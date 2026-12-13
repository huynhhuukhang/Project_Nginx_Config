#!/bin/bash
# Backup toàn bộ /etc/nginx vào backups/
set -euo pipefail

BACKUP_DIR="$HOME/Project_Nginx_Config/backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
ARCHIVE="$BACKUP_DIR/nginx_backup_${TIMESTAMP}.tar.gz"

mkdir -p "$BACKUP_DIR"

echo "==> Đang backup /etc/nginx → $ARCHIVE"
sudo tar -czf "$ARCHIVE" /etc/nginx 2>/dev/null

# Phân quyền lại cho user hiện tại
sudo chown "$USER:$USER" "$ARCHIVE"

echo "✅ Backup hoàn tất: $ARCHIVE"
echo "   Kích thước: $(du -h "$ARCHIVE" | cut -f1)"

# Giữ 10 bản backup gần nhất
cd "$BACKUP_DIR"
ls -t nginx_backup_*.tar.gz 2>/dev/null | tail -n +11 | xargs -r rm -f
echo "   Đã dọn các bản backup cũ (giữ 10 bản gần nhất)."
