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

uname() { [[ "$1" == -m ]] && printf 'aarch64\n'; }
detect_arch
[[ "${arch}" == "arm64-v8a" ]]
unset -f uname

release=centos
rpm() { [[ "$1" == -q ]]; }
yum() { echo "yum should not run when dependencies are installed" >&2; return 1; }
install_base
unset -f rpm yum

families="${test_dir}/address-families"
curl() {
    printf '%s\n' "$1" >>"${families}"
    [[ "$1" == -6 ]]
}
download https://example.invalid/test "${test_dir}/download"
[[ "$(cat "${families}")" == $'-4\n-6' ]]
unset -f curl

systemctl() {
    [[ "$1" == show && "$2" == XrayR && "$3" == -p && "$#" == 4 ]] || return 1
    case "$4" in
        MainPID) echo 'MainPID=12345' ;;
        NRestarts)
            if [[ "${MOCK_SYSTEMD_OLD:-0}" == 0 ]]; then echo 'NRestarts=3'; fi
            ;;
    esac
}

[[ "$(service_property MainPID)" == 12345 ]]
MOCK_SYSTEMD_OLD=1
[[ -z "$(service_property NRestarts)" ]]
MOCK_SYSTEMD_OLD=0
[[ "$(service_property NRestarts)" == 3 ]]
unset -f systemctl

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

XRAYR_STARTUP_GRACE_SECONDS=1 XRAYR_STABILITY_SECONDS=0 wait_for_stable_service

printf '0\n' >"${test_dir}/restart-reads"
service_property() {
    case "$1" in
        MainPID) echo 12345 ;;
        NRestarts)
            reads=$(cat "${test_dir}/restart-reads")
            printf '%s\n' "$((reads + 1))" >"${test_dir}/restart-reads"
            if [[ "${reads}" == 0 ]]; then echo 1; else echo 2; fi
            ;;
    esac
}

if XRAYR_STARTUP_GRACE_SECONDS=1 XRAYR_STABILITY_SECONDS=1 wait_for_stable_service; then
    echo "wait_for_stable_service accepted a process that restarted during observation" >&2
    exit 1
fi

echo "install.sh tests passed"
