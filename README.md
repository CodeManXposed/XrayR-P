# XrayR

[![](https://img.shields.io/badge/TgChat-@XrayR讨论-blue.svg)](https://t.me/XrayR_project)
[![](https://img.shields.io/badge/Channel-@XrayR通知-blue.svg)](https://t.me/XrayR_channel)
![](https://img.shields.io/github/stars/metamoss/XrayR)
![](https://img.shields.io/github/forks/metamoss/XrayR)
![](https://github.com/metamoss/XrayR/actions/workflows/release.yml/badge.svg)
![](https://github.com/metamoss/XrayR/actions/workflows/docker.yml/badge.svg)
[![Github All Releases](https://img.shields.io/github/downloads/metamoss/XrayR/total.svg)]()


[English](https://github.com/metamoss/XrayR/blob/master/README-en.md)|[Iranian](https://github.com/metamoss/XrayR/blob/master/README_Fa.md)|[Vietnamese](https://github.com/metamoss/XrayR/blob/master/README-vi.md)

A Xray backend framework that can easily support many panels.

一个基于Xray的后端框架，支持V2ay,Trojan,Shadowsocks协议，极易扩展，支持多面板对接。

如果您喜欢本项目，可以右上角点个star+watch，持续关注本项目的进展。

使用教程：[详细使用教程](https://xrayr-project.github.io/XrayR-doc/)


## 免责声明

本项目只是本人个人学习开发并维护，本人不保证任何可用性，也不对使用本软件造成的任何后果负责。

## 特点

* 永久开源且免费。
* 支持V2ray，Trojan， Shadowsocks多种协议。
* 支持Vless和XTLS等新特性。
* 支持单实例对接多面板、多节点，无需重复启动。
* 支持限制在线IP
* 支持节点端口级别、用户级别限速。
* 配置简单明了。
* 修改配置自动重启实例。
* 方便编译和升级，可以快速更新核心版本， 支持Xray-core新特性。

## 功能介绍

| 功能        | v2ray | trojan | shadowsocks |
|-----------|-------|--------|-------------|
| 获取节点信息    | √     | √      | √           |
| 获取用户信息    | √     | √      | √           |
| 用户流量统计    | √     | √      | √           |
| 服务器信息上报   | √     | √      | √           |
| 自动申请tls证书 | √     | √      | √           |
| 自动续签tls证书 | √     | √      | √           |
| 在线人数统计    | √     | √      | √           |
| 在线用户限制    | √     | √      | √           |
| 审计规则      | √     | √      | √           |
| 节点端口限速    | √     | √      | √           |
| 按照用户限速    | √     | √      | √           |
| 自定义DNS    | √     | √      | √           |

## 支持前端

| 前端                                                     | v2ray | trojan | shadowsocks             |
|--------------------------------------------------------|-------|--------|-------------------------|
| sspanel-uim                                            | √     | √      | √ (单端口多用户和V2ray-Plugin) |
| v2board                                                | √     | √      | √                       |
| [PMPanel](https://github.com/ByteInternetHK/PMPanel)   | √     | √      | √                       |
| [ProxyPanel](https://github.com/ProxyPanel/ProxyPanel) | √     | √      | √                       |
| [WHMCS (V2RaySocks)](https://v2raysocks.doxtex.com/)   | √     | √      | √                       |
| [GoV2Panel](https://github.com/pingProMax/gov2panel)   | √     | √      | √                       |
| [BunPanel](https://github.com/pennyMorant/bunpanel-release)   | √     | √      | √                       |

## 软件安装

### 一键安装

```
wget -N https://raw.githubusercontent.com/CodeManXposed/XrayR-P/main/install.sh && bash install.sh
```

或：

```
bash <(curl -fsSL https://raw.githubusercontent.com/CodeManXposed/XrayR-P/main/install.sh)
```

安装脚本默认优先下载本仓库 Release，旧源仅作为备用下载源。
若服务器的 IPv6 路由不可用，获取入口脚本时使用 `curl -4`；安装脚本的后续下载会先尝试 IPv4，再尝试 IPv6。基础依赖已安装时会跳过软件源检查。

### Vision + QUIC RC2 候选版

已有 VLESS + REALITY + Vision 节点可使用固定候选版本：

```bash
curl -fsSL https://raw.githubusercontent.com/CodeManXposed/XrayR-P/main/install-vision-rc2.sh | sudo bash
```

支持 Linux amd64 和 arm64（`aarch64`）。它保留现有 `/etc/XrayR/config.yml`，连续观察新进程 60 秒，异常时自动回滚。详情见 [RC2 说明](docs/vision-rc2/README.md)。

安装后可使用数字菜单：

```
XrayR
```

常用检测命令：

```
XrayR unlock   # DNS / 流媒体 / AI 解锁测试
XrayR reality  # VLESS / REALITY 本地配置自检
```

### 使用Docker部署软件

[Docker部署教程](https://xrayr-project.github.io/XrayR-doc/xrayr-xia-zai-he-an-zhuang/install/docker)

### 手动安装

[手动安装教程](https://xrayr-project.github.io/XrayR-doc/xrayr-xia-zai-he-an-zhuang/install/manual)

## 配置文件及详细使用教程

[详细使用教程](https://xrayr-project.github.io/XrayR-doc/)

## Thanks

* [Project X](https://github.com/XTLS/)
* [V2Fly](https://github.com/v2fly)
* [VNet-V2ray](https://github.com/ProxyPanel/VNet-V2ray)
* [Air-Universe](https://github.com/crossfw/Air-Universe)

## Licence

[Mozilla Public License Version 2.0](https://github.com/metamoss/XrayR/blob/master/LICENSE)

## Telgram

[XrayR后端讨论](https://t.me/XrayR_project)

[XrayR通知](https://t.me/XrayR_channel)

## Stargazers over time

[![Stargazers over time](https://starchart.cc/metamoss/XrayR.svg)](https://starchart.cc/metamoss/XrayR)
