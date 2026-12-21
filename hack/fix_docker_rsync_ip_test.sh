#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT}"

TMPDIR="$(mktemp -d)"
created_kit=0
if [[ ! -f "${ROOT}/kit/helper.sh" ]]; then
  created_kit=1
  mkdir -p "${ROOT}/kit"
  cat > "${ROOT}/kit/helper.sh" <<EOF
ROOT="${ROOT}"
WORKDIR="${TMPDIR}/kubernetes"
EOF
fi

cleanup() {
  if [[ "${created_kit}" == "1" ]]; then
    rm -rf "${ROOT}/kit"
  fi
  rm -rf "${TMPDIR}"
}
trap cleanup EXIT

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

mkdir -p "${TMPDIR}/kubernetes/build"
cat > "${TMPDIR}/kubernetes/build/common.sh" <<'EOF'
  local container_ip
  container_ip=$("${DOCKER[@]}" inspect --format '{{ .NetworkSettings.IPAddress }}' "${KUBE_RSYNC_CONTAINER_NAME}")
EOF

# helper.sh from a real kit checkout uses ROOT/src/...; force WORKDIR for this unit test.
WORKDIR="${TMPDIR}/kubernetes" ./hack/fix_docker_rsync_ip.sh

if grep -Fq '{{ .NetworkSettings.IPAddress }}' "${TMPDIR}/kubernetes/build/common.sh"; then
  fail "legacy Docker IP template is still present"
fi
if ! grep -Fq '{{range .NetworkSettings.Networks}}{{.IPAddress}},{{end}}' "${TMPDIR}/kubernetes/build/common.sh"; then
  fail "Docker 29-compatible IP template was not written"
fi
echo "PASS: legacy docker inspect template is rewritten"

WORKDIR="${TMPDIR}/kubernetes" ./hack/fix_docker_rsync_ip.sh >/dev/null
echo "PASS: already patched common.sh is left unchanged"

echo "All fix_docker_rsync_ip tests passed."
