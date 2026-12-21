# 部署总览与环境要求

PrismKey 采用**闭源预编译 Standalone 成品包**与 **Docker 镜像**双模分发，服务器上无需安装编译工具链，也不需要接触源码即可在 1 分钟内完成生产部署。

## 推荐服务器配置
- **最低配置**：1 vCPU · 512MB–1GB RAM · 10GB 磁盘（完全够中小站流畅运行）
- **推荐配置**：2 vCPU · 2GB RAM · 20GB SSD
- **操作系统**：Ubuntu 22.04 / 24.04 LTS 或 Debian 12+（Docker 方式支持任意 Linux 发行版）

## 选择适合你的部署方式

| 部署方式 | 适合人群 | 特点 | 指南入口 |
| --- | --- | --- | --- |
| **Linux 一键部署脚本（推荐）** | 大多数 VPS 站长 | 自动装 Node 24、Nginx（含 SSE 透传）、HTTPS 证书、systemd 沙箱与每日热备份 | [查看 Linux 一键部署](/deploy/linux) |
| **Docker Compose** | 习惯容器化 / 1Panel / 宝塔用户 | 拉取镜像 30 秒起服，数据卷持久化 | [查看 Docker 部署](/deploy/docker) |
| **手动预编译包** | 高级运维 / 自定义反代 | 下载 `tar.gz` 解压直接 `node server.js` | [前往 Releases 下载](https://github.com/Berg-E5/prismkey-release/releases/latest) |
