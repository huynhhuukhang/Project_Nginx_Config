#!/bin/bash
# Khôi phục Nginx từ 1 file backup
# Sử dụng: ./scripts/rollback.sh [đường-dẫn-file-backup]
set -euo pipefail

BACKUP_DIR="$HOME/Project_Nginx_Config/backups"

if [ $# -ge 1 ]; then
    ARCHIVE="$1"
else
    # Mặc định: bản backup mới nhất
    ARCHIVE=$(ls -t "$BACKUP_DIR"/nginx_backup_*.tar.gz 2>/dev/null | head -n1 || true)
fi

if [ -z "${ARCHIVE:-}" ] || [ ! -f "$ARCHIVE" ]; then
    echo "❌ Không tìm thấy file backup."
    echo "   Có sẵn:"
    ls -1t "$BACKUP_DIR"/nginx_backup_*.tar.gz 2>/dev/null || echo "   (chưa có)"
    exit 1
fi

echo "==> Sẽ khôi phục từ: $ARCHIVE"
read -p "Tiếp tục? (y/N): " CONFIRM
[[ "$CONFIRM" =~ ^[Yy]$ ]] || { echo "Hủy."; exit 0; }

echo "==> Backup trạng thái hiện tại trước khi rollback..."
sudo tar -czf "$BACKUP_DIR/before_rollback_$(date +%Y%m%d_%H%M%S).tar.gz" /etc/nginx 2>/dev/null

echo "==> Giải nén backup..."
sudo tar -xzf "$ARCHIVE" -C /

echo "==> Test & reload Nginx..."
sudo nginx -t && sudo systemctl reload nginx

echo "✅ Rollback thành công!"
