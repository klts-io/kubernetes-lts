#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

source "kit/helper.sh"
cd "${WORKDIR}"

TMPFILE="${TMPDIR}/test.log"

# grep -a: test logs can contain NUL bytes, which otherwise hide FAIL lines.
./build/run.sh make test 2>&1 | tee "${TMPFILE}" | grep -a -v -E '^I\w+ ' && exit 0

RETRY_CASES=$(grep -a -E '^FAIL\s+k8s.io/kubernetes' "${TMPFILE}" | awk '{print $2}' || echo "")

if [[ -z "${RETRY_CASES}" ]]; then
    echo "!!! Test failed without FAIL cases; treating as a build or setup error"
    cat "${TMPFILE}"
    exit 1
fi

TAG=$(helper::workdir::version)

FAILURES_TOLERATED=$(helper::config::get_test_failures_tolerated ${TAG})
if [[ "${FAILURES_TOLERATED}" != "" ]]; then
    echo "+++ Test failed, the case is as follows:"
    echo "${RETRY_CASES}"
    echo "+++ Failures tolerated, the case is as follows:"
    echo "${FAILURES_TOLERATED}"

    for tolerate in ${FAILURES_TOLERATED}; do
        RETRY_CASES=$(echo "${RETRY_CASES}" | grep -v -E "^${tolerate}$" || echo "")
    done
    if [[ "${RETRY_CASES}" == "" ]]; then
        exit 0
    fi
fi

echo "+++ Test failed, will retry 5 times"
for n in {1..5}; do
    echo "+++ Test retry ${n}, the case is as follows:"
    echo "${RETRY_CASES}"
    want=$(echo ${RETRY_CASES})
    ./build/run.sh make test WHAT="${want}" 2>&1 | tee "${TMPFILE}" | grep -a -v -E '^I\w+ ' && exit 0
    RETRY_CASES=$(grep -a -E '^FAIL\s+k8s.io/kubernetes' "${TMPFILE}" | awk '{print $2}' || echo "")
done

echo "!!! Test failed, the case is as follows:"
echo "${RETRY_CASES}"

exit 1
