# XrayR 0.9.4 Vision RC1

这是一个 Linux amd64 预发行候选版本，不是默认最新版。

它保持 XrayR `v0.9.4` 和 Xray-core `v1.8.20`，只回移 Vision 切换直接转发后抑制外层 TLS/REALITY `close_notify` 的修复。XrayR 业务源码没有改动。

## 一键安装或升级

```bash
curl -fsSL https://raw.githubusercontent.com/CodeManXposed/XrayR-P/main/install-vision-rc1.sh | sudo bash
```

- 只支持 Linux amd64。
- 固定安装 `v0.9.4-vision-rc1`，不会跟随 `latest`。
- 安装器和发行包都会进行 SHA256 校验。
- 若主机的 IPv6 路由不可用，获取入口脚本时使用 `curl -4`；安装器内部会先尝试 IPv4，再尝试 IPv6。
- 已有 `/etc/XrayR/config.yml` 会保留；升级时会备份旧二进制，启动失败则自动回滚。
- 首次安装会写入示例配置，但不会在填写面板参数前启动。

## 验证结论

隔离 Windows SledCloud 5.2.2 ↔ Linux 测试中，旧版在四层空闲连接回收场景出现 `8/8` 次 TLS 收尾 MAC 错误，RC1 为 `0/8`。150 秒 SSE 在两版均完整收到 31 个事件；旧版收尾报错，RC1 无错。

这不等于已经证明真实 Antigravity 的所有 50–65 秒中途断流都由同一个问题引起。生产灰度前仍应在独立测试节点验证真实会话。

## 来源和校验

- XrayR：`v0.9.4`，commit `944e8cd6a8376d6daa86e9e445b8afb8264c0b33`
- Xray-core：`v1.8.20`，commit `8deb953aec3c194300150bb57d858819ed2c9966`
- RC1 二进制 SHA256：`f1a9f6d31675492895e3afa36aa788ce5ef1db872a5203254bbe9be449632a76`
- 证据交付包 SHA256：`09dd0ce8ebfc69f39713853f6c63f5ac16f8c2f00356949e3dad5d53c47e46f7`
- 一键安装 ZIP SHA256：`dca877d49327b52cd8be93e4462c95da4889b886ff0006dc4a832e712e867425`

详细隔离测试结果见 [VALIDATION.md](VALIDATION.md)，回移补丁见 [vision.patch](vision.patch)。
