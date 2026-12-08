# XrayR-2026 RC2

XrayR-2026 keeps the XrayR v0.9.6 panel and configuration layer, while replacing its embedded Xray-core with the pinned official Xray-core v26.11.9 release.

## Pinned sources

- XrayR v0.9.6: `074d44ce3c26de408fad9e667322ce2d2acc1a71`
- Xray-core v26.11.9: `676eaf66f8f05d4d558ee7a74b4736623d3feeb9`
- REALITY: `4bb46b2afd8b4f1f082fbaccae34fd3c7a3f8973`
- Go toolchain: 1.27.4
- Product version: `XrayR-2026 26.11.9-rc2`

The binary stays named `XrayR`. Existing systemd units and `/etc/XrayR/config.yml` therefore keep working without path changes.

## One-click installer

Linux amd64 and arm64 (`aarch64`):

```bash
curl -fsSL https://raw.githubusercontent.com/CodeManXposed/XrayR-P/main/install-xrayr-2026.sh | bash
```

The wrapper pins the installer to a fixed commit and the release ZIP to the RC2 tag, both with SHA256 checks. Its startup check reads `systemctl show -p MainPID` on systemd 219 and newer; `NRestarts` is optional on older versions. It does not track `latest`.

The release provides `XrayR-linux-64.zip` for amd64 and `XrayR-linux-arm64-v8a.zip` for arm64. The arm64 ZIP SHA256 is `4e69985b36c6db66575ebefc1b586a8aa397a0076b1994bc7d3367aa1b4ba3db`. The arm64 binary is statically linked, was executed in a Linux ARM64 VM, and returned the expected RC2 version. Live traffic on the user's ARM host has not been tested.

If the host advertises IPv6 but cannot reach GitHub over IPv6, fetch the wrapper with `curl -4`:

```bash
curl -4 -fsSL https://raw.githubusercontent.com/CodeManXposed/XrayR-P/main/install-xrayr-2026.sh | bash
```

The wrapper and installer try IPv4 first, then IPv6. When required packages are already installed, the installer skips the package manager, so an obsolete CentOS 7 mirror list does not delay upgrades.

## Compatibility scope

The release gate includes the legacy XrayR YAML shape and a `NewV2board` VLESS TCP + REALITY + `xtls-rprx-vision` inbound on port 10030. The installer preserves the existing `/etc/XrayR/config.yml` byte for byte, watches the service for 60 seconds, and restores the prior binary if startup fails.

RC2 restores dual REALITY authentication compatibility. A legacy standalone `X25519` ClientHello from Xray 1.8.20 and a current `X25519MLKEM768` ClientHello are both accepted. The release gate starts an actual v26.11.9 server and verifies HTTP traffic through an official Xray 1.8.20 client, the current Xray client, and Mihomo 1.19.34 with its default legacy key share. Existing panel keys, Short IDs, UUIDs, routes, and YAML do not need to change.

Xray-core removed insecure Shadowsocks `none`/`plain` ciphers and its old IV replay-check switch. The XrayR `DisableIVCheck` YAML key is still accepted but no longer changes core behavior. Custom raw Xray JSON files that use fields removed after Xray-core v1.8.x are outside the compatibility guarantee.

## Vision fix

The upstream Xray-core contains the outer TLS CloseNotify suppression from XTLS/Xray-core#6834. The included minimal patch also applies the later timing correction represented by XTLS/Xray-core#7305: suppression is armed when the Direct Vision frame is emitted, including when that frame is the final write.

The regression test passes three consecutive times with the patch. Removing the timing line reproduces the failure deterministically and leaks one 24-byte TLS alert into the inner stream, causing `bad record MAC`.

## Release status

This is a prerelease for isolated validation. It is not a claim that every route, client, CDN, or GFW condition is lossless. Production rollout should follow an independent test node and a small canary.
