#!/usr/bin/env bash
# ==============================================================================
# Script: backup-db.sh
# Purpose: Creates a compressed backup of the Zabbix PostgreSQL database
# Usage: ./scripts/backup-db.sh [BACKUP_DIR]
# ==============================================================================

set -euo pipefail

BACKUP_DIR="${1:-./backups}"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
FILENAME="${BACKUP_DIR}/zabbix_db_${TIMESTAMP}.sql.gz"
CONTAINER_NAME="postgres"
DB_USER="${POSTGRES_USER:-zabbix}"
DB_NAME="${POSTGRES_DB:-zabbix}"

mkdir -p "${BACKUP_DIR}"

echo "[*] Initiating PostgreSQL backup from container '${CONTAINER_NAME}'..."

if ! docker ps --format '{{.Names}}' | grep -qw "${CONTAINER_NAME}"; then
    echo "[!] Error: Container '${CONTAINER_NAME}' is not running."
    exit 1
fi

docker exec "${CONTAINER_NAME}" pg_dump -U "${DB_USER}" "${DB_NAME}" | gzip > "${FILENAME}"

BACKUP_SIZE=$(du -h "${FILENAME}" | cut -f1)
echo "[✓] Backup completed successfully: ${FILENAME} (${BACKUP_SIZE})"

# Optional: Prune backups older than 14 days
find "${BACKUP_DIR}" -type f -name "zabbix_db_*.sql.gz" -mtime +14 -delete
echo "[*] Retention check complete. Backups older than 14 days removed."
