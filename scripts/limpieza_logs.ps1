# ==============================================================================
# SCRIPT DE ADMINISTRACION Y LIMPIEZA DE LOGS - SIGPE-INEN (Semana 17)
# Tipo: Script de Administracion (limpieza de logs antiguos y temporales)
# ==============================================================================
param(
    [int]$DiasRetencion = 30,
    [string]$TomcatLogs = "C:\xampp\tomcat\logs"
)

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$AppLogs = Join-Path $ProjectRoot "logs"
$FechaLimite = (Get-Date).AddDays(-$DiasRetencion)
$TotalEliminados = 0
$BytesLiberados = 0

foreach ($dir in @($AppLogs, $TomcatLogs)) {
    if (Test-Path $dir) {
        $antiguos = Get-ChildItem -Path $dir -File -Include "*.log","*.txt","*.tmp" -ErrorAction SilentlyContinue |
                    Where-Object { $_.LastWriteTime -lt $FechaLimite }
        foreach ($archivo in $antiguos) {
            $BytesLiberados += $archivo.Length
            Remove-Item -Path $archivo.FullName -Force -ErrorAction SilentlyContinue
            $TotalEliminados++
        }
    }
}

$kbLiberados = [Math]::Round($BytesLiberados / 1KB, 2)
$msg = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') | LIMPIEZA_LOGS | retencion=${DiasRetencion}d | eliminados=$TotalEliminados | liberado=${kbLiberados}KB"
New-Item -ItemType Directory -Path $AppLogs -Force | Out-Null
Add-Content -Path (Join-Path $AppLogs "mantenimiento.log") -Value $msg -Encoding UTF8
Write-Host "[ADMIN SIGPE-INEN] $msg"
