XrayR `v0.9.6` + Xray-core `v1.251015.0` 的 Linux amd64 预发行候选版。

修复内容：

- 使用包含 `SniffQUIC` 越界保护的 Xray-core，避免旧 core 在高 UDP/QUIC 流量下触发 slice bounds panic。
- 移植 XTLS/Xray-core #6834，Vision 切换 direct copy 后不再把外层 TLS/REALITY `close_notify` 泄入内层字节流。
- 加入 #7305 的提前抑制时序，覆盖 Direct 数据恰好是最后一次写入的场景。
- 安装脚本连续观察新进程 60 秒；退出或自动重启会回滚，成功后仍保留旧二进制。

该版本不会修改现有 `/etc/XrayR/config.yml`。它是候选版，不代表对所有网络丢包或审查干扰作出保证。
