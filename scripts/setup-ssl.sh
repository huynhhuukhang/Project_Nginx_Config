#!/bin/bash
# Thiết lập SSL tự động với Let's Encrypt (Certbot)
# Sử dụng: ./scripts/setup-ssl.sh example.com www.example.com
set -euo pipefail

if [ $# -lt 1 ]; then
    echo "Cách dùng: $0 <domain> [domain2 ...]"
    echo "Ví dụ    : $0 example.com www.example.com"
    exit 1
fi

DOMAIN="$1"
shift
EXTRA_DOMAINS=("$@")

echo "==> Domain chính: $DOMAIN"
[ ${#EXTRA_DOMAINS[@]} -gt 0 ] && echo "==> Domain phụ : ${EXTRA_DOMAINS[*]}"

echo "==> Kiểm tra DNS trỏ về IP server..."
SERVER_IP=$(curl -s ifconfig.me)
DOMAIN_IP=$(dig +short "$DOMAIN" | tail -n1)
echo "   Server IP : $SERVER_IP"
echo "   Domain IP : $DOMAIN_IP"
if [ "$SERVER_IP" != "$DOMAIN_IP" ]; then
    echo "⚠️  Cảnh báo: DNS chưa trỏ đúng về server."
    read -p "Vẫn tiếp tục? (y/N): " CONFIRM
    [[ "$CONFIRM" =~ ^[Yy]$ ]] || exit 0
fi

echo "==> Chuẩn bị webroot cho ACME challenge..."
sudo mkdir -p /var/www/certbot
sudo chown -R www-data:www-data /var/www/certbot

# Xây dựng danh sách -d
ARGS=(-d "$DOMAIN")
for d in "${EXTRA_DOMAINS[@]}"; do
    ARGS+=(-d "$d")
done

echo "==> Chạy Certbot..."
sudo certbot --nginx "${ARGS[@]}" \
    --agree-tos \
    --redirect \
    --non-interactive \
    --register-unsafely-without-email || true

echo "==> Kiểm tra auto-renew..."
sudo certbot renew --dry-run

echo "✅ SSL setup hoàn tất!"
echo "   Certbot sẽ tự động gia hạn qua systemd timer:"
systemctl list-timers | grep -i certbot || true
