<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Consulta y Reloj de Marcaje | SIGPE-INEN</title>
    <link href="css/sigpe.css?v=6" rel="stylesheet" type="text/css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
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
            max-width: 1380px;
            margin: 0 auto;
            padding: 1.35rem 2rem 3rem 2rem;
            box-sizing: border-box;
        }

        .mc-page-head {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 1rem;
            flex-wrap: wrap;
            margin-bottom: 1rem;
        }
        .mc-title-group {
            display: flex;
            align-items: center;
            gap: 0.8rem;
        }
        .mc-title-icon {
            width: 42px;
            height: 42px;
            border-radius: 11px;
            background: #eff6ff;
            border: 1px solid #bfdbfe;
            color: #0b4f8a;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.15rem;
            flex-shrink: 0;
        }
        .mc-title-group h2 {
            margin: 0;
            font-size: 1.28rem;
            font-weight: 800;
            color: #0f172a;
        }
        .mc-title-group small {
            color: #64748b;
            font-size: 0.79rem;
            font-weight: 500;
        }

        /* Tarjeta estilo Consulta Marcaje INEN */
        .mc-card {
            background: #ffffff;
            border: 1px solid #cbd5e1;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 2px 10px rgba(15, 23, 42, 0.04);
        }
        .mc-card-banner {
            background: #1b4f9c;
            color: #ffffff;
            padding: 0.65rem 1.15rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            font-size: 0.88rem;
            font-weight: 700;
            gap: 0.5rem;
            flex-wrap: wrap;
        }
        .mc-tabs-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 0.6rem 1.15rem 0 1.15rem;
            border-bottom: 1px solid #e2e8f0;
            background: #f8fafc;
            gap: 0.75rem;
            flex-wrap: wrap;
        }
        .mc-tabs-left {
            display: flex;
            gap: 0.35rem;
            flex-wrap: wrap;
        }
        .mc-tab-btn {
            padding: 0.5rem 1rem;
            font-size: 0.8rem;
            font-weight: 700;
            font-family: inherit;
            color: #64748b;
            background: transparent;
            border: 1px solid transparent;
            border-bottom: none;
            border-radius: 8px 8px 0 0;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.4rem;
            margin-bottom: -1px;
        }
        .mc-tab-btn.active {
            color: #0b4f8a;
            background: #ffffff;
            border-color: #e2e8f0;
            border-bottom: 2px solid #ffffff;
        }
        .mc-refresh-wrap {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            padding-bottom: 0.45rem;
        }
        .btn-mc-refresh {
            background: #0284c7;
            color: #ffffff;
            border: none;
            width: 32px;
            height: 32px;
            border-radius: 6px;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
        }

        .mc-body {
            padding: 1.1rem 1.2rem 1.35rem 1.2rem;
        }
        .mc-pane { display: none; }
        .mc-pane.active { display: block; }

        /* Barra rápida de Marcación Personal de HOY arriba de la Tarjeta */
        .quick-punch-bar {
            background: linear-gradient(135deg, #f0f9ff 0%, #ffffff 100%);
            border: 1px solid #bae6fd;
            border-radius: 11px;
            padding: 0.85rem 1.1rem;
            margin-bottom: 1rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 1rem;
            flex-wrap: wrap;
        }
        .qp-clock-badge {
            background: #0b4f8a;
            color: #ffffff;
            padding: 0.4rem 0.85rem;
            border-radius: 9px;
            font-family: 'Segoe UI', monospace;
            font-size: 1.05rem;
            font-weight: 800;
            letter-spacing: 0.04em;
        }
        .btn-punch-in {
            background: #16a34a;
            color: #ffffff;
            border: none;
            height: 38px;
            padding: 0 1.05rem;
            border-radius: 8px;
            font-size: 0.8rem;
            font-weight: 700;
            font-family: inherit;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.4rem;
            transition: all 0.15s;
        }
        .btn-punch-in:hover { background: #15803d; }
        .btn-punch-out {
            background: #0284c7;
            color: #ffffff;
            border: none;
            height: 38px;
            padding: 0 1.05rem;
            border-radius: 8px;
            font-size: 0.8rem;
            font-weight: 700;
            font-family: inherit;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.4rem;
            transition: all 0.15s;
        }
        .btn-punch-out:hover { background: #0369a1; }

        /* =========================================================
           PESTAÑA RELOJ BIOMÉTRICO DIGITAL (TERMINAL POR DNI/CÓDIGO)
           ========================================================= */
        .kiosk-grid {
            display: grid;
            grid-template-columns: 1fr 1.15fr;
            gap: 1.2rem;
            align-items: start;
        }
        .kiosk-clock-card {
            background: linear-gradient(145deg, #0b4f8a 0%, #003366 100%);
            color: #ffffff;
            border-radius: 14px;
            padding: 1.4rem;
            box-shadow: 0 8px 24px rgba(11, 79, 138, 0.18);
        }
        .kiosk-big-time {
            font-family: 'Segoe UI', monospace;
            font-size: 2.55rem;
            font-weight: 800;
            letter-spacing: 0.04em;
            line-height: 1.1;
            margin: 0.35rem 0 0.2rem 0;
        }
        .kiosk-date-str {
            font-size: 0.83rem;
            color: #bae6fd;
            font-weight: 600;
            margin-bottom: 1.1rem;
        }
        .kiosk-input-box {
            background: rgba(255, 255, 255, 0.12);
            border: 1px solid rgba(255, 255, 255, 0.28);
            border-radius: 11px;
            padding: 0.95rem;
        }
        .kiosk-search-row {
            display: flex;
            gap: 0.5rem;
        }
        .kiosk-input {
            flex: 1;
            height: 42px;
            border-radius: 8px;
            border: none;
            padding: 0 0.9rem;
            font-size: 0.92rem;
            font-weight: 700;
            font-family: inherit;
            color: #0f172a;
            outline: none;
        }
        .btn-kiosk-find {
            background: #38bdf8;
            color: #0f172a;
            border: none;
            border-radius: 8px;
            padding: 0 1rem;
            font-size: 0.82rem;
            font-weight: 800;
            font-family: inherit;
            cursor: pointer;
            white-space: nowrap;
        }
        .btn-kiosk-find:hover { background: #7dd3fc; }

        .kiosk-worker-result {
            background: #ffffff;
            color: #0f172a;
            border-radius: 11px;
            padding: 1rem;
            margin-top: 0.95rem;
            display: none;
        }
        .kiosk-punch-btns {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 0.6rem;
            margin-top: 0.85rem;
        }
        .kiosk-punch-btns button {
            height: 44px;
            justify-content: center;
            font-size: 0.84rem;
        }

        .feed-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            padding: 1.1rem;
        }

        /* Filtros de Consulta de Tarjeta */
        .mc-filters-row {
            display: flex;
            align-items: flex-end;
            gap: 0.75rem;
            flex-wrap: wrap;
            margin-bottom: 0.95rem;
        }
        .mc-field {
            display: flex;
            flex-direction: column;
            gap: 0.22rem;
            min-width: 145px;
            flex: 1;
            max-width: 240px;
        }
        .mc-field label {
            font-size: 0.74rem;
            font-weight: 700;
            color: #334155;
        }
        .mc-select {
            height: 37px;
            border-radius: 6px;
            border: 1px solid #cbd5e1;
            background: #ffffff;
            padding: 0 0.7rem;
            font-size: 0.8rem;
            font-weight: 600;
            font-family: inherit;
            color: #0f172a;
            outline: none;
        }
        .btn-mc-vis {
            background: #0d6efd;
            color: #ffffff;
            border: none;
            height: 37px;
            padding: 0 1.1rem;
            border-radius: 6px;
            font-size: 0.78rem;
            font-weight: 700;
            font-family: inherit;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.4rem;
        }
        .btn-mc-imp {
            background: #17a2b8;
            color: #ffffff;
            border: none;
            height: 37px;
            padding: 0 1.1rem;
            border-radius: 6px;
            font-size: 0.78rem;
            font-weight: 700;
            font-family: inherit;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.4rem;
        }
        .btn-mc-reg {
            background: #eff6ff;
            color: #0b4f8a;
            border: 1px solid #93c5fd;
            height: 37px;
            padding: 0 0.95rem;
            border-radius: 6px;
            font-size: 0.78rem;
            font-weight: 700;
            font-family: inherit;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.4rem;
            margin-left: auto;
        }

        .mc-summary-bar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 0.6rem;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            padding: 0.6rem 0.9rem;
            margin-bottom: 0.9rem;
            font-size: 0.77rem;
        }
        .mc-pills {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            flex-wrap: wrap;
        }
        .mc-pill {
            padding: 0.16rem 0.6rem;
            border-radius: 20px;
            font-weight: 700;
            font-size: 0.72rem;
        }

        .mc-table-wrap { width: 100%; overflow-x: auto; }
        .mc-table {
            width: 100%;
            border-collapse: collapse;
            text-align: center;
            font-size: 0.76rem;
        }
        .mc-table th {
            background: #ffffff;
            color: #0f172a;
            font-weight: 700;
            padding: 0.55rem 0.6rem;
            border: 1px solid #94a3b8;
            white-space: nowrap;
        }
        .mc-table td {
            padding: 0.34rem 0.55rem;
            border: 1px solid #cbd5e1;
            color: #1e293b;
            white-space: nowrap;
        }
        .mc-table tbody tr.row-libre td { background: #f1f5f9; }
        .mc-table tbody tr.row-hoy td { background: #f0fdf4 !important; font-weight: 700; }
        .mc-table tbody tr:hover td { background: #eff6ff; }
        .mc-falta-txt { color: #dc2626; font-weight: 800; }
        .mc-tard-txt { color: #b45309; font-weight: 700; }
        .mc-lic-txt { color: #0369a1; font-weight: 700; }

        .print-only-header { display: none; }

        .modal-overlay-mc {
            position: fixed;
            inset: 0;
            background: rgba(15, 23, 42, 0.55);
            backdrop-filter: blur(4px);
            z-index: 9999;
            display: none;
            align-items: center;
            justify-content: center;
            padding: 1rem;
        }
        .modal-card-mc {
            background: #ffffff;
            border-radius: 14px;
            width: 100%;
            max-width: 440px;
            border: 1px solid #e2e8f0;
            box-shadow: 0 20px 45px rgba(15, 23, 42, 0.22);
            padding: 1.3rem 1.45rem;
        }

        .dc-toast {
            position: fixed;
            bottom: 22px;
            right: 22px;
            background: #0f172a;
            color: #ffffff;
            padding: 0.78rem 1.2rem;
            border-radius: 10px;
            font-size: 0.82rem;
            font-weight: 600;
            box-shadow: 0 10px 25px rgba(15, 23, 42, 0.25);
            display: none;
            align-items: center;
            gap: 0.55rem;
            z-index: 10500;
        }

        @media (max-width: 900px) {
            .kiosk-grid { grid-template-columns: 1fr; }
        }
        @media (max-width: 768px) {
            .main-view-content { padding: 0.9rem 0.85rem 2.2rem 0.85rem; }
            .mc-field { max-width: 100%; min-width: 46%; }
            .btn-mc-vis, .btn-mc-imp, .btn-mc-reg { flex: 1; justify-content: center; margin-left: 0; }
            .quick-punch-bar { flex-direction: column; align-items: stretch; }
            .kiosk-punch-btns { grid-template-columns: 1fr; }
        }

        @media print {
            html, body {
                height: auto !important;
                overflow: visible !important;
                background: #ffffff !important;
                font-family: 'Times New Roman', Times, serif !important;
            }
            .sg-sidebar, .top-inst-bar, .mc-page-head, .mc-card-banner, .mc-tabs-row,
            .mc-filters-row, .mc-summary-bar, .quick-punch-bar, #paneReloj, .no-print {
                display: none !important;
            }
            #paneTarjeta { display: block !important; }
            .dashboard-layout, .main-view-container, .main-view-content {
                display: block !important;
                height: auto !important;
                overflow: visible !important;
                padding: 0 !important;
                margin: 0 !important;
                max-width: 100% !important;
                background: #ffffff !important;
            }
            .mc-card { border: none !important; box-shadow: none !important; border-radius: 0 !important; }
            .mc-body { padding: 0.4rem !important; }
            .print-only-header {
                display: block !important;
                margin-bottom: 0.75rem;
                color: #000000;
            }
            .print-only-header .p-dt { font-size: 0.78rem; font-weight: 700; margin-bottom: 0.6rem; }
            .print-only-header .p-line { font-size: 1.05rem; font-weight: 700; margin: 0.35rem 0; }
            .mc-table th, .mc-table td {
                border: 1px solid #475569 !important;
                padding: 0.22rem 0.4rem !important;
                font-size: 0.74rem !important;
                color: #000000 !important;
                background: #ffffff !important;
            }
        }
    </style>
</head>
<body>
    <div class="dashboard-layout">
        <jsp:include page="menu_lateral.jsp">
            <jsp:param name="activo" value="marcaje"/>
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
                <div class="mc-page-head">
                    <div class="mc-title-group">
                        <div class="mc-title-icon"><i class="fa fa-fingerprint"></i></div>
                        <div>
                            <h2>Sistema de Marcaje y Tarjeta de Control</h2>
                            <small>Registre su Entrada / Salida en tiempo real y visualice su reflejo inmediato en su Tarjeta INEN</small>
                        </div>
                    </div>
                </div>

                <div class="mc-card">
                    <div class="mc-card-banner">
                        <span><i class="fa fa-id-card-clip"></i> Marcaje de Asistencia — Departamento de Enfermería</span>
                        <span style="font-size: 0.76rem; font-weight: 500; opacity: 0.92;">
                            ${personalConsultado.apellidos} ${personalConsultado.nombres} · ${personalConsultado.regimen}
                        </span>
                    </div>

                    <div class="mc-tabs-row">
                        <div class="mc-tabs-left">
                            <button type="button"
                                    class="mc-tab-btn ${tabInicialMarcaje != 'reloj' ? 'active' : ''}"
                                    id="btnTabTarjeta"
                                    onclick="cambiarPestanaMarcaje('tarjeta')">
                                <i class="fa fa-table-list"></i> Consulta de Tarjeta
                            </button>
                            <button type="button"
                                    class="mc-tab-btn ${tabInicialMarcaje == 'reloj' ? 'active' : ''}"
                                    id="btnTabReloj"
                                    onclick="cambiarPestanaMarcaje('reloj')">
                                <i class="fa fa-clock"></i> Reloj de Marcaje (DNI / Código)
                            </button>
                        </div>

                        <div class="mc-refresh-wrap">
                            <span style="font-size: 0.77rem; font-weight: 600; color: #475569;">Actualizar</span>
                            <a href="Controlador?accion=marcaje&idPersonal=${personalConsultado.idPersonal}&anio=${anioActual}&mes=${mesActual}" class="btn-mc-refresh" title="Actualizar tarjeta">
                                <i class="fa fa-sync-alt"></i>
                            </a>
                        </div>
                    </div>

                    <div class="mc-body">
                        <!-- =========================================================
                             PESTAÑA 1: CONSULTA DE TARJETA + MARCACIÓN RÁPIDA EN 1 CLIC
                             ========================================================= -->
                        <div id="paneTarjeta" class="mc-pane ${tabInicialMarcaje != 'reloj' ? 'active' : ''}">

                            <!-- Barra de Marcación Directa de Hoy para el Usuario Conectado -->
                            <c:if test="${not empty estadoMiHoy}">
                                <div class="quick-punch-bar">
                                    <div style="display:flex; align-items:center; gap:0.85rem; flex-wrap:wrap;">
                                        <span class="qp-clock-badge" id="relojMiniTarjeta">--:--:--</span>
                                        <div>
                                            <div style="font-size:0.82rem; font-weight:800; color:#0f172a;">
                                                Mi Marcaje de Hoy (${estadoMiHoy.fechaHoy})
                                            </div>
                                            <div style="font-size:0.74rem; color:#475569; font-weight:600;">
                                                Turno Hoy:
                                                <c:choose>
                                                    <c:when test="${not empty estadoMiHoy.entradaProgHoy}">
                                                        <strong style="color:#0b4f8a;">${estadoMiHoy.codigoTurnoHoy} (${estadoMiHoy.entradaProgHoy} - ${estadoMiHoy.salidaProgHoy})</strong>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span>Sin turno programado hoy</span>
                                                    </c:otherwise>
                                                </c:choose>
                                                <span style="margin:0 6px; color:#cbd5e1;">|</span>
                                                Entrada: <strong id="lblMiEntradaHoy" style="color:#15803d;">${not empty estadoMiHoy.entradaRegHoy ? estadoMiHoy.entradaRegHoy : 'Pendiente'}</strong>
                                                · Salida: <strong id="lblMiSalidaHoy" style="color:#0369a1;">${not empty estadoMiHoy.salidaRegHoy ? estadoMiHoy.salidaRegHoy : 'Pendiente'}</strong>
                                            </div>
                                        </div>
                                    </div>

                                    <div style="display:flex; gap:0.5rem; flex-wrap:wrap;">
                                        <button type="button" class="btn-punch-in" onclick="marcarMiAsistenciaAhora(${estadoMiHoy.idPersonal}, 'ENTRADA')">
                                            <i class="fa fa-right-to-bracket"></i> Marcar Mi Entrada
                                        </button>
                                        <button type="button" class="btn-punch-out" onclick="marcarMiAsistenciaAhora(${estadoMiHoy.idPersonal}, 'SALIDA')">
                                            <i class="fa fa-right-from-bracket"></i> Marcar Mi Salida
                                        </button>
                                    </div>
                                </div>
                            </c:if>

                            <!-- ENCABEZADO EXCLUSIVO DE IMPRESIÓN OFICIAL INEN -->
                            <div class="print-only-header">
                                <div class="p-dt">Fecha: ${fechaImpresion} Hora: ${horaImpresion}</div>
                                <div class="p-line">Nombre: ${personalConsultado.apellidos} ${personalConsultado.nombres}</div>
                                <div class="p-line">Mes: ${nombreMesActual}</div>
                                <div class="p-line">Servicio: ${personalConsultado.nombreServicio}</div>
                            </div>

                            <!-- Filtros de Consulta -->
                            <form action="Controlador" method="GET" class="mc-filters-row">
                                <input type="hidden" name="accion" value="marcaje">

                                <c:if test="${puedeConsultarEquipo}">
                                    <div class="mc-field" style="max-width: 320px;">
                                        <label>Colaborador</label>
                                        <select name="idPersonal" class="mc-select" onchange="this.form.submit()">
                                            <c:forEach items="${listaPersonalMarcaje}" var="pItem">
                                                <option value="${pItem.idPersonal}" ${personalConsultado.idPersonal == pItem.idPersonal ? 'selected' : ''}>
                                                    ${pItem.apellidos}, ${pItem.nombres} (${pItem.regimen})
                                                </option>
                                            </c:forEach>
                                        </select>
                                    </div>
                                </c:if>

                                <div class="mc-field" style="max-width: 140px;">
                                    <label>Año (*)</label>
                                    <select name="anio" class="mc-select">
                                        <option value="2025" ${anioActual == 2025 ? 'selected' : ''}>2025</option>
                                        <option value="2026" ${anioActual == 2026 ? 'selected' : ''}>2026</option>
                                        <option value="2027" ${anioActual == 2027 ? 'selected' : ''}>2027</option>
                                    </select>
                                </div>

                                <div class="mc-field" style="max-width: 195px;">
                                    <label>Mes (*)</label>
                                    <select name="mes" class="mc-select">
                                        <option value="1" ${mesActual == 1 ? 'selected' : ''}>ENERO</option>
                                        <option value="2" ${mesActual == 2 ? 'selected' : ''}>FEBRERO</option>
                                        <option value="3" ${mesActual == 3 ? 'selected' : ''}>MARZO</option>
                                        <option value="4" ${mesActual == 4 ? 'selected' : ''}>ABRIL</option>
                                        <option value="5" ${mesActual == 5 ? 'selected' : ''}>MAYO</option>
                                        <option value="6" ${mesActual == 6 ? 'selected' : ''}>JUNIO</option>
                                        <option value="7" ${mesActual == 7 ? 'selected' : ''}>JULIO</option>
                                        <option value="8" ${mesActual == 8 ? 'selected' : ''}>AGOSTO</option>
                                        <option value="9" ${mesActual == 9 ? 'selected' : ''}>SETIEMBRE</option>
                                        <option value="10" ${mesActual == 10 ? 'selected' : ''}>OCTUBRE</option>
                                        <option value="11" ${mesActual == 11 ? 'selected' : ''}>NOVIEMBRE</option>
                                        <option value="12" ${mesActual == 12 ? 'selected' : ''}>DICIEMBRE</option>
                                    </select>
                                </div>

                                <button type="submit" class="btn-mc-vis">
                                    <i class="fa fa-search"></i> VISUALIZAR
                                </button>

                                <button type="button" class="btn-mc-imp" onclick="window.print()">
                                    <i class="fa fa-print"></i> IMPRIMIR
                                </button>

                                <c:if test="${puedeConsultarEquipo}">
                                    <button type="button" class="btn-mc-reg" onclick="abrirModalMarcaje()">
                                        <i class="fa fa-pen-to-square"></i> Ajuste Manual
                                    </button>
                                </c:if>
                            </form>

                            <!-- Resumen Rápido -->
                            <div class="mc-summary-bar">
                                <div>
                                    <strong style="color:#0b4f8a;"><i class="fa fa-hospital"></i> Servicio:</strong>
                                    <span>${personalConsultado.nombreServicio}</span>
                                    <span style="margin: 0 0.45rem; color:#cbd5e1;">|</span>
                                    <strong style="color:#0b4f8a;">Cód. Marcaje:</strong>
                                    <span style="font-family:monospace;">${personalConsultado.codigoMarcaje}</span>
                                </div>
                                <div class="mc-pills">
                                    <span class="mc-pill" style="background:#e0f2fe; color:#0369a1;">Programados: ${totalProgramados}</span>
                                    <span class="mc-pill" style="background:#dcfce7; color:#166534;">Asistencias: ${totalAsistencias}</span>
                                    <span class="mc-pill" style="background:#fef3c7; color:#b45309;">Tardanzas: ${totalTardanzas}</span>
                                    <span class="mc-pill" style="background:#fee2e2; color:#dc2626;">Faltas: ${totalFaltas}</span>
                                </div>
                            </div>

                            <!-- Tabla Exacta de Consulta de Tarjeta INEN -->
                            <div class="mc-table-wrap">
                                <table class="mc-table" id="tablaTarjetaControl">
                                    <thead>
                                        <tr>
                                            <th>Fecha</th>
                                            <th>Feriado</th>
                                            <th>Entrada Programada</th>
                                            <th>Entrada Registrada</th>
                                            <th>Salida Programada</th>
                                            <th>Salida Registrada</th>
                                            <th>Falta</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach items="${tarjetaMarcaje}" var="fm">
                                            <tr id="filaFecha_${fm.fechaIso}" class="${fm.fechaIso == hoyIso ? 'row-hoy' : (empty fm.entradaProgramada && empty fm.entradaRegistrada ? 'row-libre' : '')}">
                                                <td>${fm.fechaFormateada}</td>
                                                <td>${fm.feriado}</td>
                                                <td>${fm.entradaProgramada}</td>
                                                <td class="celda-ent-reg" style="font-weight: 600;">${fm.entradaRegistrada}</td>
                                                <td>${fm.salidaProgramada}</td>
                                                <td class="celda-sal-reg" style="font-weight: 600;">${fm.salidaRegistrada}</td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${fm.falta == 'FALTA'}">
                                                            <span class="mc-falta-txt">FALTA</span>
                                                        </c:when>
                                                        <c:when test="${fm.falta == 'TARDANZA'}">
                                                            <span class="mc-tard-txt">TARDANZA</span>
                                                        </c:when>
                                                        <c:when test="${not empty fm.falta}">
                                                            <span class="mc-lic-txt">${fm.falta}</span>
                                                        </c:when>
                                                    </c:choose>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </div>

                        <!-- =========================================================
                             PESTAÑA 2: RELOJ BIOMÉTRICO DIGITAL (TERMINAL POR DNI O CÓDIGO)
                             ========================================================= -->
                        <div id="paneReloj" class="mc-pane ${tabInicialMarcaje == 'reloj' ? 'active' : ''}">
                            <div class="kiosk-grid">
                                <!-- Terminal Izquierdo -->
                                <div class="kiosk-clock-card">
                                    <div style="display:flex; justify-content:space-between; align-items:center;">
                                        <span style="font-size:0.73rem; font-weight:800; text-transform:uppercase; letter-spacing:0.06em; color:#7dd3fc;">
                                            <i class="fa fa-fingerprint"></i> Terminal de Marcación INEN
                                        </span>
                                        <span style="background:rgba(16,185,129,0.22); color:#6ee7b7; border:1px solid rgba(110,231,183,0.4); padding:0.12rem 0.55rem; border-radius:20px; font-size:0.68rem; font-weight:700;">
                                            EN LÍNEA
                                        </span>
                                    </div>

                                    <div class="kiosk-big-time" id="relojGrandeKiosko">--:--:--</div>
                                    <div class="kiosk-date-str" id="fechaGrandeKiosko">Cargando fecha institucional...</div>

                                    <div class="kiosk-input-box">
                                        <label style="display:block; font-size:0.74rem; font-weight:700; color:#e0f2fe; margin-bottom:0.4rem;">
                                            Ingrese su DNI o Código de Marcaje:
                                        </label>
                                        <div class="kiosk-search-row">
                                            <input type="text" id="inputIdentificadorReloj" class="kiosk-input"
                                                   placeholder="Ej. 72704535 o 4812"
                                                   onkeydown="if(event.key==='Enter'){ event.preventDefault(); identificarEnReloj(); }">
                                            <button type="button" class="btn-kiosk-find" onclick="identificarEnReloj()">
                                                <i class="fa fa-magnifying-glass"></i> Identificar
                                            </button>
                                        </div>
                                    </div>

                                    <!-- Ficha del colaborador identificado en el reloj -->
                                    <div id="kioskResultado" class="kiosk-worker-result">
                                        <div style="display:flex; justify-content:space-between; align-items:flex-start; gap:0.5rem; flex-wrap:wrap;">
                                            <div>
                                                <div id="krNombre" style="font-size:0.92rem; font-weight:800; color:#0f172a;">-</div>
                                                <div id="krDetalle" style="font-size:0.74rem; color:#64748b; font-weight:600; margin-top:2px;">-</div>
                                            </div>
                                            <span id="krRegimen" style="background:#eff6ff; color:#0b4f8a; border:1px solid #bfdbfe; padding:0.15rem 0.55rem; border-radius:6px; font-size:0.69rem; font-weight:800;">-</span>
                                        </div>

                                        <div style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:8px; padding:0.55rem 0.75rem; margin-top:0.7rem; font-size:0.76rem; display:flex; justify-content:space-between; flex-wrap:wrap; gap:0.4rem;">
                                            <span><strong>Turno Hoy:</strong> <span id="krTurnoHoy" style="color:#0b4f8a; font-weight:700;">-</span></span>
                                            <span><strong>Marcas Hoy:</strong> Ent: <b id="krEntHoy" style="color:#15803d;">--:--</b> · Sal: <b id="krSalHoy" style="color:#0369a1;">--:--</b></span>
                                        </div>

                                        <div class="kiosk-punch-btns">
                                            <button type="button" class="btn-punch-in" onclick="marcarDesdeTerminal('ENTRADA')">
                                                <i class="fa fa-right-to-bracket"></i> MARCAR ENTRADA
                                            </button>
                                            <button type="button" class="btn-punch-out" onclick="marcarDesdeTerminal('SALIDA')">
                                                <i class="fa fa-right-from-bracket"></i> MARCAR SALIDA
                                            </button>
                                        </div>

                                        <div style="margin-top:0.7rem; text-align:right;">
                                            <a id="krLinkTarjeta" href="#" style="font-size:0.75rem; font-weight:700; color:#0284c7; text-decoration:none;">
                                                <i class="fa fa-table-list"></i> Abrir su Tarjeta de Control Mensual &rarr;
                                            </a>
                                        </div>
                                    </div>
                                </div>

                                <!-- Bitácora Derecha: Marcaciones Registradas Hoy -->
                                <div class="feed-card">
                                    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:0.8rem; padding-bottom:0.6rem; border-bottom:1px solid #e2e8f0;">
                                        <div>
                                            <h4 style="margin:0; font-size:0.95rem; font-weight:800; color:#0f172a;">
                                                <i class="fa fa-list-check" style="color:#0284c7;"></i> Marcaciones Registradas Hoy
                                            </h4>
                                            <small style="color:#64748b; font-size:0.74rem;">Reflejo directo en las Tarjetas de Control del personal</small>
                                        </div>
                                    </div>

                                    <div style="width:100%; overflow-x:auto;">
                                        <table class="mc-table" id="tablaFeedHoy">
                                            <thead>
                                                <tr>
                                                    <th style="text-align:left;">Colaborador</th>
                                                    <th>Régimen</th>
                                                    <th>Entrada</th>
                                                    <th>Salida</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:forEach items="${marcacionesHoyLista}" var="mh">
                                                    <tr>
                                                        <td style="text-align:left;">
                                                            <div style="font-weight:700; color:#0f172a;">${mh.colaborador}</div>
                                                            <div style="font-size:0.68rem; color:#64748b;">DNI: ${mh.dni} · ${mh.servicio}</div>
                                                        </td>
                                                        <td><span style="font-size:0.69rem; font-weight:700; color:#0b4f8a;">${mh.regimen}</span></td>
                                                        <td style="font-weight:700; color:#15803d;">${mh.entrada}</td>
                                                        <td style="font-weight:700; color:#0369a1;">${mh.salida}</td>
                                                    </tr>
                                                </c:forEach>
                                                <c:if test="${empty marcacionesHoyLista}">
                                                    <tr id="filaSinMarcasHoy">
                                                        <td colspan="4" style="padding:1.8rem 1rem; color:#64748b;">
                                                            Aún no se han registrado marcaciones en la fecha de hoy. ¡Pruebe marcando Entrada o Salida!
                                                        </td>
                                                    </tr>
                                                </c:if>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <!-- MODAL AJUSTE MANUAL DE MARCACIÓN (SOLO EQUIPO SUPERVISIÓN/ADMIN) -->
    <div class="modal-overlay-mc" id="modalRegistrarMarcaje" onclick="if(event.target===this) cerrarModalMarcaje()">
        <div class="modal-card-mc">
            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:0.9rem; padding-bottom:0.65rem; border-bottom:1px solid #e2e8f0;">
                <div>
                    <h4 style="margin:0; font-size:1rem; font-weight:800; color:#0f172a;">
                        <i class="fa fa-pen-to-square" style="color:#0284c7;"></i> Ajuste Manual de Marcación
                    </h4>
                    <small style="color:#64748b; font-size:0.75rem;">${personalConsultado.apellidos}, ${personalConsultado.nombres}</small>
                </div>
                <button type="button" onclick="cerrarModalMarcaje()" style="background:transparent; border:none; font-size:1.15rem; color:#94a3b8; cursor:pointer;">
                    <i class="fa fa-times"></i>
                </button>
            </div>

            <form action="Controlador" method="POST">
                <input type="hidden" name="accion" value="registrarmarcaje">
                <input type="hidden" name="idPersonal" value="${personalConsultado.idPersonal}">

                <div style="margin-bottom: 0.8rem;">
                    <label style="display:block; font-size:0.75rem; font-weight:700; color:#334155; margin-bottom:0.25rem;">Fecha *</label>
                    <input type="date" name="fecha" value="${hoyIso}" class="mc-select" style="width:100%; box-sizing:border-box;" required>
                </div>

                <div style="display:grid; grid-template-columns:1fr 1fr; gap:0.7rem; margin-bottom:0.8rem;">
                    <div>
                        <label style="display:block; font-size:0.75rem; font-weight:700; color:#334155; margin-bottom:0.25rem;">Hora Entrada</label>
                        <input type="time" name="horaEntrada" class="mc-select" style="width:100%; box-sizing:border-box;">
                    </div>
                    <div>
                        <label style="display:block; font-size:0.75rem; font-weight:700; color:#334155; margin-bottom:0.25rem;">Hora Salida</label>
                        <input type="time" name="horaSalida" class="mc-select" style="width:100%; box-sizing:border-box;">
                    </div>
                </div>

                <div style="margin-bottom: 1rem;">
                    <label style="display:block; font-size:0.75rem; font-weight:700; color:#334155; margin-bottom:0.25rem;">Observación (opcional)</label>
                    <input type="text" name="observacion" class="mc-select" style="width:100%; box-sizing:border-box;" placeholder="Ej. Regularización por supervisión">
                </div>

                <div style="display:flex; justify-content:flex-end; gap:0.55rem; border-top:1px solid #e2e8f0; padding-top:0.85rem;">
                    <button type="button" onclick="cerrarModalMarcaje()" style="background:#f1f5f9; color:#475569; border:1px solid #cbd5e1; border-radius:7px; padding:0.48rem 0.95rem; font-size:0.78rem; font-weight:700; font-family:inherit; cursor:pointer;">
                        Cancelar
                    </button>
                    <button type="submit" class="btn-mc-vis">
                        <i class="fa fa-save"></i> Guardar
                    </button>
                </div>
            </form>
        </div>
    </div>

    <div id="mcToast" class="dc-toast">
        <i class="fa fa-circle-check" style="color:#34d399; font-size:1.05rem;"></i>
        <span id="mcToastTxt">Marcación registrada</span>
    </div>

    <script>
        let idColaboradorTerminal = 0;
        const idPersonalTarjetaActual = ${personalConsultado.idPersonal};
        const hoyIsoServer = '${hoyIso}';

        function mostrarToastMc(msg) {
            const t = document.getElementById('mcToast');
            document.getElementById('mcToastTxt').innerText = msg;
            t.style.display = 'flex';
            clearTimeout(window._mcToastT);
            window._mcToastT = setTimeout(function() { t.style.display = 'none'; }, 3200);
        }

        function actualizarRelojesEnVivo() {
            const ahora = new Date();
            const hh = String(ahora.getHours()).padStart(2, '0');
            const mm = String(ahora.getMinutes()).padStart(2, '0');
            const ss = String(ahora.getSeconds()).padStart(2, '0');
            const strHora = hh + ':' + mm + ':' + ss;

            const r1 = document.getElementById('relojMiniTarjeta');
            if (r1) r1.innerText = strHora;
            const r2 = document.getElementById('relojGrandeKiosko');
            if (r2) r2.innerText = strHora;

            const f2 = document.getElementById('fechaGrandeKiosko');
            if (f2) {
                f2.innerText = ahora.toLocaleDateString('es-PE', {
                    weekday: 'long', year: 'numeric', month: 'long', day: 'numeric'
                }).toUpperCase();
            }
        }
        setInterval(actualizarRelojesEnVivo, 1000);
        actualizarRelojesEnVivo();

        function cambiarPestanaMarcaje(cual) {
            const esReloj = (cual === 'reloj');
            document.getElementById('paneReloj').classList.toggle('active', esReloj);
            document.getElementById('paneTarjeta').classList.toggle('active', !esReloj);
            document.getElementById('btnTabReloj').classList.toggle('active', esReloj);
            document.getElementById('btnTabTarjeta').classList.toggle('active', !esReloj);
        }

        function marcarMiAsistenciaAhora(idPer, tipo) {
            $.ajax({
                url: 'Controlador',
                type: 'POST',
                data: { accion: 'marcarenvivo', ajax: '1', idPersonal: idPer, tipo: tipo },
                dataType: 'json',
                success: function(res) {
                    if (res && res.success) {
                        if (tipo === 'ENTRADA') {
                            const lblE = document.getElementById('lblMiEntradaHoy');
                            if (lblE) lblE.innerText = res.hora;
                        } else {
                            const lblS = document.getElementById('lblMiSalidaHoy');
                            if (lblS) lblS.innerText = res.hora;
                        }
                        // Si la tarjeta mostrada en pantalla es la del mismo colaborador, actualizar la celda de hoy en vivo
                        if (idPer === idPersonalTarjetaActual) {
                            const filaHoy = document.getElementById('filaFecha_' + hoyIsoServer);
                            if (filaHoy) {
                                filaHoy.classList.remove('row-libre');
                                filaHoy.classList.add('row-hoy');
                                const celda = filaHoy.querySelector(tipo === 'ENTRADA' ? '.celda-ent-reg' : '.celda-sal-reg');
                                if (celda) celda.innerText = res.hora;
                            }
                        }
                        mostrarToastMc(res.msg);
                    } else {
                        alert((res && res.msg) ? res.msg : 'No se pudo registrar la marcación.');
                    }
                }
            });
        }

        function identificarEnReloj() {
            const val = (document.getElementById('inputIdentificadorReloj').value || '').trim();
            if (!val) {
                alert('Ingrese un número de DNI o Código de Marcaje.');
                return;
            }
            $.ajax({
                url: 'Controlador',
                type: 'GET',
                data: { accion: 'buscarreloj', ajax: '1', identificador: val },
                dataType: 'json',
                success: function(res) {
                    if (res && res.success) {
                        idColaboradorTerminal = res.idPersonal;
                        document.getElementById('krNombre').innerText = res.nombreCompleto;
                        document.getElementById('krDetalle').innerText = 'DNI: ' + res.dni + ' · Cód. Marcaje: ' + res.codigoMarcaje + ' · ' + res.servicio;
                        document.getElementById('krRegimen').innerText = res.regimen;
                        document.getElementById('krTurnoHoy').innerText = res.entradaProgHoy
                                ? (res.codigoTurnoHoy + ' (' + res.entradaProgHoy + ' - ' + res.salidaProgHoy + ')')
                                : 'Sin turno programado hoy';
                        document.getElementById('krEntHoy').innerText = res.entradaRegHoy || '--:--';
                        document.getElementById('krSalHoy').innerText = res.salidaRegHoy || '--:--';
                        document.getElementById('krLinkTarjeta').href = 'Controlador?accion=marcaje&idPersonal=' + res.idPersonal;
                        document.getElementById('kioskResultado').style.display = 'block';
                    } else {
                        document.getElementById('kioskResultado').style.display = 'none';
                        alert((res && res.msg) ? res.msg : 'Colaborador no encontrado.');
                    }
                }
            });
        }

        function marcarDesdeTerminal(tipo) {
            if (!idColaboradorTerminal) return;
            $.ajax({
                url: 'Controlador',
                type: 'POST',
                data: { accion: 'marcarenvivo', ajax: '1', desdeTerminal: '1', idPersonal: idColaboradorTerminal, tipo: tipo },
                dataType: 'json',
                success: function(res) {
                    if (res && res.success) {
                        if (tipo === 'ENTRADA') {
                            document.getElementById('krEntHoy').innerText = res.hora;
                        } else {
                            document.getElementById('krSalHoy').innerText = res.hora;
                        }
                        const vacio = document.getElementById('filaSinMarcasHoy');
                        if (vacio) vacio.remove();
                        const tbody = document.querySelector('#tablaFeedHoy tbody');
                        const entTxt = document.getElementById('krEntHoy').innerText;
                        const salTxt = document.getElementById('krSalHoy').innerText;
                        const regTxt = document.getElementById('krRegimen').innerText;
                        const detTxt = document.getElementById('krDetalle').innerText;
                        const tr = document.createElement('tr');
                        tr.innerHTML = '<td style="text-align:left;"><div style="font-weight:700; color:#0f172a;">' + res.nombre + '</div>'
                                     + '<div style="font-size:0.68rem; color:#64748b;">' + detTxt + '</div></td>'
                                     + '<td><span style="font-size:0.69rem; font-weight:700; color:#0b4f8a;">' + regTxt + '</span></td>'
                                     + '<td style="font-weight:700; color:#15803d;">' + entTxt + '</td>'
                                     + '<td style="font-weight:700; color:#0369a1;">' + salTxt + '</td>';
                        tbody.insertBefore(tr, tbody.firstChild);

                        if (idColaboradorTerminal === idPersonalTarjetaActual) {
                            const filaHoy = document.getElementById('filaFecha_' + hoyIsoServer);
                            if (filaHoy) {
                                filaHoy.classList.remove('row-libre');
                                filaHoy.classList.add('row-hoy');
                                const celda = filaHoy.querySelector(tipo === 'ENTRADA' ? '.celda-ent-reg' : '.celda-sal-reg');
                                if (celda) celda.innerText = res.hora;
                            }
                        }
                        mostrarToastMc(res.msg);
                    } else {
                        alert((res && res.msg) ? res.msg : 'No se pudo registrar la marcación.');
                    }
                }
            });
        }

        function abrirModalMarcaje() {
            document.getElementById('modalRegistrarMarcaje').style.display = 'flex';
        }
        function cerrarModalMarcaje() {
            document.getElementById('modalRegistrarMarcaje').style.display = 'none';
        }
    </script>
</body>
</html>
