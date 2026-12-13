#!/bin/bash
# Cài đặt Nginx & các công cụ cần thiết trên Ubuntu
set -euo pipefail

echo "==> Cập nhật package list..."
sudo apt update -y

echo "==> Cài đặt Nginx, Certbot, công cụ phụ trợ..."
sudo apt install -y \
    nginx \
    certbot \
    python3-certbot-nginx \
    curl \
    ufw \
    rsync

echo "==> Bật & khởi động Nginx..."
sudo systemctl enable nginx
sudo systemctl restart nginx

echo "==> Cấu hình UFW..."
sudo ufw allow 'Nginx Full' || true
sudo ufw allow OpenSSH    || true
sudo ufw --force enable   || true

echo "==> Tạo thư mục chứa project..."
mkdir -p ~/Project_Nginx_Config/{configs,scripts,backups,logs}

echo "==> Kiểm tra phiên bản:"
nginx -v

echo ""
echo "✅ Cài đặt hoàn tất! Truy cập http://$(curl -s ifconfig.me) để kiểm tra."
