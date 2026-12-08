# Plan de Mantenimiento — SIGPE-INEN

**Proyecto:** Sistema Web de Gestión de Personal de Enfermería del INEN (`SIGPE-INEN v1.0.0`)  
**Curso:** Curso Integrador I: Sistemas - Software (Sección 20769)  
**Estudiante:** Rodrigo Andrés Rubio Pillaca (`U18302634`)  
**Alineación curricular:** Semana 17 — Mantenimiento del Proyecto (Tipos de mantenimiento, Backups, Cron Jobs y Scripts)

---

## 1. Tipos de Mantenimiento Aplicados al Sistema

| Tipo de Mantenimiento | Objetivo en SIGPE-INEN | Ejemplos Concretos Implementados / Planificados | Frecuencia |
|---|---|---|---|
| **Correctivo** | Corregir errores o fallos detectados durante pruebas o en producción. | Eliminación de credenciales de prueba hardcodeadas en `UsuarioDAO`, corrección de tildes corruptas en `CatalogoInenUtil`, cierre seguro de recursos JDBC. | Ante incidentes (SLA < 4 horas) |
| **Preventivo** | Evitar fallos antes de que ocurran mediante revisión, limpieza y respaldo. | Backups diarios automatizados (`backup_bd.ps1`), limpieza periódica de logs (`limpieza_logs.ps1`), monitoreo de salud cada 15 min (`monitoreo_salud.ps1`), actualización de Apache POI 4.1.2 → 5.3.0. | Diario / Semanal |
| **Adaptativo** | Adaptar el sistema a cambios de entorno, versiones o normativa institucional. | Perfiles Maven (`dev` puerto 3307 / `prod` puerto 3306 + variables de entorno), actualización de matriz de 88 turnos INEN y feriados nacionales en `Feriados.java`. | Trimestral / Según norma INEN |
| **Perfectivo** | Mejorar rendimiento, seguridad y nuevas funcionalidades solicitadas por usuarios. | Exportación a Excel con Apache POI, panel administrativo de Monitoreo y Salud, roles con interruptores ON/OFF y reflejo automático de vacaciones `VC` en Rol de Turnos. | Por versión menor (`1.x.0`) |

---

## 2. Estrategia de Backups (Respaldos)

| Tipo de Backup | Qué respalda | Frecuencia | Retención | Script |
|---|---|---|---|---|
| **Completo (Full)** | Toda la base de datos `sigpe_inen` (13 tablas, rutinas y triggers) + carpeta `src/main/webapp/uploads/` comprimido en `.zip` / `.sql.gz`. | Diario — `02:00 AM` | 14 días | `scripts/backup_bd.ps1 -Tipo completo` / `scripts/backup_bd.sh completo` |
| **Diferencial** | Tablas operacionales con mayor movimiento diario (`programacion_turno`, `programacion_vacaciones`, `marcaje_asistencia`, `auditoria_seguridad`, `historial_asignacion_servicio`). | Diario — `12:30 PM` | 14 días | `scripts/backup_bd.ps1 -Tipo diferencial` / `scripts/backup_bd.sh diferencial` |
| **Nube / Repositorio** | Código fuente versionado, scripts SQL y documentación en GitHub (`main`). | Por cada cambio verificado | Histórico completo | `git push origin main` |

### Procedimiento de Restauración (Recovery)
1. Detener Apache Tomcat (`C:\xampp\tomcat\bin\shutdown.bat`).
2. Descomprimir el archivo `backups/sigpe_inen_completo_YYYYMMDD_HHMMSS.zip`.
3. Importar el respaldo en MySQL 8.0:
   ```powershell
   & "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -h 127.0.0.1 -P 3307 -u root -proot < sigpe_inen_completo_YYYYMMDD_HHMMSS.sql
   ```
4. Restaurar la carpeta `uploads/` si corresponde y reiniciar Apache Tomcat.
5. Verificar `/api/health` → estado `UP`.

---

## 3. Catálogo de Scripts Funcionales (5 Tipos de la Semana 17)

| # | Tipo (S17) | Script Windows (PowerShell) | Script Linux (Bash) | Función Principal |
|---|---|---|---|---|
| 1 | **Backup** | `scripts/backup_bd.ps1` | `scripts/backup_bd.sh` | Respaldo `mysqldump` (completo/diferencial) + compresión de `uploads/` + retención 14 días. |
| 2 | **Monitoreo** | `scripts/monitoreo_salud.ps1` | `scripts/monitoreo_salud.sh` | Verifica puertos MySQL (`3307`), Tomcat (`8082`), `/api/health`, CPU, RAM y Disco; registra alertas. |
| 3 | **Administración** | `scripts/limpieza_logs.ps1` | `scripts/limpieza_logs.sh` | Elimina logs y temporales con más de 30 días en `logs/` y `Tomcat/logs` para prevenir llenado de disco. |
| 4 | **Despliegue** | `scripts/despliegue_maven.ps1` | `scripts/despliegue_maven.sh` | Ejecuta `mvn clean test package`, respalda `.war` previo y despliega el nuevo `SIGPE-INEN.war` en Tomcat. |
| 5 | **Automatización de procesos** | `scripts/reporte_cep_por_vencer.ps1` | `scripts/reporte_cep_por_vencer.sh` | Consulta enfermeras con habilitación CEP vencida o por vencer (≤ 30 días) y exporta reporte `.csv`. |

---

## 4. Automatización con Cron Jobs y Tareas Programadas

### 4.1 Crontab Estándar Unix/Linux (`scripts/crontab_sigpe_inen.cron`)
Formato de 5 campos: `minuto hora día_mes mes día_semana comando`

```cron
# Backup completo diario a las 02:00 AM
0 2 * * * /opt/sigpe-inen/scripts/backup_bd.sh completo >> /opt/sigpe-inen/logs/cron_backup.log 2>&1

# Backup diferencial diario a las 12:30 PM
30 12 * * * /opt/sigpe-inen/scripts/backup_bd.sh diferencial >> /opt/sigpe-inen/logs/cron_backup.log 2>&1

# Monitoreo de salud del sistema cada 15 minutos
*/15 * * * * /opt/sigpe-inen/scripts/monitoreo_salud.sh >> /opt/sigpe-inen/logs/cron_monitoreo.log 2>&1

# Limpieza semanal de logs antiguos (>30 dias) cada domingo a las 03:00 AM
0 3 * * 0 /opt/sigpe-inen/scripts/limpieza_logs.sh 30 >> /opt/sigpe-inen/logs/cron_limpieza.log 2>&1

# Reporte semanal de habilitaciones CEP por vencer cada lunes a las 08:00 AM
0 8 * * 1 /opt/sigpe-inen/scripts/reporte_cep_por_vencer.sh >> /opt/sigpe-inen/logs/cron_reporte_cep.log 2>&1
```

### 4.2 Equivalente Operativo en Windows (`scripts/instalar_cron_windows.ps1`)
Ejecutar una sola vez para registrar las 4 tareas reales en el Programador de Tareas de Windows (`schtasks`):
```powershell
powershell -ExecutionPolicy Bypass -File scripts\instalar_cron_windows.ps1
```
Tareas registradas:
- `SIGPE_INEN_Backup_Diario` (Diaria — `02:00`)
- `SIGPE_INEN_Monitoreo_Salud` (Cada `15 minutos`)
- `SIGPE_INEN_Limpieza_Logs` (Semanal — Domingos `03:00`)
- `SIGPE_INEN_Reporte_CEP` (Semanal — Lunes `08:00`)
