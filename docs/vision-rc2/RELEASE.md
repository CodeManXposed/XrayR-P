XrayR `v0.9.6` + Xray-core `v1.251015.0` 的 Linux amd64/arm64 预发行候选版。

修复内容：

- 使用包含 `SniffQUIC` 越界保护的 Xray-core，避免旧 core 在高 UDP/QUIC 流量下触发 slice bounds panic。
- 移植 XTLS/Xray-core #6834，Vision 切换 direct copy 后不再把外层 TLS/REALITY `close_notify` 泄入内层字节流。
- 加入 #7305 的提前抑制时序，覆盖 Direct 数据恰好是最后一次写入的场景。
- 安装脚本连续观察新进程 60 秒；退出或自动重启会回滚，成功后仍保留旧二进制。

该版本不会修改现有 `/etc/XrayR/config.yml`。它是候选版，不代表对所有网络丢包或审查干扰作出保证。

ARM64 发布包：`XrayR-linux-arm64-v8a.zip`，SHA256 `b542cf537ea344ebe99615a6dcde7e0df60ee4f54124889ab798f82ea963a4f2`。已在 Linux ARM64 虚拟机完成安装，并在 Ubuntu 24.04 ARM64 实机升级：旧配置 SHA256 不变，新进程通过 60 秒稳定性检查，`NRestarts=0`，随后两分钟记录了 636 次连接接入。
