#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT}"

SELECT="${ROOT}/hack/select_releases.sh"
TMPDIR="$(mktemp -d)"
trap 'rm -rf "${TMPDIR}"' EXIT

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

json_releases() {
  python3 -c 'import json,sys; print(",".join(json.load(sys.stdin)["releases"]))'
}

json_field() {
  local field="$1"
  python3 -c "import json,sys; print(json.load(sys.stdin)['${field}'])"
}

expect_releases() {
  local label="$1"
  local expected="$2"
  shift 2
  local output
  output="$("${SELECT}" "$@")"
  local actual
  actual="$(printf '%s' "${output}" | json_releases)"
  if [[ "${actual}" != "${expected}" ]]; then
    echo "${output}" >&2
    fail "${label}: expected releases '${expected}', got '${actual}'"
  fi
  echo "PASS: ${label}"
}

expect_field() {
  local label="$1"
  local field="$2"
  local expected="$3"
  shift 3
  local output
  output="$("${SELECT}" "$@")"
  local actual
  actual="$(printf '%s' "${output}" | json_field "${field}")"
  if [[ "${actual}" != "${expected}" ]]; then
    echo "${output}" >&2
    fail "${label}: expected ${field}='${expected}', got '${actual}'"
  fi
  echo "PASS: ${label}"
}

expect_fail() {
  local label="$1"
  shift
  if "${SELECT}" "$@" >/dev/null 2>"${TMPDIR}/err"; then
    fail "${label}: expected command to fail"
  fi
  echo "PASS: ${label}"
}

MUST_ALL="$(python3 - <<'PY'
import yaml
cfg = yaml.safe_load(open("releases.yml"))
print(",".join(r["name"] for r in cfg["releases"] if r.get("must") is True))
PY
)"

expect_releases "docs only" "" \
  --event pull_request --changed-file README.md

expect_field "docs only skips tests" run_tests False \
  --event pull_request --changed-file README.md

expect_releases "single patch file" "v1.18.20-lts.4" \
  --event pull_request --changed-file patches/nokmem.1.20.patch

expect_releases "inherited ci patch" "v1.32.13-lts.3" \
  --event pull_request --changed-file patches/bump-go-1-25-9.1.32.patch

expect_releases "shared hack change" "${MUST_ALL}" \
  --event pull_request --changed-file hack/test.sh

expect_releases "makefile change" "${MUST_ALL}" \
  --event pull_request --changed-file Makefile

expect_releases "unknown file" "" \
  --event pull_request --changed-file OWNERS.extra

expect_field "unknown file skips tests" run_tests False \
  --event pull_request --changed-file something-unknown.txt

expect_releases "tag selects exact release" "v1.28.15-lts.4" \
  --event push --tag v1.28.15-lts.4

expect_fail "unknown tag fails" \
  --event push --tag v1.99.0-lts.0

expect_releases "/test minor 1.28" "v1.28.15-lts.4,v1.28.15-lts.0" \
  --event issue_comment --comment-body "/test 1.28"

expect_releases "/test exact and minor" "v1.32.13-lts.3,v1.28.15-lts.4,v1.28.15-lts.0" \
  --event issue_comment --comment-body "/test v1.32.13-lts.3 1.28"

expect_releases "/test all" "${MUST_ALL}" \
  --event issue_comment --comment-body "/test all"

expect_fail "unknown /test selector fails" \
  --event issue_comment --comment-body "/test 1.99"

expect_field "non-test comment skipped" run_format False \
  --event issue_comment --comment-body "looks good"

expect_releases "schedule runs all" "${MUST_ALL}" \
  --event schedule

expect_releases "dispatch default all" "${MUST_ALL}" \
  --event workflow_dispatch --dispatch-release all

expect_releases "dispatch one release" "v1.23.17-lts.3" \
  --event workflow_dispatch --dispatch-release v1.23.17-lts.3

python3 - <<PY
import pathlib, yaml
src = pathlib.Path("releases.yml").read_text()
pathlib.Path("${TMPDIR}/base-releases.yml").write_text(src)
cfg = yaml.safe_load(src)
for release in cfg["releases"]:
    if release.get("name") == "v1.32.13-lts.3":
        release["patches"] = ["fix-scheduler-volumebinding.1.28"]
        break
pathlib.Path("${TMPDIR}/head-releases.yml").write_text(yaml.safe_dump(cfg, sort_keys=False))
PY

expect_releases "releases.yml entry change" "v1.32.13-lts.3" \
  --event pull_request \
  --changed-file releases.yml \
  --releases-yml "${TMPDIR}/head-releases.yml" \
  --base-releases-yml "${TMPDIR}/base-releases.yml"

python3 - <<PY
import pathlib, yaml
src = pathlib.Path("releases.yml").read_text()
cfg = yaml.safe_load(src)
for release in cfg["releases"]:
    if release.get("name") == "v1.31.14-ci":
        patches = list(release.get("patches") or [])
        patches.append("fix-allocsperrun-parallel")
        release["patches"] = patches
        break
pathlib.Path("${TMPDIR}/head-ci-releases.yml").write_text(yaml.safe_dump(cfg, sort_keys=False))
PY

expect_releases "base ci release change" "v1.31.14-lts.3" \
  --event push \
  --changed-file releases.yml \
  --releases-yml "${TMPDIR}/head-ci-releases.yml" \
  --base-releases-yml "${TMPDIR}/base-releases.yml"

python3 - <<PY
import copy, pathlib, yaml
cfg = yaml.safe_load(pathlib.Path("releases.yml").read_text())

def write(name, data):
    pathlib.Path("${TMPDIR}/" + name).write_text(yaml.safe_dump(data, sort_keys=False))

special = copy.deepcopy(cfg)
special["releases"][:0] = [
    {"name": "v1.20.2-lts.9", "base_release": "v1.20.2-ci", "must": False, "patches": []},
    {"name": "v1.20.2-ci", "base_release": "v1.20.2", "patches": ["no-delete-images.1.24"]},
]
write("special.yml", special)

special_ci = copy.deepcopy(special)
special_ci["releases"][1]["patches"].append("nokmem.1.20")
write("special-ci.yml", special_ci)

ended = copy.deepcopy(cfg)
for release in ended["releases"]:
    if release["name"] == "v1.32.13-lts.3":
        release["must"] = False
write("ended.yml", ended)
PY

expect_releases "new must:false release is tested" "v1.20.2-lts.9" \
  --event pull_request --changed-file releases.yml \
  --releases-yml "${TMPDIR}/special.yml" \
  --base-releases-yml "${TMPDIR}/base-releases.yml"

expect_releases "new must:false release is kept with shared changes" "v1.20.2-lts.9,${MUST_ALL}" \
  --event pull_request --changed-file releases.yml --changed-file Makefile \
  --releases-yml "${TMPDIR}/special.yml" \
  --base-releases-yml "${TMPDIR}/base-releases.yml"

expect_releases "base-only change skips must:false release" "" \
  --event pull_request --changed-file releases.yml \
  --releases-yml "${TMPDIR}/special-ci.yml" \
  --base-releases-yml "${TMPDIR}/special.yml"

expect_field "base-only change names the skipped release" reason \
  "not tested by default (must: false), use /test <release>: v1.20.2-lts.9; releases.yml entries changed" \
  --event pull_request --changed-file releases.yml \
  --releases-yml "${TMPDIR}/special-ci.yml" \
  --base-releases-yml "${TMPDIR}/special.yml"

expect_releases "ending maintenance does not test the release" "" \
  --event pull_request --changed-file releases.yml \
  --releases-yml "${TMPDIR}/ended.yml" \
  --base-releases-yml "${TMPDIR}/base-releases.yml"

expect_releases "tag selects must:false release" "v1.20.2-lts.9" \
  --event push --tag v1.20.2-lts.9 --releases-yml "${TMPDIR}/special.yml"

expect_fail "ci base is not a release tag" \
  --event push --tag v1.20.2-ci --releases-yml "${TMPDIR}/special.yml"

expect_releases "/test exact must:false release" "v1.20.2-lts.9" \
  --event issue_comment --comment-body "/test v1.20.2-lts.9" --releases-yml "${TMPDIR}/special.yml"

expect_releases "/test patch version reaches must:false release" "v1.20.2-lts.9" \
  --event issue_comment --comment-body "/test 1.20.2" --releases-yml "${TMPDIR}/special.yml"

expect_fail "/test minor stays within must releases" \
  --event issue_comment --comment-body "/test 1.20" --releases-yml "${TMPDIR}/special.yml"

expect_releases "dispatch must:false release" "v1.20.2-lts.9" \
  --event workflow_dispatch --dispatch-release v1.20.2-lts.9 --releases-yml "${TMPDIR}/special.yml"

expect_releases "schedule skips must:false release" "${MUST_ALL}" \
  --event schedule --releases-yml "${TMPDIR}/special.yml"

expect_releases "multi-version patch files" "v1.32.13-lts.3,v1.28.15-lts.4" \
  --event pull_request \
  --changed-file patches/bump-go-1-25-9.1.32.patch \
  --changed-file patches/fix-scheduler-volumebinding.1.28.patch

echo "All select_releases tests passed."
