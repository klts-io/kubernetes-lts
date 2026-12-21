#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

source "kit/helper.sh"
cd "${ROOT}"

if [[ "$#" -gt 0 ]]; then
  RELEASES="$*"
else
  RELEASES=$(helper::config::list_releases)
fi

if [[ -z "${RELEASES}" ]]; then
  echo "No releases selected for patch verification"
  exit 0
fi

if [[ "${VERIFY_PATCH_DRY_RUN:-}" == "1" ]]; then
  echo "${RELEASES}"
  exit 0
fi

make ${RELEASES}
