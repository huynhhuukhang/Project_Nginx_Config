#!/bin/bash
# Deploy 1 file cấu hình vào Nginx
# Sử dụng: ./scripts/deploy.sh configs/reverse-proxy.conf
set -euo pipefail

NGINX_AVAILABLE="/etc/nginx/sites-available"
NGINX_ENABLED="/etc/nginx/sites-enabled"

if [ $# -lt 1 ]; then
    echo "Cách dùng: $0 <đường-dẫn-file.conf>"
    echo "Ví dụ    : $0 configs/reverse-proxy.conf"
    exit 1
fi

CONFIG_FILE="$1"

if [ ! -f "$CONFIG_FILE" ]; then
    echo "❌ Không tìm thấy file: $CONFIG_FILE"
    exit 1
fi

BASENAME=$(basename "$CONFIG_FILE")

echo "==> Backup cấu hình cũ (nếu có)..."
if [ -f "$NGINX_AVAILABLE/$BASENAME" ]; then
    sudo cp "$NGINX_AVAILABLE/$BASENAME" \
       ~/Project_Nginx_Config/backups/"${BASENAME}.$(date +%Y%m%d_%H%M%S).bak"
fi

echo "==> Copy file vào sites-available..."
sudo cp "$CONFIG_FILE" "$NGINX_AVAILABLE/$BASENAME"

echo "==> Tạo symlink trong sites-enabled..."
sudo ln -sf "$NGINX_AVAILABLE/$BASENAME" "$NGINX_ENABLED/$BASENAME"

echo "==> Kiểm tra cú pháp Nginx..."
if sudo nginx -t; then
    echo "==> Reload Nginx..."
    sudo systemctl reload nginx
    echo "✅ Deploy thành công: $BASENAME"
else
    echo "❌ Cú pháp sai! Đang rollback..."
    sudo rm -f "$NGINX_ENABLED/$BASENAME"
    LATEST_BACKUP=$(ls -t ~/Project_Nginx_Config/backups/"${BASENAME}".*.bak 2>/dev/null | head -n1 || true)
    if [ -n "$LATEST_BACKUP" ]; then
        sudo cp "$LATEST_BACKUP" "$NGINX_AVAILABLE/$BASENAME"
        sudo ln -sf "$NGINX_AVAILABLE/$BASENAME" "$NGINX_ENABLED/$BASENAME"
        sudo systemctl reload nginx
        echo "↩️  Đã khôi phục backup."
    fi
    exit 1
fi
