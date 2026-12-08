# ==============================================================================
# SCRIPT DE DESPLIEGUE AUTOMATIZADO MAVEN + TOMCAT - SIGPE-INEN (Semana 15 y 17)
# Tipo: Script de Despliegue (compila, ejecuta pruebas JUnit, empaqueta WAR y despliega)
# ==============================================================================
param(
    [string]$Perfil = "dev",
    [string]$TomcatHome = "C:\xampp\tomcat",
    [string]$MavenBin = "C:\Program Files\NetBeans-25\netbeans\java\maven\bin\mvn.cmd"
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

Write-Host "[DESPLIEGUE SIGPE-INEN] Paso 1/3: Compilando, probando y empaquetando con Maven (-P$Perfil)..."
& $MavenBin clean test package "-P$Perfil"
if ($LASTEXITCODE -ne 0) {
    throw "Maven fallo durante compilacion o pruebas unitarias. Despliegue cancelado."
}

$warOrigen = Join-Path $ProjectRoot "target\SIGPE-INEN.war"
if (-not (Test-Path $warOrigen)) {
    throw "No se encontro el artefacto $warOrigen"
}

Write-Host "[DESPLIEGUE SIGPE-INEN] Paso 2/3: Limpiando descriptor previo y copiando WAR a Tomcat..."
$oldCtx = Join-Path $TomcatHome "conf\Catalina\localhost\SIGPE-INEN.xml"
if (Test-Path $oldCtx) {
    Remove-Item $oldCtx -Force
}
$webappsDir = Join-Path $TomcatHome "webapps"
$warDestino = Join-Path $webappsDir "SIGPE-INEN.war"
if (Test-Path $warDestino) {
    $respaldoDir = Join-Path $ProjectRoot "backups"
    New-Item -ItemType Directory -Path $respaldoDir -Force | Out-Null
    Copy-Item $warDestino (Join-Path $respaldoDir ("SIGPE-INEN_previo_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".war")) -Force
}
Copy-Item $warOrigen $warDestino -Force

Write-Host "[DESPLIEGUE SIGPE-INEN] Paso 3/3: WAR desplegado en $warDestino"
Write-Host "URL local esperada: http://localhost:8082/SIGPE-INEN/"
