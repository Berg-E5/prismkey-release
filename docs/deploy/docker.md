# Docker Compose 部署指南

## 1. 下载编排文件

```bash
mkdir -p prismkey && cd prismkey
curl -fsSL https://raw.githubusercontent.com/Berg-E5/prismkey-release/main/docker-compose.yml -o docker-compose.yml
```

## 2. 修改生产环境变量

编辑 `docker-compose.yml`，**务必替换**以下强随机密钥（可用 `openssl rand -hex 32` 生成）：

- `APP_URL`：你的正式站点地址（如 `https://shop.example.com`），用于支付回调与邮件链接
- `JWT_USER_SECRET` / `JWT_ADMIN_SECRET`：用户与管理员双域隔离 JWT 密钥
- `CONFIG_ENCRYPTION_KEY`：AES-256-GCM 静态加密主密钥（**请妥善备份，丢失将无法解密已入库卡密与商户密钥**）
- `ADMIN_PATH`：自定义秘密后台路径（如 `vault-9x2k`，不要保留默认的 `admin`）
- `ADMIN_INIT_EMAIL` / `ADMIN_INIT_PASSWORD`：首次初始化管理员凭证

## 3. 启动与升级

```bash
# 启动服务
docker compose up -d

# 查看日志
docker compose logs -f prismkey

# 升级到最新版本
docker compose pull && docker compose up -d
```

## 4. 反向代理 SSE 注意事项
如果你使用 1Panel / 宝塔 / Caddy / 自建 Nginx 反代容器 `127.0.0.1:3000`，请务必为 SSE 路径关闭缓冲：

```nginx
location ~ ^/api/store/orders/[^/]+/stream$ {
    proxy_pass http://127.0.0.1:3000;
    proxy_http_version 1.1;
    proxy_set_header Connection "";
    proxy_buffering off;
    proxy_cache off;
    proxy_read_timeout 3600s;
}
```
