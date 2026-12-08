<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Directorio de Personal | SIGPE-INEN</title>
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
            max-width: 100% !important;
            box-sizing: border-box;
            overflow: hidden !important;
        }

        .main-view-container {
            flex: 1;
            height: 100vh;
            min-width: 0 !important;
            max-width: 100%;
            display: flex;
            flex-direction: column;
            overflow-y: auto !important;
            overflow-x: hidden !important;
            box-sizing: border-box;
            background-color: #f8fafc;
        }

        .main-view-content {
            width: 100%;
            max-width: 1380px;
            margin: 0 auto;
            padding: 1.5rem 2rem 3rem 2rem;
            box-sizing: border-box;
        }

        /* Cabecera de página limpia */
        .dir-header-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.25rem;
            flex-wrap: wrap;
            gap: 1rem;
        }

        .dir-title-group {
            display: flex;
            align-items: center;
            gap: 0.85rem;
        }

        .dir-title-icon {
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
        }

        .dir-title-group h2 {
            margin: 0;
            color: #0f172a;
            font-size: 1.3rem;
            font-weight: 800;
            letter-spacing: -0.01em;
        }

        .dir-title-group small {
            color: #64748b;
            font-size: 0.8rem;
            font-weight: 500;
        }

        .dir-top-actions {
            display: flex;
            gap: 0.6rem;
            align-items: center;
            flex-wrap: wrap;
        }

        .btn-top-excel {
            background: #ffffff;
            color: #15803d;
            border: 1px solid #86efac;
            text-decoration: none;
            padding: 0.52rem 1rem;
            border-radius: 9px;
            font-weight: 700;
            font-size: 0.8rem;
            display: inline-flex;
            align-items: center;
            gap: 0.45rem;
            transition: all 0.15s;
        }
        .btn-top-excel:hover {
            background: #f0fdf4;
            border-color: #22c55e;
        }

        .btn-top-nuevo {
            background: #0b4f8a;
            color: #ffffff;
            text-decoration: none;
            padding: 0.52rem 1.05rem;
            border-radius: 9px;
            font-weight: 700;
            font-size: 0.8rem;
            display: inline-flex;
            align-items: center;
            gap: 0.45rem;
            transition: all 0.15s;
        }
        .btn-top-nuevo:hover {
            background: #083b68;
        }

        /* Barra unificada de pestañas de grupo + buscador */
        .dir-toolbar-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            padding: 0.9rem 1.15rem;
            margin-bottom: 1.15rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 1rem;
            flex-wrap: wrap;
            box-shadow: 0 2px 8px rgba(15, 23, 42, 0.02);
        }

        .dir-group-pills {
            display: flex;
            align-items: center;
            gap: 0.45rem;
            flex-wrap: wrap;
        }

        .dir-group-pill {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            color: #475569;
            padding: 0.45rem 0.85rem;
            border-radius: 9px;
            font-size: 0.78rem;
            font-weight: 600;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.45rem;
            transition: all 0.15s;
            font-family: inherit;
        }
        .dir-group-pill:hover {
            background: #f1f5f9;
            color: #0f172a;
        }
        .dir-group-pill.active {
            background: #eff6ff;
            border-color: #93c5fd;
            color: #0b4f8a;
            font-weight: 700;
        }
        .dir-group-pill .pill-count {
            background: #e2e8f0;
            color: #334155;
            padding: 0.08rem 0.45rem;
            border-radius: 20px;
            font-size: 0.72rem;
            font-weight: 700;
        }
        .dir-group-pill.active .pill-count {
            background: #0b4f8a;
            color: #ffffff;
        }

        .dir-search-form {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            flex: 1;
            max-width: 560px;
            min-width: 260px;
        }

        .dir-filter-select {
            height: 38px;
            border-radius: 9px;
            border: 1px solid #cbd5e1;
            padding: 0 0.75rem;
            font-size: 0.8rem;
            font-weight: 600;
            font-family: inherit;
            color: #0f172a;
            background: #f8fafc;
            outline: none;
            max-width: 210px;
            cursor: pointer;
            transition: all 0.15s;
        }
        .dir-filter-select:focus {
            background: #ffffff;
            border-color: #0284c7;
            box-shadow: 0 0 0 3px rgba(2, 132, 199, 0.1);
        }

        .dir-search-box {
            flex: 1;
            position: relative;
        }

        .dir-search-box i {
            position: absolute;
            left: 12px;
            top: 50%;
            transform: translateY(-50%);
            color: #94a3b8;
            font-size: 0.82rem;
        }

        .dir-search-box input {
            width: 100%;
            height: 38px;
            border-radius: 9px;
            border: 1px solid #cbd5e1;
            padding-left: 2.2rem;
            padding-right: 0.85rem;
            font-size: 0.82rem;
            font-family: inherit;
            color: #0f172a;
            background: #f8fafc;
            outline: none;
            box-sizing: border-box;
            transition: all 0.15s;
        }
        .dir-search-box input:focus {
            background: #ffffff;
            border-color: #0284c7;
            box-shadow: 0 0 0 3px rgba(2, 132, 199, 0.1);
        }

        /* Tabla minimalista y ordenada */
        .dir-table-card {
            background: #ffffff;
            border-radius: 14px;
            border: 1px solid #e2e8f0;
            box-shadow: 0 2px 10px rgba(15, 23, 42, 0.02);
            overflow: hidden;
        }

        .dir-table {
            width: 100%;
            border-collapse: collapse;
            text-align: left;
        }

        .dir-table thead tr {
            background: #f8fafc;
            border-bottom: 1px solid #e2e8f0;
        }

        .dir-table th {
            padding: 0.8rem 1.1rem;
            color: #64748b;
            font-size: 0.72rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.05em;
        }

        .dir-table tbody tr {
            border-bottom: 1px solid #f1f5f9;
            transition: background 0.15s;
        }

        .dir-table tbody tr:last-child {
            border-bottom: none;
        }

        .dir-table tbody tr:hover {
            background: #f8fafc;
        }

        .dir-table td {
            padding: 0.78rem 1.1rem;
            vertical-align: middle;
            font-size: 0.84rem;
            color: #1e293b;
        }

        .col-avatar-wrap {
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }

        .col-avatar {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            background: #eff6ff;
            border: 1.5px solid #bfdbfe;
            color: #0b4f8a;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.85rem;
            overflow: hidden;
            flex-shrink: 0;
        }

        .col-name-text {
            font-weight: 700;
            color: #0f172a;
            font-size: 0.84rem;
            text-transform: uppercase;
            letter-spacing: 0.01em;
        }

        .col-dni-mono {
            font-family: 'Segoe UI', monospace;
            font-size: 0.8rem;
            font-weight: 600;
            color: #475569;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            padding: 0.2rem 0.55rem;
            border-radius: 6px;
            display: inline-block;
        }

        .col-cargo-text {
            font-size: 0.8rem;
            font-weight: 600;
            color: #334155;
        }

        .col-rol-tag {
            display: inline-flex;
            align-items: center;
            gap: 0.25rem;
            padding: 0.1rem 0.45rem;
            border-radius: 5px;
            font-size: 0.66rem;
            font-weight: 700;
            margin-left: 0.35rem;
            text-transform: uppercase;
        }
        .tag-directora { background: #fef3c7; color: #b45309; }
        .tag-supervisora { background: #f3e8ff; color: #6b21a8; }

        .col-servicio-text {
            font-size: 0.8rem;
            font-weight: 600;
            color: #0f172a;
            display: inline-flex;
            align-items: center;
            gap: 0.4rem;
        }
        .col-servicio-text i {
            color: #0284c7;
            font-size: 0.78rem;
        }

        .status-dot-pill {
            display: inline-flex;
            align-items: center;
            gap: 0.35rem;
            padding: 0.22rem 0.6rem;
            border-radius: 20px;
            font-size: 0.72rem;
            font-weight: 700;
            background: #f0fdf4;
            color: #15803d;
            border: 1px solid #bbf7d0;
        }

        .btn-action-ficha {
            background-color: #eff6ff;
            color: #0b4f8a;
            border: 1px solid #bfdbfe;
            border-radius: 7px;
            padding: 0.36rem 0.75rem;
            font-size: 0.76rem;
            font-weight: 700;
            font-family: inherit;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.35rem;
            transition: all 0.15s;
        }
        .btn-action-ficha:hover {
            background-color: #0b4f8a;
            color: #ffffff;
            border-color: #0b4f8a;
        }

        .btn-action-icon {
            background-color: #f8fafc;
            color: #475569;
            border: 1px solid #e2e8f0;
            border-radius: 7px;
            width: 32px;
            height: 32px;
            font-size: 0.78rem;
            cursor: pointer;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            transition: all 0.15s;
        }
        .btn-action-icon:hover {
            background-color: #e2e8f0;
            color: #0f172a;
        }

        /* =========================================================
           MODAL FICHA DE PERSONAL — DISEÑO ORDENADO Y ESTRUCTURADO
           ========================================================= */
        .ficha-modal-overlay {
            position: fixed;
            top: 0; left: 0; right: 0; bottom: 0;
            background: rgba(15, 23, 42, 0.55);
            backdrop-filter: blur(4px);
            z-index: 9999;
            display: none;
            align-items: center;
            justify-content: center;
            padding: 1.25rem;
        }

        .ficha-modal-card {
            background: #ffffff;
            border-radius: 18px;
            max-width: 860px;
            width: 100%;
            box-shadow: 0 20px 50px rgba(15, 23, 42, 0.22);
            max-height: 90vh;
            display: flex;
            flex-direction: column;
            overflow: hidden;
            border: 1px solid #e2e8f0;
        }

        /* Cabecera cálida del modal */
        .fm-header {
            padding: 1.25rem 1.6rem;
            background: linear-gradient(135deg, #ffffff 0%, #f0f7ff 100%);
            border-bottom: 1px solid #dbeafe;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 1rem;
            flex-shrink: 0;
        }

        .fm-person {
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .fm-photo {
            width: 64px;
            height: 64px;
            border-radius: 50%;
            background: #eff6ff;
            border: 2.5px solid #0284c7;
            color: #0b4f8a;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.65rem;
            overflow: hidden;
            flex-shrink: 0;
        }

        .fm-name {
            margin: 0 0 0.3rem 0;
            font-size: 1.12rem;
            font-weight: 800;
            color: #0f172a;
            text-transform: uppercase;
        }

        .fm-badges {
            display: flex;
            align-items: center;
            gap: 0.45rem;
            flex-wrap: wrap;
        }

        .fm-badge-cargo {
            background: #0b4f8a;
            color: #ffffff;
            font-size: 0.72rem;
            font-weight: 700;
            padding: 0.2rem 0.6rem;
            border-radius: 6px;
        }

        .fm-badge-srv {
            background: #ffffff;
            color: #0369a1;
            border: 1px solid #bae6fd;
            font-size: 0.72rem;
            font-weight: 700;
            padding: 0.2rem 0.6rem;
            border-radius: 6px;
            display: inline-flex;
            align-items: center;
            gap: 0.3rem;
        }

        /* Barra de pestañas de la ficha */
        .fm-tabs-bar {
            display: flex;
            gap: 0.25rem;
            padding: 0.6rem 1.6rem 0 1.6rem;
            background: #f8fafc;
            border-bottom: 1px solid #e2e8f0;
            flex-shrink: 0;
            overflow-x: auto;
        }

        .fm-tab-btn {
            background: transparent;
            border: none;
            border-bottom: 2.5px solid transparent;
            padding: 0.55rem 0.95rem;
            font-size: 0.78rem;
            font-weight: 700;
            color: #64748b;
            cursor: pointer;
            font-family: inherit;
            display: inline-flex;
            align-items: center;
            gap: 0.4rem;
            transition: all 0.15s;
            white-space: nowrap;
        }
        .fm-tab-btn:hover {
            color: #0f172a;
        }
        .fm-tab-btn.active {
            color: #0b4f8a;
            border-bottom-color: #0284c7;
            background: #ffffff;
            border-radius: 8px 8px 0 0;
        }

        /* Cuerpo desplazable de la ficha */
        .fm-body {
            padding: 1.35rem 1.6rem;
            overflow-y: auto;
            flex: 1;
            background: #ffffff;
        }

        .fm-tab-pane {
            display: none;
        }
        .fm-tab-pane.active {
            display: block;
        }

        .fm-section-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 1rem 1.15rem;
            margin-bottom: 1rem;
        }
        .fm-section-card:last-child {
            margin-bottom: 0;
        }

        .fm-sec-header {
            font-size: 0.8rem;
            font-weight: 700;
            color: #0b4f8a;
            margin-bottom: 0.85rem;
            padding-bottom: 0.45rem;
            border-bottom: 1px solid #f1f5f9;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .fm-grid-3 {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 0.75rem;
        }

        .fm-grid-2 {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 0.75rem;
        }

        .fm-field {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 9px;
            padding: 0.55rem 0.75rem;
        }

        .fm-field.span-2 {
            grid-column: span 2;
        }

        .fm-field.span-3 {
            grid-column: span 3;
        }

        .fm-label {
            font-size: 0.68rem;
            font-weight: 700;
            color: #64748b;
            text-transform: uppercase;
            letter-spacing: 0.03em;
            margin-bottom: 0.2rem;
            display: block;
        }

        .fm-val {
            font-size: 0.83rem;
            font-weight: 700;
            color: #0f172a;
            word-break: break-word;
        }

        .fm-footer {
            padding: 0.9rem 1.6rem;
            background: #f8fafc;
            border-top: 1px solid #e2e8f0;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-shrink: 0;
        }

        @media (max-width: 768px) {
            .dir-header-row {
                gap: 0.65rem;
            }
            .dir-toolbar-card {
                padding: 0.8rem 0.9rem;
                gap: 0.7rem;
            }
            .dir-group-pills {
                width: 100%;
                overflow-x: auto;
                flex-wrap: nowrap;
                padding-bottom: 2px;
            }
            .dir-group-pill {
                white-space: nowrap;
                flex-shrink: 0;
            }
            .dir-search-form {
                width: 100%;
                max-width: 100%;
                min-width: 0;
                flex-wrap: wrap;
            }
            .dir-filter-select {
                width: 100%;
                max-width: 100%;
            }
            .dir-search-box {
                width: 100%;
                min-width: 100%;
            }
            .fm-grid-3, .fm-grid-2 {
                grid-template-columns: 1fr;
            }
            .fm-field.span-2, .fm-field.span-3 {
                grid-column: span 1;
            }
            /* Transformar tabla del directorio en tarjetas limpias para móviles */
            .dir-table thead {
                display: none;
            }
            .dir-table, .dir-table tbody {
                display: block;
                width: 100%;
            }
            .dir-table tbody tr.fila-personal {
                display: flex;
                flex-wrap: wrap;
                align-items: center;
                justify-content: space-between;
                padding: 0.9rem 1rem;
                gap: 0.5rem;
                border-bottom: 1px solid #e2e8f0;
            }
            .dir-table tbody tr.fila-personal td {
                padding: 0;
                border: none;
            }
            /* Col 2 (Colaborador) arriba al 100% */
            .dir-table tbody tr.fila-personal td:nth-child(2) {
                order: 1;
                width: 100%;
                margin-bottom: 0.15rem;
            }
            /* Col 1 (DNI) y Col 5 (Estado) en segunda línea */
            .dir-table tbody tr.fila-personal td:nth-child(1) {
                order: 2;
            }
            .dir-table tbody tr.fila-personal td:nth-child(5) {
                order: 3;
            }
            /* Col 3 (Cargo) y Col 4 (Servicio) en líneas limpias */
            .dir-table tbody tr.fila-personal td:nth-child(3) {
                order: 4;
                width: 100%;
                font-size: 0.78rem;
            }
            .dir-table tbody tr.fila-personal td:nth-child(4) {
                order: 5;
                width: 100%;
            }
            /* Col 6 (Botón único Ver Ficha) abajo al 100% */
            .dir-table tbody tr.fila-personal td:nth-child(6) {
                order: 6;
                width: 100%;
                margin-top: 0.35rem;
                padding-top: 0.55rem;
                border-top: 1px dashed #e2e8f0;
                text-align: left !important;
            }
            .dir-table tbody tr.fila-personal .btn-action-ficha {
                width: 100%;
                justify-content: center;
                padding: 0.48rem 0.85rem;
            }
        }

        @media print {
            .fm-tabs-bar, .fm-footer {
                display: none !important;
            }
            .fm-tab-pane {
                display: block !important;
                margin-bottom: 1rem;
            }
        }
    </style>
</head>
<body>
    <div class="dashboard-layout">
        <jsp:include page="menu_lateral.jsp">
            <jsp:param name="activo" value="directorio"/>
        </jsp:include>

        <div class="main-view-container">
            <!-- Barra Superior Institucional Estandarizada INEN -->
            <header class="top-inst-bar">
                <div class="top-inst-left">
                    <img src="${pageContext.request.contextPath}/img/logo_inen_header.png" alt="Logo INEN" class="top-inst-logo">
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

            <main class="main-view-content">
                <!-- Cabecera limpia del Directorio -->
                <div class="dir-header-row">
                    <div class="dir-title-group">
                        <div class="dir-title-icon">
                            <i class="fa fa-address-book"></i>
                        </div>
                        <div>
                            <h2>Directorio de Personal</h2>
                            <small>Colaboradores validados y activos del Departamento de Enfermería</small>
                        </div>
                    </div>
                    <div class="dir-top-actions">
                        <a href="Controlador?accion=exportarexcel&filtro=${filtroActual}" class="btn-top-excel" title="Exportar directorio a Excel con Apache POI">
                            <i class="fa fa-file-excel"></i> Exportar Excel
                        </a>
                        <a href="Controlador?accion=registro" target="_blank" class="btn-top-nuevo">
                            <i class="fa fa-user-plus"></i> Nuevo Registro
                        </a>
                    </div>
                </div>

                <!-- Alertas -->
                <c:if test="${not empty mensajeExito}">
                    <div style="background: #dcfce7; border: 1px solid #86efac; color: #166534; padding: 0.75rem 1.1rem; border-radius: 10px; margin-bottom: 1rem; font-size: 0.84rem; font-weight: 600; display: flex; align-items: center; gap: 0.55rem;">
                        <i class="fa fa-check-circle"></i>
                        <span>${mensajeExito}</span>
                    </div>
                </c:if>
                <c:if test="${not empty error}">
                    <div style="background: #fee2e2; border: 1px solid #fca5a5; color: #991b1b; padding: 0.75rem 1.1rem; border-radius: 10px; margin-bottom: 1rem; font-size: 0.84rem; font-weight: 600; display: flex; align-items: center; gap: 0.55rem;">
                        <i class="fa fa-exclamation-circle"></i>
                        <span>${error}</span>
                    </div>
                </c:if>

                <!-- Barra unificada: Filtros por Grupo Ocupacional + Buscador -->
                <div class="dir-toolbar-card">
                    <div class="dir-group-pills">
                        <button type="button" class="dir-group-pill active" onclick="filtrarPorGrupo('TODOS', this)">
                            <span>Todos</span>
                            <span class="pill-count">${(totalGrupoLicenciado != null ? totalGrupoLicenciado : 0) + (totalGrupoTecnico != null ? totalGrupoTecnico : 0) + (totalGrupoAdministrativo != null ? totalGrupoAdministrativo : 0)}</span>
                        </button>
                        <button type="button" class="dir-group-pill" onclick="filtrarPorGrupo('LICENCIADO', this)">
                            <i class="fa fa-user-nurse" style="color:#0284c7;"></i>
                            <span>Licenciados</span>
                            <span class="pill-count">${totalGrupoLicenciado != null ? totalGrupoLicenciado : 0}</span>
                        </button>
                        <button type="button" class="dir-group-pill" onclick="filtrarPorGrupo('TECNICO', this)">
                            <i class="fa fa-user-md" style="color:#0369a1;"></i>
                            <span>Técnicos</span>
                            <span class="pill-count">${totalGrupoTecnico != null ? totalGrupoTecnico : 0}</span>
                        </button>
                        <button type="button" class="dir-group-pill" onclick="filtrarPorGrupo('ADMINISTRATIVO', this)">
                            <i class="fa fa-user-tie" style="color:#15803d;"></i>
                            <span>Administrativos</span>
                            <span class="pill-count">${totalGrupoAdministrativo != null ? totalGrupoAdministrativo : 0}</span>
                        </button>
                    </div>

                    <form action="Controlador" method="GET" class="dir-search-form">
                        <input type="hidden" name="accion" value="directorio">
                        <select id="selectFiltroServicio" class="dir-filter-select" onchange="filtrarTablaEnVivo()" title="Filtrar por servicio">
                            <option value="TODOS">Todos los servicios</option>
                            <c:forEach items="${servicios}" var="srv">
                                <option value="${srv.nombre}">${srv.nombre}</option>
                            </c:forEach>
                        </select>
                        <div class="dir-search-box">
                            <i class="fa fa-search"></i>
                            <input type="text" id="inputBusquedaRapida" name="filtro" value="${filtroActual}" placeholder="Buscar por nombre, DNI, especialidad..." oninput="filtrarTablaEnVivo()">
                        </div>
                        <c:if test="${not empty filtroActual}">
                            <a href="Controlador?accion=directorio" style="background: #f1f5f9; color: #475569; text-decoration: none; border-radius: 8px; padding: 0 0.85rem; height: 38px; font-weight: 600; font-size: 0.78rem; display: inline-flex; align-items: center;">
                                Limpiar
                            </a>
                        </c:if>
                    </form>
                </div>

                <!-- Tabla Puntual y Ordenada del Directorio -->
                <div class="dir-table-card">
                    <div style="width: 100%; overflow-x: auto;">
                        <table class="dir-table" id="tablaDirectorio">
                            <thead>
                                <tr>
                                    <th style="width: 11%;">DNI</th>
                                    <th style="width: 31%;">Colaborador</th>
                                    <th style="width: 22%;">Cargo / Régimen</th>
                                    <th style="width: 21%;">Servicio Asignado</th>
                                    <th style="width: 7%; text-align: center;">Estado</th>
                                    <th style="width: 8%; text-align: right;">Ficha</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${listaPersonal}" var="per">
                                    <tr class="fila-personal" data-grupo="${per.grupoOcupacional}" data-servicio="${per.nombreServicio}">
                                        <td>
                                            <span class="col-dni-mono">${per.dni}</span>
                                        </td>
                                        <td>
                                            <div class="col-avatar-wrap">
                                                <div class="col-avatar">
                                                    <c:choose>
                                                        <c:when test="${not empty per.fotoPerfil && per.fotoPerfil != 'default_nurse.png' && per.fotoPerfil != 'foto_perfil.png'}">
                                                            <img src="${per.fotoPerfil}" alt="Foto" style="width: 100%; height: 100%; object-fit: cover;" onerror="this.style.display='none'; this.nextElementSibling.style.display='block';">
                                                            <i class="fa fa-user" style="display: none;"></i>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <i class="fa fa-user"></i>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </div>
                                                <div>
                                                    <div class="col-name-text">${per.apellidos}, ${per.nombres}</div>
                                                    <c:if test="${not empty per.celularPersonal}">
                                                        <div style="font-size: 0.71rem; color: #64748b; font-weight: 500; margin-top: 1px;">
                                                            <i class="fa fa-phone" style="font-size: 0.64rem; color: #94a3b8;"></i> ${per.celularPersonal}
                                                        </div>
                                                    </c:if>
                                                </div>
                                            </div>
                                        </td>
                                        <td>
                                            <div class="col-cargo-text">${per.cargo}</div>
                                            <div style="font-size: 0.71rem; color: #64748b; font-weight: 600; margin-top: 1px;">
                                                ${per.regimen}<c:if test="${per.tieneEspecialidad == 'SI' && not empty per.especialidad1 && per.especialidad1 != 'NINGUNA'}"> · <span style="color: #0284c7;">${per.especialidad1}</span></c:if>
                                            </div>
                                        </td>
                                        <td>
                                            <span class="col-servicio-text">
                                                <i class="fa fa-hospital"></i>
                                                <span>${per.nombreServicio}</span>
                                            </span>
                                        </td>
                                        <td style="text-align: center;">
                                            <span class="status-dot-pill">
                                                <i class="fa fa-check-circle"></i> Activo
                                            </span>
                                        </td>
                                        <td style="text-align: right;">
                                            <button type="button" 
                                                    class="btn-action-ficha"
                                                    data-id="${per.idPersonal}"
                                                    data-nombre="${per.apellidos}, ${per.nombres}"
                                                    data-tipodoc="${per.tipoDocumento}"
                                                    data-dni="${per.dni}"
                                                    data-sexo="${per.sexo}"
                                                    data-fechanac="${per.fechaNacimiento}"
                                                    data-celular="${per.celularPersonal}"
                                                    data-emergencia="${per.celularEmergencia}"
                                                    data-celinst="${per.celularInstitucional}"
                                                    data-correo="${per.correo}"
                                                    data-direccion="${per.direccion}"
                                                    data-distrito="${per.distrito}"
                                                    data-regimen="${per.regimen}"
                                                    data-convocatoria="${per.numeroConvocatoria}"
                                                    data-marcaje="${per.codigoMarcaje}"
                                                    data-cargo="${per.cargo}"
                                                    data-grupo="${per.grupoOcupacional}"
                                                    data-idservicio="${per.idServicio}"
                                                    data-fechainicio="${per.fechaInicioLaboral}"
                                                    data-carrera="${per.carrera}"
                                                    data-grado="${per.gradoAcademico}"
                                                    data-univ="${per.universidadInstituto}"
                                                    data-idiomas="${per.idiomas}"
                                                    data-cep="${per.colegiaturaCep}"
                                                    data-esthab="${per.estadoHabilitacion}"
                                                    data-vigencia="${per.vigenciaHabilitacion}"
                                                    data-tieneesp="${per.tieneEspecialidad}"
                                                    data-esp1="${per.especialidad1}"
                                                    data-estadoesp1="${per.estadoEspecialidad1}"
                                                    data-cicloesp1="${per.cicloEspecialidad1}"
                                                    data-tramesp1="${per.tramiteCepEsp1}"
                                                    data-rne1="${per.rneEspecialidad1}"
                                                    data-tieneesp2="${per.tieneEspecialidad2}"
                                                    data-esp2="${per.especialidad2}"
                                                    data-estadoesp2="${per.estadoEspecialidad2}"
                                                    data-cicloesp2="${per.cicloEspecialidad2}"
                                                    data-tramesp2="${per.tramiteCepEsp2}"
                                                    data-rne2="${per.rneEspecialidad2}"
                                                    data-tienemaestria="${per.tieneMaestria}"
                                                    data-mencionmaestria="${per.mencionMaestria}"
                                                    data-estadomaestria="${per.estadoMaestria}"
                                                    data-tienedoctorado="${per.tieneDoctorado}"
                                                    data-menciondoctorado="${per.mencionDoctorado}"
                                                    data-estadodoctorado="${per.estadoDoctorado}"
                                                    data-servicio="${per.nombreServicio}"
                                                    data-laboroant="${per.laboroAnteriormente}"
                                                    data-servant="${per.servicioAnterior}"
                                                    data-estadocivil="${per.estadoCivil}"
                                                    data-hijos="${per.numeroHijos}"
                                                    data-chaqueta="${per.tallaChaqueta}"
                                                    data-pantalon="${per.tallaPantalon}"
                                                    data-riesgo="${per.esPersonalRiesgo}"
                                                    data-comorbilidad="${per.diagnosticoComorbilidad}"
                                                    data-locker="${per.tieneLocker}"
                                                    data-numlocker="${per.numeroLocker}"
                                                    data-condlocker="${per.condicionLocker}"
                                                    data-ubilocker="${per.ubicacionLocker}"
                                                    data-archsunedu="${per.archivoSunedu}"
                                                    data-archhab="${per.archivoHabilitacion}"
                                                    data-fotoperfil="${per.fotoPerfil}"
                                                    data-comentarios="${per.comentariosEntrevista}"
                                                    onclick="abrirModalFicha(this)"
                                                    title="Ver Ficha de Personal">
                                                <i class="fa fa-id-card"></i> Ver Ficha
                                            </button>
                                        </td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty listaPersonal}">
                                    <tr>
                                        <td colspan="6" style="padding: 3rem 1.5rem; text-align: center; color: #64748b;">
                                            <div style="width: 52px; height: 52px; border-radius: 50%; background: #f1f5f9; color: #94a3b8; display: flex; align-items: center; justify-content: center; font-size: 1.5rem; margin: 0 auto 0.75rem auto;">
                                                <i class="fa fa-search"></i>
                                            </div>
                                            <strong style="color: #0f172a; font-size: 0.95rem; display: block; margin-bottom: 0.2rem;">Sin resultados</strong>
                                            No se encontraron colaboradores con ese criterio.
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

    <!-- =========================================================
         MODAL FICHA DE PERSONAL — ORDENADA POR PESTAÑAS Y GRILLAS
         ========================================================= -->
    <div class="ficha-modal-overlay" id="modalFichaDirectorio" onclick="if(event.target===this) cerrarModalFicha()">
        <div class="ficha-modal-card">
            <!-- Cabecera del Colaborador -->
            <div class="fm-header">
                <div class="fm-person">
                    <div class="fm-photo">
                        <img id="mfImgFoto" src="" alt="Foto" style="width: 100%; height: 100%; object-fit: cover; display: none;" onerror="this.style.display='none'; document.getElementById('mfIcoFoto').style.display='block';">
                        <i class="fa fa-user" id="mfIcoFoto"></i>
                    </div>
                    <div>
                        <h3 id="mfNombre" class="fm-name">-</h3>
                        <div class="fm-badges">
                            <span id="mfCargo" class="fm-badge-cargo">-</span>
                            <span id="mfServicioHeader" class="fm-badge-srv"><i class="fa fa-hospital"></i> -</span>
                            <span class="status-dot-pill"><i class="fa fa-check-circle"></i> Activo</span>
                        </div>
                    </div>
                </div>
                <button type="button" onclick="cerrarModalFicha()" style="background: #ffffff; border: 1px solid #cbd5e1; width: 34px; height: 34px; border-radius: 50%; font-size: 1rem; color: #64748b; cursor: pointer; display: flex; align-items: center; justify-content: center;">
                    <i class="fa fa-times"></i>
                </button>
            </div>

            <!-- Tarjeta destacada de Comentarios de la Entrevista (Dotación / RR.HH.) -->
            <div id="mfBoxComentarios" style="margin: 0.85rem 1.4rem 0.35rem; background: #fffdf5; border: 1.5px solid #fde68a; border-left: 5px solid #d97706; border-radius: 12px; padding: 0.85rem 1.15rem; display: flex; align-items: flex-start; gap: 0.85rem; box-shadow: 0 2px 6px rgba(217, 119, 6, 0.06);">
                <div style="width: 38px; height: 38px; border-radius: 10px; background: #fef3c7; color: #d97706; display: flex; align-items: center; justify-content: center; font-size: 1.15rem; flex-shrink: 0; box-shadow: 0 2px 5px rgba(217, 119, 6, 0.15);">
                    <i class="fa fa-comment-dots"></i>
                </div>
                <div style="flex: 1; min-width: 0;">
                    <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 0.25rem; flex-wrap: wrap; gap: 0.35rem;">
                        <strong style="color: #92400e; font-size: 0.82rem; text-transform: uppercase; letter-spacing: 0.02em;">
                            <i class="fa fa-clipboard-user me-1"></i> Comentarios de la Entrevista Personal / Notas Administrativas
                        </strong>
                        <span style="font-size: 0.68rem; font-weight: 700; color: #b45309; background: #fef3c7; padding: 0.12rem 0.5rem; border-radius: 6px; border: 1px solid #fcd34d;">
                            Observación de Dotación
                        </span>
                    </div>
                    <p id="mfComentariosTexto" style="margin: 0; font-size: 0.84rem; color: #78350f; line-height: 1.45; font-weight: 500;">
                        -
                    </p>
                </div>
            </div>

            <!-- Pestañas de organización -->
            <div class="fm-tabs-bar">
                <button type="button" class="fm-tab-btn active" onclick="cambiarTabFicha('tabGeneral', this)">
                    <i class="fa fa-id-card"></i> 1. Datos Personales y Laborales
                </button>
                <button type="button" class="fm-tab-btn" onclick="cambiarTabFicha('tabFormacion', this)">
                    <i class="fa fa-graduation-cap"></i> 2. Formación y Colegiatura
                </button>
                <button type="button" class="fm-tab-btn" onclick="cambiarTabFicha('tabAdicional', this)">
                    <i class="fa fa-heart-pulse"></i> 3. Datos Adicionales y Bienestar
                </button>
            </div>

            <!-- Contenido de la Ficha -->
            <div class="fm-body">
                <!-- PESTAÑA 1: DATOS PERSONALES Y LABORALES -->
                <div id="tabGeneral" class="fm-tab-pane active">
                    <div class="fm-section-card">
                        <div class="fm-sec-header">
                            <span><i class="fa fa-address-card"></i> Identificación y Datos de Contacto</span>
                        </div>
                        <div class="fm-grid-3">
                            <div class="fm-field">
                                <span class="fm-label">Documento de Identidad</span>
                                <div class="fm-val" id="mfDocumento">-</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">Fecha de Nacimiento</span>
                                <div class="fm-val" id="mfFechaNac">-</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">Sexo</span>
                                <div class="fm-val" id="mfSexo">-</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">Celular Personal</span>
                                <div class="fm-val" id="mfCelular" style="color: #0284c7;">-</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">Celular de Emergencia</span>
                                <div class="fm-val" id="mfEmergencia" style="color: #dc2626;">-</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">Celular Institucional</span>
                                <div class="fm-val" id="mfCelInst">-</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">Correo Electrónico</span>
                                <div class="fm-val" id="mfCorreo">-</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">Distrito de Residencia</span>
                                <div class="fm-val" id="mfDistrito">-</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">Dirección Actual</span>
                                <div class="fm-val" id="mfDireccion">-</div>
                            </div>
                        </div>
                    </div>

                    <div class="fm-section-card">
                        <div class="fm-sec-header">
                            <span><i class="fa fa-hospital-user"></i> Información Laboral en el INEN</span>
                        </div>
                        <div class="fm-grid-3">
                            <div class="fm-field">
                                <span class="fm-label">Servicio Asignado</span>
                                <div class="fm-val" id="mfServicioDetalle" style="color: #0b4f8a;">-</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">Régimen Laboral</span>
                                <div class="fm-val" id="mfRegimen">-</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">Código de Marcaje</span>
                                <div class="fm-val" id="mfMarcaje" style="font-family: monospace; color: #0369a1;">-</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">Fecha de Inicio Laboral</span>
                                <div class="fm-val" id="mfFechaInicio">-</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">N.° de Convocatoria / Ingreso</span>
                                <div class="fm-val" id="mfConvocatoria">-</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">Antecedente / Servicio Anterior</span>
                                <div class="fm-val" id="mfServAnt">-</div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- PESTAÑA 2: FORMACIÓN ACADÉMICA Y COLEGIATURA -->
                <div id="tabFormacion" class="fm-tab-pane">
                    <div class="fm-section-card">
                        <div class="fm-sec-header">
                            <span><i class="fa fa-graduation-cap"></i> Grado Académico, Especialidad y Posgrado</span>
                            <button type="button" id="mfBtnVerSunedu" onclick="abrirDocumentoPdfDirectorio('sunedu')" style="background: #eff6ff; color: #0284c7; border: 1px solid #bae6fd; border-radius: 6px; padding: 0.25rem 0.65rem; font-size: 0.73rem; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center; gap: 0.35rem;">
                                <i class="fa fa-file-pdf"></i> Ver Constancia SUNEDU
                            </button>
                        </div>
                        <div class="fm-grid-2">
                            <div class="fm-field">
                                <span class="fm-label">Grado Académico</span>
                                <div class="fm-val" id="mfGrado">-</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">Carrera / Profesión</span>
                                <div class="fm-val" id="mfCarrera">-</div>
                            </div>
                            <div class="fm-field span-2">
                                <span class="fm-label">Universidad / Instituto Superior</span>
                                <div class="fm-val" id="mfUniv" style="color: #0b4f8a;">-</div>
                            </div>
                            <div class="fm-field" id="mfBoxEsp1">
                                <span class="fm-label">Especialidad 1 y RNE</span>
                                <div class="fm-val" id="mfEsp1">-</div>
                            </div>
                            <div class="fm-field" id="mfBoxEsp2">
                                <span class="fm-label">Segunda Especialidad</span>
                                <div class="fm-val" id="mfEsp2">-</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">Maestría</span>
                                <div class="fm-val" id="mfMaestria">-</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">Doctorado</span>
                                <div class="fm-val" id="mfDoctorado">-</div>
                            </div>
                        </div>
                    </div>

                    <div class="fm-section-card" id="mfBoxCep">
                        <div class="fm-sec-header">
                            <span><i class="fa fa-certificate"></i> Colegiatura y Habilitación Profesional (CEP)</span>
                            <button type="button" id="mfBtnVerCep" onclick="abrirDocumentoPdfDirectorio('cep')" style="background: #f0fdf4; color: #15803d; border: 1px solid #86efac; border-radius: 6px; padding: 0.25rem 0.65rem; font-size: 0.73rem; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center; gap: 0.35rem;">
                                <i class="fa fa-file-pdf"></i> Ver Constancia CEP
                            </button>
                        </div>
                        <div class="fm-grid-3">
                            <div class="fm-field">
                                <span class="fm-label">Colegio Profesional</span>
                                <div class="fm-val">COLEGIO DE ENFERMEROS DEL PERÚ</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">N.° de Colegiatura CEP</span>
                                <div class="fm-val" id="mfCep" style="font-family: monospace; color: #0b4f8a;">-</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">Estado y Vigencia</span>
                                <div class="fm-val" id="mfEstHab">-</div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- PESTAÑA 3: DATOS ADICIONALES Y BIENESTAR -->
                <div id="tabAdicional" class="fm-tab-pane">
                    <div class="fm-section-card">
                        <div class="fm-sec-header">
                            <span><i class="fa fa-user-check"></i> Idiomas, Datos Familiares y Uniforme</span>
                        </div>
                        <div class="fm-grid-2">
                            <div class="fm-field span-2">
                                <span class="fm-label">Idiomas Adicionales</span>
                                <div class="fm-val" id="mfIdiomas">-</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">Estado Civil y N.° de Hijos</span>
                                <div class="fm-val" id="mfFamiliar">-</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">Talla de Uniforme (Chaqueta / Pantalón)</span>
                                <div class="fm-val" id="mfTallas">-</div>
                            </div>
                        </div>
                    </div>

                    <div class="fm-section-card">
                        <div class="fm-sec-header">
                            <span><i class="fa fa-heart-pulse"></i> Salud Ocupacional y Locker Institucional</span>
                        </div>
                        <div class="fm-grid-2">
                            <div class="fm-field">
                                <span class="fm-label">Situación de Riesgo / Comorbilidad</span>
                                <div class="fm-val" id="mfRiesgo">-</div>
                            </div>
                            <div class="fm-field">
                                <span class="fm-label">Asignación de Locker en el INEN</span>
                                <div class="fm-val" id="mfLocker">-</div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Pie del Modal -->
            <div class="fm-footer">
                <span style="font-size: 0.74rem; color: #64748b; font-weight: 500;">
                    <i class="fa fa-shield-halved" style="color: #0284c7;"></i> Expediente validado en SIGPE-INEN
                </span>
                <div style="display: flex; gap: 0.6rem;">
                    <button type="button" onclick="window.print()" style="background: #eff6ff; color: #0b4f8a; border: 1px solid #bfdbfe; padding: 0.5rem 1rem; border-radius: 8px; font-size: 0.8rem; font-weight: 700; font-family: inherit; cursor: pointer; display: inline-flex; align-items: center; gap: 0.4rem;">
                        <i class="fa fa-print"></i> Imprimir Ficha
                    </button>
                    <button type="button" onclick="cerrarModalFicha()" style="background: #0b4f8a; color: #ffffff; border: none; padding: 0.5rem 1.15rem; border-radius: 8px; font-size: 0.8rem; font-weight: 700; font-family: inherit; cursor: pointer;">
                        Cerrar
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- MODAL VISOR DE DOCUMENTOS PDF / CONSTANCIAS -->
    <div class="ficha-modal-overlay" id="modalVisorPdfDir" style="z-index: 10050;" onclick="if(event.target===this) this.style.display='none'">
        <div class="ficha-modal-card" style="max-width: 820px; width: 95%; padding: 1.35rem;">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 0.85rem; border-bottom: 1px solid #e2e8f0; padding-bottom: 0.65rem;">
                <h4 id="visorPdfTitulo" style="margin: 0; color: #0b4f8a; font-size: 1rem; font-weight: 800; display: flex; align-items: center; gap: 0.5rem;">
                    <i class="fa fa-file-pdf" style="color: #dc2626;"></i> Visor de Documento Institucional
                </h4>
                <button type="button" onclick="document.getElementById('modalVisorPdfDir').style.display='none'" style="background: transparent; border: none; font-size: 1.25rem; color: #94a3b8; cursor: pointer;">
                    <i class="fa fa-times"></i>
                </button>
            </div>
            <div id="visorPdfContenedor" style="background: #f8fafc; border: 1px solid #cbd5e1; border-radius: 10px; min-height: 440px; overflow: hidden; display: flex; align-items: center; justify-content: center;">
            </div>
            <div style="display: flex; justify-content: flex-end; gap: 0.65rem; margin-top: 0.9rem;">
                <a id="btnDescargarPdfDir" href="#" target="_blank" style="background: #0284c7; color: #ffffff; text-decoration: none; padding: 0.48rem 0.95rem; border-radius: 7px; font-weight: 700; font-size: 0.8rem; display: none; align-items: center; gap: 0.35rem;">
                    <i class="fa fa-external-link-alt"></i> Abrir en pestaña nueva
                </a>
                <button type="button" onclick="document.getElementById('modalVisorPdfDir').style.display='none'" style="background: #0b4f8a; color: #ffffff; border: none; padding: 0.48rem 1.15rem; border-radius: 7px; font-weight: 700; font-size: 0.8rem; cursor: pointer;">
                    Cerrar Visor
                </button>
            </div>
        </div>
    </div>

    <script>
        let actualArchivoSunedu = '';
        let actualArchivoCep = '';
        let actualDatosModal = {};
        let grupoActivoFiltro = 'TODOS';

        function filtrarPorGrupo(grupo, btnEl) {
            grupoActivoFiltro = grupo;
            document.querySelectorAll('.dir-group-pill').forEach(function(b) {
                b.classList.remove('active');
            });
            if (btnEl) btnEl.classList.add('active');
            filtrarTablaEnVivo();
        }

        function filtrarTablaEnVivo() {
            const q = (document.getElementById('inputBusquedaRapida').value || '').toLowerCase().trim();
            const selSrvEl = document.getElementById('selectFiltroServicio');
            const srvFiltro = selSrvEl ? selSrvEl.value : 'TODOS';
            const filas = document.querySelectorAll('#tablaDirectorio tbody tr.fila-personal');
            filas.forEach(function(tr) {
                const grp = (tr.getAttribute('data-grupo') || '').toUpperCase();
                const srv = (tr.getAttribute('data-servicio') || '').trim();
                const texto = (tr.innerText || '').toLowerCase();
                const coincideGrupo = (grupoActivoFiltro === 'TODOS' || grp === grupoActivoFiltro);
                const coincideSrv = (srvFiltro === 'TODOS' || srv === srvFiltro);
                const coincideTexto = (!q || texto.indexOf(q) !== -1);
                tr.style.display = (coincideGrupo && coincideSrv && coincideTexto) ? '' : 'none';
            });
        }

        function cambiarTabFicha(tabId, btnEl) {
            document.querySelectorAll('.fm-tab-pane').forEach(function(p) {
                p.classList.remove('active');
            });
            document.querySelectorAll('.fm-tab-btn').forEach(function(b) {
                b.classList.remove('active');
            });
            const target = document.getElementById(tabId);
            if (target) target.classList.add('active');
            if (btnEl) btnEl.classList.add('active');
        }

        function evaluarVigenciaFecha(fechaIso) {
            if (!fechaIso || fechaIso.trim() === '') {
                return {
                    vencido: false,
                    porVencer: false,
                    badgeHtml: '<span style="background:#dcfce7; color:#166534; padding:0.15rem 0.5rem; border-radius:6px; font-size:0.72rem; font-weight:800;"><i class="fa fa-check-circle"></i> HABILITADO</span>',
                    textoLateral: 'Vigencia activa'
                };
            }
            const partes = fechaIso.trim().split('-');
            if (partes.length !== 3) {
                return {
                    vencido: false,
                    porVencer: false,
                    badgeHtml: '<span style="background:#dcfce7; color:#166534; padding:0.15rem 0.5rem; border-radius:6px; font-size:0.72rem; font-weight:800;"><i class="fa fa-check-circle"></i> HABILITADO</span>',
                    textoLateral: 'Vence: ' + fechaIso
                };
            }
            const fechaVig = new Date(parseInt(partes[0], 10), parseInt(partes[1], 10) - 1, parseInt(partes[2], 10), 23, 59, 59);
            const hoy = new Date();
            const fechaFormateada = partes[2] + '/' + partes[1] + '/' + partes[0];
            const diffDias = Math.ceil((fechaVig - hoy) / (1000 * 60 * 60 * 24));

            if (diffDias < 0) {
                return {
                    vencido: true,
                    porVencer: false,
                    badgeHtml: '<span style="background:#fee2e2; color:#dc2626; border:1px solid #fca5a5; padding:0.15rem 0.5rem; border-radius:6px; font-size:0.72rem; font-weight:800;"><i class="fa fa-exclamation-triangle"></i> VENCIDO</span>',
                    textoLateral: 'Venció el: ' + fechaFormateada
                };
            } else if (diffDias <= 30) {
                return {
                    vencido: false,
                    porVencer: true,
                    badgeHtml: '<span style="background:#fef3c7; color:#b45309; border:1px solid #fcd34d; padding:0.15rem 0.5rem; border-radius:6px; font-size:0.72rem; font-weight:800;"><i class="fa fa-bell"></i> POR VENCER</span>',
                    textoLateral: 'Vence el: ' + fechaFormateada
                };
            } else {
                return {
                    vencido: false,
                    porVencer: false,
                    badgeHtml: '<span style="background:#dcfce7; color:#166534; padding:0.15rem 0.5rem; border-radius:6px; font-size:0.72rem; font-weight:800;"><i class="fa fa-check-circle"></i> HABILITADO</span>',
                    textoLateral: 'Vence el: ' + fechaFormateada
                };
            }
        }

        function abrirModalFicha(btn) {
            const d = btn.dataset;
            actualDatosModal = d;
            actualArchivoSunedu = d.archsunedu || 'constancia_sunedu.pdf';
            actualArchivoCep = d.archhab || 'constancia_cep.pdf';

            // Siempre iniciar en la primera pestaña
            const firstTabBtn = document.querySelector('.fm-tab-btn');
            cambiarTabFicha('tabGeneral', firstTabBtn);

            // Foto de perfil
            const imgFoto = document.getElementById('mfImgFoto');
            const icoFoto = document.getElementById('mfIcoFoto');
            if (d.fotoperfil && d.fotoperfil !== 'default_nurse.png' && d.fotoperfil !== 'foto_perfil.png') {
                imgFoto.src = d.fotoperfil;
                imgFoto.style.display = 'block';
                icoFoto.style.display = 'none';
            } else {
                imgFoto.style.display = 'none';
                icoFoto.style.display = 'block';
            }

            document.getElementById('mfNombre').innerText = d.nombre || '-';
            document.getElementById('mfCargo').innerText = d.cargo || '-';
            document.getElementById('mfServicioHeader').innerHTML = '<i class="fa fa-hospital"></i> ' + (d.servicio || 'ENFERMERIA');

            // Comentarios de la Entrevista Personal
            const coment = (d.comentarios || '').trim();
            const boxComent = document.getElementById('mfBoxComentarios');
            const txtComent = document.getElementById('mfComentariosTexto');
            if (coment && coment !== 'null' && coment !== 'NINGUNO') {
                txtComent.innerText = '"' + coment + '"';
                boxComent.style.display = 'flex';
            } else {
                txtComent.innerText = 'Sin notas ni observaciones registradas en la entrevista.';
                boxComent.style.display = 'flex';
            }

            // Pestaña 1: Identificación, Contacto y Laboral
            document.getElementById('mfDocumento').innerText = (d.tipodoc || 'DNI') + ': ' + (d.dni || '-');
            document.getElementById('mfSexo').innerText = d.sexo || '-';
            document.getElementById('mfFechaNac').innerText = d.fechanac || 'No registrada';
            document.getElementById('mfCelular').innerText = d.celular || 'No registrado';
            document.getElementById('mfEmergencia').innerText = d.emergencia || 'No registrado';
            document.getElementById('mfCorreo').innerText = d.correo || 'No registrado';
            document.getElementById('mfCelInst').innerText = (d.celinst && d.celinst !== '000000000' && d.celinst !== 'NO TIENE') ? d.celinst : 'NO TIENE';
            document.getElementById('mfDistrito').innerText = d.distrito || 'LIMA';
            document.getElementById('mfDireccion').innerText = d.direccion || 'No registrada';

            document.getElementById('mfServicioDetalle').innerText = d.servicio || '-';
            document.getElementById('mfRegimen').innerText = d.regimen || '-';
            document.getElementById('mfMarcaje').innerText = (d.marcaje && d.marcaje !== '0000' && d.marcaje !== 'NINGUNO') ? d.marcaje : 'No aplica (0000)';
            document.getElementById('mfFechaInicio').innerText = d.fechainicio || 'No registrada';
            document.getElementById('mfConvocatoria').innerText = (d.convocatoria && d.convocatoria !== 'null') ? d.convocatoria : 'SIN ESPECIFICAR';

            if (d.laboroant === 'SI' && d.servant && d.servant !== 'NINGUNO' && d.servant !== 'PERSONAL NUEVO') {
                document.getElementById('mfServAnt').innerText = d.servant;
            } else {
                document.getElementById('mfServAnt').innerText = 'Personal Nuevo';
            }

            // Pestaña 2: Formación Académica y Colegiatura
            document.getElementById('mfGrado').innerText = d.grado || '-';
            document.getElementById('mfCarrera').innerText = d.carrera || '-';
            document.getElementById('mfUniv').innerText = (d.univ && d.univ !== 'NO ESPECIFICADO') ? d.univ : 'NO ESPECIFICADO';

            if (d.tieneesp === 'SI' && d.esp1 && d.esp1 !== 'NINGUNA') {
                let txtEsp1 = d.esp1;
                if (d.estadoesp1 && d.estadoesp1 !== 'NINGUNO') txtEsp1 += ' (' + d.estadoesp1 + ')';
                if (d.rne1) txtEsp1 += ' • RNE: ' + d.rne1;
                document.getElementById('mfEsp1').innerText = txtEsp1;
            } else {
                document.getElementById('mfEsp1').innerText = 'No registra especialidad';
            }

            if (d.tieneesp2 === 'SI' && d.esp2 && d.esp2 !== 'NINGUNA') {
                let txtEsp2 = d.esp2;
                if (d.rne2) txtEsp2 += ' • RNE: ' + d.rne2;
                document.getElementById('mfEsp2').innerText = txtEsp2;
            } else {
                document.getElementById('mfEsp2').innerText = 'No registra';
            }

            if (d.tienemaestria === 'SI' && d.mencionmaestria && d.mencionmaestria !== 'NINGUNA') {
                document.getElementById('mfMaestria').innerText = d.mencionmaestria + ' (' + (d.estadomaestria || 'EGRESADO/MAGISTER') + ')';
            } else {
                document.getElementById('mfMaestria').innerText = 'No registra';
            }

            if (d.tienedoctorado === 'SI' && d.menciondoctorado && d.menciondoctorado !== 'NINGUNA') {
                document.getElementById('mfDoctorado').innerText = d.menciondoctorado + ' (' + (d.estadodoctorado || 'DOCTOR') + ')';
            } else {
                document.getElementById('mfDoctorado').innerText = 'No registra';
            }

            if (d.cep === '0000' || d.grupo === 'TECNICO' || d.grupo === 'ADMINISTRATIVO') {
                document.getElementById('mfBoxCep').style.display = 'none';
                document.getElementById('mfBtnVerSunedu').style.display = 'none';
            } else {
                document.getElementById('mfBoxCep').style.display = 'block';
                document.getElementById('mfBtnVerSunedu').style.display = 'inline-flex';
                document.getElementById('mfCep').innerText = 'CEP ' + d.cep;
                const infoVig = evaluarVigenciaFecha(d.vigencia);
                document.getElementById('mfEstHab').innerHTML = infoVig.badgeHtml + ' <span style="margin-left:6px; font-size:0.76rem; color:#475569;">' + infoVig.textoLateral + '</span>';
            }

            // Pestaña 3: Información Adicional y Bienestar
            document.getElementById('mfIdiomas').innerText = (d.idiomas && d.idiomas !== 'NINGUNO') ? d.idiomas : 'Ninguno registrado';
            document.getElementById('mfFamiliar').innerText = (d.estadocivil || 'POR COMPLETAR') + ' • Hijos: ' + (d.hijos || '0');
            document.getElementById('mfTallas').innerText = 'Chaqueta: ' + (d.chaqueta || 'POR COMPLETAR') + ' / Pantalón: ' + (d.pantalon || 'POR COMPLETAR');
            document.getElementById('mfRiesgo').innerText = (d.riesgo === 'SI')
                ? ('SÍ — ' + (d.comorbilidad || 'Validado por Salud Ocupacional'))
                : 'NO (Sin comorbilidad registrada)';
            document.getElementById('mfLocker').innerText = (d.locker === 'SI')
                ? ('Locker N.° ' + (d.numlocker || '-') + ' (' + (d.condlocker || '-') + ' • ' + (d.ubilocker || '-') + ')')
                : 'No cuenta con locker asignado';

            document.getElementById('modalFichaDirectorio').style.display = 'flex';
        }

        function cerrarModalFicha() {
            document.getElementById('modalFichaDirectorio').style.display = 'none';
        }

        function abrirDocumentoPdfDirectorio(tipo) {
            const ruta = (tipo === 'sunedu') ? actualArchivoSunedu : actualArchivoCep;
            const titulo = (tipo === 'sunedu')
                ? 'Constancia SUNEDU — ' + (actualDatosModal.nombre || '')
                : 'Constancia de Habilitación CEP — ' + (actualDatosModal.nombre || '');

            document.getElementById('visorPdfTitulo').innerHTML = '<i class="fa fa-file-pdf" style="color:#dc2626;"></i> ' + titulo;
            const cont = document.getElementById('visorPdfContenedor');
            const btnExt = document.getElementById('btnDescargarPdfDir');

            if (ruta && ruta.startsWith('uploads/')) {
                cont.innerHTML = '<iframe src="' + ruta + '" style="width:100%; height:480px; border:none;"></iframe>';
                btnExt.href = ruta;
                btnExt.style.display = 'inline-flex';
            } else if (tipo === 'sunedu') {
                cont.innerHTML = '<div style="padding:1rem; text-align:center;"><img src="img/ejemplo_sunedu.png" alt="Constancia SUNEDU" style="max-width:100%; max-height:440px; border-radius:8px;"></div>';
                btnExt.style.display = 'none';
            } else {
                const info = evaluarVigenciaFecha(actualDatosModal.vigencia);
                cont.innerHTML =
                    '<div style="padding:2rem; max-width:540px; text-align:center; background:#ffffff; border:2px solid #059669; border-radius:12px; margin:1rem;">' +
                    '<div style="font-size:2.4rem; color:#059669; margin-bottom:0.5rem;"><i class="fa fa-certificate"></i></div>' +
                    '<h3 style="margin:0 0 0.35rem; color:#004884;">COLEGIO DE ENFERMEROS DEL PERÚ</h3>' +
                    '<p style="margin:0 0 1rem; color:#64748b; font-size:0.85rem;">Constancia Institucional de Habilitación Profesional</p>' +
                    '<div style="text-align:left; background:#f8fafc; padding:1rem; border-radius:8px; font-size:0.85rem; line-height:1.6;">' +
                    '<div><strong>Licenciada(o):</strong> ' + (actualDatosModal.nombre || '-') + '</div>' +
                    '<div><strong>N.° Colegiatura CEP:</strong> ' + (actualDatosModal.cep || '-') + '</div>' +
                    '<div><strong>Estado Actual:</strong> ' + info.badgeHtml + '</div>' +
                    '<div><strong>Vigencia registrada:</strong> ' + (actualDatosModal.vigencia || 'Vigente') + '</div>' +
                    '</div></div>';
                btnExt.style.display = 'none';
            }

            document.getElementById('modalVisorPdfDir').style.display = 'flex';
        }
    </script>
</body>
</html>
