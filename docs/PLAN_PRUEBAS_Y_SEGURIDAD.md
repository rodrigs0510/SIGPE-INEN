# Plan de Pruebas de Software y Reporte de Seguridad — SIGPE-INEN

**Proyecto:** `SIGPE-INEN v1.0.0`  
**Curso:** Curso Integrador I: Sistemas - Software (Sección 20769)  
**Estudiante:** Rodrigo Andrés Rubio Pillaca (`U18302634`)  
**Alineación curricular:** Semana 13 (Pruebas de Software) y Semana 14 (Pruebas de Seguridad)

---

## PARTE I — PRUEBAS DE SOFTWARE (SEMANA 13)

### 1. Estrategia y Niveles de Prueba Aplicados
Siguiendo el ciclo de vida de pruebas de la Semana 13 (Requisitos → Planificación → Diseño de casos → Entorno → Ejecución → Reporte → Cierre), se aplicaron:
- **Pruebas Unitarias (Caja Blanca y Caja Negra):** 27 casos automatizados en **JUnit 5** (`src/test/java`) ejecutados en cada compilación con `mvn test`, con medición de cobertura de código mediante **JaCoCo** (`target/site/jacoco/index.html`).
- **Pruebas de Integración y Sistema:** verificación en vivo sobre Apache Tomcat 8.5 (`localhost:8082`) y MySQL 8.0 (`localhost:3307`) cubriendo los 9 módulos funcionales (HTTP 200) y exportación Excel Apache POI.
- **Pruebas de API:** colección Postman (`docs/SIGPE-INEN.postman_collection.json`) para casos positivos y negativos.

### 2. Resultados Reales de Ejecución JUnit 5 y Cobertura JaCoCo
Comando ejecutado: `mvn clean test`

| Suite de Pruebas (`src/test/java`) | Casos | Aprobados | Fallidos | Tipo de Casos Cubiertos |
|---|---:|---:|---:|---|
| `util.CatalogoInenUtilTest` | 10 | 10 | 0 | Funcionales, Valores Límite (`-1, 0, 30, 31` días CEP), Negativas (`null`, fecha inválida) |
| `Modelo.ReglasNegocioInenTest` | 9 | 9 | 0 | Vacaciones (regla 1 año / saldo 30 d), Marcaje (límite 10 vs 11 min), Roles ON/OFF, Turnos, Excel POI |
| `Seguridad.SeguridadApiTest` | 5 | 5 | 0 | Validación DNI, rechazo SQLi, sanitización XSS, bloqueo API sin credenciales, `AppConfig` |
| `util.MonitoreoMetricasTest` | 3 | 3 | 0 | Registro de peticiones/latencia/errores, formato Prometheus, disponibilidad sin BD |
| **TOTAL** | **27** | **27** | **0** | **100% de pruebas unitarias aprobadas** |

**Cobertura de Caja Blanca (JaCoCo) en clases de lógica de negocio probadas:**
- `util.ReporteExcelPoiUtil`: **100.0%** de líneas (60/60) — 93.3% instrucciones.
- `util.MonitoreoMetricas`: **79.8%** de líneas (130/163) — 83.1% instrucciones.
- `Config.AppConfig`: **70.8%** de líneas (17/24) — 74.7% instrucciones.
- `util.CatalogoInenUtil`: **62.7%** instrucciones (506/807).
- `Modelo.FilaMarcaje`: **64.3%** instrucciones (128/199).

### 3. Matriz de Trazabilidad Resumida (Requisitos → Casos de Prueba)

| ID Caso | Requisito / Regla de Negocio | Técnica (S13) | Resultado Esperado | Estado |
|---|---|---|---|---|
| `CP-01` | Clasificación automática en 3 grupos ocupacionales | Funcional (Caja Negra) | `ENFERMERA/O` → `LICENCIADO`, `TECNICA/O` → `TECNICO` | APROBADO |
| `CP-02` / `CP-03` | Restricción de régimen `TERCERO` para administrativos | Funcional + Negativa | Retorna `false` para `ADMINISTRATIVO+TERCERO`; excepción con `null` | APROBADO |
| `CP-06` / `CP-07` | Vigencia CEP en límites `-1`, `0`, `30`, `31` días | Valores Límite + Negativa | `NO HABIL` (-1), `POR VENCER` (0 y 30), `HABIL` (31) | APROBADO |
| `CP-11` / `CP-12` | Regla de 1 año de antigüedad y saldo anual de 30 días | Funcional + Valores Límite | Con ≥1 año habilita 30 d y descuenta tramos; nuevo → saldo `0` | APROBADO |
| `CP-13` / `CP-14` | Tolerancia de marcaje de 10 minutos y detección de falta | Valores Límite | `07:10` puntual, `07:11` `TARDANZA`, sin marca ayer → `FALTA` | APROBADO |
| `CP-16` / `CP-17` | Control de permisos ON/OFF en `RolPerfil` | Funcional + Negativa | Evalúa interruptores activos; rechaza módulo nulo/desconocido | APROBADO |
| `CP-19` | Exportación del padrón del directorio a Excel `.xls` | Funcional / Integración | Archivo binario OLE2 válido (`D0 CF 11 E0`) generado con POI 5.3 | APROBADO |

---

## PARTE II — REPORTE DETALLADO DE PRUEBAS DE SEGURIDAD (SEMANA 14)

### 1. Metodología Aplicada (Alineada al Taller Integrado de S14)
Se ejecutó una evaluación controlada sobre el entorno local (`localhost:8082` y MySQL `3307`) cubriendo:
1. **Análisis estático de código (SAST):** revisión manual de credenciales hardcodeadas, uso de `PreparedStatement` y validaciones de entrada.
2. **Análisis de dependencias (SCA):** revisión de librerías heredadas en `WEB-INF/lib`.
3. **Pruebas dinámicas (DAST) y de API REST (Postman / HTTP):** verificación de encabezados HTTP, cookies de sesión, autenticación, autorización en APIs y payloads de inyección SQL y XSS.

### 2. Hallazgos Detectados y Observaciones Levantadas (Antes vs. Después)

| ID | Categoría (S14) | Hallazgo Inicial (Antes) | Severidad | Corrección Aplicada (Después) | Verificación |
|---|---|---|---|---|---|
| `OBS-SEC-01` | Autenticación / Credenciales Hardcodeadas | `UsuarioDAO.validar()` incluía claves de respaldo hardcodeadas (`'admin'`, `'admin123'`, `'123456'`) y permitía ingresar usando el DNI como contraseña alternativa. | **CRÍTICA** | Se eliminaron todas las claves hardcodeadas. Ahora exige estrictamente `password_hash = SHA2(?, 256)` y `estado_cuenta = 'ACTIVA'`. | Verificado en vivo: `RRUBIO/admin123` → rechazado y auditado (`WARN`); `RRUBIO/72704535` → aceptado. |
| `OBS-SEC-02` | Configuración / Secretos en Código | `Conexion.java` contenía URL, usuario y contraseña de MySQL escritos directamente en código Java. | **ALTA** | Se creó `Config/AppConfig.java` y `src/main/resources/config.properties` con perfiles Maven (`dev`/`prod`) y soporte a variables de entorno (`SIGPE_DB_PASSWORD`). | Verificado en compilación Maven y pruebas unitarias (`SEC-05`). |
| `OBS-SEC-03` | Seguridad en APIs REST | `ApiSigpeServlet` (`/api/resumen`, `/api/marcaje`) exponía datos del personal y marcaje sin exigir autenticación. | **ALTA** | Se implementó `estaAutorizado()` exigiendo sesión activa o encabezado `X-API-Key`, más validación estricta del parámetro `dni` (`^[0-9]{8,12}$`). | Verificado en vivo: sin clave → `HTTP 401`; SQLi en `dni` → `HTTP 400`; con clave válida → `HTTP 200`. |
| `OBS-SEC-04` | Configuración de Seguridad HTTP y Sesiones | Ausencia de encabezados de seguridad HTTP y falta de bandera `HttpOnly` en cookie `JSESSIONID`. | **MEDIA** | Se implementó `Filtro/SecurityHeadersFilter.java` (`X-Frame-Options: SAMEORIGIN`, `X-Content-Type-Options: nosniff`, `Referrer-Policy`, `Cache-Control: no-store`) y `<http-only>true</http-only>` en `web.xml`. | Verificado en encabezados HTTP reales de `login.jsp` y vistas protegidas. |
| `OBS-SEC-05` | Dependencias Vulnerables (SCA) | El proyecto anterior incluía `poi-4.1.2.jar` (versión antigua con CVEs conocidos). | **MEDIA** | Actualizado a `org.apache.poi:poi:5.3.0` y `mysql-connector-j:8.4.0` gestionados centralmente en `pom.xml`. | Verificado en `mvn package` y descarga real de Excel (`19,456 bytes`). |
| `OBS-SEC-06` | Inyección SQL y XSS | Revisión de los 7 DAO y entradas de formularios. | **BAJA (Controlado)** | Todas las consultas DML usan `PreparedStatement` parametrizado; `CatalogoInenUtil.sanitizarMayusculas()` elimina `< > " ' ;` y los logs Logback nunca registran contraseñas. | Verificado en `SEC-02`, `SEC-03` y auditoría de `sigpe-inen-json.log`. |

### 3. Conclusión de Seguridad
Las **5 observaciones activas (`OBS-SEC-01` a `OBS-SEC-05`) fueron levantadas y verificadas al 100%** en el servidor Tomcat local, manteniendo compatibilidad total con los 9 módulos funcionales del sistema y las cuentas institucionales de prueba.
