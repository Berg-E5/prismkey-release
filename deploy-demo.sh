#!/usr/bin/env bash
# ==============================================================================
# PrismKey — Public Demo Instance Deployer (with Daily 04:00 Auto-Reset Cron)
# ==============================================================================
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "请使用 sudo 运行: sudo bash $0" >&2
  exit 1
fi

curl -fsSL https://raw.githubusercontent.com/Berg-E5/prismkey-release/main/prismkey-manager.sh -o /tmp/prismkey-manager.sh
RELEASE_REPO="Berg-E5/prismkey-release" bash /tmp/prismkey-manager.sh install

# Add daily 04:00 auto-reset so public demo data stays clean every morning
cat > /etc/cron.d/prismkey-demo-reset <<'EOF'
0 4 * * * root systemctl stop prismkey.service && rm -f /opt/prismkey/data/prismkey.db* && systemctl start prismkey.service
EOF
chmod 644 /etc/cron.d/prismkey-demo-reset

echo "[OK] PrismKey 演示站已部署，并已启用每日 04:00 自动重置演示数据库！"
