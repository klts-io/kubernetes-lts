#!/usr/bin/env bash
# Applies the 2026-12-28 issue cleanup to klts-io/kubernetes-lts. Needs gh with issue write access.
# An issue whose body changed since the new text was written is skipped.
set -euo pipefail
export GH_REPO=klts-io/kubernetes-lts
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

body_sha() { printf '%s' "$1" | python3 -c 'import hashlib,sys; print(hashlib.sha256(sys.stdin.read().rstrip("\n").encode()).hexdigest())'; }

replace_body() { # number, expected sha of the current body, new body file, extra gh args
  local n=$1 want=$2 file=$3; shift 3
  if [ "$(body_sha "$(gh issue view "$n" --json body --jq .body)")" != "$want" ]; then
    echo "#$n: body changed or already updated, skipped"; return
  fi
  gh issue edit "$n" --body-file "$file" "$@"
}

# 297: add the CVE feed line, then close 117
gh issue view 297 --json body --jq .body > "$tmp/297.md"
if ! grep -q 'official-cve-feed' "$tmp/297.md"; then
  python3 - "$tmp/297.md" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding="utf-8").read()
anchor="- [ ] Check that historical release links remain available and record any broken links.\n"
if s.count(anchor)!=1: sys.exit("#297: checklist changed, stopped before closing #117")
s=s.replace(anchor,anchor+"- [ ] Check the [official CVE feed](https://kubernetes.io/docs/reference/issues-security/official-cve-feed/) for CVEs published since the last review, and open an issue for each one that affects a KLTS line.\n")
open(p,"w",encoding="utf-8").write(s)
PY
  gh issue edit 297 --body-file "$tmp/297.md"
fi
if [ "$(gh issue view 117 --json state --jq .state)" = OPEN ]; then
  gh issue close 117 --reason completed --comment "Checking the official CVE feed is now part of the monthly checklist in #297. Automating it is tracked in #164."
fi

# 255: next-release tracker
cat > "$tmp/255.md" <<'BODY_255'
Tracker for the next KLTS release, targeting the 2027-01-31 month-end review in #297.

The original scope of this issue, releasing v1.16–v1.34 with the 2026 CVE patchset, is done. All 19 tags were published as GitHub Releases by 2026-12-24. The dependency and Go fixes merged since then are on `main` and in no published tag.

## On main, not in a published tag

- #289, then #291: `golang.org/x/net` v0.64.0, `x/text` v0.44.0 and `x/crypto` v0.60.0 on v1.16–v1.34. #291 supersedes the v0.23.0 pin from #289.
- #281: Go 1.26.11 on v1.16–v1.34. Published tags use Go 1.25.9, Go 1.25.11 on v1.33, and Go 1.26.10 on v1.34.
- #290: OpenTelemetry v1.47.0 on v1.26–v1.34 for CVE-2026-128086.
- #292: `must: true` is v1.18, v1.23 and v1.26–v1.34.

## Open dependency work

- #285: spdystream CVE-2026-35469, v1.21–v1.32, with v1.16–v1.20 to be confirmed
- #286: grpc-go CVE-2026-84304, v1.16–v1.34
- #288: protobuf CVE-2024-24786, v1.22–v1.25
- #295: Go 1.26.12. The kube-cross and go-runner images were still missing from registry.k8s.io on 2026-12-28.

## Blocking: Verify fails on main

The last completed full run on `main` is the 2026-12-25 scheduled run on `40c3a0b`: https://github.com/klts-io/kubernetes-lts/actions/runs/51834082809. 15 of 38 jobs failed. v1.18 and v1.23 passed every job. The previous scheduled run failed only on v1.18 Test, so these failures appeared with the changes merged after it.

| Lines | Job | Failure |
| --- | --- | --- |
| v1.30–v1.32 | Test | `go vet` errors under Go 1.26: `%q` with integer arguments and non-constant format strings. #281 added `fix-go1.26-compat` only up to v1.29. |
| v1.33, v1.34 | Test | Packages fail to build, for example `pkg/kubelet/images`. The log does not show the compiler error. |
| v1.29–v1.31 | Test | CEL `unicode_strings` cases in `TestValidationExpressions` and `TestCelCostStability`. Cause not diagnosed. |
| v1.26–v1.28 | Test-Integration | `TestAPIServerTracing` times out waiting for traces on every retry. #290 raised the OTLP exporter on these lines, which is the first thing to check. |
| v1.30–v1.34 | Test-Integration | Build failures in `apiextensions-apiserver/test/integration` or `scheduler_perf`, plus individual test failures. |

## Release names

| Current tag | Next tag | must |
| --- | --- | --- |
| `v1.34.13-lts.0` | `v1.34.13-lts.1` | true |
| `v1.33.13-lts.0` | `v1.33.13-lts.1` | true |
| `v1.32.13-lts.3` | `v1.32.13-lts.4` | true |
| `v1.31.14-lts.3` | `v1.31.14-lts.4` | true |
| `v1.30.14-lts.3` | `v1.30.14-lts.4` | true |
| `v1.29.15-lts.3` | `v1.29.15-lts.4` | true |
| `v1.28.15-lts.4` | `v1.28.15-lts.5` | true |
| `v1.27.16-lts.3` | `v1.27.16-lts.4` | true |
| `v1.26.15-lts.3` | `v1.26.15-lts.4` | true |
| `v1.25.16-lts.3` | `v1.25.16-lts.4` | false |
| `v1.24.17-lts.3` | `v1.24.17-lts.4` | false |
| `v1.23.17-lts.3` | `v1.23.17-lts.4` | true |
| `v1.22.17-lts.3` | `v1.22.17-lts.4` | false |
| `v1.21.14-lts.4` | `v1.21.14-lts.5` | false |
| `v1.20.15-lts.4` | `v1.20.15-lts.5` | false |
| `v1.19.16-lts.5` | `v1.19.16-lts.6` | false |
| `v1.18.20-lts.4` | `v1.18.20-lts.5` | true |
| `v1.17.17-lts.4` | `v1.17.17-lts.5` | false |
| `v1.16.15-lts.4` | `v1.16.15-lts.5` | false |

Do not republish `v1.28.15-lts.0`.

## Tasks

- [x] Recheck the `v1.18.20-lts.4` Test failure. It passed in the 2026-12-25 run, after the log handling fix in #281.
- [ ] Fix the Verify failures above and get a green full run on `main`.
- [ ] Decide which of #285, #286, #288 and #295 this release waits for.
- [ ] Decide whether `must: false` lines are published in the same batch.
- [ ] Bump `releases.yml` and the README version table to the next names.
- [ ] Tag, publish, and confirm Images, Packages, Source and Verify for each new tag.
BODY_255
replace_body 255 1a6c05ef128b34e6d2d2141f7b23597fbde2e43790b27b73b44199faccfa48cc "$tmp/255.md" --title "Release v1.16–v1.34 at the 2027-01-31 month-end"

# 273: status after the child issues were closed
cat > "$tmp/273.md" <<'BODY_273'
Tracking issue for the KLTS dependency vulnerability scan across published `v1.16`–`v1.34` sources in `klts-io/kubernetes`.

This issue keeps the scan coverage, package pins, and the P2/P3 backlog. Each P0 and P1 item has its own child issue.

## Status on 2026-12-28

All P0 items are fixed on `main`. Three P1 items are open: #285, #286 and #288. None of the fixes are in a published tag yet; the release is tracked in #255. `govulncheck` has not been re-run on `main`.

## Scan coverage

As of 2026-12-24:

- `v1.24`–`v1.34`: symbol-level scan of all seven components.
- `v1.16`–`v1.23`: symbol-level scan of `kube-apiserver` only. `kubelet` and `kube-controller-manager` symbol scans on those lines exceeded the 8G scan host (swap thrashing) and were stopped. Other components on `v1.16`–`v1.23` stay at package-level conclusions.
- The symbol-level result tables are still being collected. Package pins below are from the published `go.mod` of each current LTS tag.

## Priority

- **P0**: paths on `kube-apiserver` that are reachable before authentication.
- **P1**: reachable, but needs an authenticated user or a peer the component already trusts.
- **P2**: old lines only, or a narrow trigger. Tracked here, no child issue yet.
- **P3**: record "not applicable" conclusions and run the scan on a schedule.

`main` builds v1.16–v1.34 with Go 1.26.11 since #281, which closed #228. Go 1.26.12 is tracked in #295.

Published Go toolchains today:

| Lines | Published Go |
| --- | --- |
| v1.16–v1.32 | 1.25.9 |
| v1.33 | 1.25.11 |
| v1.34 | 1.26.10 |

## P0 children, fixed on main

- [x] `golang.org/x/net` HTTP/2 server below v0.23.0 on v1.16–v1.26: #274, fixed by #289
- [x] October 2026 `golang.org/x/net` HTTP/2 server CVEs on all 19 lines: #275, #282, #283, fixed by #291 with x/net v0.64.0
- [x] OpenTelemetry baggage parse, CVE-2026-128086, on v1.26–v1.34: #276, #284, fixed by #290 with otel v1.47.0

## P1 children

- [ ] #285: `github.com/moby/spdystream` CVE-2026-35469 on v1.21–v1.32, with v1.16–v1.20 to be confirmed (replaces #277)
- [ ] #286: `google.golang.org/grpc` CVE-2026-84304 on v1.16–v1.34 (replaces #278)
- [x] `golang.org/x/net` client, IDNA and html tokenizer, plus `golang.org/x/text`: #279, #287, fixed by #291 with x/text v0.44.0
- [ ] #288: `google.golang.org/protobuf` CVE-2024-24786 on v1.22–v1.25 (replaces #280)

## Published package pins

These are the published tags, not `main`.

| Tag | x/net | x/text | x/crypto | grpc | protobuf | spdystream | otel |
| --- | --- | --- | --- | --- | --- | --- | --- |
| v1.16.15-lts.4 | 20191004 | v0.3.2 | 20200220 | v1.23.0 | golang/protobuf v1.3.1 | docker/spdystream | — |
| v1.17.17-lts.4 | 20191004 | v0.3.2 | 20200220 | v1.23.1 | golang/protobuf v1.3.2 | docker/spdystream | — |
| v1.18.20-lts.4 | 20201110 | v0.3.2 | 20200220 (replace) | v1.26.0 | golang/protobuf v1.3.2 | docker/spdystream | — |
| v1.19.16-lts.5 | 20201110 | v0.3.3 | 20200622 | v1.27.0 | v1.24.0 | docker/spdystream | — |
| v1.20.15-lts.4 | 20201110 | v0.3.6 | 20201002 | v1.27.1 | v1.25.0 | docker/spdystream | — |
| v1.21.14-lts.4 | 20211209 | v0.3.6 | 20211202 | v1.27.1 | v1.26.0 | moby v0.2.0 | — |
| v1.22.17-lts.3 | 20211209 | v0.3.6 | 20210220 | v1.38.0 | v1.26.0 | moby v0.2.0 | v0.20.0 |
| v1.23.17-lts.3 | v0.7.0 | v0.7.0 | 20220214 | v1.40.0 | v1.27.1 | moby v0.2.0 | v0.20.0 |
| v1.24.17-lts.3 | v0.8.0 | v0.8.0 | 20220214 | v1.40.0 | v1.27.1 | moby v0.2.0 | v0.20.0 |
| v1.25.16-lts.3 | v0.17.0 | v0.13.0 | v0.14.0 | v1.47.0 | v1.28.0 | moby v0.2.0 | v0.20.0 |
| v1.26.15-lts.3 | v0.17.0 | v0.13.0 | v0.14.0 | v1.56.3 | v1.33.0 | moby v0.2.0 | v1.10.0 |
| v1.27.16-lts.3 | v0.23.0 | v0.14.0 | v0.21.0 | v1.56.3 | v1.33.0 | moby v0.2.0 | v1.10.0 |
| v1.28.15-lts.4 | v0.23.0 | v0.14.0 | v0.21.0 | v1.56.3 | v1.33.0 | moby v0.2.0 | v1.10.0 |
| v1.29.15-lts.3 | v0.23.0 | v0.14.0 | v0.21.0 | v1.58.3 | v1.33.0 | moby v0.2.0 | v1.19.0 |
| v1.30.14-lts.3 | v0.23.0 | v0.14.0 | v0.21.0 | v1.58.3 | v1.33.0 | moby v0.2.0 | v1.19.0 |
| v1.31.14-lts.3 | v0.26.0 | v0.16.0 | v0.24.0 | v1.65.0 | v1.34.2 | moby v0.4.0 | v1.28.0 |
| v1.32.13-lts.3 | v0.30.0 | v0.19.0 | v0.28.0 | v1.65.0 | v1.35.1 | moby v0.5.0 | v1.28.0 |
| v1.33.13-lts.0 | v0.38.0 | v0.23.0 | v0.36.0 | v1.68.1 | v1.36.5 | moby v0.5.1 | v1.41.0 |
| v1.34.13-lts.0 | v0.56.0 | v0.39.0 | v0.53.0 | v1.72.1 | v1.36.12 | moby v0.5.1 | v1.41.0 |

Fix floors used by the child issues: `x/net` v0.23.0 for the older HTTP/2 server CVEs, `x/net` v0.60.0 for the October 2026 set, `otel` v1.47.0, `spdystream` v0.5.1, `grpc` v1.83.1, `protobuf` v1.33.0.

## P2, tracked here

These stay on this issue. Most are compiled in and not called on the scanned paths.

- `golang.org/x/crypto/ssh` on v1.16–v1.21 SSH tunnel. `main` has x/crypto v0.60.0 since #291, which closed #158 (CVE-2022-27191) and #129 (CVE-2021-43565).
- `oauth2` / `jws`, `jwt`, `go-jose`.
- `runc` / `ebpf` and similar node-side modules.

## P3, tracked here

- [ ] Re-run `govulncheck` on `main` and confirm the fixed advisories are gone (carried over from #279, #283 and #287).
- [ ] Record "not applicable" conclusions from the scan, including package hits with no call path.
- [ ] Record the v1.16–v1.20 spdystream conclusion from #285 and the v1.16–v1.21 protobuf conclusion from #288.
- [ ] Re-run the scan on a schedule.

Kubernetes CVEs are outside this scan. The monthly review in #297 covers them, and #164 tracks automating the official CVE feed.

## Related issues

| Issue | Relation |
| --- | --- |
| #255 | Next release, which publishes the fixes above. |
| #295 | Go 1.26.12, stdlib CVEs. |
| #228, #229 | Go toolchain parity. Closed by the move to Go 1.26.11 in #281. |
| #206 | otelhttp CVE-2023-45142 on v1.25. Closed as not planned; v1.25 is past its maintenance end. |
| #128 | x/text CVE-2021-38561. Closed, fixed on `main` by #291. |
| #101 | gogo-protobuf CVE-2021-3121. Closed. Different from CVE-2024-24786. |
| #119 | CVE-2021-29923, Go IP parsing. Closed as not planned; there is no upstream fix to backport. |

## Labels

P0 children should carry `priority/critical`. P1 children should carry `priority/high`. P2 maps to `priority/medium`. P3 maps to `priority/low`. The creating token could open issues and could not add labels.
BODY_273
replace_body 273 3823cf41029a37172147b20464de4b5e216395eb74d629bbd8d607586e6d6147 "$tmp/273.md"
