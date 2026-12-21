#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT}"

if ! python3 -c 'import yaml' >/dev/null 2>&1; then
  pip3 install pyyaml >/dev/null
fi

exec python3 "${ROOT}/hack/select_releases.py" "$@"
