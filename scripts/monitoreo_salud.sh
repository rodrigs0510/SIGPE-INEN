#!/bin/bash
# Script de Monitoreo de Salud (Linux/Unix) - SIGPE-INEN (Semana 16 y 17)
URL="${1:-http://localhost:8082/SIGPE-INEN/api/health}"
LOG_FILE="$(dirname "$0")/../logs/monitoreo_salud.log"
mkdir -p "$(dirname "$LOG_FILE")"

HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$URL" || echo "000")
DISK_PCT=$(df -P / | awk 'NR==2 {gsub("%",""); print $5}')
MEM_PCT=$(free | awk '/Mem:/ {printf "%.1f", $3/$2 * 100.0}')

ESTADO="OK"
if [ "$HTTP_CODE" != "200" ] || [ "$DISK_PCT" -gt 90 ]; then
  ESTADO="ALERTA"
fi
echo "$(date '+%Y-%m-%d %H:%M:%S') | $ESTADO | HTTP=$HTTP_CODE | RAM=${MEM_PCT}% | DISCO=${DISK_PCT}%" >> "$LOG_FILE"
