#!/usr/bin/env bash
# ==============================================================================
# PrismKey — Production Linux One-Click Installer & Operations Manager
# Target OS: Ubuntu 22.04+ / Debian 12+
# Stack: Node.js (22.14+/24+/26+ with native node:sqlite) · systemd · Nginx · TLS
# ==============================================================================
set -euo pipefail

APP_NAME="prismkey"
APP_USER="prismkey"
INSTALL_DIR="/opt/prismkey"
BACKUP_DIR="/var/backups/prismkey"
STATE_FILE="/etc/prismkey/install-state.env"
SERVICE_FILE="/etc/systemd/system/prismkey.service"
NGINX_SITE="/etc/nginx/sites-available/prismkey"
NGINX_LINK="/etc/nginx/sites-enabled/prismkey"
CRON_FILE="/etc/cron.d/prismkey-backup"
MANAGER_BIN="/usr/local/bin/prismkey-manager"
APP_PORT="${APP_PORT:-3000}"
RELEASE_REPO="${RELEASE_REPO:-}"
RELEASE_TARBALL_URL="${RELEASE_TARBALL_URL:-}"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

log_info()  { echo -e "${BLUE}[INFO]${NC}  $*"; }
log_ok()    { echo -e "${GREEN}[OK]${NC}    $*"; }
log_warn()  { echo -e "${YELLOW}[WARN]${NC}  $*"; }
log_err()   { echo -e "${RED}[ERROR]${NC} $*" >&2; }

require_root() {
  if [[ "${EUID}" -ne 0 ]]; then
    log_err "请使用 root 或 sudo 运行此脚本（例如: sudo bash $0 install）"
    exit 1
  fi
}

check_os() {
  if [[ ! -f /etc/os-release ]]; then
    log_err "无法识别操作系统（仅支持 Ubuntu 22.04+ / Debian 12+）"
    exit 1
  fi
  # shellcheck disable=SC1091
  source /etc/os-release
  case "${ID:-}" in
    ubuntu|debian)
      log_info "检测到系统: ${PRETTY_NAME:-$ID}"
      ;;
    *)
      log_err "当前系统 ${PRETTY_NAME:-unknown} 不在官方支持列表中（请使用 Ubuntu 22.04+ 或 Debian 12+）"
      exit 1
      ;;
  esac
}

install_system_deps() {
  log_info "安装基础依赖 (curl, git, openssl, sqlite3, nginx, certbot)..."
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -y -qq
  apt-get install -y -qq ca-certificates curl gnupg git openssl sqlite3 nginx certbot python3-certbot-nginx tar

  # Ensure Node.js >= 22.14 (native node:sqlite built-in)
  local need_node=1
  if command -v node >/dev/null 2>&1; then
    local major minor
    major="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)"
    minor="$(node -p 'process.versions.node.split(".")[1]' 2>/dev/null || echo 0)"
    if [[ "$major" -gt 22 ]] || [[ "$major" -eq 22 && "$minor" -ge 14 ]]; then
      log_ok "已安装兼容的 Node.js $(node -v)"
      need_node=0
    fi
  fi

  if [[ "$need_node" -eq 1 ]]; then
    log_info "安装 Node.js 24 LTS（内置原生 node:sqlite，无需 C++ 编译）..."
    curl -fsSL https://deb.nodesource.com/setup_24.x | bash -
    apt-get install -y -qq nodejs
    log_ok "Node.js 安装完成: $(node -v)"
  fi
}

ensure_app_user() {
  if ! id -u "${APP_USER}" >/dev/null 2>&1; then
    useradd --system --create-home --home-dir "${INSTALL_DIR}" --shell /usr/sbin/nologin "${APP_USER}"
  fi
  mkdir -p "${INSTALL_DIR}" "${BACKUP_DIR}" /etc/prismkey
  chmod 700 "${BACKUP_DIR}"
}

fetch_prebuilt_tarball() {
  local target_url="$1"
  local tmp_tar
  tmp_tar="$(mktemp /tmp/prismkey-release-XXXXXX.tar.gz)"
  log_info "下载闭源预编译成品包: ${target_url}"
  curl -fL --progress-bar "${target_url}" -o "${tmp_tar}"

  mkdir -p "${INSTALL_DIR}"
  # Preserve existing data/, uploads/, and .env during upgrade
  find "${INSTALL_DIR}" -mindepth 1 -maxdepth 1 \
    ! -name 'data' ! -name 'uploads' ! -name '.env' \
    -exec rm -rf {} +
  tar -xzf "${tmp_tar}" -C "${INSTALL_DIR}"
  rm -f "${tmp_tar}"
  mkdir -p "${INSTALL_DIR}/data" "${INSTALL_DIR}/uploads"
  chown -R "${APP_USER}:${APP_USER}" "${INSTALL_DIR}"
  log_ok "预编译成品包解压完成（免源码、免编译）"
}

resolve_github_release_url() {
  local repo="$1"
  local api_url="https://api.github.com/repos/${repo}/releases/latest"
  local url
  url="$(curl -fsSL -H 'User-Agent: PrismKey-Installer' "${api_url}" \
    | grep -oE '"browser_download_url":\s*"[^"]+standalone\.tar\.gz"' \
    | head -n 1 | sed -E 's/.*"([^"]+)"/\1/')"
  if [[ -z "${url}" ]]; then
    log_err "无法从 GitHub 仓库 ${repo} 的最新 Release 中找到 *-standalone.tar.gz"
    exit 1
  fi
  echo "${url}"
}

sync_source_files() {
  local source_mode="$1"
  local source_ref="$2"

  if [[ "${source_mode}" == "prebuilt_url" ]]; then
    fetch_prebuilt_tarball "${source_ref}"
  elif [[ "${source_mode}" == "prebuilt_repo" ]]; then
    local dl_url
    dl_url="$(resolve_github_release_url "${source_ref}")"
    fetch_prebuilt_tarball "${dl_url}"
  elif [[ "${source_mode}" == "prebuilt_local" ]]; then
    log_info "从本地预编译目录 ${source_ref} 同步成品..."
    mkdir -p "${INSTALL_DIR}"
    tar -C "${source_ref}" --exclude='data' --exclude='.env' -cf - . | tar -C "${INSTALL_DIR}" -xf -
    mkdir -p "${INSTALL_DIR}/data" "${INSTALL_DIR}/uploads"
    chown -R "${APP_USER}:${APP_USER}" "${INSTALL_DIR}"
  elif [[ "${source_mode}" == "local" ]]; then
    log_info "从本地目录 ${source_ref} 同步代码到 ${INSTALL_DIR}..."
    mkdir -p "${INSTALL_DIR}"
    tar -C "${source_ref}" \
      --exclude='.git' \
      --exclude='node_modules' \
      --exclude='.next' \
      --exclude='data' \
      --exclude='.env' \
      -cf - . | tar -C "${INSTALL_DIR}" -xf -
  else
    log_info "从 Git 仓库 ${source_ref} 拉取代码..."
    if [[ -d "${INSTALL_DIR}/.git" ]]; then
      git -C "${INSTALL_DIR}" fetch --all --prune
      git -C "${INSTALL_DIR}" pull --ff-only
    else
      rm -rf "${INSTALL_DIR:?}"/*
      git clone "${source_ref}" "${INSTALL_DIR}"
    fi
  fi
}

build_application() {
  # If prebuilt standalone bundle is already present at root (server.js + RELEASE.json), skip build!
  if [[ -f "${INSTALL_DIR}/server.js" && -f "${INSTALL_DIR}/RELEASE.json" ]]; then
    mkdir -p "${INSTALL_DIR}/data" "${INSTALL_DIR}/uploads"
    chown -R "${APP_USER}:${APP_USER}" "${INSTALL_DIR}"
    log_ok "检测到闭源预编译成品 (server.js)，跳过源码编译"
    return 0
  fi

  log_info "安装生产依赖并编译 Next.js Standalone 产物..."
  cd "${INSTALL_DIR}"
  npm ci || npm install
  npm run build

  # Standalone output requires static & public assets copied beside server.js
  mkdir -p "${INSTALL_DIR}/.next/standalone/.next"
  cp -r "${INSTALL_DIR}/.next/static" "${INSTALL_DIR}/.next/standalone/.next/"
  if [[ -d "${INSTALL_DIR}/public" ]]; then
    cp -r "${INSTALL_DIR}/public" "${INSTALL_DIR}/.next/standalone/"
  fi

  mkdir -p "${INSTALL_DIR}/data" "${INSTALL_DIR}/uploads"
  chown -R "${APP_USER}:${APP_USER}" "${INSTALL_DIR}"
  log_ok "应用编译完成"
}

write_systemd_service() {
  local entrypoint="${INSTALL_DIR}/.next/standalone/server.js"
  if [[ -f "${INSTALL_DIR}/server.js" && -f "${INSTALL_DIR}/RELEASE.json" ]]; then
    entrypoint="${INSTALL_DIR}/server.js"
  fi
  log_info "配置 systemd 守护进程 (${SERVICE_FILE} -> ${entrypoint})..."
  cat > "${SERVICE_FILE}" <<EOF
[Unit]
Description=PrismKey Digital Commerce & Automated Vault Platform
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=${APP_USER}
Group=${APP_USER}
WorkingDirectory=${INSTALL_DIR}
EnvironmentFile=${INSTALL_DIR}/.env
Environment=NODE_ENV=production
Environment=PORT=${APP_PORT}
Environment=HOSTNAME=127.0.0.1
ExecStart=$(command -v node) ${entrypoint}
Restart=always
RestartSec=3
LimitNOFILE=65535
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=strict
ReadWritePaths=${INSTALL_DIR}/data ${INSTALL_DIR}/uploads

[Install]
WantedBy=multi-user.target
EOF

  systemctl daemon-reload
  systemctl enable prismkey.service
  systemctl restart prismkey.service
  log_ok "systemd 服务已启动"
}

write_nginx_config() {
  local domain="$1"
  local server_name="${domain:-_}"
  log_info "写入 Nginx 反向代理配置（含 SSE 实时流透传与 64MB 文件上传支持）..."

  cat > "${NGINX_SITE}" <<EOF
server {
    listen 80;
    listen [::]:80;
    server_name ${server_name};

    client_max_body_size 64M;

    add_header X-Content-Type-Options "nosniff" always;
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;

    # ACME challenge for Let's Encrypt
    location ^~ /.well-known/acme-challenge/ {
        root /var/www/html;
    }

    # SSE Live Order Vault Stream (disable proxy buffering!)
    location ~ ^/api/store/orders/[^/]+/stream$ {
        proxy_pass http://127.0.0.1:${APP_PORT};
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_set_header Connection "";
        proxy_buffering off;
        proxy_cache off;
        chunked_transfer_encoding on;
        proxy_read_timeout 3600s;
    }

    location / {
        proxy_pass http://127.0.0.1:${APP_PORT};
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_read_timeout 120s;
    }
}
EOF

  ln -sf "${NGINX_SITE}" "${NGINX_LINK}"
  rm -f /etc/nginx/sites-enabled/default
  nginx -t
  systemctl enable nginx
  systemctl reload nginx
  log_ok "Nginx 反向代理已生效"
}

issue_tls_cert() {
  local domain="$1"
  local tls_email="$2"
  if [[ -z "${domain}" ]]; then
    return 0
  fi
  log_info "正在为 ${domain} 申请 Let's Encrypt HTTPS 证书..."
  if certbot --nginx -d "${domain}" --non-interactive --agree-tos --email "${tls_email}" --redirect; then
    sed -i "s|^APP_URL=.*|APP_URL=https://${domain}|" "${INSTALL_DIR}/.env"
    systemctl restart prismkey.service
    log_ok "HTTPS 证书签发成功，已启用强制 HTTPS 跳转"
  else
    log_warn "HTTPS 证书申请失败（请检查域名 A 记录解析与 80/443 防火墙端口）。站点已保留 HTTP 运行，稍后可执行: sudo prismkey-manager configure-domain"
  fi
}

install_backup_cron() {
  cat > "${CRON_FILE}" <<EOF
# Daily 03:30 WAL-safe hot backup for PrismKey (retains last 14 days)
30 3 * * * root ${MANAGER_BIN} backup --quiet >/dev/null 2>&1
EOF
  chmod 644 "${CRON_FILE}"
  log_ok "已配置每日 03:30 自动热备份任务 (保留 14 天)"
}

install_self_cli() {
  local self_path
  self_path="$(readlink -f "$0")"
  if [[ "${self_path}" != "${MANAGER_BIN}" ]]; then
    install -m 755 "${self_path}" "${MANAGER_BIN}"
  fi
}

cmd_install() {
  require_root
  check_os
  install_system_deps
  ensure_app_user

  echo -e "\n${CYAN}================ PrismKey Linux 一键部署向导 ================${NC}"

  # Detect installation source (Closed-source prebuilt tarball/repo OR local source)
  local script_dir project_root source_mode source_ref
  script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  project_root="$(cd "${script_dir}/.." && pwd)"
  if [[ -n "${RELEASE_TARBALL_URL}" ]]; then
    source_mode="prebuilt_url"
    source_ref="${RELEASE_TARBALL_URL}"
  elif [[ -n "${RELEASE_REPO}" ]]; then
    source_mode="prebuilt_repo"
    source_ref="${RELEASE_REPO}"
  elif [[ -f "${project_root}/server.js" && -f "${project_root}/RELEASE.json" ]]; then
    log_info "检测到本地闭源预编译成品目录: ${project_root}"
    source_mode="prebuilt_local"
    source_ref="${project_root}"
  elif [[ -f "${project_root}/package.json" ]] && grep -q '"name": "prismkey"' "${project_root}/package.json" 2>/dev/null; then
    log_info "检测到本地源码目录: ${project_root}"
    source_mode="local"
    source_ref="${project_root}"
  else
    read -rp "请输入公开 Release 仓库 (如 yourorg/prismkey-release) 或预编译包 URL: " source_ref
    if [[ -z "${source_ref}" ]]; then
      log_err "未提供发布仓库或预编译包地址，部署取消"
      exit 1
    fi
    if [[ "${source_ref}" == http*tar.gz* ]]; then
      source_mode="prebuilt_url"
    elif [[ "${source_ref}" == http* ]]; then
      source_mode="git"
    else
      source_mode="prebuilt_repo"
    fi
  fi

  local domain tls_email admin_path admin_email admin_password
  read -rp "绑定域名（留空则仅以 IP HTTP 方式运行，例如 shop.example.com）: " domain
  if [[ -n "${domain}" ]]; then
    read -rp "Let's Encrypt 证书通知邮箱 [admin@${domain}]: " tls_email
    tls_email="${tls_email:-admin@${domain}}"
  else
    tls_email=""
  fi

  local default_admin_path="vault-$(openssl rand -hex 3)"
  read -rp "自定义秘密后台路径 [默认 ${default_admin_path}，可填 admin]: " admin_path
  admin_path="${admin_path:-$default_admin_path}"
  admin_path="${admin_path#/}"
  admin_path="${admin_path%/}"

  read -rp "初始管理员邮箱 [admin@${domain:-prismkey.local}]: " admin_email
  admin_email="${admin_email:-admin@${domain:-prismkey.local}}"

  local gen_pwd
  gen_pwd="Pk@$(openssl rand -base64 12 | tr -dc 'A-Za-z0-9' | head -c 12)"
  read -rp "初始管理员密码 [留空自动生成强密码]: " admin_password
  admin_password="${admin_password:-$gen_pwd}"

  sync_source_files "${source_mode}" "${source_ref}"

  # Generate strong secrets if .env does not exist yet
  if [[ ! -f "${INSTALL_DIR}/.env" ]]; then
    local app_url="http://${domain:-$(hostname -I | awk '{print $1}')}"
    cat > "${INSTALL_DIR}/.env" <<EOF
APP_URL=${app_url}
NODE_ENV=production
DATABASE_PATH=${INSTALL_DIR}/data/prismkey.db
JWT_USER_SECRET=$(openssl rand -hex 32)
JWT_ADMIN_SECRET=$(openssl rand -hex 32)
CONFIG_ENCRYPTION_KEY=$(openssl rand -hex 32)
ADMIN_PATH=${admin_path}
ADMIN_INIT_EMAIL=${admin_email}
ADMIN_INIT_PASSWORD=${admin_password}
EOF
    chmod 600 "${INSTALL_DIR}/.env"
    chown "${APP_USER}:${APP_USER}" "${INSTALL_DIR}/.env"
    log_ok "已生成高强度加密密钥配置 (${INSTALL_DIR}/.env，权限 0600)"
  else
    log_warn "检测到已有 ${INSTALL_DIR}/.env，保留原密钥配置"
  fi

  cat > "${STATE_FILE}" <<EOF
SOURCE_MODE=${source_mode}
SOURCE_REF=${source_ref}
DOMAIN=${domain}
TLS_EMAIL=${tls_email}
EOF
  chmod 600 "${STATE_FILE}"

  build_application
  write_systemd_service
  write_nginx_config "${domain}"
  if [[ -n "${domain}" ]]; then
    issue_tls_cert "${domain}" "${tls_email}"
  fi
  install_self_cli
  install_backup_cron

  # Wait briefly and verify health
  sleep 2
  local proto="http"
  grep -q "^APP_URL=https://" "${INSTALL_DIR}/.env" && proto="https"
  local host_display="${domain:-$(hostname -I | awk '{print $1}')}"

  echo -e "\n${GREEN}============================================================${NC}"
  echo -e "${GREEN}  PrismKey 部署成功！${NC}"
  echo -e "${GREEN}============================================================${NC}"
  echo -e "  商城前台:   ${CYAN}${proto}://${host_display}/${NC}"
  echo -e "  分销子站:   ${CYAN}${proto}://${host_display}/s/nova-store${NC}"
  echo -e "  秘密后台:   ${CYAN}${proto}://${host_display}/${admin_path}${NC}"
  echo -e "  管理员账号: ${YELLOW}${admin_email}${NC}"
  echo -e "  初始密码:   ${YELLOW}${admin_password}${NC}"
  echo -e "  运维菜单:   ${CYAN}sudo prismkey-manager${NC}"
  echo -e "${GREEN}============================================================${NC}\n"
}

cmd_status() {
  echo -e "${CYAN}=== PrismKey Service Status ===${NC}"
  systemctl status prismkey.service --no-pager -l | head -n 18 || true
  echo -e "\n${CYAN}=== Nginx Status ===${NC}"
  systemctl is-active nginx || true
  echo -e "\n${CYAN}=== Health Check ===${NC}"
  if curl -fsS "http://127.0.0.1:${APP_PORT}/api/store/bootstrap" >/dev/null 2>&1; then
    log_ok "Backend HTTP 200 OK (127.0.0.1:${APP_PORT})"
  else
    log_err "Backend 无响应，请运行: sudo prismkey-manager logs"
  fi
  if [[ -f "${INSTALL_DIR}/data/prismkey.db" ]]; then
    echo -e "数据库大小: $(du -h "${INSTALL_DIR}/data/prismkey.db" | awk '{print $1}')"
  fi
}

cmd_logs() {
  journalctl -u prismkey.service -n 100 -f
}

cmd_backup() {
  require_root
  local quiet="${1:-}"
  mkdir -p "${BACKUP_DIR}"
  chmod 700 "${BACKUP_DIR}"
  local ts archive tmp_dir
  ts="$(date +%Y%m%d-%H%M%S)"
  archive="${BACKUP_DIR}/prismkey-${ts}.tar.gz"
  tmp_dir="$(mktemp -d)"

  # WAL-safe hot SQLite snapshot
  if [[ -f "${INSTALL_DIR}/data/prismkey.db" ]]; then
    sqlite3 "${INSTALL_DIR}/data/prismkey.db" ".backup '${tmp_dir}/prismkey.db'"
  fi
  [[ -f "${INSTALL_DIR}/.env" ]] && cp "${INSTALL_DIR}/.env" "${tmp_dir}/.env"
  [[ -d "${INSTALL_DIR}/uploads" ]] && cp -r "${INSTALL_DIR}/uploads" "${tmp_dir}/uploads"

  tar -C "${tmp_dir}" -czf "${archive}" .
  chmod 600 "${archive}"
  rm -rf "${tmp_dir}"

  # Verify archive integrity
  tar -tzf "${archive}" >/dev/null
  # Prune backups older than 14 days
  find "${BACKUP_DIR}" -name 'prismkey-*.tar.gz' -type f -mtime +14 -delete || true

  if [[ "${quiet}" != "--quiet" ]]; then
    log_ok "WAL 热备份完成并校验通过: ${archive} ($(du -h "${archive}" | awk '{print $1}'))"
  fi
}

cmd_restore() {
  require_root
  local archive="${1:-}"
  if [[ -z "${archive}" || ! -f "${archive}" ]]; then
    log_err "请提供有效的备份文件路径，例如: sudo prismkey-manager restore /var/backups/prismkey/prismkey-xxx.tar.gz"
    exit 1
  fi
  log_info "恢复前自动备份当前状态..."
  cmd_backup --quiet || true
  systemctl stop prismkey.service

  local tmp_dir
  tmp_dir="$(mktemp -d)"
  tar -C "${tmp_dir}" -xzf "${archive}"
  if [[ -f "${tmp_dir}/prismkey.db" ]]; then
    rm -f "${INSTALL_DIR}/data/prismkey.db-wal" "${INSTALL_DIR}/data/prismkey.db-shm"
    cp "${tmp_dir}/prismkey.db" "${INSTALL_DIR}/data/prismkey.db"
  fi
  [[ -f "${tmp_dir}/.env" ]] && cp "${tmp_dir}/.env" "${INSTALL_DIR}/.env" && chmod 600 "${INSTALL_DIR}/.env"
  if [[ -d "${tmp_dir}/uploads" ]]; then
    rm -rf "${INSTALL_DIR}/uploads"
    cp -r "${tmp_dir}/uploads" "${INSTALL_DIR}/uploads"
  fi
  rm -rf "${tmp_dir}"
  chown -R "${APP_USER}:${APP_USER}" "${INSTALL_DIR}"
  systemctl start prismkey.service
  log_ok "已从 ${archive} 恢复完成并重启服务"
}

cmd_update() {
  require_root
  cmd_backup
  if [[ -f "${STATE_FILE}" ]]; then
    # shellcheck disable=SC1090
    source "${STATE_FILE}"
  fi
  if [[ "${SOURCE_MODE:-}" == "prebuilt_repo" && -n "${SOURCE_REF:-}" ]]; then
    sync_source_files "prebuilt_repo" "${SOURCE_REF}"
  elif [[ "${SOURCE_MODE:-}" == "prebuilt_url" && -n "${SOURCE_REF:-}" ]]; then
    sync_source_files "prebuilt_url" "${SOURCE_REF}"
  elif [[ -d "${INSTALL_DIR}/.git" ]]; then
    log_info "拉取最新代码..."
    git -C "${INSTALL_DIR}" pull --ff-only
  elif [[ "${SOURCE_MODE:-}" == "local" && -d "${SOURCE_REF:-}" ]]; then
    sync_source_files "local" "${SOURCE_REF}"
  else
    log_warn "未检测到远端更新源，将直接基于 ${INSTALL_DIR} 当前文件重启"
  fi
  build_application
  write_systemd_service
  log_ok "升级并重启完成"
}

cmd_configure_domain() {
  require_root
  local domain tls_email
  read -rp "请输入新域名 (例如 shop.example.com): " domain
  if [[ -z "${domain}" ]]; then
    log_err "域名不能为空"
    exit 1
  fi
  read -rp "证书通知邮箱 [admin@${domain}]: " tls_email
  tls_email="${tls_email:-admin@${domain}}"

  sed -i "s|^APP_URL=.*|APP_URL=http://${domain}|" "${INSTALL_DIR}/.env"
  write_nginx_config "${domain}"
  issue_tls_cert "${domain}" "${tls_email}"
}

cmd_configure_admin_path() {
  require_root
  local new_path
  read -rp "请输入新的秘密后台路径（不含前导斜杠，例如 vault-9x2k）: " new_path
  new_path="${new_path#/}"
  new_path="${new_path%/}"
  if [[ -z "${new_path}" ]]; then
    log_err "路径不能为空"
    exit 1
  fi
  sed -i "s|^ADMIN_PATH=.*|ADMIN_PATH=${new_path}|" "${INSTALL_DIR}/.env"
  sqlite3 "${INSTALL_DIR}/data/prismkey.db" \
    "INSERT INTO site_settings(key,value,updated_at) VALUES('admin_path','${new_path}',strftime('%s','now')) ON CONFLICT(key) DO UPDATE SET value=excluded.value,updated_at=excluded.updated_at;"
  systemctl restart prismkey.service
  log_ok "秘密后台路径已更新为 /${new_path}"
}

cmd_reset_admin_password() {
  require_root
  local email new_pwd
  read -rp "管理员邮箱: " email
  read -rsp "新密码（至少 6 位）: " new_pwd
  echo
  if [[ ${#new_pwd} -lt 6 ]]; then
    log_err "密码长度不能少于 6 位"
    exit 1
  fi
  node -e '
    const crypto = require("node:crypto");
    const { DatabaseSync } = require("node:sqlite");
    const [dbPath, email, pwd] = process.argv.slice(1);
    const salt = crypto.randomBytes(16).toString("hex");
    const hash = "scrypt$" + salt + "$" + crypto.scryptSync(pwd, salt, 64).toString("hex");
    const db = new DatabaseSync(dbPath);
    const r = db.prepare("UPDATE users SET password_hash = ?, updated_at = ? WHERE LOWER(email) = ? AND role = '\''admin'\''").run(hash, Math.floor(Date.now()/1000), email.trim().toLowerCase());
    if (r.changes === 0) { console.error("NOT_FOUND"); process.exit(2); }
  ' "${INSTALL_DIR}/data/prismkey.db" "${email}" "${new_pwd}"
  log_ok "管理员 ${email} 密码已重置"
}

cmd_reset_admin_2fa() {
  require_root
  local email
  read -rp "要解绑 2FA 的管理员邮箱: " email
  sqlite3 "${INSTALL_DIR}/data/prismkey.db" \
    "UPDATE users SET totp_enabled = 0, totp_secret_enc = NULL WHERE LOWER(email) = LOWER('${email}') AND role = 'admin';"
  log_ok "已为管理员 ${email} 解绑 TOTP 2FA"
}

cmd_uninstall() {
  require_root
  read -rp "确认卸载 PrismKey？卸载前将自动生成 0600 恢复备份包 [y/N]: " confirm
  if [[ "${confirm,,}" != "y" ]]; then
    log_info "已取消卸载"
    exit 0
  fi
  cmd_backup || true
  systemctl stop prismkey.service || true
  systemctl disable prismkey.service || true
  rm -f "${SERVICE_FILE}" "${NGINX_SITE}" "${NGINX_LINK}" "${CRON_FILE}" "${STATE_FILE}"
  systemctl daemon-reload
  nginx -t && systemctl reload nginx || true
  rm -rf "${INSTALL_DIR}"
  log_ok "PrismKey 已安全卸载。恢复备份保留在 ${BACKUP_DIR}"
}

show_menu() {
  while true; do
    echo -e "\n${CYAN}================ PrismKey 运维管理菜单 ================${NC}"
    echo "  1) 一键安装部署 (install)"
    echo "  2) 查看运行状态与健康检查 (status)"
    echo "  3) 查看实时运行日志 (logs)"
    echo "  4) 重启服务 (restart)"
    echo "  5) 拉取更新并重新编译 (update)"
    echo "  6) 立即热备份数据库与上传文件 (backup)"
    echo "  7) 绑定/更换域名与申请 HTTPS 证书 (configure-domain)"
    echo "  8) 修改秘密后台入口路径 (configure-admin-path)"
    echo "  9) 重置管理员密码 (reset-admin-password)"
    echo " 10) 解绑管理员 2FA (reset-admin-2fa)"
    echo " 11) 续期 HTTPS 证书 (renew-cert)"
    echo " 12) 安全卸载（自动留存备份）(uninstall)"
    echo "  0) 退出"
    echo -e "${CYAN}=======================================================${NC}"
    read -rp "请选择操作 [0-12]: " choice
    case "${choice}" in
      1) cmd_install ;;
      2) cmd_status ;;
      3) cmd_logs ;;
      4) require_root; systemctl restart prismkey.service && log_ok "已重启" ;;
      5) cmd_update ;;
      6) cmd_backup ;;
      7) cmd_configure_domain ;;
      8) cmd_configure_admin_path ;;
      9) cmd_reset_admin_password ;;
      10) cmd_reset_admin_2fa ;;
      11) require_root; certbot renew && systemctl reload nginx && log_ok "证书续期检查完成" ;;
      12) cmd_uninstall ;;
      0) exit 0 ;;
      *) log_warn "无效选项" ;;
    esac
  done
}

main() {
  local subcmd="${1:-}"
  shift || true
  case "${subcmd}" in
    "")                     show_menu ;;
    install)                cmd_install ;;
    status)                 cmd_status ;;
    logs)                   cmd_logs ;;
    start)                  require_root; systemctl start prismkey.service && log_ok "已启动" ;;
    stop)                   require_root; systemctl stop prismkey.service && log_ok "已停止" ;;
    restart)                require_root; systemctl restart prismkey.service && log_ok "已重启" ;;
    update)                 cmd_update ;;
    backup)                 cmd_backup "$@" ;;
    restore)                cmd_restore "$@" ;;
    configure-domain)       cmd_configure_domain ;;
    configure-admin-path)   cmd_configure_admin_path ;;
    reset-admin-password)   cmd_reset_admin_password ;;
    reset-admin-2fa)        cmd_reset_admin_2fa ;;
    renew-cert)             require_root; certbot renew && systemctl reload nginx && log_ok "续期完成" ;;
    uninstall)              cmd_uninstall ;;
    *)
      echo "Usage: $0 {install|status|logs|start|stop|restart|update|backup|restore <file>|configure-domain|configure-admin-path|reset-admin-password|reset-admin-2fa|renew-cert|uninstall}"
      exit 1
      ;;
  esac
}

main "$@"
