@echo off
chcp 65001 >nul
title SIGPE-INEN - Enlace Publico Web (Cloudflare Tunnel Gratis)
echo ============================================================================
echo   PUBLICANDO SIGPE-INEN EN LA WEB (100%% GRATIS - CLOUDFLARE TUNNEL)
echo ============================================================================
echo.
echo Asegurate de que tu proyecto este corriendo en NetBeans / Tomcat (puerto 8082).
echo En unos segundos aparecera tu enlace HTTPS (termina en .trycloudflare.com).
echo Al enlace que aparezca agregale al final:  /SIGPE-INEN/
echo.
"c:\Users\RODRIGO\Desktop\Rodrigo\Universidad VI Ciclo\tools\cloudflared.exe" tunnel --url http://localhost:8082
pause
