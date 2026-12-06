#!/usr/bin/env bash

set -euo pipefail

repo_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
source "${repo_dir}/install.sh"

test_dir=$(mktemp -d "${TMPDIR:-/tmp}/xrayr-install-test.XXXXXX")
trap 'rm -rf -- "${test_dir}"' EXIT

payload="${test_dir}/XrayR-linux.zip"
digest="${payload}.dgst"
printf 'xrayr-test-payload\n' >"${payload}"

if command -v sha256sum >/dev/null 2>&1; then
    expected=$(sha256sum "${payload}" | awk '{print $1}')
else
    expected=$(shasum -a 256 "${payload}" | awk '{print $1}')
fi

printf 'SHA2-256= %s\n' "${expected}" >"${digest}"
verify_checksum "${payload}" "${digest}"

printf 'SHA256= %s\n' "${expected}" >"${digest}"
verify_checksum "${payload}" "${digest}"

XRAYR_EXPECTED_SHA256="${expected}" verify_checksum "${payload}" "${digest}"
if XRAYR_EXPECTED_SHA256="$(printf '%064d' 0)" verify_checksum "${payload}" "${digest}"; then
    echo "verify_checksum accepted a mismatched pinned digest" >&2
    exit 1
fi

printf 'SHA2-256= %064d\n' 0 >"${digest}"
if verify_checksum "${payload}" "${digest}"; then
    echo "verify_checksum accepted a mismatched digest" >&2
    exit 1
fi

printf 'MD5= ignored\n' >"${digest}"
if verify_checksum "${payload}" "${digest}"; then
    echo "verify_checksum accepted a digest without SHA-256" >&2
    exit 1
fi

[[ "$(normalize_version "")" == "" ]]
[[ "$(normalize_version "0.9.8")" == "v0.9.8" ]]
[[ "$(normalize_version "v0.9.8")" == "v0.9.8" ]]

check_status() {
    return 0
}

service_property() {
    case "$1" in
        MainPID) echo 12345 ;;
        NRestarts) echo 0 ;;
    esac
}

XRAYR_STARTUP_GRACE_SECONDS=1 XRAYR_STABILITY_SECONDS=0 wait_for_stable_service

service_property() {
    case "$1" in
        MainPID) echo 12345 ;;
        NRestarts) echo 1 ;;
    esac
}

if XRAYR_STARTUP_GRACE_SECONDS=1 XRAYR_STABILITY_SECONDS=0 wait_for_stable_service; then
    echo "wait_for_stable_service accepted an already-restarted process" >&2
    exit 1
fi

echo "install.sh tests passed"
