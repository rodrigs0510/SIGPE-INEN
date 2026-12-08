<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Rol de Turnos Consolidado General | SIGPE-INEN</title>
    <link href="css/sigpe.css?v=6" rel="stylesheet" type="text/css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        html, body {
            width: 100%;
            height: 100%;
            margin: 0;
            padding: 0;
            overflow: hidden !important;
            font-family: 'Poppins', 'Segoe UI', -apple-system, BlinkMacSystemFont, Roboto, sans-serif;
            background-color: #f8fafc;
            color: #0f172a;
        }
        .dashboard-layout {
            display: flex;
            height: 100vh;
            width: 100% !important;
            overflow: hidden !important;
        }
        .main-view-container {
            flex: 1;
            height: 100vh;
            min-width: 0 !important;
            display: flex;
            flex-direction: column;
            overflow-y: auto !important;
            overflow-x: hidden !important;
            background-color: #f8fafc;
        }
        .main-view-content {
            width: 100%;
            max-width: 1560px;
            margin: 0 auto;
            padding: 1.25rem 1.5rem 2.5rem 1.5rem;
            box-sizing: border-box;
        }

        .cons-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 1rem;
            flex-wrap: wrap;
            margin-bottom: 1rem;
        }
        .cons-title-wrap {
            display: flex;
            align-items: center;
            gap: 0.85rem;
        }
        .cons-icon {
            width: 44px;
            height: 44px;
            border-radius: 12px;
            background: #eff6ff;
            border: 1px solid #bfdbfe;
            color: #0b4f8a;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.2rem;
            flex-shrink: 0;
        }
        .cons-title-wrap h2 {
            margin: 0;
            font-size: 1.25rem;
            font-weight: 800;
            color: #0f172a;
        }
        .cons-title-wrap small {
            color: #64748b;
            font-size: 0.79rem;
            font-weight: 500;
        }

        .cons-actions {
            display: flex;
            align-items: center;
            gap: 0.55rem;
            flex-wrap: wrap;
        }
        .btn-cons-sec {
            background: #ffffff;
            color: #334155;
            border: 1px solid #cbd5e1;
            text-decoration: none;
            padding: 0.5rem 0.9rem;
            border-radius: 9px;
            font-size: 0.79rem;
            font-weight: 700;
            font-family: inherit;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.4rem;
        }
        .btn-cons-sec:hover { background: #f1f5f9; }
        .btn-cons-pri {
            background: #0b4f8a;
            color: #ffffff;
            border: none;
            padding: 0.5rem 0.95rem;
            border-radius: 9px;
            font-size: 0.79rem;
            font-weight: 700;
            font-family: inherit;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.4rem;
        }
        .btn-cons-pri:hover { background: #083b68; }

        /* KPIs compactos */
        .kpi-strip {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 0.75rem;
            margin-bottom: 1rem;
        }
        .kpi-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 0.75rem 1rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            text-decoration: none;
            color: inherit;
            transition: all 0.15s;
        }
        .kpi-card:hover {
            border-color: #93c5fd;
            box-shadow: 0 3px 10px rgba(2, 132, 199, 0.08);
        }
        .kpi-lbl {
            font-size: 0.71rem;
            font-weight: 700;
            color: #64748b;
            text-transform: uppercase;
        }
        .kpi-val {
            font-size: 1.35rem;
            font-weight: 800;
            color: #0f172a;
            line-height: 1.15;
            margin-top: 2px;
        }
        .kpi-ico {
            width: 38px;
            height: 38px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1rem;
        }

        /* Alerta de Faltantes por Servicio */
        .faltantes-strip {
            background: #fffbeb;
            border: 1px solid #fde68a;
            border-left: 4px solid #d97706;
            border-radius: 11px;
            padding: 0.7rem 1rem;
            margin-bottom: 1rem;
            display: flex;
            align-items: center;
            gap: 0.75rem;
            flex-wrap: wrap;
        }
        .faltante-chip {
            background: #ffffff;
            border: 1px solid #fcd34d;
            color: #92400e;
            padding: 0.18rem 0.6rem;
            border-radius: 20px;
            font-size: 0.72rem;
            font-weight: 700;
            display: inline-flex;
            align-items: center;
            gap: 0.35rem;
        }

        /* Barra de filtros totales */
        .cons-filters-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 13px;
            padding: 0.85rem 1rem;
            margin-bottom: 1rem;
            display: flex;
            align-items: flex-end;
            gap: 0.7rem;
            flex-wrap: wrap;
        }
        .cf-group {
            display: flex;
            flex-direction: column;
            gap: 0.22rem;
            min-width: 130px;
        }
        .cf-group label {
            font-size: 0.67rem;
            font-weight: 700;
            color: #64748b;
            text-transform: uppercase;
        }
        .cf-select, .cf-input {
            height: 36px;
            border-radius: 8px;
            border: 1px solid #cbd5e1;
            background: #f8fafc;
            padding: 0 0.65rem;
            font-size: 0.78rem;
            font-weight: 600;
            font-family: inherit;
            color: #0f172a;
            outline: none;
        }
        .cf-select:focus, .cf-input:focus {
            background: #ffffff;
            border-color: #0284c7;
        }

        /* Matriz Consolidada (replica Excel INEN) */
        .matrix-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 13px;
            overflow: hidden;
            box-shadow: 0 2px 10px rgba(15, 23, 42, 0.03);
        }
        .matrix-scroll {
            width: 100%;
            overflow-x: auto;
            max-height: 68vh;
            overflow-y: auto;
        }
        .matrix-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
            font-size: 0.72rem;
        }
        .matrix-table th, .matrix-table td {
            border-right: 1px solid #e2e8f0;
            border-bottom: 1px solid #e2e8f0;
            padding: 0.35rem 0.4rem;
            white-space: nowrap;
            text-align: center;
        }
        .matrix-table thead th {
            position: sticky;
            top: 0;
            background: #0b4f8a;
            color: #ffffff;
            font-weight: 700;
            z-index: 5;
        }
        .matrix-table thead tr.row-tot-dia th {
            top: 32px;
            background: #e0f2fe;
            color: #0369a1;
            font-size: 0.7rem;
            z-index: 4;
        }
        .matrix-table thead tr.row-tot-noche th {
            top: 58px;
            background: #ede9fe;
            color: #5b21b6;
            font-size: 0.7rem;
            z-index: 4;
        }
        .matrix-table td.col-srv {
            text-align: left;
            font-weight: 700;
            color: #0b4f8a;
            background: #f8fafc;
            max-width: 190px;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .matrix-table td.col-srv a {
            color: #0b4f8a;
            text-decoration: none;
        }
        .matrix-table td.col-srv a:hover {
            text-decoration: underline;
            color: #0284c7;
        }
        .matrix-table td.col-nom {
            text-align: left;
            font-weight: 600;
            color: #0f172a;
            max-width: 220px;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .matrix-table tr.fila-faltante td {
            background: #fef2f2 !important;
        }

        .cond-badge {
            display: inline-block;
            min-width: 22px;
            padding: 0.08rem 0.35rem;
            border-radius: 5px;
            font-weight: 800;
            font-size: 0.68rem;
        }
        .cond-N { background: #dbeafe; color: #1d4ed8; }
        .cond-C { background: #e0f2fe; color: #0369a1; }
        .cond-T { background: #ffedd5; color: #c2410c; }
        .cond-F { background: #fee2e2; color: #dc2626; }

        .cell-t {
            min-width: 28px;
            font-weight: 700;
            font-size: 0.7rem;
        }
        .t-DIURNA { background: #eff6ff; color: #1e40af; }
        .t-NOCTURNA { background: #f3e8ff; color: #6b21a8; }
        .t-AUSENTISMO { background: #fef3c7; color: #b45309; }
        .t-ADMINISTRATIVO { background: #dcfce7; color: #166534; }
        .wk-sab { background: #f1f5f9; }
        .wk-dom, .wk-fer { background: #fef2f2; }

        @media (max-width: 960px) {
            .main-view-content { padding: 0.9rem 0.8rem 2rem 0.8rem; }
            .kpi-strip { grid-template-columns: repeat(2, 1fr); }
            .cf-group { flex: 1 1 140px; }
        }
        @media print {
            .sg-sidebar, .top-inst-bar, .cons-actions, .cons-filters-card { display: none !important; }
            .main-view-container { height: auto !important; overflow: visible !important; }
            .matrix-scroll { max-height: none !important; overflow: visible !important; }
        }
    </style>
</head>
<body>
    <div class="dashboard-layout">
        <jsp:include page="menu_lateral.jsp">
            <jsp:param name="activo" value="turnos"/>
        </jsp:include>

        <div class="main-view-container">
            <header class="top-inst-bar">
                <div class="top-inst-left">
                    <img src="${pageContext.request.contextPath}/img/logo_inen_header.png" alt="Logo INEN" class="top-inst-logo">
                    <div class="top-inst-titles">
                        <div class="t1">INSTITUTO NACIONAL DE ENFERMEDADES NEOPLÁSICAS</div>
                        <div class="t2">DEPARTAMENTO DE ENFERMERÍA</div>
                        <div class="t3">Av. Angamos Este 2520, Surquillo 15038 · Sistema SIGPE-INEN</div>
                    </div>
                </div>
            </header>

            <main class="main-view-content">
                <div class="cons-header">
                    <div class="cons-title-wrap">
                        <div class="cons-icon"><i class="fa fa-layer-group"></i></div>
                        <div>
                            <h2>Rol de Turnos Consolidado General</h2>
                            <small>${nombreMesActual} ${anioActual} · Todos los servicios del Departamento en una sola vista</small>
                        </div>
                    </div>
                    <div class="cons-actions">
                        <a href="Controlador?accion=servicios&anio=${anioActual}&mes=${mesActual}" class="btn-cons-sec">
                            <i class="fa fa-arrow-left"></i> Volver a Servicios
                        </a>
                        <button type="button" onclick="window.print()" class="btn-cons-pri">
                            <i class="fa fa-print"></i> Imprimir Consolidado
                        </button>
                    </div>
                </div>

                <!-- Tarjetas KPI Clickeables -->
                <div class="kpi-strip">
                    <a href="Controlador?accion=rolconsolidado&anio=${anioActual}&mes=${mesActual}&cargo=${cargoActual}&filtroRegimen=TODOS&idServicio=${idServicioActual}" class="kpi-card">
                        <div>
                            <div class="kpi-lbl">Total en Vista</div>
                            <div class="kpi-val">${filasConsolidadas.size()}</div>
                        </div>
                        <div class="kpi-ico" style="background:#eff6ff; color:#0b4f8a;"><i class="fa fa-users"></i></div>
                    </a>
                    <a href="Controlador?accion=rolconsolidado&anio=${anioActual}&mes=${mesActual}&cargo=${cargoActual}&filtroRegimen=TERCEROS&idServicio=${idServicioActual}" class="kpi-card">
                        <div>
                            <div class="kpi-lbl">Personal Terceros (T)</div>
                            <div class="kpi-val" style="color:#c2410c;">${totalTerceros}</div>
                        </div>
                        <div class="kpi-ico" style="background:#ffedd5; color:#c2410c;"><i class="fa fa-id-badge"></i></div>
                    </a>
                    <a href="Controlador?accion=rolconsolidado&anio=${anioActual}&mes=${mesActual}&cargo=${cargoActual}&filtroRegimen=FALTANTE&idServicio=${idServicioActual}" class="kpi-card">
                        <div>
                            <div class="kpi-lbl">Faltantes / Brechas (F)</div>
                            <div class="kpi-val" style="color:#dc2626;">${totalFaltantes}</div>
                        </div>
                        <div class="kpi-ico" style="background:#fee2e2; color:#dc2626;"><i class="fa fa-triangle-exclamation"></i></div>
                    </a>
                    <div class="kpi-card">
                        <div>
                            <div class="kpi-lbl">Servicios con Personal</div>
                            <div class="kpi-val" style="color:#0284c7;">${totalServiciosEnVista}</div>
                        </div>
                        <div class="kpi-ico" style="background:#e0f2fe; color:#0284c7;"><i class="fa fa-hospital"></i></div>
                    </div>
                </div>

                <!-- Desglose rápido de Faltantes por Servicio -->
                <c:if test="${not empty faltantesPorServicio}">
                    <div class="faltantes-strip">
                        <strong style="font-size: 0.77rem; color: #92400e; display: inline-flex; align-items: center; gap: 0.35rem;">
                            <i class="fa fa-triangle-exclamation"></i> Faltantes detectados por servicio:
                        </strong>
                        <c:forEach items="${faltantesPorServicio}" var="entry">
                            <span class="faltante-chip">
                                ${entry.key}: <strong>${entry.value}</strong>
                            </span>
                        </c:forEach>
                    </div>
                </c:if>

                <!-- Filtros Totales (Mes, Año, Grupo, Condición / Terceros / Faltantes, Servicio y Buscador) -->
                <form action="Controlador" method="GET" class="cons-filters-card">
                    <input type="hidden" name="accion" value="rolconsolidado">

                    <div class="cf-group">
                        <label>Mes</label>
                        <select name="mes" class="cf-select" onchange="this.form.submit()">
                            <option value="1" ${mesActual == 1 ? 'selected' : ''}>Enero</option>
                            <option value="2" ${mesActual == 2 ? 'selected' : ''}>Febrero</option>
                            <option value="3" ${mesActual == 3 ? 'selected' : ''}>Marzo</option>
                            <option value="4" ${mesActual == 4 ? 'selected' : ''}>Abril</option>
                            <option value="5" ${mesActual == 5 ? 'selected' : ''}>Mayo</option>
                            <option value="6" ${mesActual == 6 ? 'selected' : ''}>Junio</option>
                            <option value="7" ${mesActual == 7 ? 'selected' : ''}>Julio</option>
                            <option value="8" ${mesActual == 8 ? 'selected' : ''}>Agosto</option>
                            <option value="9" ${mesActual == 9 ? 'selected' : ''}>Setiembre</option>
                            <option value="10" ${mesActual == 10 ? 'selected' : ''}>Octubre</option>
                            <option value="11" ${mesActual == 11 ? 'selected' : ''}>Noviembre</option>
                            <option value="12" ${mesActual == 12 ? 'selected' : ''}>Diciembre</option>
                        </select>
                    </div>

                    <div class="cf-group" style="min-width: 95px;">
                        <label>Año</label>
                        <select name="anio" class="cf-select" onchange="this.form.submit()">
                            <option value="2025" ${anioActual == 2025 ? 'selected' : ''}>2025</option>
                            <option value="2026" ${anioActual == 2026 ? 'selected' : ''}>2026</option>
                            <option value="2027" ${anioActual == 2027 ? 'selected' : ''}>2027</option>
                        </select>
                    </div>

                    <div class="cf-group" style="min-width: 170px;">
                        <label>Grupo Ocupacional</label>
                        <select name="cargo" class="cf-select" onchange="this.form.submit()">
                            <option value="TODOS" ${cargoActual == 'TODOS' ? 'selected' : ''}>Todos (Lic. y Téc.)</option>
                            <option value="ENFERMERA/O" ${cargoActual == 'ENFERMERA/O' ? 'selected' : ''}>Licenciadas/os en Enfermería</option>
                            <option value="TECNICA/O EN ENFERMERIA" ${cargoActual == 'TECNICA/O EN ENFERMERIA' ? 'selected' : ''}>Técnicas/os en Enfermería</option>
                        </select>
                    </div>

                    <div class="cf-group" style="min-width: 170px;">
                        <label>Filtrar Condición</label>
                        <select name="filtroRegimen" class="cf-select" onchange="this.form.submit()">
                            <option value="TODOS" ${filtroRegimenActual == 'TODOS' ? 'selected' : ''}>TODOS</option>
                            <option value="TERCEROS" ${filtroRegimenActual == 'TERCEROS' ? 'selected' : ''}>SOLO TERCEROS (T)</option>
                            <option value="FALTANTE" ${filtroRegimenActual == 'FALTANTE' ? 'selected' : ''}>SOLO FALTANTES (F)</option>
                            <option value="CAS" ${filtroRegimenActual == 'CAS' ? 'selected' : ''}>SOLO CAS (C)</option>
                            <option value="NOMBRADO" ${filtroRegimenActual == 'NOMBRADO' ? 'selected' : ''}>SOLO NOMBRADOS (N)</option>
                        </select>
                    </div>

                    <div class="cf-group" style="min-width: 190px;">
                        <label>Servicio</label>
                        <select name="idServicio" class="cf-select" onchange="this.form.submit()">
                            <option value="0">Todos los servicios</option>
                            <c:forEach items="${listaServicios}" var="srv">
                                <option value="${srv.idServicio}" ${idServicioActual == srv.idServicio ? 'selected' : ''}>${srv.nombre}</option>
                            </c:forEach>
                        </select>
                    </div>

                    <div class="cf-group" style="flex: 1; min-width: 190px;">
                        <label>Búsqueda rápida</label>
                        <input type="text" id="buscarConsolidado" class="cf-input" placeholder="Filtrar colaborador o servicio..." oninput="filtrarConsolidadoVivo()">
                    </div>
                </form>

                <!-- Matriz Maestra Consolidada -->
                <div class="matrix-card">
                    <div class="matrix-scroll">
                        <table class="matrix-table" id="tablaConsolidada">
                            <thead>
                                <tr>
                                    <th>N°</th>
                                    <th style="text-align:left;">SERVICIO</th>
                                    <th style="text-align:left;">APELLIDOS Y NOMBRES</th>
                                    <th>COND</th>
                                    <th>HRS</th>
                                    <th>D / N</th>
                                    <c:forEach begin="1" end="${diasEnMes}" var="d">
                                        <th>
                                            <div style="font-size:0.62rem; opacity:0.85;">${letrasDias[d]}</div>
                                            <div>${d}</div>
                                        </th>
                                    </c:forEach>
                                </tr>
                                <tr class="row-tot-dia">
                                    <th colspan="6" style="text-align:right; padding-right:0.75rem;">TOTAL GUARDIAS DÍA &rarr;</th>
                                    <c:forEach begin="1" end="${diasEnMes}" var="d">
                                        <th>${totalesDiurnos[d]}</th>
                                    </c:forEach>
                                </tr>
                                <tr class="row-tot-noche">
                                    <th colspan="6" style="text-align:right; padding-right:0.75rem;">TOTAL GUARDIAS NOCHE &rarr;</th>
                                    <c:forEach begin="1" end="${diasEnMes}" var="d">
                                        <th>${totalesNocturnos[d]}</th>
                                    </c:forEach>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${filasConsolidadas}" var="f">
                                    <tr class="fila-cons ${f.faltante ? 'fila-faltante' : ''}">
                                        <td style="font-weight:700; color:#64748b;">${f.numeroFila}</td>
                                        <td class="col-srv" title="Abrir editor de ${f.nombreServicio}">
                                            <a href="Controlador?accion=turnos&idServicio=${f.idServicio}&anio=${anioActual}&mes=${mesActual}">
                                                <i class="fa fa-hospital" style="color:#0284c7; font-size:0.68rem;"></i> ${f.nombreServicio}
                                            </a>
                                        </td>
                                        <td class="col-nom" title="${f.apellidosNombres}">
                                            ${f.apellidosNombres}
                                            <c:if test="${f.esSupervisora}">
                                                <span style="background:#f3e8ff; color:#6b21a8; font-size:0.62rem; font-weight:800; padding:0.06rem 0.35rem; border-radius:4px; margin-left:4px;">SUP I</span>
                                            </c:if>
                                        </td>
                                        <td>
                                            <span class="cond-badge cond-${f.tipoLetra}">${f.tipoLetra}</span>
                                        </td>
                                        <td style="font-weight:700; color:#0b4f8a;">
                                            <fmt:formatNumber value="${f.totalHoras}" maxFractionDigits="1"/>
                                        </td>
                                        <td style="font-weight:700; color:#334155;">
                                            ${f.totalDiurnos} / ${f.totalNocturnos}
                                        </td>
                                        <c:forEach begin="1" end="${diasEnMes}" var="d">
                                            <c:set var="cod" value="${f.codigosPorDia[d]}"/>
                                            <c:set var="tg" value="${f.tiposGuardiaPorDia[d]}"/>
                                            <td class="cell-t ${not empty cod ? 't-'.concat(tg) : clasesDia[d]}">
                                                ${cod}
                                            </td>
                                        </c:forEach>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty filasConsolidadas}">
                                    <tr>
                                        <td colspan="${6 + diasEnMes}" style="padding: 2.5rem 1rem; text-align: center; color: #64748b; font-size: 0.85rem;">
                                            No hay registros programados que coincidan con el filtro seleccionado.
                                        </td>
                                    </tr>
                                </c:if>
                            </tbody>
                        </table>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <script>
        function filtrarConsolidadoVivo() {
            const q = (document.getElementById('buscarConsolidado').value || '').toLowerCase().trim();
            document.querySelectorAll('#tablaConsolidada tbody tr.fila-cons').forEach(function(tr) {
                const txt = (tr.innerText || '').toLowerCase();
                tr.style.display = (!q || txt.indexOf(q) !== -1) ? '' : 'none';
            });
        }
    </script>
</body>
</html>
