# ==============================================================================
# INSTALADOR DE TAREAS PROGRAMADAS (EQUIVALENTE CRON EN WINDOWS) - SIGPE-INEN
# Semana 17: Registra automaticamente los 4 trabajos programados en el
# Programador de Tareas de Windows para el usuario actual.
# Uso:
#   Instalar    : powershell -ExecutionPolicy Bypass -File scripts\instalar_cron_windows.ps1
#   Desinstalar : powershell -ExecutionPolicy Bypass -File scripts\instalar_cron_windows.ps1 -Desinstalar
# ==============================================================================
param(
    [switch]$Desinstalar
)

$ScriptsDir = $PSScriptRoot

$tareas = @(
    @{
        Nombre = "SIGPE_INEN_Backup_Diario"
        Desc   = "Backup completo diario de MySQL (sigpe_inen) y uploads a las 02:00 AM (Semana 17)"
        Script = Join-Path $ScriptsDir "backup_bd.ps1"
        Args   = "-Tipo completo"
        Trigger = New-ScheduledTaskTrigger -Daily -At 2:00AM
    },
    @{
        Nombre = "SIGPE_INEN_Monitoreo_Salud"
        Desc   = "Monitoreo de salud de Tomcat, MySQL, /api/health, CPU/RAM/Disco cada 15 min (Semana 16/17)"
        Script = Join-Path $ScriptsDir "monitoreo_salud.ps1"
        Args   = ""
        Trigger = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(1) -RepetitionInterval (New-TimeSpan -Minutes 15)
    },
    @{
        Nombre = "SIGPE_INEN_Limpieza_Logs"
        Desc   = "Limpieza semanal de logs mayores a 30 dias cada domingo 03:00 AM (Semana 17)"
        Script = Join-Path $ScriptsDir "limpieza_logs.ps1"
        Args   = "-DiasRetencion 30"
        Trigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Sunday -At 3:00AM
    },
    @{
        Nombre = "SIGPE_INEN_Reporte_CEP"
        Desc   = "Reporte semanal automatizado de habilitaciones CEP por vencer cada lunes 08:00 AM (Semana 17)"
        Script = Join-Path $ScriptsDir "reporte_cep_por_vencer.ps1"
        Args   = ""
        Trigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Monday -At 8:00AM
    }
)

if ($Desinstalar) {
    foreach ($t in $tareas) {
        Unregister-ScheduledTask -TaskName $t.Nombre -Confirm:$false -ErrorAction SilentlyContinue
        Write-Host "[CRON WINDOWS] Tarea eliminada: $($t.Nombre)"
    }
    exit 0
}

foreach ($t in $tareas) {
    $argStr = "-NoProfile -ExecutionPolicy Bypass -File `"$($t.Script)`" $($t.Args)".Trim()
    $action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument $argStr
    $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable
    try {
        Register-ScheduledTask -TaskName $t.Nombre -Action $action -Trigger $t.Trigger -Settings $settings -Description $t.Desc -Force | Out-Null
        Write-Host "[CRON WINDOWS] Registrada correctamente: $($t.Nombre)"
    } catch {
        Write-Warning "No se pudo registrar $($t.Nombre): $($_.Exception.Message)"
    }
}

Write-Host "`n--- Verificacion de tareas SIGPE_INEN activas ---"
Get-ScheduledTask -TaskName "SIGPE_INEN_*" -ErrorAction SilentlyContinue | Select-Object TaskName, State | Format-Table -AutoSize
