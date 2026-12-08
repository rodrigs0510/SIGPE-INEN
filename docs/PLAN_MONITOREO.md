# Plan de Monitoreo y Observabilidad — SIGPE-INEN

**Proyecto:** Sistema Web de Gestión de Personal de Enfermería del INEN (`SIGPE-INEN v1.0.0`)  
**Curso:** Curso Integrador I: Sistemas - Software (Sección 20769)  
**Estudiante:** Rodrigo Andrés Rubio Pillaca (`U18302634`)  
**Alineación curricular:** Semana 16 — Monitoreo del Proyecto (Logs, Rendimiento, Salud del Sistema, KPIs y Alertas)

---

## 1. Objetivo del Monitoreo
Garantizar la **disponibilidad continua**, el **rendimiento adecuado** y la **trazabilidad de seguridad** de **SIGPE-INEN**, permitiendo detectar de forma temprana caídas de base de datos, lentitud en módulos críticos (Rol de Turnos, Marcaje y Vacaciones), errores HTTP o saturación de recursos del servidor (CPU, RAM y Disco).

---

## 2. Arquitectura de Observabilidad (3 Pilares)

1. **Logs Estructurados (SLF4J + Logback — `src/main/resources/logback.xml`):**
   - **Niveles configurados:** `DEBUG` (trazabilidad interna de peticiones y conexión), `INFO` (login exitoso, logout, exportación Excel, arranque), `WARN` (intentos fallidos de login, accesos no autorizados 401/403, respuestas lentas > 1000 ms), `ERROR` (fallos SQL o excepciones HTTP 5xx).
   - **Buenas prácticas aplicadas (S16):**
     - Formato legible diario (`logs/sigpe-inen.log`) y **formato estructurado JSON** (`logs/sigpe-inen-json.log`).
     - Incluye fecha/hora ISO, nivel, logger, usuario autenticado (`user`), dirección IP (`ip`), identificador de traza (`traceId`) y mensaje.
     - **Nunca registra contraseñas ni datos sensibles.**
     - Rotación diaria automática con retención de **30 días**.
2. **Métricas de Rendimiento y Salud (`util/MonitoreoMetricas.java` + `Controlador/MonitoreoServlet.java`):**
   - Endpoint ligero de salud: `GET /api/health` (verifica Tomcat + ping real `SELECT 1` a MySQL 8.0, retorna HTTP `200 UP` o `503 DOWN`).
   - Endpoint de métricas completas: `GET /api/metrics` (JSON) y `GET /api/metrics?format=prometheus` (formato compatible con **Prometheus / Grafana**).
   - Panel visual administrativo integrado: **Monitoreo y Salud** (`Controlador?accion=monitoreo`, exclusivo para roles `ADMINISTRATIVO` y `DIRECTORA DEL DEPARTAMENTO`).
3. **Trazas (`Filtro/MonitoreoFilter.java`):**
   - Genera un `traceId` único por petición HTTP, lo inyecta en Logback (`MDC`) y lo devuelve en el encabezado `X-Trace-Id` para correlacionar rápidamente cualquier incidente.

---

## 3. Métricas Clave (KPIs) y Acuerdos de Nivel de Servicio (SLA)

| Indicador (KPI) | Descripción en SIGPE-INEN | Meta / Umbral Saludable | Fuente de Medición |
|---|---|---|---|
| **Disponibilidad (Uptime / SLA)** | Porcentaje de tiempo operativo de Tomcat + MySQL | ≥ 99.5% | `/api/health` y `monitoreo_salud.ps1` |
| **Tiempo de Respuesta (Latencia)** | Promedio de respuesta de páginas y consultas | < 500 ms (Alerta > 1000 ms) | `MonitoreoFilter.java` |
| **Tasa de Errores HTTP (5xx)** | Porcentaje de fallos internos del servidor | < 1% (Alerta > 5%) | `MonitoreoMetricas.java` |
| **Throughput** | Peticiones procesadas y sesiones concurrentes | Registro continuo | `MonitoreoFilter` + `SesionListener` |
| **Uso de CPU** | Carga del procesador del servidor | < 85% | `OperatingSystemMXBean` / `monitoreo_salud.ps1` |
| **Uso de Memoria (RAM / JVM)** | Consumo de memoria heap JVM y RAM física | < 85% | `Runtime` / `Win32_OperatingSystem` |
| **Uso de Disco** | Espacio ocupado en la partición de datos/logs | < 90% | `File.getUsableSpace()` / `Win32_LogicalDisk` |
| **Latencia MySQL** | Tiempo de verificación de conexión a `sigpe_inen` | < 100 ms | `Conexion.probarLatenciaBdMs()` |
| **MTTR** *(Mean Time To Recovery)* | Tiempo medio de recuperación tras una falla | ≤ 30 minutos | Plan de Recuperación + Backups |
| **MTBF** *(Mean Time Between Failures)* | Tiempo medio entre fallos críticos | ≥ 720 horas (30 días) | Registro histórico de incidentes |

---

## 4. Matriz de Alertas Inteligentes y Responsables

| Condición de Alerta | Prioridad | Canal / Registro | Acción Inmediata | Responsable |
|---|---|---|---|---|
| MySQL `sigpe_inen` no responde (`SELECT 1` falla) | **CRÍTICA** | Panel Monitoreo + `monitoreo_salud.log` + Logback `ERROR` | Reiniciar servicio MySQL 8.0 (`3307`) y revisar logs de BD | Administrador TI / DBA |
| Apache Tomcat no responde en puerto `8082` | **CRÍTICA** | `monitoreo_salud.log` | Reiniciar Tomcat y verificar `catalina.out` | Administrador TI |
| Uso de CPU > 95% sostenido | **CRÍTICA** | Panel Monitoreo + `monitoreo_salud.log` | Identificar proceso consumidor y optimizar consulta | Soporte de Infraestructura |
| Uso de CPU > 85% o RAM JVM > 85% | **ADVERTENCIA** | Panel Monitoreo + `monitoreo_salud.log` | Monitorear concurrencia y ajustar `-Xmx` si persiste | Administrador TI |
| Espacio en Disco > 90% | **ALTA** | Panel Monitoreo + `monitoreo_salud.log` | Ejecutar `scripts/limpieza_logs.ps1` y revisar `backups/` | Operador de Mantenimiento |
| Petición HTTP lenta > 1000 ms o tasa 5xx > 5% | **ADVERTENCIA** | Logback `WARN` / `ERROR` (`sigpe-inen-json.log`) | Revisar consulta SQL o traza `X-Trace-Id` | Desarrollador / Soporte |
| Múltiples intentos fallidos de login o acceso `401` a API | **ADVERTENCIA** | Logback `WARN` + tabla `auditoria_seguridad` | Revisar IP origen y bloquear acceso indebido | Responsable de Seguridad |

---

## 5. Integración Opcional con Prometheus
El endpoint `GET /api/metrics?format=prometheus` (con encabezado `X-API-Key`) entrega las métricas en el formato estándar de Prometheus (`sigpe_up`, `sigpe_cpu_usage_percent`, `sigpe_jvm_memory_usage_percent`, `sigpe_disk_usage_percent`, `sigpe_http_requests_total`, `sigpe_http_errors_5xx_total`, `sigpe_http_latency_avg_ms`, `sigpe_db_latency_ms`, `sigpe_active_sessions`), permitiendo conectarlo directamente a un servidor Prometheus + Grafana cuando el INEN requiera monitoreo centralizado multi-servidor.
