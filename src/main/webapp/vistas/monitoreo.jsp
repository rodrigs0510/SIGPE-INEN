<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Monitoreo y Salud del Sistema | SIGPE-INEN</title>
    <link rel="stylesheet" href="css/sigpe.css">
    <style>
        body { margin: 0; font-family: 'Poppins', 'Segoe UI', sans-serif; background: #f1f5f9; color: #0f172a; }
        .sg-shell { display: flex; min-height: 100vh; }
        .sg-main { flex: 1; padding: 1.5rem 2rem; overflow-x: hidden; }
        .mon-header { display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 1rem; margin-bottom: 1.25rem; }
        .mon-title h2 { margin: 0; font-size: 1.35rem; color: #0b4f8a; }
        .mon-title small { color: #64748b; font-size: 0.82rem; }
        .mon-actions { display: flex; gap: 0.55rem; flex-wrap: wrap; }
        .btn-mon { display: inline-flex; align-items: center; gap: 0.45rem; padding: 0.5rem 0.9rem; border-radius: 9px; font-size: 0.8rem; font-weight: 600; text-decoration: none; border: 1px solid #cbd5e1; background: #ffffff; color: #0f172a; cursor: pointer; }
        .btn-mon-primary { background: #0284c7; color: #ffffff; border-color: #0284c7; }
        .btn-mon:hover { opacity: 0.92; }

        .status-banner { display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 1rem; padding: 0.9rem 1.2rem; border-radius: 12px; margin-bottom: 1.25rem; font-size: 0.88rem; font-weight: 600; }
        .status-UP { background: #dcfce7; border: 1px solid #86efac; color: #166534; }
        .status-WARNING { background: #fef9c3; border: 1px solid #fde047; color: #854d0e; }
        .status-DOWN { background: #fee2e2; border: 1px solid #fca5a5; color: #991b1b; }

        .kpi-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(210px, 1fr)); gap: 1rem; margin-bottom: 1.25rem; }
        .kpi-card { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 1rem 1.15rem; box-shadow: 0 2px 6px rgba(15,23,42,0.03); }
        .kpi-label { font-size: 0.72rem; font-weight: 700; text-transform: uppercase; color: #64748b; letter-spacing: 0.4px; }
        .kpi-value { font-size: 1.55rem; font-weight: 800; color: #0b4f8a; margin: 0.3rem 0; }
        .kpi-sub { font-size: 0.74rem; color: #64748b; }
        .bar-bg { height: 7px; background: #e2e8f0; border-radius: 999px; overflow: hidden; margin-top: 0.45rem; }
        .bar-fill { height: 100%; background: #0284c7; border-radius: 999px; }

        .panel-box { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 1.15rem 1.25rem; margin-bottom: 1.25rem; box-shadow: 0 2px 6px rgba(15,23,42,0.03); }
        .panel-box h3 { margin: 0 0 0.85rem 0; font-size: 0.98rem; color: #0b4f8a; display: flex; align-items: center; gap: 0.5rem; }

        .alerta-row { padding: 0.65rem 0.9rem; border-radius: 9px; margin-bottom: 0.5rem; font-size: 0.82rem; display: flex; justify-content: space-between; align-items: center; gap: 1rem; }
        .alerta-CRITICA, .alerta-ALTA { background: #fee2e2; color: #991b1b; border: 1px solid #fca5a5; }
        .alerta-ADVERTENCIA { background: #fef9c3; color: #854d0e; border: 1px solid #fde047; }
        .alerta-ok { background: #f0fdf4; color: #166534; border: 1px solid #bbf7d0; padding: 0.7rem 0.9rem; border-radius: 9px; font-size: 0.84rem; font-weight: 600; }

        .log-viewer { background: #0f172a; color: #e2e8f0; border-radius: 10px; padding: 0.9rem 1rem; font-family: Consolas, monospace; font-size: 0.75rem; max-height: 330px; overflow-y: auto; line-height: 1.55; }
        .log-line { border-bottom: 1px solid rgba(255,255,255,0.06); padding: 0.22rem 0; word-break: break-word; }
        .lvl-error { color: #fca5a5; font-weight: 700; }
        .lvl-warn { color: #fde047; font-weight: 700; }
        .lvl-info { color: #93c5fd; }
    </style>
</head>
<body>
<div class="sg-shell">
    <jsp:include page="menu_lateral.jsp">
        <jsp:param name="activo" value="monitoreo"/>
    </jsp:include>

    <main class="sg-main">
        <div class="mon-header">
            <div class="mon-title">
                <h2><i class="fa fa-heartbeat"></i> Monitoreo de Rendimiento y Salud del Sistema</h2>
                <small>Observabilidad en tiempo real: Logs estructurados (Logback), Métricas de Servidor/JVM, MySQL y Alertas (Semana 16)</small>
            </div>
            <div class="mon-actions">
                <a href="Controlador?accion=monitoreo" class="btn-mon btn-mon-primary"><i class="fa fa-sync-alt"></i> Actualizar</a>
                <a href="api/health" target="_blank" class="btn-mon"><i class="fa fa-stethoscope"></i> /api/health</a>
                <a href="api/metrics" target="_blank" class="btn-mon"><i class="fa fa-chart-line"></i> /api/metrics (JSON)</a>
                <a href="api/metrics?format=prometheus" target="_blank" class="btn-mon"><i class="fa fa-fire"></i> Prometheus</a>
            </div>
        </div>

        <div class="status-banner status-${metricas.estadoGeneral}">
            <div>
                <i class="fa fa-server"></i>
                Estado General: <strong>${metricas.estadoGeneral}</strong> &nbsp;|&nbsp;
                Entorno: <strong>${metricas.entorno}</strong> &nbsp;|&nbsp;
                Versión: <strong>v${metricas.version}</strong> &nbsp;|&nbsp;
                Base de Datos MySQL: <strong>${metricas.bdEstado} (${metricas.bdLatenciaMs} ms)</strong>
            </div>
            <div>Tiempo activo (Uptime): <strong>${metricas.uptimeSegundos} seg</strong></div>
        </div>

        <!-- Dashboard Típico (Semana 16): CPU, RAM, Disco, Usuarios, Latencia, Errores, Disponibilidad -->
        <div class="kpi-grid">
            <div class="kpi-card">
                <div class="kpi-label"><i class="fa fa-microchip"></i> Uso de CPU</div>
                <div class="kpi-value">${metricas.cpuUsoPct}%</div>
                <div class="kpi-sub">Umbral alerta: &gt; 85% (Warning) / &gt; 95% (Crítica)</div>
                <div class="bar-bg"><div class="bar-fill" style="width:${metricas.cpuUsoPct > 100 ? 100 : metricas.cpuUsoPct}%;"></div></div>
            </div>
            <div class="kpi-card">
                <div class="kpi-label"><i class="fa fa-memory"></i> Memoria JVM (RAM)</div>
                <div class="kpi-value">${metricas.ramUsoPct}%</div>
                <div class="kpi-sub">${metricas.ramUsadaMb} MB usados de ${metricas.ramMaximaMb} MB máx.</div>
                <div class="bar-bg"><div class="bar-fill" style="width:${metricas.ramUsoPct > 100 ? 100 : metricas.ramUsoPct}%;"></div></div>
            </div>
            <div class="kpi-card">
                <div class="kpi-label"><i class="fa fa-hdd"></i> Espacio en Disco</div>
                <div class="kpi-value">${metricas.discoUsoPct}%</div>
                <div class="kpi-sub">${metricas.discoLibreGb} GB libres (Alerta &gt; 90%)</div>
                <div class="bar-bg"><div class="bar-fill" style="width:${metricas.discoUsoPct > 100 ? 100 : metricas.discoUsoPct}%;"></div></div>
            </div>
            <div class="kpi-card">
                <div class="kpi-label"><i class="fa fa-users"></i> Sesiones Activas</div>
                <div class="kpi-value">${metricas.sesionesActivas}</div>
                <div class="kpi-sub">Total peticiones procesadas: ${metricas.totalPeticiones}</div>
            </div>
            <div class="kpi-card">
                <div class="kpi-label"><i class="fa fa-tachometer-alt"></i> Tiempo de Respuesta</div>
                <div class="kpi-value">${metricas.latenciaPromedioMs} ms</div>
                <div class="kpi-sub">Máxima: ${metricas.latenciaMaximaMs} ms | Lentas (&gt;1s): ${metricas.peticionesLentas}</div>
            </div>
            <div class="kpi-card">
                <div class="kpi-label"><i class="fa fa-exclamation-triangle"></i> Tasa de Errores HTTP</div>
                <div class="kpi-value">${metricas.tasaErroresPct}%</div>
                <div class="kpi-sub">Errores 4xx: ${metricas.errores4xx} | Errores 5xx: ${metricas.errores5xx}</div>
            </div>
            <div class="kpi-card">
                <div class="kpi-label"><i class="fa fa-check-circle"></i> Disponibilidad (SLA)</div>
                <div class="kpi-value">${metricas.disponibilidadPct}%</div>
                <div class="kpi-sub">Meta institucional INEN: &ge; 99.5%</div>
            </div>
            <div class="kpi-card">
                <div class="kpi-label"><i class="fa fa-database"></i> Salud MySQL 8.0</div>
                <div class="kpi-value">${metricas.bdEstado}</div>
                <div class="kpi-sub">Latencia consulta SELECT 1: ${metricas.bdLatenciaMs} ms</div>
            </div>
        </div>

        <!-- Alertas Inteligentes -->
        <div class="panel-box">
            <h3><i class="fa fa-bell"></i> Alertas Inteligentes Configuradas</h3>
            <c:choose>
                <c:when test="${empty metricas.alertas}">
                    <div class="alerta-ok">
                        <i class="fa fa-shield-alt"></i> Operación normal: Todos los indicadores (CPU, RAM, Disco, MySQL y Tasa de Errores) están dentro de los umbrales saludables.
                    </div>
                </c:when>
                <c:otherwise>
                    <c:forEach var="a" items="${metricas.alertas}">
                        <div class="alerta-row alerta-${a.prioridad}">
                            <div><strong>[${a.prioridad}]</strong> ${a.mensaje}</div>
                            <div><em>Acción recomendada: ${a.accion}</em></div>
                        </div>
                    </c:forEach>
                </c:otherwise>
            </c:choose>
        </div>

        <!-- Visor de Logs Estructurados (Logback) -->
        <div class="panel-box">
            <h3><i class="fa fa-file-alt"></i> Últimos Registros de Log Estructurado (Logback - sigpe-inen.log / sigpe-inen-json.log)</h3>
            <div class="log-viewer">
                <c:choose>
                    <c:when test="${empty ultimosLogs}">
                        <div class="log-line">Aún no se han generado entradas en el archivo de log de la sesión actual.</div>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="linea" items="${ultimosLogs}">
                            <div class="log-line ${linea.contains('| ERROR') ? 'lvl-error' : (linea.contains('| WARN') ? 'lvl-warn' : 'lvl-info')}">
                                <c:out value="${linea}"/>
                            </div>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </main>
</div>
</body>
</html>
