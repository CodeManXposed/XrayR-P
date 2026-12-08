# XrayR-2026 RC2

This prerelease combines XrayR v0.9.6 with the official Xray-core v26.11.9 release and Go 1.27.4.

Highlights:

- preserves the existing XrayR executable path, systemd service, and `/etc/XrayR/config.yml`;
- upgrades Xray-core from the old v1.8.x generation to v26.11.9;
- retains the focused Vision final-write CloseNotify timing fix;
- accepts both legacy standalone X25519 and current X25519MLKEM768 REALITY ClientHello key shares;
- verifies legacy NewV2board VLESS + REALITY + Vision configuration and port 10030 inbound construction;
- verifies real HTTP transfer through official Xray 1.8.20, current Xray v26.11.9, and Mihomo 1.19.34 with its default legacy key share against the same server;
- includes current Xray-core QUIC, REALITY, XHTTP, TLS, routing, and protocol fixes through v26.11.9;
- installs through a pinned SHA256 wrapper with 60-second process-stability checking and automatic binary rollback.

Known compatibility boundary: Shadowsocks `none`/`plain` and the old core IV-check switch were removed upstream. Raw custom Xray JSON using deleted fields may require migration. The REALITY compatibility patch deliberately restores the pre-ML-KEM X25519 server path while retaining the new hybrid path. This RC has passed local regression, cross-version transfer, and compile gates but still requires an isolated real-route soak before production.

Install the pinned Linux amd64 or arm64 build with:

```bash
curl -fsSL https://raw.githubusercontent.com/CodeManXposed/XrayR-P/main/install-xrayr-2026.sh | bash
```

On a host with a broken IPv6 route, use `curl -4` for the bootstrap command. The installer then tries IPv4 before IPv6 and skips package repositories when all dependencies are installed.

ARM64 asset: `XrayR-linux-arm64-v8a.zip` (SHA256 `4e69985b36c6db66575ebefc1b586a8aa397a0076b1994bc7d3367aa1b4ba3db`). Its statically linked binary passed a Linux ARM64 version smoke test; production traffic on ARM64 remains to be validated.
