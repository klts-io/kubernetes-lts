#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERIFY="${ROOT}/.github/workflows/verify.yml"
VERIFY_RELEASE="${ROOT}/.github/workflows/verify-release.yml"

if [[ ! -f "${VERIFY}" ]]; then
  echo "missing ${VERIFY}" >&2
  exit 1
fi
if [[ ! -f "${VERIFY_RELEASE}" ]]; then
  echo "missing ${VERIFY_RELEASE}" >&2
  exit 1
fi

python3 - <<'PY'
from pathlib import Path
import sys

verify = Path(".github/workflows/verify.yml").read_text()
release = Path(".github/workflows/verify-release.yml").read_text()
errors = []

required_verify = [
    "tags:",
    "workflow_dispatch:",
    "schedule:",
    "issue_comment:",
    "select_releases.sh",
    "fromJson(needs.Select-Releases.outputs.releases)",
    "./.github/workflows/verify-release.yml",
]
for item in required_verify:
    if item not in verify:
        errors.append(f"verify.yml missing {item}")

if "Test-v1-" in verify:
    errors.append("verify.yml still contains static per-release Test jobs")

required_release = [
    "workflow_call:",
    "inputs.release",
    "make test\n",
    "make test-cmd",
    "make test-integration",
]
for item in required_release:
    if item not in release:
        errors.append(f"verify-release.yml missing {item}")

if errors:
    print("\n".join(errors), file=sys.stderr)
    sys.exit(1)

print("Verify workflows are version-scoped.")
PY
