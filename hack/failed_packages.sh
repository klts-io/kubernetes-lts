#!/usr/bin/env bash

# Collect failed Go test packages from classic `go test` output and from
# gotestsum's pkgname-and-test-fails format used by Kubernetes v1.32+.
collect_failed_packages() {
    local log="$1"
    python3 - "$log" <<'PY'
import re
import sys

ansi = re.compile(r"\x1b\[[0-9;]*[A-Za-z]")
seen = set()
packages = []

def add(pkg: str) -> None:
    if pkg and pkg not in seen:
        seen.add(pkg)
        packages.append(pkg)

with open(sys.argv[1], errors="replace") as fh:
    for raw in fh:
        line = ansi.sub("", raw).replace("\x00", "").rstrip("\n")
        match = re.match(r"^FAIL\s+(\S+)", line)
        if match:
            add(match.group(1))
            continue
        match = re.match(r"^✖\s+(\S+)", line)
        if match:
            add(match.group(1))
            continue
        match = re.match(r"^=== FAIL:\s+(\S+)\s+", line)
        if match:
            add(match.group(1))

print("\n".join(packages))
PY
}

# Older releases record tolerated packages as k8s.io/kubernetes/... paths.
# Module-mode gotestsum reports the staging import path instead.
package_is_tolerated() {
    local failed="$1"
    local tolerated="$2"
    [[ "${failed}" == "${tolerated}" ]] && return 0
    [[ "${tolerated}" == *"/${failed}" ]] && return 0
    [[ "${failed}" == *"/${tolerated}" ]] && return 0
    return 1
}

drop_tolerated_packages() {
    local packages="$1"
    shift
    local pkg tolerate keep
    local remaining=()
    for pkg in ${packages}; do
        keep=1
        for tolerate in "$@"; do
            if package_is_tolerated "${pkg}" "${tolerate}"; then
                keep=0
                break
            fi
        done
        if [[ "${keep}" == "1" ]]; then
            remaining+=("${pkg}")
        fi
    done
    if [[ ${#remaining[@]} -gt 0 ]]; then
        printf '%s\n' "${remaining[@]}"
    fi
}
