# 架构与安全设计

## 技术架构
- **运行时**：Node.js 22.14+ / 24 LTS（原生内置 `node:sqlite`，零 C++ 原生编译依赖）
- **全栈框架**：Next.js App Router (SSR / API Routes / Edge Middleware) + React 19 + TypeScript
- **存储引擎**：SQLite WAL 高并发模式 + 显式 `BEGIN IMMEDIATE` 写事务原子锁（单机零外置数据库依赖，轻松承载数千并发浏览与高频抢购）
- **实时通信**：原生 Server-Sent Events (SSE)，无需强依赖 Redis 即可实现支付状态与发卡结果毫秒级推送

## 安全防护矩阵

### 1. 静态敏感数据全量 AES-256-GCM 加密
以下数据在写入 SQLite 前均使用环境变量 `CONFIG_ENCRYPTION_KEY` 派生密钥执行 AES-256-GCM 加密：
- 卡密库明文、结构化账号密码与 2FA Secret
- 所有支付网关商户私钥 / Webhook Secret
- SMTP 发信密码、Telegram Bot Token、站对站上游 HMAC 密钥
- 已交付订单的加密资产载荷

### 2. 并发零超卖与防恶意锁库
- **行级租约锁**：下单瞬间在 `BEGIN IMMEDIATE` 原子事务内锁定具体卡密行并写入 `locked_until` 租约；高并发抢购绝不超卖。
- **超时自动回滚**：未支付订单到期自动释放卡密回库，并自动退回预扣的钱包余额。
- **反同行恶意锁库**：内置单 IP 最大同时未支付订单配额（`max_pending_per_ip`）、下单频率限流、IP / 邮箱 / 邮箱域名黑名单。

### 3. 企业级网络安全边界
- **SSRF 防护**：Webhook 自动发货与站对站上游 HTTP 请求强制校验公网目标，拦截 `127.0.0.0/8`、`10/8`、`172.16/12`、`192.168/16`、`169.254.169.254`、`::1` 并禁用重定向。
- **防爆破与敏感接口限流**：登录连续失败 5 次自动锁定 15 分钟；优惠券校验、礼品卡兑换、游客查单、售后工单均独立限流。
- **防同源存储型 XSS**：签名文件下载强制输出 `Content-Disposition: attachment`、`X-Content-Type-Options: nosniff`、`Content-Security-Policy: sandbox`。
- **RBAC 全路由覆盖 + 秘密后台路径**：支持将 `/admin` 改为任意难以猜测的路径（如 `/vault-ctrl-9x`），所有管理端 API 统一强制检验角色权限与 IP/CIDR 白名单 API Token。
