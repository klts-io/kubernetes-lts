#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT}"

TMPDIR="$(mktemp -d)"
trap 'rm -rf "${TMPDIR}"' EXIT

mkdir -p "${ROOT}/kit"
created_kit=0
if [[ ! -f "${ROOT}/kit/helper.sh" ]]; then
  created_kit=1
  cat > "${ROOT}/kit/helper.sh" <<'EOF'
ROOT="${ROOT:-$(pwd)}"
function helper::config::list_releases() {
  echo "v1.32.13-lts.3 v1.31.14-lts.3"
}
EOF
fi

cleanup_kit() {
  if [[ "${created_kit}" == "1" ]]; then
    rm -rf "${ROOT}/kit"
  fi
  rm -rf "${TMPDIR}"
}
trap cleanup_kit EXIT

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

all_output="$(VERIFY_PATCH_DRY_RUN=1 ./hack/verify_patch.sh)"
if [[ "${all_output}" != *"v1.32.13-lts.3"* ]]; then
  fail "default verify-patch should list must releases, got: ${all_output}"
fi
echo "PASS: verify-patch default lists releases"

scoped_output="$(VERIFY_PATCH_DRY_RUN=1 ./hack/verify_patch.sh v1.28.15-lts.4 v1.23.17-lts.3)"
if [[ "${scoped_output}" != "v1.28.15-lts.4 v1.23.17-lts.3" ]]; then
  fail "scoped verify-patch should keep requested releases, got: ${scoped_output}"
fi
echo "PASS: verify-patch accepts selected releases"

echo "All verify_patch tests passed."
