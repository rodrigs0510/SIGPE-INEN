<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Roles de Turnos por Servicio · SIGPE-INEN</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        * { box-sizing: border-box; }
        html, body { height: 100%; margin: 0; padding: 0; }
        body {
            background-color: #f8fafc;
            font-family: 'Poppins', 'Segoe UI', -apple-system, BlinkMacSystemFont, Roboto, sans-serif;
            color: #0f172a;
            overflow: hidden;
        }

        .sg-shell {
            display: flex;
            height: 100vh;
            width: 100vw;
            overflow: hidden;
        }

        .sg-main {
            flex: 1;
            min-width: 0;
            height: 100vh;
            overflow-y: auto;
            display: flex;
            flex-direction: column;
            background: #f8fafc;
        }

        /* Topbar institucional limpia */
        .top-inst-bar {
            background: #ffffff;
            border-bottom: 1px solid #e2e8f0;
            padding: 0.65rem 2rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-shrink: 0;
        }

        .top-inst-left {
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .top-inst-logo {
            height: 48px;
            width: auto;
            display: block;
        }

        .top-inst-titles {
            line-height: 1.25;
        }

        .top-inst-titles .t1 {
            font-size: 0.9rem;
            font-weight: 700;
            color: #0b4f8a;
            letter-spacing: 0.02em;
        }

        .top-inst-titles .t2 {
            font-size: 0.72rem;
            font-weight: 600;
            color: #0284c7;
            letter-spacing: 0.06em;
        }

        .top-inst-titles .t3 {
            font-size: 0.68rem;
            color: #64748b;
        }

        
        .top-inst-user { display: flex; align-items: center; gap: 0.75rem; }
        .top-inst-user-badge { display: inline-flex; align-items: center; gap: 0.65rem; background: #f8fafc; border: 1px solid #cbd5e1; padding: 0.35rem 0.85rem; border-radius: 20px; }
        .top-inst-avatar { width: 32px; height: 32px; border-radius: 50%; background: #0284c7; color: #ffffff; display: flex; align-items: center; justify-content: center; font-size: 0.85rem; flex-shrink: 0; }
        .top-inst-user-badge .user-name { font-weight: 700; font-size: 0.82rem; color: #0f172a; line-height: 1.2; white-space: nowrap; }
        .top-inst-user-badge .user-role { font-weight: 700; font-size: 0.66rem; color: #0284c7; text-transform: uppercase; line-height: 1.2; }

        .services-container {
            max-width: 1380px;
            width: 100%;
            margin: 0 auto;
            padding: 1.25rem 2rem 3rem 2rem;
        }

        /* Cabecera ejecutiva compacta (reemplaza al banner cargado) */
        .page-header-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 1rem;
            margin-bottom: 1rem;
            padding-bottom: 0.85rem;
            border-bottom: 1px solid #e2e8f0;
        }

        .page-header-left {
            display: flex;
            align-items: center;
            gap: 0.85rem;
            flex-wrap: wrap;
        }

        .page-title {
            font-size: 1.28rem;
            font-weight: 700;
            color: #003366;
            margin: 0;
            display: flex;
            align-items: center;
            gap: 0.55rem;
        }

        .page-title i {
            color: #0284c7;
        }

        .badge-total-services {
            background: #e0f2fe;
            color: #0369a1;
            font-size: 0.74rem;
            font-weight: 600;
            padding: 0.25rem 0.65rem;
            border-radius: 20px;
            display: inline-flex;
            align-items: center;
            gap: 0.35rem;
            border: 1px solid #bae6fd;
        }

        /* Selector de periodo ordenado a la derecha */
        .period-box {
            display: inline-flex;
            align-items: center;
            gap: 0.45rem;
            background: #ffffff;
            border: 1.5px solid #cbd5e1;
            padding: 0.35rem 0.75rem;
            border-radius: 10px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.04);
        }

        .period-lbl {
            font-size: 0.73rem;
            font-weight: 700;
            color: #475569;
            text-transform: uppercase;
            letter-spacing: 0.04em;
            display: flex;
            align-items: center;
            gap: 0.35rem;
        }

        .period-select {
            background: #f8fafc;
            border: 1px solid #cbd5e1;
            border-radius: 6px;
            padding: 0.3rem 0.55rem;
            font: 600 0.8rem 'Poppins', sans-serif;
            color: #0f172a;
            outline: none;
            cursor: pointer;
        }

        .period-select:focus {
            border-color: #0284c7;
            background: #ffffff;
        }

        /* Barra de Filtros y Búsqueda */
        .filters-toolbar {
            background: #ffffff;
            border-radius: 12px;
            padding: 0.75rem 1rem;
            margin-bottom: 1.25rem;
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            gap: 0.85rem;
            border: 1px solid #e2e8f0;
            box-shadow: 0 1px 4px rgba(0,0,0,0.03);
        }

        .filters-left {
            display: flex;
            align-items: center;
            gap: 0.75rem;
            flex: 1;
            min-width: 280px;
        }

        .search-box {
            position: relative;
            flex: 1;
            max-width: 480px;
        }

        .search-box i {
            position: absolute;
            left: 0.85rem;
            top: 50%;
            transform: translateY(-50%);
            color: #94a3b8;
            font-size: 0.85rem;
        }

        .search-box input {
            width: 100%;
            background: #f8fafc;
            border: 1.5px solid #cbd5e1;
            border-radius: 8px;
            padding: 0.48rem 0.85rem 0.48rem 2.25rem;
            font-size: 0.84rem;
            font-family: inherit;
            color: #0f172a;
            outline: none;
            transition: all 0.15s ease;
        }

        .search-box input:focus {
            background: #ffffff;
            border-color: #0284c7;
            box-shadow: 0 0 0 3px rgba(2, 132, 199, 0.12);
        }

        .filter-area-select {
            background: #f8fafc;
            border: 1.5px solid #cbd5e1;
            border-radius: 8px;
            padding: 0.48rem 0.75rem;
            font-size: 0.82rem;
            font-weight: 500;
            color: #334155;
            outline: none;
            cursor: pointer;
            font-family: inherit;
        }

        .filter-area-select:focus {
            border-color: #0284c7;
            background: #ffffff;
        }

        .counter-badge {
            font-size: 0.78rem;
            color: #64748b;
            font-weight: 600;
            white-space: nowrap;
        }

        /* Cuadrícula de Servicios Limpia y Ordenada */
        .services-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(340px, 1fr));
            gap: 1.15rem;
        }

        .card-servicio {
            background: #ffffff;
            border-radius: 12px;
            border: 1.5px solid #e2e8f0;
            padding: 1.15rem 1.25rem;
            box-shadow: 0 2px 6px rgba(0,0,0,0.02);
            transition: transform 0.15s ease, box-shadow 0.15s ease, border-color 0.15s ease;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }

        .card-servicio:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 18px rgba(0, 51, 102, 0.08);
            border-color: #0284c7;
        }

        .card-top-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 0.5rem;
            margin-bottom: 0.65rem;
        }

        .badge-area {
            font-size: 0.68rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.04em;
            color: #0369a1;
            background: #e0f2fe;
            padding: 0.2rem 0.55rem;
            border-radius: 6px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
            max-width: 60%;
        }

        /* Estado del rol: limpio y sin repetir el mes */
        .status-pill {
            font-size: 0.7rem;
            font-weight: 600;
            padding: 0.2rem 0.55rem;
            border-radius: 20px;
            display: inline-flex;
            align-items: center;
            gap: 0.3rem;
            white-space: nowrap;
        }

        .status-saved {
            background: #dcfce7;
            color: #15803d;
            border: 1px solid #bbf7d0;
        }

        .status-editing {
            background: #e0f2fe;
            color: #0369a1;
            border: 1px solid #bae6fd;
        }

        .status-empty {
            background: #f1f5f9;
            color: #64748b;
            border: 1px solid #e2e8f0;
        }

        .card-title {
            font-size: 0.95rem;
            font-weight: 700;
            color: #003366;
            margin: 0 0 0.85rem 0;
            line-height: 1.35;
            min-height: 2.6rem;
            display: flex;
            align-items: center;
        }

        .card-info-table {
            background: #f8fafc;
            border: 1px solid #f1f5f9;
            border-radius: 8px;
            padding: 0.55rem 0.75rem;
            margin-bottom: 0.95rem;
            display: flex;
            flex-direction: column;
            gap: 0.35rem;
        }

        .info-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            font-size: 0.78rem;
        }

        .info-lbl {
            color: #64748b;
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 0.4rem;
        }

        .info-lbl i {
            color: #94a3b8;
            font-size: 0.74rem;
        }

        .info-val {
            color: #0f172a;
            font-weight: 600;
            text-align: right;
            max-width: 60%;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .info-val.supervisor-assigned {
            color: #004884;
        }

        .info-val.supervisor-empty {
            color: #94a3b8;
            font-weight: 500;
            font-style: italic;
        }

        .btn-open-turnos {
            background: #004884;
            color: #ffffff;
            text-decoration: none;
            padding: 0.6rem 1rem;
            border-radius: 8px;
            font-weight: 600;
            font-size: 0.82rem;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.45rem;
            transition: background 0.15s ease;
            text-align: center;
        }

        .btn-open-turnos:hover {
            background: #002d5a;
            color: #ffffff;
        }
    </style>
</head>
<body>
<div class="sg-shell">

    <jsp:include page="menu_lateral.jsp">
        <jsp:param name="activo" value="turnos"/>
    </jsp:include>

    <div class="sg-main">

                        <!-- Topbar institucional estandarizada -->
        <header class="top-inst-bar">
            <div class="top-inst-left">
                <img src="${pageContext.request.contextPath}/img/logo_inen_header.png" alt="INEN" class="top-inst-logo">
                <div class="top-inst-titles">
                    <div class="t1">INSTITUTO NACIONAL DE ENFERMEDADES NEOPLÁSICAS</div>
                    <div class="t2">DEPARTAMENTO DE ENFERMERÍA</div>
                    <div class="t3">Av. Angamos Este 2520, Surquillo 15038 · Sistema SIGPE-INEN</div>
                </div>
            </div>
            <div class="top-inst-user">
                <div class="top-inst-user-badge">
                    <div class="top-inst-avatar">
                        <i class="fa fa-user"></i>
                    </div>
                    <div style="display:flex; flex-direction:column; line-height:1.2;">
                        <span class="user-name"><c:out value="${sessionScope.nombreCompleto != null ? sessionScope.nombreCompleto : 'Personal INEN'}"/></span>
                        <span class="user-role"><c:out value="${sessionScope.rol != null ? sessionScope.rol : 'PERSONAL'}"/></span>
                    </div>
                </div>
                <a href="Controlador?accion=logout" class="top-inst-logout" title="Cerrar sesión">
                    <i class="fa fa-sign-out-alt"></i>
                    <span>Cerrar sesión</span>
                </a>
            </div>
        </header>

        <div class="services-container">

            <!-- ENCABEZADO EJECUTIVO COMPACTO (Sin banner gigante ni usuario duplicado) -->
            <div class="page-header-row">
                <div class="page-header-left">
                    <h1 class="page-title">
                        <i class="fa fa-calendar-alt"></i> Roles de Turnos por Servicio
                    </h1>
                    <span class="badge-total-services">
                        <i class="fa fa-hospital"></i> ${listaServiciosResumen.size()} Servicios hospitalarios
                    </span>
                </div>

                <div class="page-header-right" style="display: flex; align-items: center; gap: 0.65rem; flex-wrap: wrap;">
                    <c:if test="${esAlcanceGlobal}">
                        <a href="Controlador?accion=rolconsolidado&anio=${anio != null ? anio : 2026}&mes=${mes != null ? mes : 12}"
                           style="background: #0b4f8a; color: #ffffff; text-decoration: none; padding: 0.5rem 1rem; border-radius: 9px; font-size: 0.8rem; font-weight: 700; display: inline-flex; align-items: center; gap: 0.45rem; white-space: nowrap; box-shadow: 0 2px 6px rgba(11, 79, 138, 0.18);">
                            <i class="fa fa-layer-group"></i> Rol Consolidado General
                        </a>
                    </c:if>
                    <form action="Controlador" method="GET" style="margin: 0;">
                        <input type="hidden" name="accion" value="servicios">
                        <div class="period-box">
                            <span class="period-lbl"><i class="fa fa-calendar-check" style="color: #0284c7;"></i> Periodo:</span>
                            <select name="mes" id="selMes" onchange="this.form.submit()" class="period-select" title="Seleccionar mes">
                                <option value="1" ${mes == 1 ? 'selected' : ''}>Enero</option>
                                <option value="2" ${mes == 2 ? 'selected' : ''}>Febrero</option>
                                <option value="3" ${mes == 3 ? 'selected' : ''}>Marzo</option>
                                <option value="4" ${mes == 4 ? 'selected' : ''}>Abril</option>
                                <option value="5" ${mes == 5 ? 'selected' : ''}>Mayo</option>
                                <option value="6" ${mes == 6 ? 'selected' : ''}>Junio</option>
                                <option value="7" ${mes == 7 ? 'selected' : ''}>Julio</option>
                                <option value="8" ${mes == 8 ? 'selected' : ''}>Agosto</option>
                                <option value="9" ${mes == 9 ? 'selected' : ''}>Setiembre</option>
                                <option value="10" ${mes == 10 ? 'selected' : ''}>Octubre</option>
                                <option value="11" ${mes == 11 ? 'selected' : ''}>Noviembre</option>
                                <option value="12" ${mes == null || mes == 12 ? 'selected' : ''}>Diciembre</option>
                            </select>
                            <select name="anio" id="selAnio" onchange="this.form.submit()" class="period-select" title="Seleccionar año">
                                <option value="2025" ${anio == 2025 ? 'selected' : ''}>2025</option>
                                <option value="2026" ${anio == null || anio == 2026 ? 'selected' : ''}>2026</option>
                                <option value="2027" ${anio == 2027 ? 'selected' : ''}>2027</option>
                            </select>
                        </div>
                    </form>
                </div>
            </div>

            <!-- BARRA DE FILTROS Y BÚSQUEDA RÁPIDA -->
            <div class="filters-toolbar">
                <div class="filters-left">
                    <div class="search-box">
                        <i class="fa fa-search"></i>
                        <input type="text" id="inputBuscarServicio" placeholder="Buscar por nombre de servicio (ej. UCI, 4to Piso, Emergencia)..." onkeyup="filtrarServicios();">
                    </div>
                    <select id="selectFiltroArea" class="filter-area-select" onchange="filtrarServicios();" title="Filtrar por Área">
                        <option value="">Todas las Áreas</option>
                        <option value="quirúrgica">Área Quirúrgica</option>
                        <option value="hospitalaria">Área Hospitalaria</option>
                        <option value="crítico">Paciente Crítico / UCI</option>
                        <option value="pediatría">Pediatría</option>
                        <option value="dotación">Dirección y Dotación</option>
                    </select>
                </div>
                <div class="counter-badge" id="lblContador">
                    Mostrando <strong>${listaServiciosResumen.size()}</strong> de ${listaServiciosResumen.size()} servicios
                </div>
            </div>

            <!-- CUADRÍCULA DE SERVICIOS -->
            <div class="services-grid" id="contenedorServicios">
                <c:forEach var="item" items="${listaServiciosResumen}">
                    <div class="card-servicio" 
                         data-nombre="${item.nombre.toLowerCase()}" 
                         data-area="${item.area.toLowerCase()}">
                        
                        <div>
                            <!-- Fila superior: Área y Estado limpio -->
                            <div class="card-top-row">
                                <span class="badge-area" title="${item.area}"><c:out value="${item.area}"/></span>
                                <c:choose>
                                    <c:when test="${item.estadoRol == 'BLOQUEADO'}">
                                        <span class="status-pill status-saved"><i class="fa fa-lock"></i> Guardado</span>
                                    </c:when>
                                    <c:when test="${item.totalPersonal > 0}">
                                        <span class="status-pill status-editing"><i class="fa fa-circle" style="font-size: 0.55rem;"></i> En edición</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="status-pill status-empty"><i class="fa fa-minus-circle"></i> Sin personal</span>
                                    </c:otherwise>
                                </c:choose>
                            </div>

                            <!-- Nombre del Servicio -->
                            <h3 class="card-title" title="${item.nombre}"><c:out value="${item.nombre}"/></h3>

                            <!-- Información ordenada y esencial -->
                            <div class="card-info-table">
                                <div class="info-row">
                                    <span class="info-lbl"><i class="fa fa-users"></i> Personal:</span>
                                    <span class="info-val">
                                        ${item.totalPersonal} asignados
                                        <c:if test="${item.totalFaltantes > 0}">
                                            <span style="color:#7c3aed; font-size:0.72rem;">(+${item.totalFaltantes})</span>
                                        </c:if>
                                    </span>
                                </div>
                                <div class="info-row">
                                    <span class="info-lbl"><i class="fa fa-user-tie"></i> Supervisora:</span>
                                    <span class="info-val ${item.supervisora == 'POR ASIGNAR' ? 'supervisor-empty' : 'supervisor-assigned'}" title="${item.supervisora}">
                                        <c:out value="${item.supervisora}"/>
                                    </span>
                                </div>
                            </div>
                        </div>

                        <!-- Botón directo de acción -->
                        <a href="Controlador?accion=turnos&idServicio=${item.idServicio}&mes=${mes != null ? mes : 12}&anio=${anio != null ? anio : 2026}" 
                           class="btn-open-turnos">
                            <i class="fa fa-calendar-alt"></i> Abrir Rol de Turnos
                        </a>
                    </div>
                </c:forEach>
            </div>

        </div>
    </div>
</div>

<script>
    function filtrarServicios() {
        var query = document.getElementById('inputBuscarServicio').value.toLowerCase().trim();
        var areaFiltro = document.getElementById('selectFiltroArea').value.toLowerCase().trim();
        var cards = document.querySelectorAll('.card-servicio');
        var visibles = 0;

        cards.forEach(function(card) {
            var nombre = card.getAttribute('data-nombre') || '';
            var area = card.getAttribute('data-area') || '';

            var coincideNombre = (query === '' || nombre.indexOf(query) >= 0);
            var coincideArea = (areaFiltro === '' || area.indexOf(areaFiltro) >= 0);

            if (coincideNombre && coincideArea) {
                card.style.display = 'flex';
                visibles++;
            } else {
                card.style.display = 'none';
            }
        });

        var lbl = document.getElementById('lblContador');
        if (lbl) {
            lbl.innerHTML = 'Mostrando <strong>' + visibles + '</strong> de ' + cards.length + ' servicios';
        }
    }
</script>
</body>
</html>
