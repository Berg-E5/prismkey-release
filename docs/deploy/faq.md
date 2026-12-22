# 环境变量、升级备份与常见问题排查（FAQ）

---

## 一、完整环境变量参考

PrismKey 通过 `.env`（Linux 脚本部署默认位于 `/opt/prismkey/.env`）或 Docker Compose `environment` 读取配置：

| 变量名 | 必填 | 默认值 | 说明 |
| --- | --- | --- | --- |
| `APP_URL` | 推荐 | `http://localhost:3000` | 公网完整访问域名（含 `https://`，末尾不加斜杠），用于支付回调与邮件链接 |
| `PORT` | 否 | `3000` | Node 服务监听端口 |
| `DATABASE_PATH` | 否 | `./data/prismkey.db` | SQLite WAL 数据库路径（Docker 建议挂载持久化卷 `/app/data/prismkey.db`） |
| `ADMIN_PATH` | 推荐 | `admin` | 秘密后台访问路径（如 `ops-8f3k`），设置后原 `/admin` 将返回 404 |
| `ADMIN_INIT_EMAIL` | 否 | `admin@prismkey.local` | 首次启动数据库为空时初始化的超级管理员邮箱 |
| `ADMIN_INIT_PASSWORD` | 否 | `Admin@123456` | 首次启动数据库为空时初始化的超级管理员密码 |
| `JWT_USER_SECRET` | **生产必改** | *(开发默认值)* | 前台会员登录 Cookie 签名密钥（建议 32+ 位随机十六进制） |
| `JWT_ADMIN_SECRET` | **生产必改** | *(开发默认值)* | 管理后台会话签名密钥（建议 32+ 位随机十六进制） |
| `CONFIG_ENCRYPTION_KEY` | **生产必改** | *(开发默认值)* | 卡密内容、支付私钥、SMTP/TG Token 的 AES-256-GCM 主加密密钥 |

::: danger 切勿丢失或随意更换 CONFIG_ENCRYPTION_KEY
所有入库卡密、支付渠道密钥和 2FA 密钥都使用 `CONFIG_ENCRYPTION_KEY` 加密存储。迁移服务器时请务必将 `.env` 与 `data/prismkey.db`、`uploads/` 一并备份。
:::

---

## 二、日常运维与无损升级

### Linux 一键脚本用户
直接运行交互式管理面板：
```bash
sudo prismkey-manager
```
内置功能包括：查看状态、实时日志、重启服务、**无损升级到 GitHub 最新 Release**、修改 `ADMIN_PATH`、立即执行 SQLite WAL 热备份、从备份恢复、SSL 证书续期检查。

### Docker Compose 用户升级
```bash
cd prismkey
docker compose pull
docker compose up -d
```
数据库文件位于挂载卷 `./data` 中，升级镜像会自动执行增量表结构迁移，不会丢失任何订单或卡密数据。

### 手动备份与迁移
只需备份以下 3 项即可实现整站完整迁移：
1. `.env`（包含加密主密钥与站点配置）
2. `data/prismkey.db`（使用 `sqlite3 prismkey.db ".backup 'backup.db'"` 或通过 `prismkey-manager` 热备份，避免直接拷 WAL 脏页）
3. `uploads/`（如果你使用了 `FILE` 数字文件交付模式）

---

## 三、常见问题排查（FAQ）

### 1. 支付成功后资产保险库没有自动刷新解锁？
PrismKey 通过 SSE (`/api/store/orders/{orderNo}/stream`) 实时推送交付结果。如果你自建了 Nginx / Cloudflare 反向代理，请确保为 `/api/store/orders/` 关闭了代理缓冲：
```nginx
location ~ ^/api/store/orders/.+/stream$ {
    proxy_pass http://127.0.0.1:3000;
    proxy_http_version 1.1;
    proxy_set_header Connection "";
    proxy_buffering off;
    proxy_cache off;
    chunked_transfer_encoding off;
    proxy_read_timeout 3600s;
}
```
> 使用 `prismkey-manager.sh` 自动生成的 Nginx 配置已内置此优化，无需手动调整。

### 2. 支付成功但订单仍停留在「待支付」？
1. 打开后台 **支付与回调 → Webhook 回调审计**，查看是否收到支付平台的回调请求：
   - **未收到任何记录**：检查支付平台后台填写的回调 URL 是否准确为 `https://你的域名/api/webhooks/pay/{provider}/{channelId}`，且服务器防火墙/CDN 未拦截回调 IP。
   - **收到记录但验签失败**：点击该条记录打开报文检查器，核对公钥/密钥是否填错或包含多余空格；修正密钥后，直接点击 **一键重放补单** 即可幂等补发。
2. 如果是 USDT 链上人工转错金额导致的掉单，可在 **订单与质保** 点击该订单的 **手动补单**，填入链上 TxHash 即可放行自动发货。

### 3. 忘记管理员密码或丢失 2FA 验证器怎么办？
- 如果只是子管理员丢失 2FA，超级管理员可在 **会员与钱包** 中打开该账号档案点击「重置 2FA」。
- 如果是唯一超级管理员丢失 2FA，可通过服务器 SSH 执行：
  ```bash
  sqlite3 /opt/prismkey/data/prismkey.db "UPDATE users SET totp_enabled = 0, totp_secret_enc = NULL WHERE email = 'admin@prismkey.local';"
  ```

### 4. 分销子站绑定独立域名后无法访问？
1. 确认分销域名已做 A 记录或 CNAME 解析到主站服务器 IP。
2. 确认 Nginx/反代已为该域名配置 HTTPS 证书并将原始 `Host` 请求头透传给 PrismKey（`proxy_set_header Host $host;`）。
3. 在后台 **分销子站** 点击对应分销商的 **绑定域名**，填入纯域名（如 `shop.partner.com`，不带 `https://`）。
