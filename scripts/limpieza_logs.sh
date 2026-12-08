#!/bin/bash
# Script de Administracion y Limpieza de Logs (Linux/Unix) - SIGPE-INEN (Semana 17)
DIAS="${1:-30}"
LOG_DIR="$(dirname "$0")/../logs"
mkdir -p "$LOG_DIR"
find "$LOG_DIR" -type f -name "*.log" -mtime +"$DIAS" -delete
echo "$(date '+%Y-%m-%d %H:%M:%S') | LIMPIEZA_LOGS | retencion=${DIAS}d | OK" >> "$LOG_DIR/mantenimiento.log"
