# PrismKey — 新一代数字商品电商与自动化履约平台

> 本仓库为 **PrismKey 官方安装发布仓库**，提供开箱即用的预编译成品包、Docker Compose 配置与 Linux 一键运维脚本（免源码、免编译，30 秒上线）。

---

## 方式一：Linux 免 Docker 一键部署（推荐 · Ubuntu 22.04+ / Debian 12+）

自动下载最新预编译成品包（免源码编译）、配置 systemd 安全沙箱、Nginx（含 SSE 实时发卡流透传）、Let's Encrypt HTTPS 证书与每日 WAL 在线热备份：

```bash
curl -fsSL https://raw.githubusercontent.com/Berg-E5/prismkey-release/main/prismkey-manager.sh -o /tmp/prismkey-manager.sh
sudo RELEASE_REPO="Berg-E5/prismkey-release" bash /tmp/prismkey-manager.sh install
```

部署完成后，随时打开 12 项交互式运维菜单或升级到最新版：

```bash
sudo prismkey-manager          # 交互式运维菜单
sudo prismkey-manager status   # 健康检查与状态
sudo prismkey-manager update   # 自动备份并平滑升级到最新 Release
sudo prismkey-manager backup   # 立即 WAL 热备份
```

---

## 方式二：手动下载预编译包运行（任意支持 Node.js 22.14+ / 24+ 的服务器）

1. 从 [Releases](https://github.com/Berg-E5/prismkey-release/releases/latest) 下载 `prismkey-*-standalone.tar.gz` 与 `SHA256SUMS.txt`：
   ```bash
   sha256sum -c SHA256SUMS.txt
   mkdir -p /opt/prismkey && tar -xzf prismkey-*-standalone.tar.gz -C /opt/prismkey
   cd /opt/prismkey
   cp .env.example .env
   # 编辑 .env 替换密钥与 ADMIN_PATH
   NODE_ENV=production node server.js
   ```

---

## 方式三：Docker Compose 部署

```bash
mkdir -p prismkey && cd prismkey
curl -fsSL https://raw.githubusercontent.com/Berg-E5/prismkey-release/main/docker-compose.yml -o docker-compose.yml
# 编辑 docker-compose.yml 修改你的域名与随机密钥
docker compose up -d
```

---

## 核心特性
- **原生 SSR + SEO**：动态 Open Graph 与 JSON-LD 结构化数据，搜索引擎友好
- **极速滑出结账抽屉 + SSE 实时保险箱**：支持多商品合并购物车、批发阶梯价、免跳页毫秒级发卡
- **5 合 1 数字交付引擎**：AES-256 加密卡密库（批次号 + 导出自动出库）、**成品号内置实时 TOTP 2FA 动态取码器**、防盗链限次签名文件下载、人工定制表单、Webhook 外部 API 自动开通
- **9 通道聚合支付 + 多账号容灾池 + Webhook 审计重放台**
- **企业级增长与生态**：分销商独立子站（`/s/[slug]` + 独立/泛域名路由 + T+N 延迟结算）、站对站双向供应链、内置免费 Telegram 售货机器人、细粒度 RBAC 与 IP 白名单 API 令牌、保险箱一键售后换新

