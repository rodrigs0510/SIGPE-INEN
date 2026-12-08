# ==============================================================================
# SCRIPT DE MONITOREO DE SALUD Y RENDIMIENTO - SIGPE-INEN (Semana 16 y 17)
# Tipo: Script de Monitoreo (verifica MySQL, Tomcat, /api/health, CPU, RAM, Disco)
# ==============================================================================
param(
    [string]$HealthUrl = "http://localhost:8082/SIGPE-INEN/api/health",
    [int]$MySqlPort = 3307,
    [int]$TomcatPort = 8082,
    [int]$UmbralCpu = 85,
    [int]$UmbralRam = 85,
    [int]$UmbralDisco = 90
)

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$LogDir = Join-Path $ProjectRoot "logs"
New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
$LogFile = Join-Path $LogDir "monitoreo_salud.log"

$fecha = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$alertas = @()

# 1. Verificacion de puertos criticos (MySQL y Apache Tomcat)
$mysqlOk = Test-NetConnection -ComputerName 127.0.0.1 -Port $MySqlPort -InformationLevel Quiet
$tomcatOk = Test-NetConnection -ComputerName 127.0.0.1 -Port $TomcatPort -InformationLevel Quiet
if (-not $mysqlOk) { $alertas += "CRITICA: MySQL no responde en puerto $MySqlPort" }
if (-not $tomcatOk) { $alertas += "CRITICA: Apache Tomcat no responde en puerto $TomcatPort" }

# 2. Verificacion del endpoint /api/health
$apiEstado = "SIN_RESPUESTA"
$latenciaMs = -1
if ($tomcatOk) {
    try {
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        $resp = Invoke-RestMethod -Uri $HealthUrl -TimeoutSec 5
        $sw.Stop()
        $latenciaMs = $sw.ElapsedMilliseconds
        $apiEstado = $resp.status
        if ($apiEstado -ne "UP") { $alertas += "ADVERTENCIA: /api/health reporta estado $apiEstado" }
    } catch {
        $apiEstado = "ERROR"
        $alertas += "CRITICA: Fallo consulta a $HealthUrl ($($_.Exception.Message))"
    }
}

# 3. Salud del Sistema Operativo (CPU, RAM, Disco - Semana 16)
$cpu = [Math]::Round((Get-CimInstance Win32_Processor | Measure-Object -Property LoadPercentage -Average).Average, 1)
$os = Get-CimInstance Win32_OperatingSystem
$ramPct = [Math]::Round((($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / $os.TotalVisibleMemorySize) * 100, 1)
$disco = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
$discoPct = [Math]::Round((($disco.Size - $disco.FreeSpace) / $disco.Size) * 100, 1)

if ($cpu -gt $UmbralCpu) { $alertas += "ADVERTENCIA: CPU alta (${cpu}% > ${UmbralCpu}%)" }
if ($ramPct -gt $UmbralRam) { $alertas += "ADVERTENCIA: RAM alta (${ramPct}% > ${UmbralRam}%)" }
if ($discoPct -gt $UmbralDisco) { $alertas += "ALTA: Disco casi lleno (${discoPct}% > ${UmbralDisco}%)" }

$estadoFinal = if ($alertas.Count -eq 0) { "OK" } else { "ALERTA" }
$resumen = "$fecha | $estadoFinal | MySQL=$mysqlOk | Tomcat=$tomcatOk | API=$apiEstado (${latenciaMs}ms) | CPU=${cpu}% | RAM=${ramPct}% | Disco=${discoPct}%"
Add-Content -Path $LogFile -Value $resumen -Encoding UTF8

Write-Host "================================================================="
Write-Host " MONITOREO DE SALUD SIGPE-INEN - $fecha"
Write-Host "================================================================="
Write-Host " MySQL (3307)   : $(if ($mysqlOk) { 'ACTIVO' } else { 'CAIDO' })"
Write-Host " Tomcat (8082)  : $(if ($tomcatOk) { 'ACTIVO' } else { 'CAIDO' })"
Write-Host " API /health    : $apiEstado (${latenciaMs} ms)"
Write-Host " CPU / RAM / C: : ${cpu}% / ${ramPct}% / ${discoPct}%"
if ($alertas.Count -eq 0) {
    Write-Host " Alertas        : Ninguna (Sistema saludable)"
} else {
    Write-Host " Alertas        : $($alertas -join ' ; ')"
}
Write-Host " Log guardado   : $LogFile"
