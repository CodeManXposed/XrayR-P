#!/usr/bin/env bash

set -euo pipefail

readonly release="v0.9.6-xrayr-2026-rc1"
readonly installer_revision="9b31eb7bf611fa09f8e3f10e4cb8c1262db30526"
readonly installer_url="https://raw.githubusercontent.com/CodeManXposed/XrayR-P/${installer_revision}/install.sh"
readonly installer_sha256="dcbdc68c6717045ee67b226d69c83b675d2eb45260bdd2f8c9add0bd8dd84414"
readonly package_sha256="e1f39bd6568d933d90c2db9c7bfa203797af15b2fd9c5d12e355c98f2873232c"

fail() {
    echo "错误: $*" >&2
    exit 1
}

sha256_file() {
    local file="$1"
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum "${file}" | awk '{print $1}'
    elif command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "${file}" | awk '{print $1}'
    else
        fail "需要 sha256sum 或 shasum，不能跳过校验。"
    fi
}

[[ ${EUID} -eq 0 ]] || fail "请使用 root 用户运行，或使用 curl ... | sudo bash。"
[[ $(uname -s) == "Linux" ]] || fail "XrayR-2026 RC1 仅提供 Linux amd64。"
case "$(uname -m)" in
    x86_64|amd64) ;;
    *) fail "XrayR-2026 RC1 仅提供 Linux amd64，当前架构为 $(uname -m)。" ;;
esac

config_before=""
if [[ -f /etc/XrayR/config.yml ]]; then
    config_before=$(sha256_file /etc/XrayR/config.yml)
fi

work_dir=$(mktemp -d "${TMPDIR:-/tmp}/xrayr-2026.XXXXXX")
trap 'rm -rf -- "${work_dir}"' EXIT
installer="${work_dir}/install.sh"

if command -v curl >/dev/null 2>&1; then
    curl -fsSL --connect-timeout 15 --retry 2 --retry-delay 2 "${installer_url}" -o "${installer}"
elif command -v wget >/dev/null 2>&1; then
    wget -q --timeout=20 --tries=2 -O "${installer}" "${installer_url}"
else
    fail "需要 curl 或 wget。"
fi

actual_installer_sha256=$(sha256_file "${installer}")
[[ "${actual_installer_sha256}" == "${installer_sha256}" ]] || fail "安装器 SHA256 校验失败。"

echo "安装固定候选版本 XrayR-2026 RC1（Linux amd64）"
echo "现有 /etc/XrayR/config.yml 将原样保留；启动失败会自动回滚旧二进制。"
XRAYR_EXPECTED_SHA256="${package_sha256}" \
XRAYR_STARTUP_GRACE_SECONDS=15 \
XRAYR_STABILITY_SECONDS=60 \
bash "${installer}" "${release}"

if [[ -n "${config_before}" ]]; then
    [[ -f /etc/XrayR/config.yml ]] || fail "更新后找不到原配置文件。"
    config_after=$(sha256_file /etc/XrayR/config.yml)
    [[ "${config_after}" == "${config_before}" ]] || fail "更新后配置文件哈希发生变化，请立即检查。"
    echo "旧配置文件 SHA256 未变化。"
fi

/usr/local/XrayR/XrayR version
echo "XrayR-2026 RC1 安装及 60 秒启动稳定性检查完成。"
