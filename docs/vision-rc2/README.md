# XrayR 0.9.6 Vision + QUIC RC2

这是面向现有 `VLESS + REALITY + xtls-rprx-vision` 节点的 Linux amd64/arm64 预发行候选版。

## 一键安装或升级

```bash
curl -fsSL https://raw.githubusercontent.com/CodeManXposed/XrayR-P/main/install-vision-rc2.sh | sudo bash
```

- 固定安装 `v0.9.6-vision-quic-rc2`，不会跟随 `latest`。
- 已有 `/etc/XrayR/config.yml` 原样保留，所以原节点端口（例如 `10030`）仍由原配置决定。
- 更新前保留当前二进制；新进程连续观察 60 秒，期间退出或自动重启会立即回滚。
- 成功后仍保留 `/usr/local/XrayR/XrayR.previous`，方便人工回退。
- 支持 Linux amd64 和 arm64（`aarch64`）。
- 若主机的 IPv6 路由不可用，获取入口脚本时使用 `curl -4`；安装器内部会先尝试 IPv4，再尝试 IPv6。

## 组成

- XrayR：metamoss `v0.9.6`，commit `074d44ce3c26de408fad9e667322ce2d2acc1a71`
- Xray-core：`v1.251015.0`，commit `b69a376aa1b61ad94c9c05b2c2cd263567b8cc23`
- Vision 修复：移植上游 [#6834](https://github.com/XTLS/Xray-core/pull/6834)，并加入 [#7305](https://github.com/XTLS/Xray-core/pull/7305) 指出的“最后一次 Direct 写入”时序修复
- QUIC：该 core 基线已经包含旧版 `SniffQUIC` 越界崩溃的容量检查

XrayR 业务源码没有修改；补丁仅作用于隔离检出的 Xray-core 源码。

## 验证范围

- Xray-core QUIC 嗅探测试通过。
- Vision 最后一次 Direct 写入回归测试用 Go 1.25.3 连续运行 3 轮通过。
- 删除提前抑制修复后，同一测试稳定多出 24 字节外层 TLS 记录，并在无源站 `close_notify` 时复现 `bad record MAC`。
- Linux amd64 和 arm64 均为静态链接、剥离符号的 ELF；arm64 二进制已在 Linux ARM64 虚拟机中通过完整安装验证。Ubuntu 24.04 ARM64 实机升级后，旧配置 SHA256 未变化，新进程通过 60 秒稳定性检查，`NRestarts=0`，并在随后两分钟记录了 636 次连接接入。

这些结果证明已覆盖本次观察到的 XrayR 进程崩溃和 Vision 收尾 MAC 错误，不等于承诺所有网络丢包、GFW 干扰或真实 Antigravity 50–65 秒断流都已消失。生产替换前仍应先在独立实验节点跑真实会话。

## 校验

- Linux amd64 二进制 SHA256：`3a427e1701436520da8781c41c8e375b6890ce494226717478b1bdfb3aaf7658`
- 发布 ZIP SHA256：`f2743ece4ef5ac475aaf33607ea5c7a30bd239f81a4bebe158c82d77c7015b41`
- Linux arm64 二进制 SHA256：`4aea7be69a02b9e13004967f2cf28df7bb495027c78cb6ec0307a2d604064c6b`
- Linux arm64 发布 ZIP SHA256：`b542cf537ea344ebe99615a6dcde7e0df60ee4f54124889ab798f82ea963a4f2`
- 固定版本安装器 SHA256：`59131f577a9f49649d6a3beacd5fe76e767ec116444d79a32079fc2d17a7ac0f`
- Xray-core 补丁 SHA256：`bed6deb0f9278e94e3cd8b56bda80cba8ac03ebca642599977a311cd6f05928a`
