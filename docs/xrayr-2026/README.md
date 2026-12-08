# XrayR-2026 RC1

XrayR-2026 keeps the XrayR v0.9.6 panel and configuration layer, while replacing its embedded Xray-core with the pinned official Xray-core v26.11.9 release.

## Pinned sources

- XrayR v0.9.6: `074d44ce3c26de408fad9e667322ce2d2acc1a71`
- Xray-core v26.11.9: `676eaf66f8f05d4d558ee7a74b4736623d3feeb9`
- Go toolchain: 1.27.4
- Product version: `XrayR-2026 26.11.9-rc1`

The binary stays named `XrayR`. Existing systemd units and `/etc/XrayR/config.yml` therefore keep working without path changes.

## One-click installer

Linux amd64 only:

```bash
curl -fsSL https://raw.githubusercontent.com/CodeManXposed/XrayR-P/main/install-xrayr-2026.sh | bash
```

The wrapper pins the installer to a fixed commit and the release ZIP to the RC1 tag, both with SHA256 checks. Its startup check reads `systemctl show -p MainPID` on systemd 219 and newer; `NRestarts` is optional on older versions. It does not track `latest`.

## Compatibility scope

The release gate includes the legacy XrayR YAML shape and a `NewV2board` VLESS TCP + REALITY + `xtls-rprx-vision` inbound on port 10030. The installer preserves the existing `/etc/XrayR/config.yml` byte for byte, watches the service for 60 seconds, and restores the prior binary if startup fails.

Xray-core removed insecure Shadowsocks `none`/`plain` ciphers and its old IV replay-check switch. The XrayR `DisableIVCheck` YAML key is still accepted but no longer changes core behavior. Custom raw Xray JSON files that use fields removed after Xray-core v1.8.x are outside the compatibility guarantee.

## Vision fix

The upstream Xray-core contains the outer TLS CloseNotify suppression from XTLS/Xray-core#6834. The included minimal patch also applies the later timing correction represented by XTLS/Xray-core#7305: suppression is armed when the Direct Vision frame is emitted, including when that frame is the final write.

The regression test passes three consecutive times with the patch. Removing the timing line reproduces the failure deterministically and leaks one 24-byte TLS alert into the inner stream, causing `bad record MAC`.

## Release status

This is a prerelease for isolated validation. It is not a claim that every route, client, CDN, or GFW condition is lossless. Production rollout should follow an independent test node and a small canary.
