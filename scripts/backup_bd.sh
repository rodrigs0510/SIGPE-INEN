#!/bin/bash
# Script de Backup Automatizado (Linux/Unix) - SIGPE-INEN (Semana 17)
set -e
TIPO="${1:-completo}"
DB_HOST="${SIGPE_DB_HOST:-127.0.0.1}"
DB_PORT="${SIGPE_DB_PORT:-3307}"
DB_NAME="${SIGPE_DB_NAME:-sigpe_inen}"
DB_USER="${SIGPE_DB_USER:-root}"
BACKUP_DIR="$(dirname "$0")/../backups"
mkdir -p "$BACKUP_DIR"

FECHA=$(date +%Y%m%d_%H%M%S)
ARCHIVO="$BACKUP_DIR/sigpe_inen_${TIPO}_${FECHA}.sql.gz"

if [ "$TIPO" = "completo" ]; then
  mysqldump -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" --single-transaction --databases "$DB_NAME" | gzip > "$ARCHIVO"
else
  mysqldump -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" --single-transaction "$DB_NAME" \
    programacion_turno programacion_vacaciones marcaje_asistencia auditoria_seguridad | gzip > "$ARCHIVO"
fi

# Retencion de 14 dias
find "$BACKUP_DIR" -name "sigpe_inen_*.sql.gz" -mtime +14 -delete
echo "$(date '+%Y-%m-%d %H:%M:%S') | OK | tipo=$TIPO | archivo=$ARCHIVO" >> "$BACKUP_DIR/historial_backups.log"
