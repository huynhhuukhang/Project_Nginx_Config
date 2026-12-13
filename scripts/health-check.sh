#!/bin/bash
# Kiểm tra sức khỏe Nginx + các endpoint
set -uo pipefail

NGINX_STATUS=$(systemctl is-active nginx || true)
CONFIG_TEST=$(sudo nginx -t 2>&1 | tail -n1)

echo "======================================"
echo "   NGINX HEALTH CHECK - $(date)"
echo "======================================"
echo "Service status : $NGINX_STATUS"
echo "Config test    : $CONFIG_TEST"
echo "--------------------------------------"

# Danh sách URL cần kiểm tra
URLS=(
    "http://localhost/"
    "http://localhost/health"
)

for URL in "${URLS[@]}"; do
    CODE=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$URL" || echo "000")
    if [ "$CODE" -ge 200 ] && [ "$CODE" -lt 400 ]; then
        STATUS="✅ OK"
    else
        STATUS="❌ FAIL"
    fi
    printf "%-40s %s (HTTP %s)\n" "$URL" "$STATUS" "$CODE"
done

echo "--------------------------------------"
echo "Kết nối đang mở (port 80/443):"
ss -tlnp 2>/dev/null | grep -E ':(80|443)\b' || echo "  (không có)"

echo "--------------------------------------"
echo "Top 5 lỗi gần nhất trong error.log:"
sudo tail -n 5 /var/log/nginx/error.log 2>/dev/null || echo "  (không có log)"
echo "======================================"

# Exit code
[ "$NGINX_STATUS" = "active" ] && [ -z "$(echo "$CONFIG_TEST" | grep -i fail)" ] && exit 0 || exit 1
