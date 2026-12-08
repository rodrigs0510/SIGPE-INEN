# Guía de Despliegue con Maven y Servidores — SIGPE-INEN

**Proyecto:** `SIGPE-INEN v1.0.0`  
**Curso:** Curso Integrador I: Sistemas - Software (Sección 20769)  
**Alineación curricular:** Semana 15 — Despliegue del Proyecto (Maven, Ciclo de Vida, Perfiles y Configuración de Servidores)

---

## 1. Arquitectura de Servidores Configurados

| Componente (Semana 15) | Software Utilizado | Puerto / Ruta Local | Función en SIGPE-INEN |
|---|---|---|---|
| **Servidor de Aplicaciones Java** | Apache Tomcat `8.5.96` | `http://localhost:8082/SIGPE-INEN/` (`C:\xampp\tomcat`) | Ejecuta Servlets, JSP, JSTL, Filtros y despliega `SIGPE-INEN.war`. |
| **Servidor de Base de Datos** | MySQL Server `8.0` | `127.0.0.1:3307` (BD: `sigpe_inen`) | Almacena las 13 tablas relacionales (personal, usuarios, roles, turnos, vacaciones, marcaje, auditoría). |
| **Servidor de Archivos** | Almacenamiento local (`uploads/` y `backups/`) | `src/main/webapp/uploads/` | Custodia fotos de perfil, constancias SUNEDU/CEP y respaldos comprimidos. |
| **Publicación HTTPS (Demo)** | Cloudflare Tunnel (`PUBLICAR_EN_WEB.bat`) | Túnel temporal hacia `localhost:8082` | Permite acceso web público seguro durante la sustentación oral. |

---

## 2. Estructura Estándar de Maven y Perfiles

El proyecto sigue exactamente la estructura estándar Maven (`pom.xml`, `src/main/java`, `src/main/resources`, `src/main/webapp`, `src/test/java`, `target/`, `README.md`) con **Versionado Semántico (`1.0.0`)** y dos perfiles:
- **`dev` (activo por defecto):** conecta a MySQL local en puerto `3307` (`config.properties` filtrado automáticamente por Maven).
- **`prod`:** orientado a servidor de producción en puerto `3306` y sobrescritura de credenciales mediante variables de entorno (`SIGPE_DB_URL`, `SIGPE_DB_USER`, `SIGPE_DB_PASSWORD`, `SIGPE_API_KEY`).

---

## 3. Ciclo de Vida Maven Ejecutado

```powershell
# 1. Validar y compilar el codigo fuente Java 17
mvn clean compile

# 2. Ejecutar las 27 pruebas unitarias JUnit 5 y generar cobertura JaCoCo
mvn test

# 3. Empaquetar el artefacto desplegable target/SIGPE-INEN.war
mvn package -Pdev

# 4. Generar documentacion tecnica Javadoc (Semana 07)
mvn javadoc:javadoc
```

---

## 4. Despliegue Automatizado en Apache Tomcat

Se puede desplegar de forma manual copiando `target/SIGPE-INEN.war` hacia `C:\xampp\tomcat\webapps\` o automáticamente con el script:
```powershell
powershell -ExecutionPolicy Bypass -File scripts\despliegue_maven.ps1 -Perfil dev
```

### Observaciones Levantadas Durante el Taller de Despliegue (Troubleshooting S15)
1. **Conflicto de descriptor antiguo de NetBeans (`conf/Catalina/localhost/SIGPE-INEN.xml`):** Tomcat priorizaba un descriptor XML previo apuntando a una carpeta Ant antigua (`build/web`) en lugar de descomprimir el nuevo `SIGPE-INEN.war`. **Solución:** se eliminó el descriptor obsoleto y se automatizó su limpieza dentro de `scripts/despliegue_maven.ps1`.
2. **Configuración de puerto HTTP `8082` en `server.xml`:** se verificó `<Connector port="8082" protocol="HTTP/1.1" />` para evitar colisión con otros servicios en el puerto `8080`.
3. **Compatibilidad Java 17 / Java 21:** se fijó `<maven.compiler.release>17</maven.compiler.release>` en `pom.xml` para asegurar ejecución uniforme tanto en JDK 17 como en JDK 21 sobre Tomcat 8.5.
4. **Verificación post-despliegue:** comprobación automática de `GET http://localhost:8082/SIGPE-INEN/api/health` retornando `HTTP 200 {"status":"UP","baseDatos":"CONECTADO"}`.
