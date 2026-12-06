# XrayR-2026 RC1

This prerelease combines XrayR v0.9.6 with the official Xray-core v26.11.9 release and Go 1.27.4.

Highlights:

- preserves the existing XrayR executable path, systemd service, and `/etc/XrayR/config.yml`;
- upgrades Xray-core from the old v1.8.x generation to v26.11.9;
- retains the focused Vision final-write CloseNotify timing fix;
- verifies legacy NewV2board VLESS + REALITY + Vision configuration and port 10030 inbound construction;
- includes current Xray-core QUIC, REALITY, XHTTP, TLS, routing, and protocol fixes through v26.11.9;
- installs through a pinned SHA256 wrapper with 60-second process-stability checking and automatic binary rollback.

Known compatibility boundary: Shadowsocks `none`/`plain` and the old core IV-check switch were removed upstream. Raw custom Xray JSON using deleted fields may require migration. This RC has passed local regression and compile gates but still requires an isolated real-route soak before production.

After the release workflow succeeds, install the pinned Linux amd64 build with:

```bash
curl -fsSL https://raw.githubusercontent.com/CodeManXposed/XrayR-P/main/install-xrayr-2026.sh | bash
```
