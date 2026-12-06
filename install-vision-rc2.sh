#!/usr/bin/env bash

set -euo pipefail

readonly release="v0.9.6-vision-quic-rc2"
readonly installer_url="https://raw.githubusercontent.com/CodeManXposed/XrayR-P/${release}/install.sh"
readonly installer_sha256="ba9fe5b563331a1619097198cb6970221b422d6f0fb9b3ebe897556cdceb8ceb"
readonly package_sha256="f2743ece4ef5ac475aaf33607ea5c7a30bd239f81a4bebe158c82d77c7015b41"

fail() {
    echo "错误: $*" >&2
    exit 1
}

[[ ${EUID} -eq 0 ]] || fail "请使用 root 用户运行，或使用 curl ... | sudo bash。"
[[ $(uname -s) == "Linux" ]] || fail "此候选版本仅提供 Linux amd64。"
case "$(uname -m)" in
    x86_64|amd64) ;;
    *) fail "此候选版本仅提供 Linux amd64，当前架构为 $(uname -m)。" ;;
esac

work_dir=$(mktemp -d "${TMPDIR:-/tmp}/xrayr-vision-rc2.XXXXXX")
trap 'rm -rf -- "${work_dir}"' EXIT
installer="${work_dir}/install.sh"

if command -v curl >/dev/null 2>&1; then
    curl -fsSL --connect-timeout 15 --retry 2 --retry-delay 2 "${installer_url}" -o "${installer}"
elif command -v wget >/dev/null 2>&1; then
    wget -q --timeout=20 --tries=2 -O "${installer}" "${installer_url}"
else
    fail "需要 curl 或 wget。"
fi

if command -v sha256sum >/dev/null 2>&1; then
    actual_installer_sha256=$(sha256sum "${installer}" | awk '{print $1}')
elif command -v shasum >/dev/null 2>&1; then
    actual_installer_sha256=$(shasum -a 256 "${installer}" | awk '{print $1}')
else
    fail "需要 sha256sum 或 shasum，不能跳过校验。"
fi

[[ "${actual_installer_sha256}" == "${installer_sha256}" ]] || fail "安装器 SHA256 校验失败。"

echo "安装固定候选版本 ${release}（Linux amd64）"
XRAYR_EXPECTED_SHA256="${package_sha256}" bash "${installer}" "${release}"
