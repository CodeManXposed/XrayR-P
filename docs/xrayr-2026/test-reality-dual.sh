#!/usr/bin/env bash

set -euo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
source_root=${XRAYR_2026_SOURCE_ROOT:-${repo_root}}
work_dir=$(mktemp -d "${TMPDIR:-/tmp}/xrayr-2026-reality.XXXXXX")
server_pid=""
web_pid=""
client_pid=""

cleanup() {
    [[ -z "${client_pid}" ]] || kill "${client_pid}" 2>/dev/null || true
    [[ -z "${server_pid}" ]] || kill "${server_pid}" 2>/dev/null || true
    [[ -z "${web_pid}" ]] || kill "${web_pid}" 2>/dev/null || true
    [[ ! -d "${work_dir}" ]] || rm -rf -- "${work_dir}"
}
trap cleanup EXIT

case "$(uname -s)/$(uname -m)" in
    Linux/x86_64|Linux/amd64)
        old_asset="Xray-linux-64.zip"
        mihomo_asset="mihomo-linux-amd64-v1.19.34.gz"
        mihomo_sha256="223fab877e5795ce780ba39902e5f0b1113c1256ae244a7160f1165e017e9ccc"
        ;;
    Darwin/arm64)
        old_asset="Xray-macos-arm64-v8a.zip"
        mihomo_asset="mihomo-darwin-arm64-v1.19.34.gz"
        mihomo_sha256="1a7a20eca63fbbaec90137717465bfde488d0db2a3a79b8fadebf9b2545b6e4c"
        ;;
    *)
        echo "unsupported test host: $(uname -s)/$(uname -m)" >&2
        exit 1
        ;;
esac

(cd "${source_root}" && go build -buildvcs=false -trimpath -o "${work_dir}/xray-dual" ./src/xray-core/main)
curl -fsSL --connect-timeout 15 --retry 2 \
    -o "${work_dir}/${old_asset}" \
    "https://github.com/XTLS/Xray-core/releases/download/v1.8.20/${old_asset}"
unzip -q "${work_dir}/${old_asset}" -d "${work_dir}/old"
chmod +x "${work_dir}/old/xray"
curl -fsSL --connect-timeout 15 --retry 2 \
    -o "${work_dir}/${mihomo_asset}" \
    "https://github.com/MetaCubeX/mihomo/releases/download/v1.19.34/${mihomo_asset}"
if command -v sha256sum >/dev/null 2>&1; then
    printf '%s  %s\n' "${mihomo_sha256}" "${work_dir}/${mihomo_asset}" | sha256sum -c -
else
    [[ "$(shasum -a 256 "${work_dir}/${mihomo_asset}" | awk '{print $1}')" == "${mihomo_sha256}" ]]
fi
gzip -dc "${work_dir}/${mihomo_asset}" >"${work_dir}/mihomo"
chmod +x "${work_dir}/mihomo"

mkdir -p "${work_dir}/web"
printf '%s\n' dual-reality-ok >"${work_dir}/web/probe.txt"

cat >"${work_dir}/server.json" <<'JSON'
{
  "log": {"loglevel": "warning"},
  "inbounds": [{
    "listen": "127.0.0.1",
    "port": 19100,
    "protocol": "vless",
    "settings": {
      "clients": [{"id": "11111111-1111-4111-8111-111111111111", "flow": "xtls-rprx-vision"}],
      "decryption": "none"
    },
    "streamSettings": {
      "network": "tcp",
      "security": "reality",
      "realitySettings": {
        "show": false,
        "target": "www.amazon.com:443",
        "serverNames": ["www.amazon.com"],
        "privateKey": "kMSJTg63d9Fkm5dxo6H6Dst7-fsHxuxTS0vF4p2kOis",
        "shortIds": ["0123456789abcdef"]
      }
    }
  }],
  "outbounds": [{
    "protocol": "freedom",
    "tag": "direct",
    "settings": {"finalRules": [{"ip": ["127.0.0.1"], "action": "allow"}]}
  }]
}
JSON

cat >"${work_dir}/client.json" <<'JSON'
{
  "log": {"loglevel": "warning"},
  "inbounds": [{
    "listen": "127.0.0.1",
    "port": 19101,
    "protocol": "socks",
    "settings": {"auth": "noauth", "udp": true}
  }],
  "outbounds": [{
    "protocol": "vless",
    "settings": {"vnext": [{
      "address": "127.0.0.1",
      "port": 19100,
      "users": [{
        "id": "11111111-1111-4111-8111-111111111111",
        "encryption": "none",
        "flow": "xtls-rprx-vision"
      }]
    }]},
    "streamSettings": {
      "network": "tcp",
      "security": "reality",
      "realitySettings": {
        "show": false,
        "fingerprint": "chrome",
        "serverName": "www.amazon.com",
        "publicKey": "8vhn_HMC6jDIZpHVD67X6vH_w9OJm6xuo3M-FeIkLAw",
        "shortId": "0123456789abcdef",
        "spiderX": "/"
      }
    }
  }]
}
JSON

cat >"${work_dir}/mihomo.yaml" <<'YAML'
mixed-port: 19102
allow-lan: false
mode: global
log-level: warning
ipv6: false
proxies:
  - name: dual-reality
    type: vless
    server: 127.0.0.1
    port: 19100
    uuid: 11111111-1111-4111-8111-111111111111
    network: tcp
    udp: true
    tls: true
    flow: xtls-rprx-vision
    servername: www.amazon.com
    client-fingerprint: chrome
    reality-opts:
      public-key: 8vhn_HMC6jDIZpHVD67X6vH_w9OJm6xuo3M-FeIkLAw
      short-id: 0123456789abcdef
proxy-groups:
  - name: GLOBAL
    type: select
    proxies:
      - dual-reality
YAML

python3 -m http.server 18080 --bind 127.0.0.1 --directory "${work_dir}/web" \
    >"${work_dir}/web.log" 2>&1 &
web_pid=$!
"${work_dir}/xray-dual" run -c "${work_dir}/server.json" \
    >"${work_dir}/server.log" 2>&1 &
server_pid=$!
sleep 1
kill -0 "${web_pid}"
kill -0 "${server_pid}"

run_client() {
    local label="$1"
    local binary="$2"

    "${binary}" run -c "${work_dir}/client.json" \
        >"${work_dir}/client-${label}.log" 2>&1 &
    client_pid=$!
    sleep 1
    kill -0 "${client_pid}"
    result=$(curl --socks5 127.0.0.1:19101 -fsS --max-time 15 \
        http://127.0.0.1:18080/probe.txt)
    [[ "${result}" == "dual-reality-ok" ]]
    kill "${client_pid}"
    wait "${client_pid}" 2>/dev/null || true
    client_pid=""
    echo "REALITY client ${label}: pass"
}

run_client "1.8.20" "${work_dir}/old/xray"
run_client "26.11.9" "${work_dir}/xray-dual"

"${work_dir}/mihomo" -d "${work_dir}/mihomo-state" -f "${work_dir}/mihomo.yaml" \
    >"${work_dir}/client-mihomo.log" 2>&1 &
client_pid=$!
sleep 1
kill -0 "${client_pid}"
result=$(curl --socks5 127.0.0.1:19102 -fsS --max-time 15 \
    http://127.0.0.1:18080/probe.txt)
[[ "${result}" == "dual-reality-ok" ]]
kill "${client_pid}"
wait "${client_pid}" 2>/dev/null || true
client_pid=""
echo "REALITY client Mihomo 1.19.34 (default legacy key share): pass"

echo "legacy X25519 and hybrid X25519MLKEM768 handshakes both passed"
