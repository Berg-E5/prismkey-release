# Linux 一键部署与运维手册

在全新的 **Ubuntu 22.04+ / Debian 12+** 服务器上，只需两条命令即可完成全自动生产部署：

```bash
curl -fsSL https://raw.githubusercontent.com/Berg-E5/prismkey-release/main/prismkey-manager.sh -o /tmp/prismkey-manager.sh
sudo RELEASE_REPO="Berg-E5/prismkey-release" bash /tmp/prismkey-manager.sh install
```

## 脚本自动完成的工作
1. 自动安装 Node.js 24 LTS（内置 `node:sqlite`）、Nginx、Certbot、SQLite3。
2. 从官方 Release 自动拉取最新预编译 `prismkey-*-standalone.tar.gz`（免源码、免编译）。
3. 使用 `openssl rand -hex 32` 自动生成高强度 JWT 密钥与 AES-256-GCM 主密钥（`.env` 权限 `0600`）。
4. 引导设置绑定域名、自定义秘密后台路径（如 `/vault-8x2k`）与初始管理员账号。
5. 以独立非 root 用户 `prismkey` 配置 systemd 沙箱守护进程（`ProtectSystem=strict`）。
6. 自动生成 Nginx 反代配置（为 `/api/store/orders/*/stream` 专门开启 `proxy_buffering off` 保障 SSE 实时推卡，支持 64MB 文件上传）并签发 Let's Encrypt HTTPS 证书。
7. 写入每日 `03:30` 的 **SQLite WAL 安全热备份**任务（保留最近 14 天，存放于 `/var/backups/prismkey/`）。

## 日常运维命令
安装完成后脚本自动注册全局命令 `prismkey-manager`：

```bash
sudo prismkey-manager                       # 打开 12 项交互式运维菜单
sudo prismkey-manager status                # 查看服务状态、数据库体积与 HTTP 健康检查
sudo prismkey-manager logs                  # 实时查看 systemd 运行日志
sudo prismkey-manager update                # 自动备份 → 拉取最新 Release → 平滑重启
sudo prismkey-manager backup                # 立即执行 WAL 安全热备份
sudo prismkey-manager restore <archive>     # 从备份包一键恢复
sudo prismkey-manager configure-domain      # 绑定/更换域名并自动申请 HTTPS
sudo prismkey-manager configure-admin-path  # 修改秘密后台路径
sudo prismkey-manager reset-admin-password  # 重置管理员密码
sudo prismkey-manager reset-admin-2fa       # 紧急解绑管理员 TOTP 2FA
sudo prismkey-manager renew-cert            # 手动续期 HTTPS 证书
sudo prismkey-manager uninstall             # 自动留存 0600 恢复包后安全卸载
```
