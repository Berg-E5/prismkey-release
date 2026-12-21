<div align="center">

# 🔑 PrismKey

**新一代全栈数字商品电商与自动化履约平台**

*原生 SSR/SEO · 极速滑出结账 + SSE 秒发 · 成品号内置实时 2FA 取码 · 9 通道支付容灾 · 免费自带 Telegram 机器人*

[![Release](https://img.shields.io/github/v/release/Berg-E5/prismkey-release?style=flat-square&color=4f46e5)](https://github.com/Berg-E5/prismkey-release/releases/latest)
[![Official Docs](https://img.shields.io/badge/官方文档-VitePress-0ea5e9?style=flat-square)](https://berg-e5.github.io/prismkey-release/)
[![Node.js](https://img.shields.io/badge/Node.js-22.14%2B%20%2F%2024%20LTS-10b981?style=flat-square)](https://nodejs.org)
[![Deploy to Render](https://img.shields.io/badge/1--Click%20Demo-Render-8b5cf6?style=flat-square)](https://render.com/deploy?repo=https://github.com/Berg-E5/prismkey-release)

[📚 官方文档](https://berg-e5.github.io/prismkey-release/) · [🚀 一键部署指南](https://berg-e5.github.io/prismkey-release/deploy/linux) · [🎮 体验演示站](https://berg-e5.github.io/prismkey-release/demo) · [📦 下载 v1.0.0](https://github.com/Berg-E5/prismkey-release/releases/latest)

</div>

---

## ✨ 核心亮点（全面超越传统发卡系统）

| 能力维度 | PrismKey 核心实现 |
| --- | --- |
| **原生 SSR + SEO** | Next.js App Router 服务端渲染 + 动态 Open Graph 卡片 + `Product` JSON-LD 结构化数据 + 自动 `sitemap.xml`，搜索引擎天然收录 |
| **极速交易转化** | 右侧滑出极速结账抽屉 + 多商品合并购物车 + 批发阶梯价实时生效 + **SSE 毫秒级解锁资产保险箱** + `Cmd/Ctrl+K` 全局搜索 |
| **5 合 1 数字交付引擎** | 静态卡密（批次号 + 导出即出库）、**结构化成品号（内置实时 6 位 TOTP 2FA 动态取码器）**、50MB 防盗链签名文件、人工定制表单、外部 HMAC Webhook 自动开通 |
| **售后质保闭环** | 仅付款后可见的私密交付指南 + 保险箱内置售后工单 + **客服一键作废原卡并自动补发新资产（SSE 实时推送）** |
| **9 通道支付与容灾** | 支付宝、微信 v3、易支付、Stripe、PayPal、BEpusdt、TokenPay、站内钱包、Sandbox 模拟器；支持多账号权重/限额容灾池 + **Webhook 回调原文审计与一键重放补单** |
| **毛利财务与增长** | SKU 成本价 + 真实净利润/利润率/4 阶段转化漏斗看板 + 大客户 VIP 专属价 + 库存模糊显示 + 优惠券/礼品卡/会员等级/AFF 返佣 + 退款自动冲销 |
| **企业级生态扩展** | **分销商独立子站**（`/s/[slug]` + 独立/泛域名 Host 自动路由 + T+N 延迟结算）、**站对站双向 HMAC 供应链**、**免费内置 Telegram 机器人与消息群发**、细粒度 RBAC + IP/CIDR 白名单 API Token |
| **银行级安全防护** | 卡密/密钥全量 AES-256-GCM 落盘加密 · SQLite WAL 原子锁零超卖 · 单 IP 防恶意锁库 · SSRF 拦截 · 登录防爆破锁定 · 管理员 2FA · 自定义秘密后台路径 |

---

## ⚡ 30 秒一键部署（免源码、免编译）

### 方式一：Linux 一键安装脚本（推荐 · Ubuntu 22.04+ / Debian 12+）

自动拉取最新预编译成品包、安装 Node 24、配置 `systemd` 沙箱、Nginx（含 SSE 实时流透传）、Let's Encrypt HTTPS 证书与每日 WAL 热备份：

```bash
curl -fsSL https://raw.githubusercontent.com/Berg-E5/prismkey-release/main/prismkey-manager.sh -o /tmp/prismkey-manager.sh
sudo RELEASE_REPO="Berg-E5/prismkey-release" bash /tmp/prismkey-manager.sh install
```

部署完成后随时打开 12 项交互式运维菜单：
```bash
sudo prismkey-manager
```

### 方式二：Docker Compose 部署

```bash
mkdir -p prismkey && cd prismkey
curl -fsSL https://raw.githubusercontent.com/Berg-E5/prismkey-release/main/docker-compose.yml -o docker-compose.yml
# 修改 docker-compose.yml 中的域名与随机密钥后启动
docker compose up -d
```

### 方式三：1 分钟云端一键拉起免费演示站（Render）

点击下方按钮即可基于本仓库的 `Dockerfile.demo` 与 `render.yaml` 在免费云容器上拉起完整的 PrismKey 在线演示站（自动拉取闭源预编译成品包，零源码泄露）：

[![Deploy to Render](https://render.com/images/deploy-to-render-button.svg)](https://render.com/deploy?repo=https://github.com/Berg-E5/prismkey-release)

> 如果你有自有 VPS 想部署带「每日凌晨 04:00 自动重置数据」的公网演示站，可直接执行 `sudo bash deploy-demo.sh`，详见 [演示站文档](https://berg-e5.github.io/prismkey-release/demo)。

---

## 🎮 开箱演示凭证

| 角色 / 功能 | 默认凭证 / 测试码 |
| --- | --- |
| 管理控制台 (`/admin`) | `admin@prismkey.local` / `Admin@123456` |
| 会员 & 分销工作台 (`/account` · `/reseller`) | `demo@prismkey.local` / `Demo@123456`（含 ¥200 余额与子站 `/s/nova-store`） |
| 测试优惠码 | `PRISM10`（9 折）、`WELCOME20`（满 ¥50 减 ¥20） |
| 测试礼品卡 | `PKGC-DEMO-2026-8888`（¥50 余额） |

---

## 📚 完整文档导航
访问官方文档站 **[https://berg-e5.github.io/prismkey-release/](https://berg-e5.github.io/prismkey-release/)** 查看详细配置、支付回调接入、分销独立域名绑定、站对站供应链协议与开放 API 手册。
