<div align="center">

# 🔑 PrismKey

**新一代全栈数字商品电商与自动化履约平台（v1.1.0 · Admin Console 2.0）**

*原生 SSR/SEO · 极速滑出结账 + SSE 毫秒交付 · 成品号内置实时 2FA 取码 · 9 通道多号池容灾 · 免费自带 Telegram 机器人*

[![Release](https://img.shields.io/github/v/release/Berg-E5/prismkey-release?style=flat-square&color=4f46e5)](https://github.com/Berg-E5/prismkey-release/releases/latest)
[![Official Docs](https://img.shields.io/badge/官方文档-VitePress-0ea5e9?style=flat-square)](https://berg-e5.github.io/prismkey-release/)
[![Node.js](https://img.shields.io/badge/Node.js-22.14%2B%20%2F%2024%20LTS-10b981?style=flat-square)](https://nodejs.org)
[![SQLite WAL](https://img.shields.io/badge/Database-SQLite%20WAL%20Zero--Oversell-6366f1?style=flat-square)](https://berg-e5.github.io/prismkey-release/guide/architecture)
[![Deploy to Render](https://img.shields.io/badge/1--Click%20Demo-Render-8b5cf6?style=flat-square)](https://render.com/deploy?repo=https://github.com/Berg-E5/prismkey-release)

[📚 官方文档](https://berg-e5.github.io/prismkey-release/) · [🧭 10 分钟上手教程](https://berg-e5.github.io/prismkey-release/guide/getting-started) · [🖥️ 后台 2.0 手册](https://berg-e5.github.io/prismkey-release/guide/admin-console) · [🚀 Linux 一键部署](https://berg-e5.github.io/prismkey-release/deploy/linux) · [📦 下载 v1.1.0](https://github.com/Berg-E5/prismkey-release/releases/latest)

</div>

---

## 📖 项目简介

**PrismKey** 是一套面向数字商品零售商、AI 账号/软件密钥服务商、以及多级分销/供应链总仓打造的**全栈自动化电商与履约系统**。

与传统发卡系统（前后端分离复杂部署、需要额外维护 MySQL + Redis、成品号无 2FA 支持、Webhook 掉单难排查、分销与机器人额外收费）不同，PrismKey 采用 **Next.js 15 App Router + Node.js 原生 `node:sqlite` (WAL 模式)** 单体高性能架构：

- **开箱极简运维**：零 MySQL、零 Redis 依赖，单进程即可承载高并发抢购；基于 SQLite `BEGIN IMMEDIATE` 原子写事务锁定库存，彻底杜绝并发超卖。
- **开箱即带完整商业闭环**：涵盖前台 SEO 商城、极速多商品购物车、**5 合 1 数字交付保险库**、**9 大支付网关多号池容灾**、**Admin Console 2.0 专业级控制台**、会员钱包与等级、分销独立子站、站对站双向供应链、以及**完全免费的内置 Telegram 售货机器人**。
- **零源码泄露的闭源成品分发**：本仓库为公开安装发布仓，提供经零源码/SourceMap 审计的预编译独立运行包（`standalone.tar.gz`）、SHA-256 校验、一键 Linux 运维脚本、Docker Compose 及官方文档。

### 🖥️ Admin Console 2.0 控制台实景预览

![PrismKey Admin Console 2.0](./docs/public/admin-console-2.png)

---

## ✨ 完整功能全景

### 1. 前台商城与极速转化体验
- **原生 SSR + SEO 优化**：商品页服务端直出、动态 Open Graph 分享卡片、`Product` JSON-LD 结构化数据、自动生成 `sitemap.xml` 与 `robots.txt`。
- **丝滑购物动线**：`Cmd/Ctrl + K` 全局瞬时搜索、分类筛选、首页 2/3 轮播推广横幅、首访三选项公告弹窗（本次关闭 / 今日不再提示 / 永久隐藏）。
- **统一购物车 & 极速结账**：支持多商品合并下单、**多件阶梯批发价实时自动生效**、优惠券核销、会员等级自动折扣、大客户 VIP 单品特价、站内钱包余额抵扣。
- **实时交付资产保险库（Vault）**：支付成功后通过 **SSE (Server-Sent Events)** 毫秒级自动解锁资产，无需手动刷新页面；同时支持凭邮箱 + 订单号免登录查单（`/lookup`）与 SMTP 自动发货邮件。
- **暗黑/浅色主题与中英双语**：无闪烁暗黑模式切换 + 中/英双语商品与界面支持。

### 2. 5 合 1 数字交付引擎
| 模式 | 标识 | 典型场景 | 核心特性 |
| --- | --- | --- | --- |
| **静态卡密** | `KEY` | 激活码、兑换码、点卡、邀请码 | AES-256-GCM 加密存储、入库自动去重、**批次号追踪**、整批作废、**导出 TXT/CSV 并可选导出即售出防重卖** |
| **成品账号 + 2FA** | `ACCOUNT` | ChatGPT/Claude/游戏/海外成品号 | 结构化导入 `账号\|密码\|TOTP密钥\|备注`，**买家保险库内置实时 30 秒倒计时 6 位 2FA 验证码取码器**，免装验证器 |
| **加密数字文件** | `FILE` | 设计规范、电子书、脚本包、素材包 | 后台直传最大 50MB，付款后自动签发**限时 + 限次签名下载令牌**，防直链盗刷 |
| **人工代充 / 定制** | `MANUAL` | 代充会员、代注册、企业席位开通 | **可视化自定义表单设计器**（区服/账号/备注），付款后进入人工履约队列，客服一键回执发货 |
| **外部 API 自动开通** | `WEBHOOK` | VPS、面板账号、第三方 SaaS 授权 | 付款后异步 POST 请求上游接口，携带 `HMAC-SHA256` 签名校验与自动回传凭证 |

> **售后闭环**：支持配置**仅付款后可见的私密使用教程**；买家可在保质期内直接在保险库提交质保工单，客服在后台一键**原子作废异常资产并自动抽取新卡密补发**（SSE 实时推送至买家页面）。

### 3. 9 大支付通道、多号池容灾与回调审计
- **内置 9 种网关协议**：支付宝官方（当面付/网页）、微信支付 V3、易支付/彩虹易支付、Stripe Checkout、PayPal Orders V2、BEpusdt (USDT-TRC20/Polygon)、TokenPay、站内会员钱包、Sandbox 沙盒测试通道。
- **多号池轮询与熔断**：同协议支持添加多个商户号，按权重与日收款限额自动轮询分流，故障通道自动隔离。
- **Webhook 审计台 + 一键重放补单**：记录每次支付回调的原始 Headers、Body、验签状态与耗时；支持可视化检查报文、幂等一键重放补单，以及 USDT 链上核对后的 **TxHash 手动补单**。

### 4. Admin Console 2.0 专业管理后台（12 大模块）
- **经营概览 2.0**：周期 GMV、商品成本、通道手续费、**真实净利润与毛利率**、近 14 日营收+净利双曲线图、4 阶段转化漏斗、渠道收入占比、热销商品 Top 5、低库存预警。
- **商品与分类工作台**：双语商品编辑侧滑抽屉、封面渐变/图片选择器、**多 SKU 与阶梯批发价编辑器**、人工表单设计器、库存精确/模糊展示切换、分类完整 CRUD。
- **库存与文件保险库**：SKU/批次/状态多维筛选与分页、**单条卡密解密查看与编辑（自动写入安全审计日志）**、批量导入抽屉、导出弹窗、数字文件管理。
- **订单与质保中心**：状态计数筛选 + 搜索分页、**订单详情抽屉**（完整成本/毛利/AFF/分销账单、代充表单、已解密交付资产、补单弹窗、退款与分润自动冲销弹窗）。
- **会员与钱包管理**：会员列表与资金池统计、**会员档案抽屉**（人工钱包充值/扣款调账并写流水与审计日志、封禁/解封、调整会员等级、重置 2FA、查订单与资金明细）及会员等级配置。
- **支付与回调**：9 大网关全部**结构化中文表单配置**（附可选高级 JSON 模式）、一键复制回调 URL、日限额进度条、Webhook 报文检查器。
- **营销与门面中心**：优惠券（支持限定商品与有效期）、批量礼品卡、大客户单品特价、**首页轮播横幅可视化编辑**、**首访弹窗公告管理**、AFF 提现审核。
- **企业级扩展**：
  - **分销子站网络**：独立子站路径 `/s/[slug]` + **独立/泛域名 Host 自动路由** + 自定义加价 + **T+N 延迟结算** + 退款自动冲销未结利润。
  - **站对站双向供应链**：既可接入上游总仓自动同步商品与自动采买，也可作为总仓签发下游商户 API Key、折扣与预存余额。
  - **免费内置 Telegram 机器人**：支持自定义菜单与 **Telegram Mini App 按钮设计器**、交互式指令模拟器、订单/低库存实时推送与全量群发广播。
  - **RBAC 与作用域 API Token**：自定义角色权限矩阵勾选、子管理员管理、可设 IP/CIDR 白名单与有效期的 `pk_live_...` API Token 及无感密钥轮换。
  - **系统安全设置**：站点品牌配置、SMTP 自动发信测试、管理员 TOTP 2FA、IP/邮箱风控黑名单、可搜索安全审计日志。

---

## ⚡ 快速安装部署（免源码、免编译）

### 方式一：Linux 一键安装脚本（推荐 · Ubuntu 22.04+ / Debian 12+）

自动完成：拉取最新闭源成品包并校验 SHA-256 → 安装 Node.js 24 → 配置 `systemd` 沙箱服务 → 配置 Nginx（含 SSE 实时推送零缓冲优化）→ 申请 Let's Encrypt HTTPS 证书 → 启用每日凌晨 SQLite WAL 热备份。

```bash
curl -fsSL https://raw.githubusercontent.com/Berg-E5/prismkey-release/main/prismkey-manager.sh -o /tmp/prismkey-manager.sh
sudo RELEASE_REPO="Berg-E5/prismkey-release" bash /tmp/prismkey-manager.sh install
```

部署完成后随时打开交互式运维面板（启停、升级、改秘密后台路径、手动备份/恢复、查看日志）：

```bash
sudo prismkey-manager
```

> **老版本无损升级**：已安装 `v1.0.0` 的用户直接运行 `sudo prismkey-manager` 选择「升级到最新版本」，自动保留 SQLite 数据库与加密配置，平滑升级至 `v1.1.0`。

### 方式二：Docker Compose 部署

```bash
mkdir -p prismkey && cd prismkey
curl -fsSL https://raw.githubusercontent.com/Berg-E5/prismkey-release/main/docker-compose.yml -o docker-compose.yml
# 务必修改 docker-compose.yml 中的 APP_URL 与三个 32+ 位随机密钥
docker compose up -d
```

### 方式三：1 分钟云端一键拉起免费演示站（Render）

[![Deploy to Render](https://render.com/images/deploy-to-render-button.svg)](https://render.com/deploy?repo=https://github.com/Berg-E5/prismkey-release)

> 自有 VPS 搭建带「每日凌晨 04:00 自动重置演示数据」的公开体验站，直接执行 `sudo bash deploy-demo.sh`，详见 [演示站部署文档](https://berg-e5.github.io/prismkey-release/demo)。

---

## 🧭 首次上线 10 分钟使用指南

### 第 1 步：登录后台并完成安全加固
首次启动后系统自动初始化演示数据：

| 入口 | 默认地址 | 默认凭证 |
| --- | --- | --- |
| **管理控制台 2.0** | `https://你的域名/admin`（或你设置的 `ADMIN_PATH`） | `admin@prismkey.local` / `Admin@123456` |
| **会员中心 & 分销工作台** | `/account` · `/reseller` | `demo@prismkey.local` / `Demo@123456`（含 ¥200 余额与子站 `/s/nova-store`） |
| **内置测试优惠码 / 礼品卡** | 下单页 / 钱包充值页 | 优惠码 `PRISM10`、`WELCOME20` · 礼品卡 `PKGC-DEMO-2026-8888` |

> ⚠️ **上线前必做**：
> 1. 通过环境变量设置强随机 `JWT_USER_SECRET`、`JWT_ADMIN_SECRET`、`CONFIG_ENCRYPTION_KEY` 与自定义秘密路径 `ADMIN_PATH`（如 `ops-k9x2m`）。
> 2. 进入后台 **系统设置 → 2FA 与风控规则** 立即绑定管理员 TOTP 两步验证。
> 3. 进入 **系统设置 → SMTP 自动发信** 配置发信服务器并点击「发送测试邮件」确认买家可收到发货邮件。

### 第 2 步：配置支付渠道与异步回调
进入 **支付与回调**：
1. 选择需要启用的网关（如支付宝、易支付、Stripe、BEpusdt），点击 **配置密钥与路由**。
2. 直接在中文表单中填写商户号与密钥（系统自动 AES-256 加密入库），可配置多账号轮询权重与日收款限额。
3. 点击 **复制地址**，将对应通道的异步回调 URL 填入支付平台后台：
   ```text
   https://你的域名/api/webhooks/pay/{provider}/{channelId}
   ```
4. 勾选启用保存后，可在 **Webhook 回调审计** 实时查看每一笔回调原文、验签结果与一键重放补单。

### 第 3 步：上架商品、多规格与阶梯批发价
进入 **商品与分类**：
1. 在 **商品分类** 中新建或编辑业务分类。
2. 点击 **新建商品** 打开侧滑编辑抽屉：填写中英双语名称与卖点、选择封面渐变或图片 URL、选择交付模式（`KEY` / `ACCOUNT` / `FILE` / `MANUAL` / `WEBHOOK`），填写**售前公开详情**与**🔒 售后私密使用教程**。
3. 保存后点击该商品的 **编辑 / 规格**，可添加多个 SKU 规格（分别设置售价、进货成本价、划线原价、限购数量及**满 N 件阶梯批发价**）；若为 `MANUAL` 商品，可直接在抽屉中拖建买家下单表单字段。

### 第 4 步：批量导入卡密 / 成品账号（支持 2FA）
进入 **库存与文件库**：
1. 点击右上角 **批量入库**，选择目标商品规格并可选填写供应商批次号（留空自动生成 `BATCH-YYYYMMDD-XXXX`）。
2. 每行粘贴一条记录，系统自动去重并加密入库：
   - **普通卡密 (`KEY`)**：`PRISM-XXXX-YYYY-ZZZZ`
   - **成品号 + 2FA (`ACCOUNT`)**：`账号|密码|Base32_TOTP密钥|备注说明`（示例：`user01@mail.com|Pass#2026|JBSWY3DPEHPK3PXP|美区独享质保30天`）
3. 若为 **数字文件 (`FILE`)** 商品，切到 **数字文件保险库** 上传文件并设定最大下载次数与有效期。

### 第 5 步：测试闭环与日常运营
1. 打开前台商城，用自带的 **Sandbox 沙盒通道** 走一遍「加购 → 结账 → 模拟支付 → 保险库 SSE 秒解资产 → 查看 2FA 动态码」完整链路。
2. 正式对外营业前，在 **支付与回调** 中停用 `Sandbox` 通道。
3. 日常在 **经营概览** 监控毛利与转化率，在 **订单与质保** 处理人工履约/补单/退款/质保换货，在 **会员与钱包** 进行大客户调账与等级维护。

---

## ⚙️ 核心环境变量一览

| 变量名 | 默认值 | 说明 |
| --- | --- | --- |
| `APP_URL` | `http://localhost:3000` | 站点公网完整访问地址（用于生成支付回调与邮件查单链接） |
| `PORT` | `3000` | 服务监听端口 |
| `DATABASE_PATH` | `./data/prismkey.db` | SQLite WAL 数据库文件路径 |
| `ADMIN_PATH` | `admin` | 秘密管理后台路径（如设为 `studio-9x`，则 `/admin` 返回 404，仅 `/studio-9x` 可访问） |
| `ADMIN_INIT_EMAIL` | `admin@prismkey.local` | 首次启动自动创建的超级管理员邮箱 |
| `ADMIN_INIT_PASSWORD` | `Admin@123456` | 首次启动自动创建的超级管理员密码 |
| `JWT_USER_SECRET` | *(内置开发默认值)* | 前台会员会话签名密钥（生产环境务必设为 32+ 位随机串） |
| `JWT_ADMIN_SECRET` | *(内置开发默认值)* | 后台管理员会话签名密钥（生产环境务必设为 32+ 位随机串） |
| `CONFIG_ENCRYPTION_KEY` | *(内置开发默认值)* | 卡密库、支付密钥、SMTP/TG 凭证的 AES-256-GCM 主加密密钥（**请妥善备份，切勿随意更换**） |

---

## 📚 完整官方文档目录

访问在线文档站：**[https://berg-e5.github.io/prismkey-release/](https://berg-e5.github.io/prismkey-release/)**

- **入门与后台指南**
  - [关于 PrismKey 与能力对比](https://berg-e5.github.io/prismkey-release/guide/about)
  - [首次上线 10 分钟完整使用教程](https://berg-e5.github.io/prismkey-release/guide/getting-started)
  - [Admin Console 2.0 全模块操作手册](https://berg-e5.github.io/prismkey-release/guide/admin-console)
  - [架构设计与安全防护白皮书](https://berg-e5.github.io/prismkey-release/guide/architecture)
- **部署与运维**
  - [Linux 一键部署与 12 项运维菜单](https://berg-e5.github.io/prismkey-release/deploy/linux)
  - [Docker Compose 容器部署](https://berg-e5.github.io/prismkey-release/deploy/docker)
  - [环境变量清单、备份恢复与 FAQ](https://berg-e5.github.io/prismkey-release/deploy/faq)
  - [演示站体验与自动重置部署](https://berg-e5.github.io/prismkey-release/demo)
- **核心业务手册**
  - [5 合 1 数字交付引擎与 2FA 保险库](https://berg-e5.github.io/prismkey-release/features/delivery)
  - [9 通道支付、多号池与回调审计](https://berg-e5.github.io/prismkey-release/features/payments)
  - [营销、VIP 特价、轮播横幅与批发阶梯价](https://berg-e5.github.io/prismkey-release/features/marketing)
  - [分销商独立子站、独立域名与 T+N 结算](https://berg-e5.github.io/prismkey-release/features/reseller)
  - [站对站双向供应链协议](https://berg-e5.github.io/prismkey-release/features/supply)
  - [免费 Telegram 机器人、Mini App 菜单与群发](https://berg-e5.github.io/prismkey-release/features/telegram)
  - [RBAC 作用域 API Token 与开放接口](https://berg-e5.github.io/prismkey-release/api/)
