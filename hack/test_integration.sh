#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

source "kit/helper.sh"
source "$(dirname "${BASH_SOURCE[0]}")/failed_packages.sh"
export KUBE_ROOT=$(dirname "$(readlink -f "$0")")/..
export TERM=linux
echo "KUBE_ROOT directory: $KUBE_ROOT"
cd "${WORKDIR}"
echo "WORKDIR directory: $WORKDIR"

TMPFILE="${TMPDIR}/test-integration.log"

# Etcd was added for testing in 1.21 and later
function test-integration() {
    # WHAT is not forwarded into the build container, so pass it on the make line.
    local what="${WHAT:-}"
    ./build/shell.sh -c "
# generate .make/go-pkgdeps.mk 
go install ./cmd/...

# run test-integration
KUBE_RUN_COPY_OUTPUT=y TERM=linux PATH=\$(pwd)/third_party/etcd:\${PATH} DBG_CODEGEN=1 make test-integration WHAT='${what}'
"
}

# grep -a: test logs can contain NUL bytes, which otherwise hide FAIL lines.
test-integration 2>&1 | tee "${TMPFILE}" | grep -a -v -E '^I\w+ ' && exit 0

echo "-------print TMPFILE:"
cat "${TMPFILE}"
echo "-------TMPFILE end."

RETRY_CASES=$(collect_failed_packages "${TMPFILE}")

if [[ -z "${RETRY_CASES}" ]]; then
    echo "!!! Test failed without FAIL cases; treating as a build or setup error"
    cat "${TMPFILE}"
    exit 1
fi

TAG=$(helper::workdir::version)

FAILURES_TOLERATED=$(helper::config::get_test_integration_failures_tolerated ${TAG})
if [[ "${FAILURES_TOLERATED}" != "" ]]; then
    echo "+++ Test failed, the case is as follows:"
    echo "${RETRY_CASES}"
    echo "+++ Failures tolerated, the case is as follows:"
    echo "${FAILURES_TOLERATED}"

    RETRY_CASES=$(drop_tolerated_packages "${RETRY_CASES}" ${FAILURES_TOLERATED})
    if [[ "${RETRY_CASES}" == "" ]]; then
        exit 0
    fi
fi

echo "+++ Test failed, will retry 5 times"
for n in {1..5}; do
    echo "+++ Test retry ${n}, the case is as follows:"
    echo "${RETRY_CASES}"
    want=$(echo ${RETRY_CASES})
    test-integration WHAT="${want}" 2>&1 | tee "${TMPFILE}" | grep -a -v -E '^I\w+ ' && exit 0
    RETRY_CASES=$(collect_failed_packages "${TMPFILE}")
done

echo "!!! Test failed, the case is as follows:"
echo "${RETRY_CASES}"

exit 1
