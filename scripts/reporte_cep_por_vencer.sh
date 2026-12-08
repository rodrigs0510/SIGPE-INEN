#!/bin/bash
# Script de Automatizacion de Reporte CEP por Vencer (Linux/Unix) - SIGPE-INEN (Semana 17)
set -e
DB_HOST="${SIGPE_DB_HOST:-127.0.0.1}"
DB_PORT="${SIGPE_DB_PORT:-3307}"
DB_NAME="${SIGPE_DB_NAME:-sigpe_inen}"
DB_USER="${SIGPE_DB_USER:-root}"
OUT_FILE="$(dirname "$0")/../backups/reporte_cep_alerta_$(date +%Y%m%d).csv"
mkdir -p "$(dirname "$OUT_FILE")"

mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" "$DB_NAME" --batch -e "
SELECT p.dni, CONCAT(p.apellidos, ', ', p.nombres) AS colaborador,
       p.colegiatura_cep, IFNULL(p.vigencia_habilitacion,'SIN FECHA') AS vigencia_cep
FROM personal p
WHERE p.estado_registro='APROBADO'
  AND p.dni NOT LIKE 'FALT%'
  AND UPPER(IFNULL(p.cargo,'')) LIKE '%ENFERMERA%'
  AND (p.vigencia_habilitacion IS NULL OR DATEDIFF(p.vigencia_habilitacion, CURDATE()) <= 30);" | tr '\t' ',' > "$OUT_FILE"
echo "Reporte generado en $OUT_FILE"
