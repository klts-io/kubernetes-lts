#!/usr/bin/env bash

# Opens one issue per entry of the official Kubernetes CVE feed that this
# repository does not track yet.
#
# An entry is tracked when any issue (open or closed) has its CVE ID in the
# title. The feed also carries advisories for other Kubernetes projects
# (ingress-nginx, cluster-api providers, CSI drivers, client libraries). An
# entry gets an issue only when its "Affected Versions" section names a
# component KLTS ships. An entry without that section gets one when its text
# names a server component. Entries left out are listed in the job summary.
#
# Environment:
#   SINCE          ignore entries published before this date (YYYY-MM-DD);
#                  default is LOOKBACK_DAYS before today
#   LOOKBACK_DAYS  default 90, so one or two missed monthly runs lose nothing
#   DRY_RUN        "true" lists what would be opened and opens nothing
#   MAX_NEW        stop with an error after this many new issues (default 20)
#   LABEL          label for the new issues (default official-cve-feed)
#   FEED_FILE      read the feed from this file instead of FEED_URL

set -o errexit
set -o nounset
set -o pipefail

FEED_URL="${FEED_URL:-https://kubernetes.io/docs/reference/issues-security/official-cve-feed/index.json}"
FEED_FILE="${FEED_FILE:-}"
LOOKBACK_DAYS="${LOOKBACK_DAYS:-90}"
SINCE="${SINCE:-$(date -u -d "${LOOKBACK_DAYS} days ago" +%F)}"
LABEL="${LABEL:-official-cve-feed}"
DRY_RUN="${DRY_RUN:-false}"
MAX_NEW="${MAX_NEW:-20}"
# Matched against the "Affected Versions" section.
CORE_REGEX="${CORE_REGEX:-kube-apiserver|kube-controller-manager|kube-scheduler|kube-proxy|kubelet|kubectl|kubeadm|cloud-controller-manager|(^|[^a-z/-])kubernetes[: ]+[<>=~ ]*v?[0-9]}"
# Matched against the whole advisory when it has no such section. kubectl is
# left out here because advisories for other projects quote kubectl commands.
TEXT_REGEX="${TEXT_REGEX:-kube-apiserver|kube-controller-manager|kube-scheduler|kube-proxy|kubelet|kubeadm|cloud-controller-manager|(^|[^a-z/-])kubernetes[: ]+[<>=~ ]*v?[0-9]}"
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/stdout}"

TMP="$(mktemp -d)"
trap 'rm -rf "${TMP}"' EXIT

if [[ -n "${FEED_FILE}" ]]; then
    cp "${FEED_FILE}" "${TMP}/feed.json"
else
    curl -fsSL --retry 3 --retry-delay 10 -o "${TMP}/feed.json" "${FEED_URL}"
fi

if ! jq -e '(.items | type) == "array" and (.items | length) > 0' "${TMP}/feed.json" >/dev/null; then
    echo "The CVE feed has no items array: ${FEED_URL}" >&2
    exit 1
fi

gh issue list --state all --limit 10000 --json title --jq '.[].title' >"${TMP}/titles.txt"

# Prints the "Affected Versions" section of an advisory read from stdin.
function affected_section() {
    awk '
        done { next }
        # Only a heading counts, not "one of the affected versions listed below".
        !found {
            if (match(tolower($0), /^[#* ]*affected versions/)) {
                found = 1
                print substr($0, RLENGTH + 1)
            }
            next
        }
        /^(#+ |\*\*[A-Za-z])/ { done = 1; next }
        { print }
    '
}

created=0
tracked=0
declare -a skipped=()

{
    echo "## CVE feed"
    echo
    echo "Entries published since ${SINCE}. Dry run: ${DRY_RUN}."
    echo
} >>"${SUMMARY}"

while IFS= read -r item; do
    id="$(jq -r '.id // ""' <<<"${item}")"
    summary="$(jq -r '.summary // ""' <<<"${item}")"
    url="$(jq -r '.url // ""' <<<"${item}")"

    if ! [[ "${id}" =~ ^CVE-[0-9]+-[0-9]+$ ]]; then
        echo "Skip an entry with an unexpected id: ${id}" >&2
        continue
    fi

    # CVE-2026-2270 must not match CVE-2026-22701.
    if grep -qiE -- "${id}([^0-9]|\$)" "${TMP}/titles.txt"; then
        tracked=$((tracked + 1))
        continue
    fi

    jq -r '.content_text // ""' <<<"${item}" >"${TMP}/content.txt"
    section="$(affected_section <"${TMP}/content.txt")"
    if [[ -n "${section//[[:space:]]/}" ]]; then
        applies="$(grep -ciE -- "${CORE_REGEX}" <<<"${section}" || true)"
    else
        applies="$( { echo "${summary}"; cat "${TMP}/content.txt"; } | grep -ciE -- "${TEXT_REGEX}" || true)"
    fi
    if [[ "${applies}" -eq 0 ]]; then
        skipped+=("| ${id} | ${summary//|/\\|} | ${url} |")
        continue
    fi

    # The rating is either "rated **High** (...)" or follows the CVSS link, as
    # in "CVSS Rating: [CVSS:3.1/...](...) - Medium (5.8)".
    severity="$(grep -iE '(^|[^a-z])rated[^a-z]|CVSS' "${TMP}/content.txt" |
        grep -oiwE 'critical|high|medium|low' | head -n 1 | tr '[:upper:]' '[:lower:]' || true)"

    title="${id}: ${summary}"
    title="${title:0:250}"

    {
        echo "Upstream official CVE feed issue: ${url}"
        echo
        echo "- CVE record: $(jq -r '.external_url // "n/a"' <<<"${item}")"
        echo "- Published: $(jq -r '.date_published // "n/a"' <<<"${item}")"
        echo "- Feed status: $(jq -r '.status // "n/a"' <<<"${item}")"
        echo "- Announcement: $(jq -r '._kubernetes_io.google_group_url // "n/a"' <<<"${item}")"
        echo
        echo "<details>"
        echo "<summary>Advisory text from the official CVE feed</summary>"
        echo
        # Code spans keep the acknowledged people from being notified.
        head -c 55000 "${TMP}/content.txt" |
            sed -E 's#(^|[^[:alnum:]_./`@-])@([[:alnum:]][[:alnum:]/-]*)#\1`@\2`#g'
        echo
        echo
        echo "</details>"
        echo
        echo "### KLTS follow-up"
        echo
        echo "- [ ] Affected maintained KLTS lines:"
        echo "- [ ] kubernetes-lts PR:"
        echo "- [ ] website PR (if needed):"
        echo
        echo "Opened by \`hack/cve_feed_issues.sh\` from the [official Kubernetes CVE feed](https://kubernetes.io/docs/reference/issues-security/official-cve-feed/)."
    } >"${TMP}/body.md"

    if [[ "${created}" -ge "${MAX_NEW}" ]]; then
        echo "More than ${MAX_NEW} new entries. Check SINCE and the existing issue titles, then rerun." | tee -a "${SUMMARY}" >&2
        exit 1
    fi

    labels=(--label "${LABEL}")
    if [[ -n "${severity}" ]]; then
        labels+=(--label "priority/${severity}")
    fi

    if [[ "${DRY_RUN}" == "true" ]]; then
        echo "- Would open: ${title} (${labels[*]})" | tee -a "${SUMMARY}"
    else
        new_url="$(gh issue create --title "${title}" --body-file "${TMP}/body.md" "${labels[@]}")"
        echo "- Opened ${new_url}: ${title}" | tee -a "${SUMMARY}"
    fi
    created=$((created + 1))
done < <(jq -c --arg since "${SINCE}" '[.items[] | select((.date_published // "") >= $since)] | sort_by(.date_published) | .[]' "${TMP}/feed.json")

{
    echo
    echo "New: ${created}. Already tracked: ${tracked}. Left out as not a KLTS component: ${#skipped[@]}."
    if [[ "${#skipped[@]}" -gt 0 ]]; then
        echo
        echo "| Left out | Summary | Upstream |"
        echo "| --- | --- | --- |"
        printf '%s\n' "${skipped[@]}"
    fi
} >>"${SUMMARY}"
