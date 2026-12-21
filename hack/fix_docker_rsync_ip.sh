#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

source "kit/helper.sh"

COMMON_SH="${WORKDIR}/build/common.sh"
OLD_TEMPLATE="{{ .NetworkSettings.IPAddress }}"
NEW_TEMPLATE="{{range .NetworkSettings.Networks}}{{.IPAddress}},{{end}}"

if [[ ! -f "${COMMON_SH}" ]]; then
  echo "No ${COMMON_SH}; skip Docker rsync IP fix"
  exit 0
fi

if grep -Fq "${NEW_TEMPLATE}" "${COMMON_SH}"; then
  echo "Docker rsync IP detection already supports Docker 29+"
  exit 0
fi

if ! grep -Fq "${OLD_TEMPLATE}" "${COMMON_SH}"; then
  echo "No legacy Docker IP inspect template in ${COMMON_SH}"
  exit 0
fi

# Docker Engine 29+ removed the flat NetworkSettings.IPAddress field.
# Use the per-network address, matching kubernetes/kubernetes@4815a28.
python3 - <<PY
from pathlib import Path
path = Path("${COMMON_SH}")
text = path.read_text()
old = '''container_ip=\$("\${DOCKER[@]}" inspect --format '{{ .NetworkSettings.IPAddress }}' "\${KUBE_RSYNC_CONTAINER_NAME}")'''
new = '''container_ip=\$("\${DOCKER[@]}" inspect --format '{{range .NetworkSettings.Networks}}{{.IPAddress}},{{end}}' "\${KUBE_RSYNC_CONTAINER_NAME}" | cut -d',' -f1)'''
if old not in text:
    raise SystemExit(f"legacy docker inspect line not found in {path}")
path.write_text(text.replace(old, new, 1))
print(f"Patched Docker rsync IP detection in {path}")
PY
