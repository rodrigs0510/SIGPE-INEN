# ==============================================================================
# SCRIPT DE AUTOMATIZACION DE PROCESOS - SIGPE-INEN (Semana 17)
# Tipo: Automatizacion de reportes (alerta semanal de habilitaciones CEP por vencer)
# ==============================================================================
param(
    [string]$DbHost = "127.0.0.1",
    [int]$DbPort = 3307,
    [string]$DbName = "sigpe_inen",
    [string]$DbUser = "root",
    [string]$DbPass = "root"
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$OutDir = Join-Path $ProjectRoot "backups"
New-Item -ItemType Directory -Path $OutDir -Force | Out-Null

$mysql = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
if (-not (Test-Path $mysql)) { $mysql = "C:\xampp\mysql\bin\mysql.exe" }

$fecha = Get-Date -Format "yyyyMMdd"
$csvFile = Join-Path $OutDir "reporte_cep_alerta_${fecha}.csv"

$query = @"
SELECT p.dni, CONCAT(p.apellidos, ', ', p.nombres) AS colaborador,
       p.colegiatura_cep, IFNULL(p.vigencia_habilitacion, 'SIN FECHA') AS vigencia_cep,
       IFNULL(s.nombre, 'SIN SERVICIO') AS servicio,
       CASE
           WHEN p.vigencia_habilitacion IS NULL OR p.vigencia_habilitacion < CURDATE() THEN 'NO HABIL'
           WHEN DATEDIFF(p.vigencia_habilitacion, CURDATE()) <= 30 THEN 'POR VENCER'
           ELSE 'HABIL'
       END AS estado_cep
FROM personal p
LEFT JOIN servicio s ON s.id_servicio = p.id_servicio
WHERE p.estado_registro = 'APROBADO'
  AND p.dni NOT LIKE 'FALT%'
  AND UPPER(IFNULL(p.cargo, '')) LIKE '%ENFERMERA%'
  AND (p.vigencia_habilitacion IS NULL OR DATEDIFF(p.vigencia_habilitacion, CURDATE()) <= 30)
ORDER BY p.vigencia_habilitacion ASC;
"@

$env:MYSQL_PWD = $DbPass
try {
    $salida = $query | & $mysql -h $DbHost -P $DbPort -u $DbUser $DbName --batch
} finally {
    Remove-Item Env:\MYSQL_PWD -ErrorAction SilentlyContinue
}

# Convertir TSV de MySQL a CSV limpio
$csvLineas = $salida | ForEach-Object { ($_ -replace "`t", ",") }
$csvLineas | Set-Content -Path $csvFile -Encoding UTF8

$cantidad = [Math]::Max(0, ($csvLineas | Measure-Object).Count - 1)
Write-Host "[AUTOMATIZACION SIGPE-INEN] Reporte CEP generado: $csvFile ($cantidad enfermeras con alerta CEP)"
