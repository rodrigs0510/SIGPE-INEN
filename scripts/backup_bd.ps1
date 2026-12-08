# ==============================================================================
# SCRIPT DE BACKUP AUTOMATIZADO - SIGPE-INEN (Semana 17: Mantenimiento)
# Tipo: Script de Backup (Full / Diferencial + compresion + retencion 14 dias)
# Uso:  powershell -ExecutionPolicy Bypass -File scripts\backup_bd.ps1 -Tipo completo
# ==============================================================================
param(
    [ValidateSet("completo", "diferencial")]
    [string]$Tipo = "completo",
    [string]$DbHost = "127.0.0.1",
    [int]$DbPort = 3307,
    [string]$DbName = "sigpe_inen",
    [string]$DbUser = "root",
    [string]$DbPass = "root",
    [int]$DiasRetencion = 14
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$BackupDir = Join-Path $ProjectRoot "backups"
$LogFile = Join-Path $BackupDir "historial_backups.log"
New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null

# Ubicar mysqldump automaticamente (MySQL Server 8.0 o XAMPP)
$mysqldump = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqldump.exe"
if (-not (Test-Path $mysqldump)) {
    $mysqldump = "C:\xampp\mysql\bin\mysqldump.exe"
}
if (-not (Test-Path $mysqldump)) {
    throw "No se encontro mysqldump.exe en MySQL Server 8.0 ni en XAMPP."
}

$fecha = Get-Date -Format "yyyyMMdd_HHmmss"
$sqlFile = Join-Path $BackupDir "sigpe_inen_${Tipo}_${fecha}.sql"
$zipFile = Join-Path $BackupDir "sigpe_inen_${Tipo}_${fecha}.zip"

Write-Host "[BACKUP SIGPE-INEN] Iniciando respaldo ($Tipo) de la base de datos '$DbName'..."

$env:MYSQL_PWD = $DbPass
try {
    if ($Tipo -eq "completo") {
        & $mysqldump -h $DbHost -P $DbPort -u $DbUser --routines --triggers --single-transaction --databases $DbName --result-file="$sqlFile"
    } else {
        # Respaldo diferencial de tablas operacionales de mayor movimiento diario
        & $mysqldump -h $DbHost -P $DbPort -u $DbUser --single-transaction $DbName programacion_turno programacion_vacaciones marcaje_asistencia auditoria_seguridad historial_asignacion_servicio --result-file="$sqlFile"
    }
} finally {
    Remove-Item Env:\MYSQL_PWD -ErrorAction SilentlyContinue
}

if (-not (Test-Path $sqlFile) -or (Get-Item $sqlFile).Length -lt 100) {
    throw "El archivo de respaldo SQL esta vacio o no se genero correctamente."
}

# Empaquetar SQL + carpeta de uploads en un archivo ZIP comprimido
$uploadsDir = Join-Path $ProjectRoot "src\main\webapp\uploads"
$archivosComprimir = @($sqlFile)
if (Test-Path $uploadsDir) {
    $archivosComprimir += $uploadsDir
}
Compress-Archive -Path $archivosComprimir -DestinationPath $zipFile -Force

$tamSqlKb = [Math]::Round((Get-Item $sqlFile).Length / 1KB, 2)
$tamZipKb = [Math]::Round((Get-Item $zipFile).Length / 1KB, 2)

# Politica de retencion: eliminar respaldos antiguos mayores a N dias
$fechaLimite = (Get-Date).AddDays(-$DiasRetencion)
$eliminados = Get-ChildItem -Path $BackupDir -Filter "sigpe_inen_*.zip" | Where-Object { $_.LastWriteTime -lt $fechaLimite }
foreach ($f in $eliminados) {
    Remove-Item $f.FullName -Force
}

$lineaLog = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') | OK | tipo=$Tipo | sql=${tamSqlKb}KB | zip=${tamZipKb}KB | archivo=$(Split-Path -Leaf $zipFile)"
Add-Content -Path $LogFile -Value $lineaLog -Encoding UTF8
Write-Host "[BACKUP SIGPE-INEN] Respaldo exitoso: $zipFile (${tamZipKb} KB)"
