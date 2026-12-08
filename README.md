# SIGPE-INEN — Sistema Web de Gestión de Personal de Enfermería del INEN

![Java](https://img.shields.io/badge/Java-17%20(Maven%203.9)-blue)
![Tomcat](https://img.shields.io/badge/Servidor-Apache%20Tomcat%208.5-orange)
![MySQL](https://img.shields.io/badge/Base%20de%20Datos-MySQL%208.0-00758F)
![JUnit](https://img.shields.io/badge/Pruebas-JUnit%205%20(27%2F27%20OK)-brightgreen)
![Version](https://img.shields.io/badge/Versi%C3%B3n-1.0.0-informational)

Proyecto Final del curso **Curso Integrador I: Sistemas - Software (Sección 20769)** — Universidad Tecnológica del Perú (UTP).  
**Autor:** Rodrigo Andrés Rubio Pillaca (`U18302634`)  
**Docente:** Mg. Martín Teobaldo Rey Romero  
**Institución beneficiaria:** Departamento de Enfermería — Instituto Nacional de Enfermedades Neoplásicas (INEN)

---

## 1. Alcance Funcional (100% Operativo)
1. **Directorio de Personal:** padrón filtrado por grupo ocupacional (Licenciados, Técnicos, Administrativos), fichas completas, vigencia CEP y exportación institucional a Excel (`.xls`) con **Apache POI 5.3.0**.
2. **Registro Público y Solicitudes:** registro en 6 pasos con validaciones INEN y bandeja de validación/aprobación de cuentas.
3. **Roles y Accesos (Interruptores ON/OFF):** gestión dinámica de permisos por módulo y alcance territorial de servicios.
4. **Asignación de Personal:** asignación de servicio único activo e historial auditable de rotaciones.
5. **Rol de Turnos Mensual + Retén + Consolidado:** matriz oficial de 88 códigos de turno INEN, metas de 150 h / 144 h, cálculo automático de guardias diurnas/nocturnas y consolidado general.
6. **Programación de Vacaciones (2026–2028):** regla de 1 año de antigüedad, saldo anual de 30 días y reflejo automático del código `VC` en el Rol de Turnos.
7. **Consulta de Marcaje:** reloj en vivo, cruce turno programado vs. marcación real (tolerancia 10 min, tardanzas y faltas) y tarjeta imprimible.
8. **Mi Cuenta / Mi Ficha:** autogestión de datos personales, vigencia CEP, comorbilidad y locker.
9. **Monitoreo y Salud del Sistema (Admin):** panel en vivo con CPU, RAM JVM, Disco, sesiones activas, latencia, tasa de errores, salud de MySQL, alertas inteligentes y visor de logs estructurados.

---

## 2. Arquitectura, Librerías y Buenas Prácticas (Semanas 08–17)
- **Patrones:** MVC (`Modelo`, `vistas/`, `Controlador`), DAO (`ModeloDAO`, `Interfaces/CRUD`) y principios SOLID.
- **Librerías Java (Semana 10):** Google Guava (`ImmutableList`, `ImmutableSet`, `ArrayListMultimap`, `Preconditions`), Apache POI `5.3.0`, Apache Commons Lang3 `3.14.0`, SLF4J + Logback `1.5.7`.
- **Estructura Estándar Maven (Semana 15):**
  ```text
  SIGPE-INEN/
  ├── pom.xml                       # Dependencias, perfiles dev/prod, JUnit, JaCoCo, Javadoc
  ├── src/
  │   ├── main/
  │   │   ├── java/                 # Config, Controlador, Filtro, Interfaces, Modelo, ModeloDAO, util
  │   │   ├── resources/            # config.properties, logback.xml (texto + JSON)
  │   │   └── webapp/               # index.jsp, login.jsp, vistas/, css/, img/, WEB-INF/web.xml
  │   └── test/java/                # 27 pruebas unitarias JUnit 5 (funcionales, limite, seguridad)
  ├── sql/sigpe_inen_completa.sql   # Base de datos unificada MySQL 8.0 (13 tablas)
  ├── scripts/                      # 5 tipos de scripts (PS1/SH) + crontab + instalador Windows
  ├── docs/                         # Planes de Pruebas, Seguridad, Despliegue, Monitoreo, Mantenimiento y Postman
  └── PUBLICAR_EN_WEB.bat           # Enlace HTTPS temporal (Cloudflare Tunnel) para sustentacion
  ```

---

## 3. Requisitos e Instalación Rápida (Maven + Tomcat + MySQL)

### Requisitos Previos
- **Java JDK 17+** (`JAVA_HOME` configurado)
- **Apache Maven 3.9+** (o Maven integrado en NetBeans 25)
- **MySQL Server 8.0** (puerto `3307` en perfil `dev`, o `3306` en `prod`)
- **Apache Tomcat 8.5** (puerto `8082`)

### Pasos de Despliegue
1. **Importar base de datos MySQL 8.0:**
   ```powershell
   & "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -h 127.0.0.1 -P 3307 -u root -proot < sql\sigpe_inen_completa.sql
   ```
2. **Compilar, ejecutar las 27 pruebas JUnit 5 y empaquetar `.war`:**
   ```powershell
   mvn clean test package -Pdev
   ```
3. **Generar documentación Javadoc y reporte de cobertura JaCoCo:**
   - Cobertura JaCoCo: `target/site/jacoco/index.html`
   - Javadoc HTML: ejecutar `mvn javadoc:javadoc` → `target/site/apidocs/index.html`
4. **Desplegar en Apache Tomcat (automático con script):**
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\despliegue_maven.ps1 -Perfil dev
   ```
5. **Abrir en el navegador:**
   `http://localhost:8082/SIGPE-INEN/`

---

## 4. Credenciales de Prueba (Cuentas Activas en MySQL)

| Usuario | Contraseña | Rol en SIGPE-INEN | Alcance |
|---|---|---|---|
| `RRUBIO` | `72704535` | `ADMINISTRATIVO` | Acceso total + Monitoreo y Salud |
| `CALDERETE` | `Inen2026` | `DIRECTORA DEL DEPARTAMENTO` | Acceso directivo global + Monitoreo |
| `ECELIS` | `Inen2026` | `SUPERVISOR GENERAL` | Supervisión global de servicios |
| `MHUERTA` | `Inen2026` | `SUPERVISORA II` | Bloque de servicios asignados |
| `CVALLEJOS` | `Inen2026` | `SUPERVISORA I` | Programación de su servicio |
| `AAVELLANEDA` | `Inen2026` | `LICENCIADO EN ENFERMERIA` | Consulta personal (Turnos, Vacaciones, Marcaje, Mi Cuenta) |

---

## 5. Endpoints de API y Monitoreo
- `GET /api/health` — Estado de salud de Tomcat y MySQL (`UP` / `DOWN`).
- `GET /api/metrics` — Métricas de rendimiento y recursos en JSON *(requiere sesión o encabezado `X-API-Key: SIGPE-INEN-2026-KEY`)*.
- `GET /api/metrics?format=prometheus` — Métricas en formato Prometheus.
- `GET /api/resumen` — Resumen de personal activo por régimen *(requiere sesión o `X-API-Key`)*.
- `GET /api/marcaje?dni=72704535` — Consulta diaria de marcaje *(requiere sesión o `X-API-Key`)*.

Colección lista para importar en Postman: `docs/SIGPE-INEN.postman_collection.json`.

---

## 6. Documentación Técnica Incluida (`docs/`)
- [Plan de Pruebas y Reporte de Seguridad (S13 y S14)](docs/PLAN_PRUEBAS_Y_SEGURIDAD.md)
- [Guía de Despliegue con Maven y Tomcat (S15)](docs/GUIA_DESPLIEGUE_MAVEN.md)
- [Plan de Monitoreo y Observabilidad (S16)](docs/PLAN_MONITOREO.md)
- [Plan de Mantenimiento, Backups y Cron Jobs (S17)](docs/PLAN_MANTENIMIENTO.md)
