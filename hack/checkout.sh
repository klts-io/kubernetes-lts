#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

kit/checkout.sh $@
./hack/fix_docker_rsync_ip.sh
