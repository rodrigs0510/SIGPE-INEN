<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Roles y Accesos | SIGPE-INEN</title>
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
            flex-shrink: 0;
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

        .btn-top-nuevo {
            background: #0b4f8a;
            color: #ffffff;
            border: none;
            text-decoration: none;
            padding: 0.55rem 1.1rem;
            border-radius: 9px;
            font-weight: 700;
            font-size: 0.8rem;
            font-family: inherit;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.45rem;
            transition: all 0.15s;
        }
        .btn-top-nuevo:hover {
            background: #083b68;
        }

        /* =========================================================
           SECCIÓN 1: CONSTRUCTOR DE ROLES ESTILO DISCORD
           ========================================================= */
        .dc-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            box-shadow: 0 2px 10px rgba(15, 23, 42, 0.03);
            display: grid;
            grid-template-columns: 285px 1fr;
            overflow: hidden;
            margin-bottom: 1.5rem;
        }

        /* Columna izquierda: Lista de Roles */
        .dc-roles-sidebar {
            background: #f8fafc;
            border-right: 1px solid #e2e8f0;
            padding: 1rem;
            display: flex;
            flex-direction: column;
            gap: 0.65rem;
        }

        .dc-sidebar-top {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 0 0.25rem 0.45rem 0.25rem;
            border-bottom: 1px solid #e2e8f0;
        }

        .dc-sidebar-label {
            font-size: 0.72rem;
            font-weight: 800;
            color: #64748b;
            text-transform: uppercase;
            letter-spacing: 0.05em;
        }

        .dc-roles-list {
            display: flex;
            flex-direction: column;
            gap: 0.35rem;
        }

        .dc-role-item {
            width: 100%;
            background: transparent;
            border: 1px solid transparent;
            border-radius: 9px;
            padding: 0.58rem 0.75rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 0.5rem;
            cursor: pointer;
            font-family: inherit;
            text-align: left;
            transition: all 0.15s;
            color: #334155;
        }
        .dc-role-item:hover {
            background: #eef2f6;
            color: #0f172a;
        }
        .dc-role-item.active {
            background: #ffffff;
            border-color: #93c5fd;
            color: #0b4f8a;
            box-shadow: 0 2px 6px rgba(2, 132, 199, 0.08);
        }

        .dc-role-left {
            display: flex;
            align-items: center;
            gap: 0.55rem;
            min-width: 0;
        }

        .dc-role-dot {
            width: 11px;
            height: 11px;
            border-radius: 50%;
            flex-shrink: 0;
        }

        .dc-role-name {
            font-size: 0.78rem;
            font-weight: 700;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }

        .dc-role-count {
            background: #e2e8f0;
            color: #475569;
            font-size: 0.68rem;
            font-weight: 700;
            padding: 0.08rem 0.48rem;
            border-radius: 20px;
            flex-shrink: 0;
        }
        .dc-role-item.active .dc-role-count {
            background: #eff6ff;
            color: #0b4f8a;
            border: 1px solid #bfdbfe;
        }

        /* Columna derecha: Configuración e Interruptores ON/OFF */
        .dc-role-editor {
            padding: 1.25rem 1.5rem;
            display: flex;
            flex-direction: column;
            gap: 1.1rem;
        }

        .dc-editor-head {
            display: flex;
            align-items: flex-start;
            justify-content: space-between;
            gap: 1rem;
            flex-wrap: wrap;
            padding-bottom: 0.9rem;
            border-bottom: 1px solid #f1f5f9;
        }

        .dc-meta-grid {
            display: grid;
            grid-template-columns: 1.2fr 1fr 1.2fr;
            gap: 0.85rem;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 11px;
            padding: 0.9rem 1rem;
        }

        .dc-field label {
            display: block;
            font-size: 0.69rem;
            font-weight: 700;
            color: #64748b;
            text-transform: uppercase;
            letter-spacing: 0.03em;
            margin-bottom: 0.3rem;
        }

        .dc-input, .dc-select {
            width: 100%;
            height: 37px;
            border-radius: 8px;
            border: 1px solid #cbd5e1;
            background: #ffffff;
            padding: 0 0.75rem;
            font-size: 0.8rem;
            font-weight: 600;
            color: #0f172a;
            font-family: inherit;
            box-sizing: border-box;
            outline: none;
        }
        .dc-input:focus, .dc-select:focus {
            border-color: #0284c7;
            box-shadow: 0 0 0 3px rgba(2, 132, 199, 0.1);
        }
        .dc-input[readonly] {
            background: #f1f5f9;
            color: #475569;
        }

        .dc-color-row {
            display: flex;
            align-items: center;
            gap: 0.42rem;
            flex-wrap: wrap;
            min-height: 37px;
        }

        .dc-color-swatch {
            width: 24px;
            height: 24px;
            border-radius: 50%;
            border: 2.5px solid transparent;
            cursor: pointer;
            transition: transform 0.12s;
            padding: 0;
        }
        .dc-color-swatch:hover {
            transform: scale(1.1);
        }
        .dc-color-swatch.selected {
            border-color: #0f172a;
            box-shadow: 0 0 0 2px #ffffff inset;
        }

        /* Grilla de Interruptores estilo Discord */
        .dc-switches-title {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 0.5rem;
            flex-wrap: wrap;
        }

        .dc-switches-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 0.65rem;
        }

        .dc-switch-row {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            padding: 0.7rem 0.9rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 0.85rem;
            transition: all 0.15s;
        }
        .dc-switch-row:hover {
            border-color: #cbd5e1;
            background: #f8fafc;
        }
        .dc-switch-row.is-on {
            border-color: #bae6fd;
            background: #f0f9ff;
        }

        .dc-sw-info {
            display: flex;
            align-items: center;
            gap: 0.7rem;
            min-width: 0;
        }

        .dc-sw-icon {
            width: 34px;
            height: 34px;
            border-radius: 9px;
            background: #f1f5f9;
            color: #475569;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.88rem;
            flex-shrink: 0;
        }
        .dc-switch-row.is-on .dc-sw-icon {
            background: #0284c7;
            color: #ffffff;
        }

        .dc-sw-title {
            font-size: 0.8rem;
            font-weight: 700;
            color: #0f172a;
            line-height: 1.2;
        }

        .dc-sw-desc {
            font-size: 0.7rem;
            color: #64748b;
            font-weight: 500;
            margin-top: 2px;
            line-height: 1.25;
        }

        /* Toggle Switch animado */
        .dc-toggle {
            position: relative;
            display: inline-block;
            width: 44px;
            height: 24px;
            flex-shrink: 0;
            cursor: pointer;
        }
        .dc-toggle input {
            opacity: 0;
            width: 0;
            height: 0;
        }
        .dc-slider {
            position: absolute;
            inset: 0;
            background-color: #cbd5e1;
            transition: 0.2s;
            border-radius: 24px;
        }
        .dc-slider:before {
            position: absolute;
            content: "";
            height: 18px;
            width: 18px;
            left: 3px;
            bottom: 3px;
            background-color: #ffffff;
            transition: 0.2s;
            border-radius: 50%;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.2);
        }
        .dc-toggle input:checked + .dc-slider {
            background-color: #10b981;
        }
        .dc-toggle input:checked + .dc-slider:before {
            transform: translateX(20px);
        }
        .dc-toggle input:disabled + .dc-slider {
            opacity: 0.65;
            cursor: not-allowed;
        }

        .dc-editor-footer {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 0.75rem;
            flex-wrap: wrap;
            padding-top: 0.85rem;
            border-top: 1px solid #f1f5f9;
        }

        .btn-save-role {
            background: #0b4f8a;
            color: #ffffff;
            border: none;
            border-radius: 9px;
            padding: 0.58rem 1.25rem;
            font-size: 0.82rem;
            font-weight: 700;
            font-family: inherit;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.45rem;
            transition: all 0.15s;
        }
        .btn-save-role:hover {
            background: #083b68;
        }

        .btn-del-role {
            background: #fef2f2;
            color: #dc2626;
            border: 1px solid #fecaca;
            border-radius: 8px;
            padding: 0.48rem 0.9rem;
            font-size: 0.76rem;
            font-weight: 700;
            font-family: inherit;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.35rem;
        }
        .btn-del-role:hover {
            background: #fee2e2;
        }

        /* =========================================================
           SECCIÓN 2: BUSCADOR DEL DIRECTORIO Y ASIGNACIÓN DE ROL
           ========================================================= */
        .assign-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            box-shadow: 0 2px 10px rgba(15, 23, 42, 0.03);
            overflow: hidden;
        }

        .assign-toolbar {
            padding: 1rem 1.25rem;
            border-bottom: 1px solid #e2e8f0;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 1rem;
            flex-wrap: wrap;
            background: #ffffff;
        }

        .assign-search-group {
            display: flex;
            align-items: center;
            gap: 0.6rem;
            flex: 1;
            max-width: 580px;
            min-width: 260px;
        }

        .assign-search-box {
            position: relative;
            flex: 1;
        }
        .assign-search-box i {
            position: absolute;
            left: 12px;
            top: 50%;
            transform: translateY(-50%);
            color: #94a3b8;
            font-size: 0.82rem;
        }
        .assign-search-box input {
            width: 100%;
            height: 38px;
            border-radius: 9px;
            border: 1px solid #cbd5e1;
            background: #f8fafc;
            padding-left: 2.2rem;
            padding-right: 0.85rem;
            font-size: 0.81rem;
            font-family: inherit;
            color: #0f172a;
            box-sizing: border-box;
            outline: none;
        }
        .assign-search-box input:focus {
            background: #ffffff;
            border-color: #0284c7;
            box-shadow: 0 0 0 3px rgba(2, 132, 199, 0.1);
        }

        .assign-table {
            width: 100%;
            border-collapse: collapse;
            text-align: left;
        }
        .assign-table thead tr {
            background: #f8fafc;
            border-bottom: 1px solid #e2e8f0;
        }
        .assign-table th {
            padding: 0.75rem 1.1rem;
            font-size: 0.71rem;
            font-weight: 700;
            color: #64748b;
            text-transform: uppercase;
            letter-spacing: 0.04em;
        }
        .assign-table tbody tr {
            border-bottom: 1px solid #f1f5f9;
        }
        .assign-table tbody tr:last-child {
            border-bottom: none;
        }
        .assign-table td {
            padding: 0.75rem 1.1rem;
            vertical-align: middle;
            font-size: 0.82rem;
        }

        .person-cell {
            display: flex;
            align-items: center;
            gap: 0.7rem;
        }
        .person-avatar {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            background: #eff6ff;
            border: 1.5px solid #bfdbfe;
            color: #0b4f8a;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.84rem;
            overflow: hidden;
            flex-shrink: 0;
        }

        .role-pill-preview {
            display: inline-flex;
            align-items: center;
            gap: 0.35rem;
            padding: 0.18rem 0.55rem;
            border-radius: 20px;
            font-size: 0.7rem;
            font-weight: 700;
            background: #f1f5f9;
            color: #1e293b;
            border: 1px solid #cbd5e1;
        }

        .row-select {
            width: 100%;
            height: 36px;
            border-radius: 8px;
            border: 1px solid #cbd5e1;
            background: #ffffff;
            padding: 0 0.65rem;
            font-size: 0.78rem;
            font-weight: 600;
            font-family: inherit;
            color: #0f172a;
            outline: none;
        }
        .row-select:focus {
            border-color: #0284c7;
        }

        .btn-assign-save {
            background: #eff6ff;
            color: #0b4f8a;
            border: 1px solid #93c5fd;
            border-radius: 8px;
            height: 36px;
            padding: 0 0.9rem;
            font-size: 0.77rem;
            font-weight: 700;
            font-family: inherit;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 0.35rem;
            transition: all 0.15s;
            white-space: nowrap;
        }
        .btn-assign-save:hover {
            background: #0b4f8a;
            color: #ffffff;
            border-color: #0b4f8a;
        }

        .btn-alcance-srv {
            background: #f5f3ff;
            color: #6d28d9;
            border: 1px solid #ddd6fe;
            border-radius: 8px;
            height: 36px;
            padding: 0 0.65rem;
            font-size: 0.73rem;
            font-weight: 700;
            font-family: inherit;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.3rem;
            white-space: nowrap;
        }

        /* Modal limpio */
        .modal-overlay-dc {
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
        .modal-card-dc {
            background: #ffffff;
            border-radius: 16px;
            width: 100%;
            max-width: 480px;
            border: 1px solid #e2e8f0;
            box-shadow: 0 20px 45px rgba(15, 23, 42, 0.22);
            padding: 1.35rem 1.5rem;
            max-height: 90vh;
            overflow-y: auto;
        }

        /* Toast flotante de confirmación */
        .dc-toast {
            position: fixed;
            bottom: 22px;
            right: 22px;
            background: #0f172a;
            color: #ffffff;
            padding: 0.75rem 1.15rem;
            border-radius: 10px;
            font-size: 0.81rem;
            font-weight: 600;
            box-shadow: 0 10px 25px rgba(15, 23, 42, 0.25);
            display: none;
            align-items: center;
            gap: 0.55rem;
            z-index: 10500;
        }

        /* =========================================================
           ADAPTACIÓN COMPLETA PARA CELULARES Y TABLETS
           ========================================================= */
        @media (max-width: 960px) {
            .main-view-content {
                padding: 1rem 0.9rem 2.5rem 0.9rem;
            }
            .dc-card {
                grid-template-columns: 1fr;
            }
            .dc-roles-sidebar {
                border-right: none;
                border-bottom: 1px solid #e2e8f0;
                padding: 0.85rem;
            }
            .dc-roles-list {
                flex-direction: row;
                overflow-x: auto;
                padding-bottom: 4px;
                gap: 0.45rem;
            }
            .dc-role-item {
                width: auto;
                flex-shrink: 0;
                background: #ffffff;
                border-color: #e2e8f0;
                padding: 0.48rem 0.75rem;
            }
            .dc-meta-grid {
                grid-template-columns: 1fr;
            }
            .dc-switches-grid {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 768px) {
            .dc-role-editor {
                padding: 1rem;
            }
            .dc-editor-footer .btn-save-role {
                width: 100%;
                justify-content: center;
            }
            .assign-toolbar {
                padding: 0.9rem;
            }
            .assign-search-group {
                width: 100%;
                max-width: 100%;
                min-width: 0;
                flex-wrap: wrap;
            }
            .assign-search-box {
                min-width: 100%;
            }
            /* Convertir tabla de asignación en tarjetas móviles ordenadas */
            .assign-table thead {
                display: none;
            }
            .assign-table, .assign-table tbody {
                display: block;
                width: 100%;
            }
            .assign-table tbody tr.fila-asignacion {
                display: flex;
                flex-direction: column;
                gap: 0.65rem;
                padding: 0.95rem 1rem;
                border-bottom: 1px solid #e2e8f0;
            }
            .assign-table tbody tr.fila-asignacion td {
                padding: 0;
                width: 100%;
            }
            .mobile-field-lbl {
                display: block !important;
                font-size: 0.68rem;
                font-weight: 700;
                color: #64748b;
                text-transform: uppercase;
                margin-bottom: 0.22rem;
            }
            .btn-assign-save {
                width: 100%;
                height: 38px;
            }
        }
    </style>
</head>
<body>
    <div class="dashboard-layout">
        <jsp:include page="menu_lateral.jsp">
            <jsp:param name="activo" value="roles"/>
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
                <!-- Cabecera Principal -->
                <div class="dir-header-row">
                    <div class="dir-title-group">
                        <div class="dir-title-icon">
                            <i class="fa fa-user-shield"></i>
                        </div>
                        <div>
                            <h2>Roles y Accesos</h2>
                            <small>Cree roles estilo Discord, active sus accesos con botones y asígnelos al personal</small>
                        </div>
                    </div>
                    <button type="button" class="btn-top-nuevo" onclick="abrirModalNuevoRol()">
                        <i class="fa fa-plus-circle"></i> Crear Nuevo Rol
                    </button>
                </div>

                <c:if test="${param.msg == 'creado'}">
                    <div style="background: #dcfce7; border: 1px solid #86efac; color: #166534; padding: 0.72rem 1rem; border-radius: 10px; margin-bottom: 1rem; font-size: 0.82rem; font-weight: 600; display: flex; align-items: center; gap: 0.5rem;">
                        <i class="fa fa-check-circle"></i> ¡Nuevo rol creado correctamente! Configure abajo sus botones de acceso.
                    </div>
                </c:if>
                <c:if test="${param.err == 'duplicado'}">
                    <div style="background: #fee2e2; border: 1px solid #fca5a5; color: #991b1b; padding: 0.72rem 1rem; border-radius: 10px; margin-bottom: 1rem; font-size: 0.82rem; font-weight: 600; display: flex; align-items: center; gap: 0.5rem;">
                        <i class="fa fa-exclamation-circle"></i> Ya existe un rol con ese nombre o el nombre ingresado no es válido.
                    </div>
                </c:if>

                <!-- =========================================================
                     PARTE SUPERIOR: CONSTRUCTOR DE ROLES E INTERRUPTORES ON/OFF
                     ========================================================= -->
                <div class="dc-card">
                    <!-- Lista Lateral de Roles -->
                    <aside class="dc-roles-sidebar">
                        <div class="dc-sidebar-top">
                            <span class="dc-sidebar-label"><i class="fa fa-tags"></i> Roles (${listaRoles.size()})</span>
                            <button type="button" onclick="abrirModalNuevoRol()" style="background: #eff6ff; color: #0b4f8a; border: 1px solid #bfdbfe; border-radius: 6px; padding: 0.18rem 0.5rem; font-size: 0.7rem; font-weight: 700; font-family: inherit; cursor: pointer;">
                                + Nuevo
                            </button>
                        </div>
                        <div class="dc-roles-list" id="listaRolesSidebar">
                            <c:forEach items="${listaRoles}" var="r">
                                <button type="button"
                                        class="dc-role-item ${rolSeleccionado != null && rolSeleccionado.idRol == r.idRol ? 'active' : ''}"
                                        id="btnRolItem_${r.idRol}"
                                        data-id="${r.idRol}"
                                        data-nombre="${r.nombreRol}"
                                        data-desc="${r.descripcion}"
                                        data-color="${r.colorHex}"
                                        data-alcance="${r.tipoAlcance}"
                                        data-protegido="${r.esProtegido ? '1' : '0'}"
                                        data-p-directorio="${r.permDirectorio ? '1' : '0'}"
                                        data-p-solicitudes="${r.permSolicitudes ? '1' : '0'}"
                                        data-p-roles="${r.permRoles ? '1' : '0'}"
                                        data-p-asignacion="${r.permAsignacion ? '1' : '0'}"
                                        data-p-turnos="${r.permTurnos ? '1' : '0'}"
                                        data-p-vacaciones="${r.permVacaciones ? '1' : '0'}"
                                        data-p-descansos="${r.permDescansos ? '1' : '0'}"
                                        data-p-cambios="${r.permCambios ? '1' : '0'}"
                                        data-p-marcaje="${r.permMarcaje ? '1' : '0'}"
                                        data-p-micuenta="1"
                                        onclick="seleccionarRolEnPanel(this)">
                                    <span class="dc-role-left">
                                        <span class="dc-role-dot" style="background: ${r.colorHex};"></span>
                                        <span class="dc-role-name">${r.nombreRol}</span>
                                    </span>
                                    <span class="dc-role-count" id="countRol_${r.idRol}">${r.totalMiembros}</span>
                                </button>
                            </c:forEach>
                        </div>
                    </aside>

                    <!-- Panel Derecho: Interruptores del Rol Seleccionado -->
                    <section class="dc-role-editor">
                        <form id="formPermisosRol" action="Controlador" method="POST" onsubmit="return guardarPermisosRolAjax(event)">
                            <input type="hidden" name="accion" value="guardarpermisosrol">
                            <input type="hidden" name="idRolEdit" id="inputIdRolEdit" value="${rolSeleccionado.idRol}">
                            <input type="hidden" name="txtColorRolEdit" id="inputColorRolEdit" value="${rolSeleccionado.colorHex}">

                            <div class="dc-editor-head">
                                <div style="display: flex; align-items: center; gap: 0.65rem; flex-wrap: wrap;">
                                    <span id="dotRolHeader" style="width: 14px; height: 14px; border-radius: 50%; background: ${rolSeleccionado.colorHex}; display: inline-block;"></span>
                                    <h3 id="lblNombreRolHeader" style="margin: 0; font-size: 1.05rem; font-weight: 800; color: #0f172a;">
                                        <c:out value="${rolSeleccionado.nombreRol}"/>
                                    </h3>
                                    <span id="badgeProtegidoHeader" style="display: ${rolSeleccionado.esProtegido ? 'inline-flex' : 'none'}; align-items: center; gap: 0.25rem; background: #fef3c7; color: #b45309; border: 1px solid #fde68a; border-radius: 6px; padding: 0.14rem 0.5rem; font-size: 0.68rem; font-weight: 700;">
                                        <i class="fa fa-lock"></i> Rol Institucional Base
                                    </span>
                                </div>
                                <span id="badgeResumenActivos" style="background: #eff6ff; color: #0b4f8a; border: 1px solid #bfdbfe; border-radius: 20px; padding: 0.22rem 0.7rem; font-size: 0.73rem; font-weight: 700;">
                                    ${rolSeleccionado.totalPermisosActivos} / 10 botones activos
                                </span>
                            </div>

                            <!-- Datos básicos del rol -->
                            <div class="dc-meta-grid" style="margin-bottom: 1rem;">
                                <div class="dc-field">
                                    <label>Nombre del Rol</label>
                                    <input type="text" name="txtNombreRolEdit" id="txtNombreRolEdit" class="dc-input"
                                           value="${rolSeleccionado.nombreRol}"
                                           ${rolSeleccionado.esProtegido ? 'readonly' : ''} required>
                                </div>
                                <div class="dc-field">
                                    <label>Alcance de Servicios</label>
                                    <select name="cboAlcanceRolEdit" id="cboAlcanceRolEdit" class="dc-select">
                                        <option value="TODOS" ${rolSeleccionado.tipoAlcance == 'TODOS' ? 'selected' : ''}>Todos los servicios (Global)</option>
                                        <option value="MULTIPLES" ${rolSeleccionado.tipoAlcance == 'MULTIPLES' ? 'selected' : ''}>Bloque de servicios asignados</option>
                                        <option value="PROPIO" ${rolSeleccionado.tipoAlcance == 'PROPIO' ? 'selected' : ''}>Solo su servicio actual</option>
                                    </select>
                                </div>
                                <div class="dc-field">
                                    <label>Color Distintivo</label>
                                    <div class="dc-color-row" id="paletaColoresEdit">
                                        <button type="button" class="dc-color-swatch" data-hex="#0284c7" style="background:#0284c7;" onclick="elegirColorEdit('#0284c7')"></button>
                                        <button type="button" class="dc-color-swatch" data-hex="#0b4f8a" style="background:#0b4f8a;" onclick="elegirColorEdit('#0b4f8a')"></button>
                                        <button type="button" class="dc-color-swatch" data-hex="#b45309" style="background:#b45309;" onclick="elegirColorEdit('#b45309')"></button>
                                        <button type="button" class="dc-color-swatch" data-hex="#7c3aed" style="background:#7c3aed;" onclick="elegirColorEdit('#7c3aed')"></button>
                                        <button type="button" class="dc-color-swatch" data-hex="#0d9488" style="background:#0d9488;" onclick="elegirColorEdit('#0d9488')"></button>
                                        <button type="button" class="dc-color-swatch" data-hex="#15803d" style="background:#15803d;" onclick="elegirColorEdit('#15803d')"></button>
                                        <button type="button" class="dc-color-swatch" data-hex="#dc2626" style="background:#dc2626;" onclick="elegirColorEdit('#dc2626')"></button>
                                        <button type="button" class="dc-color-swatch" data-hex="#475569" style="background:#475569;" onclick="elegirColorEdit('#475569')"></button>
                                    </div>
                                </div>
                                <div class="dc-field" style="grid-column: 1 / -1;">
                                    <label>Descripción / Función del Rol</label>
                                    <input type="text" name="txtDescripcionRolEdit" id="txtDescripcionRolEdit" class="dc-input"
                                           value="${rolSeleccionado.descripcion}" placeholder="Describa brevemente la responsabilidad de este rol...">
                                </div>
                            </div>

                            <!-- Botones / Interruptores ON-OFF por Apartado -->
                            <div class="dc-switches-title" style="margin-bottom: 0.65rem;">
                                <span style="font-size: 0.78rem; font-weight: 800; color: #0b4f8a; text-transform: uppercase; letter-spacing: 0.03em;">
                                    <i class="fa fa-sliders"></i> Botones de Acceso a los Apartados del Sistema
                                </span>
                                <div style="display: flex; gap: 0.45rem;">
                                    <button type="button" onclick="marcarTodosSwitches(true)" style="background:#f0fdf4; color:#15803d; border:1px solid #bbf7d0; border-radius:6px; padding:0.2rem 0.55rem; font-size:0.7rem; font-weight:700; font-family:inherit; cursor:pointer;">
                                        Activar todos
                                    </button>
                                    <button type="button" onclick="marcarTodosSwitches(false)" style="background:#f8fafc; color:#475569; border:1px solid #cbd5e1; border-radius:6px; padding:0.2rem 0.55rem; font-size:0.7rem; font-weight:700; font-family:inherit; cursor:pointer;">
                                        Solo básicos
                                    </button>
                                </div>
                            </div>

                            <div class="dc-switches-grid">
                                <div class="dc-switch-row ${rolSeleccionado.permDirectorio ? 'is-on' : ''}">
                                    <div class="dc-sw-info">
                                        <div class="dc-sw-icon"><i class="fa fa-address-book"></i></div>
                                        <div>
                                            <div class="dc-sw-title">Directorio de Personal</div>
                                            <div class="dc-sw-desc">Ver padrón general y consultar fichas completas</div>
                                        </div>
                                    </div>
                                    <label class="dc-toggle">
                                        <input type="checkbox" name="perm_directorio" id="sw_directorio" value="1" ${rolSeleccionado.permDirectorio ? 'checked' : ''} onchange="refrescarEstiloSwitch(this)">
                                        <span class="dc-slider"></span>
                                    </label>
                                </div>

                                <div class="dc-switch-row ${rolSeleccionado.permSolicitudes ? 'is-on' : ''}">
                                    <div class="dc-sw-info">
                                        <div class="dc-sw-icon"><i class="fa fa-user-check"></i></div>
                                        <div>
                                            <div class="dc-sw-title">Solicitudes de Ingreso</div>
                                            <div class="dc-sw-desc">Revisar registros nuevos y aprobar credenciales</div>
                                        </div>
                                    </div>
                                    <label class="dc-toggle">
                                        <input type="checkbox" name="perm_solicitudes" id="sw_solicitudes" value="1" ${rolSeleccionado.permSolicitudes ? 'checked' : ''} onchange="refrescarEstiloSwitch(this)">
                                        <span class="dc-slider"></span>
                                    </label>
                                </div>

                                <div class="dc-switch-row ${rolSeleccionado.permRoles ? 'is-on' : ''}">
                                    <div class="dc-sw-info">
                                        <div class="dc-sw-icon"><i class="fa fa-user-shield"></i></div>
                                        <div>
                                            <div class="dc-sw-title">Roles y Accesos</div>
                                            <div class="dc-sw-desc">Crear roles, configurar botones y asignar cargos</div>
                                        </div>
                                    </div>
                                    <label class="dc-toggle">
                                        <input type="checkbox" name="perm_roles" id="sw_roles" value="1" ${rolSeleccionado.permRoles ? 'checked' : ''} onchange="refrescarEstiloSwitch(this)">
                                        <span class="dc-slider"></span>
                                    </label>
                                </div>

                                <div class="dc-switch-row ${rolSeleccionado.permAsignacion ? 'is-on' : ''}">
                                    <div class="dc-sw-info">
                                        <div class="dc-sw-icon"><i class="fa fa-hospital-user"></i></div>
                                        <div>
                                            <div class="dc-sw-title">Asignación de Personal</div>
                                            <div class="dc-sw-desc">Distribuir personal en servicios y ver historial</div>
                                        </div>
                                    </div>
                                    <label class="dc-toggle">
                                        <input type="checkbox" name="perm_asignacion" id="sw_asignacion" value="1" ${rolSeleccionado.permAsignacion ? 'checked' : ''} onchange="refrescarEstiloSwitch(this)">
                                        <span class="dc-slider"></span>
                                    </label>
                                </div>

                                <div class="dc-switch-row ${rolSeleccionado.permTurnos ? 'is-on' : ''}">
                                    <div class="dc-sw-info">
                                        <div class="dc-sw-icon"><i class="fa fa-calendar-days"></i></div>
                                        <div>
                                            <div class="dc-sw-title">Rol de Turnos</div>
                                            <div class="dc-sw-desc">Programar o consultar programación mensual</div>
                                        </div>
                                    </div>
                                    <label class="dc-toggle">
                                        <input type="checkbox" name="perm_turnos" id="sw_turnos" value="1" ${rolSeleccionado.permTurnos ? 'checked' : ''} onchange="refrescarEstiloSwitch(this)">
                                        <span class="dc-slider"></span>
                                    </label>
                                </div>

                                <div class="dc-switch-row ${rolSeleccionado.permVacaciones ? 'is-on' : ''}">
                                    <div class="dc-sw-info">
                                        <div class="dc-sw-icon"><i class="fa fa-umbrella-beach"></i></div>
                                        <div>
                                            <div class="dc-sw-title">Vacaciones</div>
                                            <div class="dc-sw-desc">Registro y seguimiento de periodos vacacionales</div>
                                        </div>
                                    </div>
                                    <label class="dc-toggle">
                                        <input type="checkbox" name="perm_vacaciones" id="sw_vacaciones" value="1" ${rolSeleccionado.permVacaciones ? 'checked' : ''} onchange="refrescarEstiloSwitch(this)">
                                        <span class="dc-slider"></span>
                                    </label>
                                </div>

                                <div class="dc-switch-row ${rolSeleccionado.permDescansos ? 'is-on' : ''}">
                                    <div class="dc-sw-info">
                                        <div class="dc-sw-icon"><i class="fa fa-notes-medical"></i></div>
                                        <div>
                                            <div class="dc-sw-title">Descansos Médicos</div>
                                            <div class="dc-sw-desc">Subir certificados médicos y validar licencias</div>
                                        </div>
                                    </div>
                                    <label class="dc-toggle">
                                        <input type="checkbox" name="perm_descansos" id="sw_descansos" value="1" ${rolSeleccionado.permDescansos ? 'checked' : ''} onchange="refrescarEstiloSwitch(this)">
                                        <span class="dc-slider"></span>
                                    </label>
                                </div>

                                <div class="dc-switch-row ${rolSeleccionado.permCambios ? 'is-on' : ''}">
                                    <div class="dc-sw-info">
                                        <div class="dc-sw-icon"><i class="fa fa-right-left"></i></div>
                                        <div>
                                            <div class="dc-sw-title">Cambios de Turno</div>
                                            <div class="dc-sw-desc">Solicitar, aceptar o visar permutas de guardia</div>
                                        </div>
                                    </div>
                                    <label class="dc-toggle">
                                        <input type="checkbox" name="perm_cambios" id="sw_cambios" value="1" ${rolSeleccionado.permCambios ? 'checked' : ''} onchange="refrescarEstiloSwitch(this)">
                                        <span class="dc-slider"></span>
                                    </label>
                                </div>

                                <div class="dc-switch-row ${rolSeleccionado.permMarcaje ? 'is-on' : ''}">
                                    <div class="dc-sw-info">
                                        <div class="dc-sw-icon"><i class="fa fa-fingerprint"></i></div>
                                        <div>
                                            <div class="dc-sw-title">Marcaje de Terceros</div>
                                            <div class="dc-sw-desc">Consultar marcaciones cruzadas con el rol</div>
                                        </div>
                                    </div>
                                    <label class="dc-toggle">
                                        <input type="checkbox" name="perm_marcaje" id="sw_marcaje" value="1" ${rolSeleccionado.permMarcaje ? 'checked' : ''} onchange="refrescarEstiloSwitch(this)">
                                        <span class="dc-slider"></span>
                                    </label>
                                </div>

                                <div class="dc-switch-row is-on">
                                    <div class="dc-sw-info">
                                        <div class="dc-sw-icon"><i class="fa fa-id-badge"></i></div>
                                        <div>
                                            <div class="dc-sw-title">Mi Cuenta / Expediente</div>
                                            <div class="dc-sw-desc">Acceso permanente a su propia ficha personal</div>
                                        </div>
                                    </div>
                                    <label class="dc-toggle">
                                        <input type="checkbox" id="sw_micuenta" checked disabled>
                                        <span class="dc-slider"></span>
                                    </label>
                                </div>
                            </div>

                            <div class="dc-editor-footer" style="margin-top: 1.05rem;">
                                <div>
                                    <button type="button" id="btnEliminarRolActual" class="btn-del-role"
                                            style="display: ${rolSeleccionado.esProtegido ? 'none' : 'inline-flex'};"
                                            onclick="confirmarEliminarRol()">
                                        <i class="fa fa-trash-can"></i> Eliminar Rol
                                    </button>
                                </div>
                                <button type="submit" class="btn-save-role" id="btnGuardarPermisos">
                                    <i class="fa fa-floppy-disk"></i> Guardar Accesos del Rol
                                </button>
                            </div>
                        </form>
                    </section>
                </div>

                <!-- =========================================================
                     PARTE INFERIOR: BUSCADOR DEL DIRECTORIO PARA ASIGNAR CARGO Y ROL
                     ========================================================= -->
                <div class="assign-card">
                    <div class="assign-toolbar">
                        <div>
                            <h3 style="margin: 0; font-size: 1.02rem; font-weight: 800; color: #0f172a; display: flex; align-items: center; gap: 0.5rem;">
                                <i class="fa fa-users-gear" style="color: #0284c7;"></i> Asignar Cargo o Rol al Personal del Directorio
                            </h3>
                            <small style="color: #64748b; font-size: 0.77rem; font-weight: 500;">
                                Busque cualquier colaborador activo por nombre, DNI o servicio y asígnele su cargo o el rol creado
                            </small>
                        </div>

                        <div class="assign-search-group">
                            <select id="filtroRolDirectorio" class="row-select" style="max-width: 215px;" onchange="filtrarPersonalAsignacion()">
                                <option value="TODOS">Todos los roles</option>
                                <c:forEach items="${listaRoles}" var="rOpt">
                                    <option value="${rOpt.nombreRol}">${rOpt.nombreRol}</option>
                                </c:forEach>
                            </select>
                            <div class="assign-search-box">
                                <i class="fa fa-search"></i>
                                <input type="text" id="buscadorPersonalRol" placeholder="Buscar por nombre, apellidos, DNI o servicio..." oninput="filtrarPersonalAsignacion()">
                            </div>
                        </div>
                    </div>

                    <div style="width: 100%; overflow-x: auto;">
                        <table class="assign-table" id="tablaAsignacionRoles">
                            <thead>
                                <tr>
                                    <th style="width: 32%;">Colaborador del Directorio</th>
                                    <th style="width: 25%;">Cargo Institucional</th>
                                    <th style="width: 28%;">Rol del Sistema (Accesos)</th>
                                    <th style="width: 15%; text-align: right;">Acción</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${listaPersonal}" var="per">
                                    <c:set var="idsAlcanceCsv" value=""/>
                                    <c:if test="${not empty mapaAlcance[per.idPersonal]}">
                                        <c:forEach items="${mapaAlcance[per.idPersonal]}" var="idSrvItem" varStatus="st">
                                            <c:set var="idsAlcanceCsv" value="${idsAlcanceCsv}${st.first ? '' : ','}${idSrvItem}"/>
                                        </c:forEach>
                                    </c:if>
                                    <tr class="fila-asignacion"
                                        id="filaPer_${per.idPersonal}"
                                        data-rol="${per.rolSistema}"
                                        data-alcance-csv="${idsAlcanceCsv}">
                                        <td>
                                            <div class="person-cell">
                                                <div class="person-avatar">
                                                    <c:choose>
                                                        <c:when test="${not empty per.fotoPerfil && per.fotoPerfil != 'default_nurse.png' && per.fotoPerfil != 'foto_perfil.png'}">
                                                            <img src="${per.fotoPerfil}" alt="Foto" style="width:100%; height:100%; object-fit:cover;" onerror="this.style.display='none'; this.nextElementSibling.style.display='block';">
                                                            <i class="fa fa-user" style="display:none;"></i>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <i class="fa fa-user"></i>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </div>
                                                <div>
                                                    <div style="font-weight: 700; color: #0f172a; font-size: 0.83rem; text-transform: uppercase;">
                                                        ${per.apellidos}, ${per.nombres}
                                                    </div>
                                                    <div style="font-size: 0.72rem; color: #64748b; font-weight: 600; display: flex; align-items: center; gap: 0.45rem; flex-wrap: wrap; margin-top: 2px;">
                                                        <span>DNI: ${per.dni}</span>
                                                        <span>·</span>
                                                        <span style="color: #0284c7;"><i class="fa fa-hospital"></i> ${per.nombreServicio}</span>
                                                    </div>
                                                </div>
                                            </div>
                                        </td>

                                        <td>
                                            <span class="mobile-field-lbl" style="display:none;">Cargo Institucional</span>
                                            <select class="row-select sel-cargo-fila" id="cargoPer_${per.idPersonal}">
                                                <option value="ENFERMERA/O" ${per.cargo == 'ENFERMERA/O' ? 'selected' : ''}>ENFERMERA/O</option>
                                                <option value="ENFERMERA/O ESPECIALISTA" ${per.cargo == 'ENFERMERA/O ESPECIALISTA' ? 'selected' : ''}>ENFERMERA/O ESPECIALISTA</option>
                                                <option value="TECNICA/O EN ENFERMERIA" ${per.cargo == 'TECNICA/O EN ENFERMERIA' ? 'selected' : ''}>TECNICA/O EN ENFERMERIA</option>
                                                <option value="ASISTENTE ADMINISTRATIVA/O" ${per.cargo == 'ASISTENTE ADMINISTRATIVA/O' ? 'selected' : ''}>ASISTENTE ADMINISTRATIVA/O</option>
                                                <option value="TECNICO ADMINISTRATIVO" ${per.cargo == 'TECNICO ADMINISTRATIVO' ? 'selected' : ''}>TECNICO ADMINISTRATIVO</option>
                                                <option value="AUXILIAR ADMINISTRATIVO" ${per.cargo == 'AUXILIAR ADMINISTRATIVO' ? 'selected' : ''}>AUXILIAR ADMINISTRATIVO</option>
                                                <option value="DIGITADOR" ${per.cargo == 'DIGITADOR' ? 'selected' : ''}>DIGITADOR</option>
                                                <c:if test="${per.cargo != 'ENFERMERA/O' && per.cargo != 'ENFERMERA/O ESPECIALISTA' && per.cargo != 'TECNICA/O EN ENFERMERIA' && per.cargo != 'ASISTENTE ADMINISTRATIVA/O' && per.cargo != 'TECNICO ADMINISTRATIVO' && per.cargo != 'AUXILIAR ADMINISTRATIVO' && per.cargo != 'DIGITADOR'}">
                                                    <option value="${per.cargo}" selected>${per.cargo}</option>
                                                </c:if>
                                            </select>
                                        </td>

                                        <td>
                                            <span class="mobile-field-lbl" style="display:none;">Rol del Sistema</span>
                                            <div style="display: flex; align-items: center; gap: 0.4rem;">
                                                <select class="row-select sel-rol-fila" id="rolPer_${per.idPersonal}" onchange="verificarBotonAlcanceFila(${per.idPersonal})">
                                                    <c:forEach items="${listaRoles}" var="rDisp">
                                                        <option value="${rDisp.nombreRol}"
                                                                data-alcance="${rDisp.tipoAlcance}"
                                                                ${per.rolSistema == rDisp.nombreRol ? 'selected' : ''}>
                                                            ${rDisp.nombreRol}
                                                        </option>
                                                    </c:forEach>
                                                </select>
                                                <button type="button"
                                                        class="btn-alcance-srv"
                                                        id="btnAlcance_${per.idPersonal}"
                                                        style="display: none;"
                                                        onclick="abrirModalAlcanceServicios(${per.idPersonal}, '${per.apellidos}, ${per.nombres}')"
                                                        title="Seleccionar servicios a cargo">
                                                    <i class="fa fa-hospital"></i>
                                                    <span id="lblCantSrv_${per.idPersonal}">Servicios</span>
                                                </button>
                                            </div>
                                        </td>

                                        <td style="text-align: right;">
                                            <button type="button"
                                                    class="btn-assign-save"
                                                    id="btnGuardarPer_${per.idPersonal}"
                                                    onclick="guardarAsignacionPersonal(${per.idPersonal})">
                                                <i class="fa fa-check"></i> Asignar
                                            </button>
                                        </td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty listaPersonal}">
                                    <tr>
                                        <td colspan="4" style="padding: 2.5rem 1rem; text-align: center; color: #64748b;">
                                            No hay colaboradores aprobados en el Directorio todavía.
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

    <!-- MODAL CREAR NUEVO ROL ESTILO DISCORD -->
    <div class="modal-overlay-dc" id="modalNuevoRol" onclick="if(event.target===this) cerrarModalNuevoRol()">
        <div class="modal-card-dc">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 1rem; padding-bottom: 0.7rem; border-bottom: 1px solid #e2e8f0;">
                <div>
                    <h4 style="margin: 0; font-size: 1.02rem; font-weight: 800; color: #0f172a; display: flex; align-items: center; gap: 0.45rem;">
                        <i class="fa fa-plus-circle" style="color: #0284c7;"></i> Crear Nuevo Rol
                    </h4>
                    <small style="color: #64748b; font-size: 0.76rem;">Luego podrá encender o apagar sus botones de acceso</small>
                </div>
                <button type="button" onclick="cerrarModalNuevoRol()" style="background: transparent; border: none; font-size: 1.15rem; color: #94a3b8; cursor: pointer;">
                    <i class="fa fa-times"></i>
                </button>
            </div>

            <form action="Controlador" method="POST">
                <input type="hidden" name="accion" value="crearrolsistema">
                <input type="hidden" name="txtColorNuevoRol" id="inputColorNuevoRol" value="#0284c7">

                <div style="margin-bottom: 0.85rem;">
                    <label style="display:block; font-size:0.75rem; font-weight:700; color:#334155; margin-bottom:0.3rem;">Nombre del Rol *</label>
                    <input type="text" name="txtNombreNuevoRol" class="dc-input" placeholder="Ej. COORDINADOR DE DOTACION" style="text-transform: uppercase;" required>
                </div>

                <div style="margin-bottom: 0.85rem;">
                    <label style="display:block; font-size:0.75rem; font-weight:700; color:#334155; margin-bottom:0.3rem;">Alcance de Servicios</label>
                    <select name="cboAlcanceNuevoRol" class="dc-select">
                        <option value="PROPIO">Solo su servicio actual</option>
                        <option value="MULTIPLES">Bloque de múltiples servicios asignados</option>
                        <option value="TODOS">Todos los servicios del INEN (Global)</option>
                    </select>
                </div>

                <div style="margin-bottom: 0.85rem;">
                    <label style="display:block; font-size:0.75rem; font-weight:700; color:#334155; margin-bottom:0.3rem;">Color del Rol</label>
                    <div class="dc-color-row" id="paletaColoresNuevo">
                        <button type="button" class="dc-color-swatch selected" data-hex="#0284c7" style="background:#0284c7;" onclick="elegirColorNuevo('#0284c7', this)"></button>
                        <button type="button" class="dc-color-swatch" data-hex="#0b4f8a" style="background:#0b4f8a;" onclick="elegirColorNuevo('#0b4f8a', this)"></button>
                        <button type="button" class="dc-color-swatch" data-hex="#b45309" style="background:#b45309;" onclick="elegirColorNuevo('#b45309', this)"></button>
                        <button type="button" class="dc-color-swatch" data-hex="#7c3aed" style="background:#7c3aed;" onclick="elegirColorNuevo('#7c3aed', this)"></button>
                        <button type="button" class="dc-color-swatch" data-hex="#0d9488" style="background:#0d9488;" onclick="elegirColorNuevo('#0d9488', this)"></button>
                        <button type="button" class="dc-color-swatch" data-hex="#15803d" style="background:#15803d;" onclick="elegirColorNuevo('#15803d', this)"></button>
                        <button type="button" class="dc-color-swatch" data-hex="#dc2626" style="background:#dc2626;" onclick="elegirColorNuevo('#dc2626', this)"></button>
                    </div>
                </div>

                <div style="margin-bottom: 1.15rem;">
                    <label style="display:block; font-size:0.75rem; font-weight:700; color:#334155; margin-bottom:0.3rem;">Descripción breve</label>
                    <input type="text" name="txtDescNuevoRol" class="dc-input" placeholder="Ej. Apoyo administrativo en control de turnos y terceros">
                </div>

                <div style="display: flex; justify-content: flex-end; gap: 0.6rem; border-top: 1px solid #e2e8f0; padding-top: 0.9rem;">
                    <button type="button" onclick="cerrarModalNuevoRol()" style="background:#f1f5f9; color:#475569; border:1px solid #cbd5e1; border-radius:8px; padding:0.5rem 1rem; font-size:0.8rem; font-weight:700; font-family:inherit; cursor:pointer;">
                        Cancelar
                    </button>
                    <button type="submit" class="btn-save-role">
                        <i class="fa fa-check"></i> Crear Rol
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- MODAL DE SELECCIÓN DE BLOQUE DE SERVICIOS (PARA ROLES CON ALCANCE MÚLTIPLE EJ. SUPERVISORA II) -->
    <div class="modal-overlay-dc" id="modalAlcanceServicios" onclick="if(event.target===this) cerrarModalAlcance()">
        <div class="modal-card-dc" style="max-width: 560px;">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 0.85rem; padding-bottom: 0.65rem; border-bottom: 1px solid #e2e8f0;">
                <div>
                    <h4 style="margin: 0; font-size: 1rem; font-weight: 800; color: #0f172a;">
                        <i class="fa fa-hospital" style="color: #6d28d9;"></i> Servicios bajo Supervisión
                    </h4>
                    <small id="subtituloModalAlcance" style="color: #64748b; font-size: 0.76rem;">-</small>
                </div>
                <button type="button" onclick="cerrarModalAlcance()" style="background: transparent; border: none; font-size: 1.15rem; color: #94a3b8; cursor: pointer;">
                    <i class="fa fa-times"></i>
                </button>
            </div>

            <div style="max-height: 310px; overflow-y: auto; display: grid; grid-template-columns: repeat(auto-fill, minmax(220px, 1fr)); gap: 0.45rem; padding: 0.25rem;">
                <c:forEach items="${servicios}" var="srv">
                    <label style="display: flex; align-items: center; gap: 0.5rem; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 8px; padding: 0.48rem 0.65rem; font-size: 0.76rem; font-weight: 600; color: #1e293b; cursor: pointer;">
                        <input type="checkbox" class="chk-alcance-srv" value="${srv.idServicio}">
                        <span>${srv.nombre}</span>
                    </label>
                </c:forEach>
            </div>

            <div style="display: flex; justify-content: flex-end; gap: 0.6rem; border-top: 1px solid #e2e8f0; padding-top: 0.9rem; margin-top: 0.9rem;">
                <button type="button" onclick="cerrarModalAlcance()" style="background:#f1f5f9; color:#475569; border:1px solid #cbd5e1; border-radius:8px; padding:0.48rem 0.95rem; font-size:0.78rem; font-weight:700; font-family:inherit; cursor:pointer;">
                    Cancelar
                </button>
                <button type="button" class="btn-save-role" onclick="confirmarSeleccionAlcance()">
                    <i class="fa fa-check"></i> Listo (Guardar con Asignar)
                </button>
            </div>
        </div>
    </div>

    <!-- Formulario oculto para eliminar rol personalizado -->
    <form id="formEliminarRol" action="Controlador" method="POST" style="display:none;">
        <input type="hidden" name="accion" value="eliminarrolsistema">
        <input type="hidden" name="idRolEliminar" id="inputIdRolEliminar" value="">
    </form>

    <!-- Toast de confirmación -->
    <div id="dcToast" class="dc-toast">
        <i class="fa fa-circle-check" style="color: #34d399; font-size: 1rem;"></i>
        <span id="dcToastTexto">Cambios guardados</span>
    </div>

    <script>
        let idPersonalAlcanceActivo = 0;

        function mostrarToast(msg) {
            const t = document.getElementById('dcToast');
            document.getElementById('dcToastTexto').innerText = msg;
            t.style.display = 'flex';
            clearTimeout(window._dcToastTimer);
            window._dcToastTimer = setTimeout(function() {
                t.style.display = 'none';
            }, 2800);
        }

        function elegirColorEdit(hex) {
            document.getElementById('inputColorRolEdit').value = hex;
            document.getElementById('dotRolHeader').style.background = hex;
            document.querySelectorAll('#paletaColoresEdit .dc-color-swatch').forEach(function(b) {
                b.classList.toggle('selected', b.getAttribute('data-hex') === hex);
            });
        }

        function elegirColorNuevo(hex, btn) {
            document.getElementById('inputColorNuevoRol').value = hex;
            document.querySelectorAll('#paletaColoresNuevo .dc-color-swatch').forEach(function(b) {
                b.classList.remove('selected');
            });
            if (btn) btn.classList.add('selected');
        }

        function refrescarEstiloSwitch(chk) {
            const row = chk.closest('.dc-switch-row');
            if (row) {
                row.classList.toggle('is-on', chk.checked);
            }
            actualizarContadorSwitches();
        }

        function actualizarContadorSwitches() {
            const ids = ['sw_directorio', 'sw_solicitudes', 'sw_roles', 'sw_asignacion', 'sw_turnos', 'sw_vacaciones', 'sw_descansos', 'sw_cambios', 'sw_marcaje'];
            let activos = 1; // Mi cuenta siempre activo
            ids.forEach(function(id) {
                const el = document.getElementById(id);
                if (el && el.checked) activos++;
            });
            document.getElementById('badgeResumenActivos').innerText = activos + ' / 10 botones activos';
        }

        function marcarTodosSwitches(encender) {
            const ids = ['sw_directorio', 'sw_solicitudes', 'sw_roles', 'sw_asignacion', 'sw_turnos', 'sw_vacaciones', 'sw_descansos', 'sw_cambios', 'sw_marcaje'];
            const nombreActual = (document.getElementById('txtNombreRolEdit').value || '').toUpperCase();
            ids.forEach(function(id) {
                const el = document.getElementById(id);
                if (!el) return;
                if (!encender && nombreActual === 'ADMINISTRATIVO' && id === 'sw_roles') {
                    el.checked = true;
                } else if (!encender && (id === 'sw_turnos' || id === 'sw_vacaciones' || id === 'sw_descansos' || id === 'sw_cambios')) {
                    el.checked = true;
                } else {
                    el.checked = encender;
                }
                refrescarEstiloSwitch(el);
            });
        }

        function seleccionarRolEnPanel(btn) {
            document.querySelectorAll('.dc-role-item').forEach(function(b) {
                b.classList.remove('active');
            });
            btn.classList.add('active');

            const d = btn.dataset;
            document.getElementById('inputIdRolEdit').value = d.id;
            document.getElementById('lblNombreRolHeader').innerText = d.nombre;
            const inpNombre = document.getElementById('txtNombreRolEdit');
            inpNombre.value = d.nombre;
            inpNombre.readOnly = (d.protegido === '1');

            document.getElementById('badgeProtegidoHeader').style.display = (d.protegido === '1') ? 'inline-flex' : 'none';
            document.getElementById('btnEliminarRolActual').style.display = (d.protegido === '1') ? 'none' : 'inline-flex';
            document.getElementById('txtDescripcionRolEdit').value = d.desc || '';
            document.getElementById('cboAlcanceRolEdit').value = d.alcance || 'PROPIO';

            elegirColorEdit(d.color || '#0284c7');

            const mapaSw = {
                'sw_directorio': d.pDirectorio,
                'sw_solicitudes': d.pSolicitudes,
                'sw_roles': d.pRoles,
                'sw_asignacion': d.pAsignacion,
                'sw_turnos': d.pTurnos,
                'sw_vacaciones': d.pVacaciones,
                'sw_descansos': d.pDescansos,
                'sw_cambios': d.pCambios,
                'sw_marcaje': d.pMarcaje
            };
            Object.keys(mapaSw).forEach(function(id) {
                const chk = document.getElementById(id);
                if (chk) {
                    chk.checked = (mapaSw[id] === '1');
                    refrescarEstiloSwitch(chk);
                }
            });

            if (window.history && window.history.replaceState) {
                window.history.replaceState(null, '', 'Controlador?accion=roles&idRol=' + d.id);
            }
        }

        function guardarPermisosRolAjax(ev) {
            ev.preventDefault();
            const form = document.getElementById('formPermisosRol');
            const btnSave = document.getElementById('btnGuardarPermisos');
            const idRol = document.getElementById('inputIdRolEdit').value;
            const datos = $(form).serialize() + '&ajax=1';

            btnSave.disabled = true;
            btnSave.innerHTML = '<i class="fa fa-spinner fa-spin"></i> Guardando...';

            $.ajax({
                url: 'Controlador',
                type: 'POST',
                data: datos,
                dataType: 'json',
                success: function(res) {
                    btnSave.disabled = false;
                    btnSave.innerHTML = '<i class="fa fa-floppy-disk"></i> Guardar Accesos del Rol';
                    if (res && res.success) {
                        const itemBtn = document.getElementById('btnRolItem_' + idRol);
                        if (itemBtn) {
                            const nuevoNom = res.nombreRol || document.getElementById('txtNombreRolEdit').value;
                            const nuevoCol = document.getElementById('inputColorRolEdit').value;
                            const nuevoAlc = document.getElementById('cboAlcanceRolEdit').value;
                            itemBtn.dataset.nombre = nuevoNom;
                            itemBtn.dataset.desc = document.getElementById('txtDescripcionRolEdit').value;
                            itemBtn.dataset.color = nuevoCol;
                            itemBtn.dataset.alcance = nuevoAlc;
                            itemBtn.dataset.pDirectorio = document.getElementById('sw_directorio').checked ? '1' : '0';
                            itemBtn.dataset.pSolicitudes = document.getElementById('sw_solicitudes').checked ? '1' : '0';
                            itemBtn.dataset.pRoles = document.getElementById('sw_roles').checked ? '1' : '0';
                            itemBtn.dataset.pAsignacion = document.getElementById('sw_asignacion').checked ? '1' : '0';
                            itemBtn.dataset.pTurnos = document.getElementById('sw_turnos').checked ? '1' : '0';
                            itemBtn.dataset.pVacaciones = document.getElementById('sw_vacaciones').checked ? '1' : '0';
                            itemBtn.dataset.pDescansos = document.getElementById('sw_descansos').checked ? '1' : '0';
                            itemBtn.dataset.pCambios = document.getElementById('sw_cambios').checked ? '1' : '0';
                            itemBtn.dataset.pMarcaje = document.getElementById('sw_marcaje').checked ? '1' : '0';

                            itemBtn.querySelector('.dc-role-name').innerText = nuevoNom;
                            itemBtn.querySelector('.dc-role-dot').style.background = nuevoCol;
                            document.getElementById('lblNombreRolHeader').innerText = nuevoNom;
                        }
                        mostrarToast(res.msg || 'Permisos del rol guardados correctamente.');
                    } else {
                        alert((res && res.msg) ? res.msg : 'No se pudieron guardar los permisos.');
                    }
                },
                error: function() {
                    form.submit();
                }
            });
            return false;
        }

        function confirmarEliminarRol() {
            const idRol = document.getElementById('inputIdRolEdit').value;
            const nom = document.getElementById('txtNombreRolEdit').value;
            if (confirm('¿Desea eliminar el rol personalizado "' + nom + '"? Los usuarios que lo tengan pasarán automáticamente a su rol ocupacional base.')) {
                document.getElementById('inputIdRolEliminar').value = idRol;
                document.getElementById('formEliminarRol').submit();
            }
        }

        function abrirModalNuevoRol() {
            document.getElementById('modalNuevoRol').style.display = 'flex';
        }
        function cerrarModalNuevoRol() {
            document.getElementById('modalNuevoRol').style.display = 'none';
        }

        function filtrarPersonalAsignacion() {
            const q = (document.getElementById('buscadorPersonalRol').value || '').toLowerCase().trim();
            const rolSel = document.getElementById('filtroRolDirectorio').value;
            document.querySelectorAll('#tablaAsignacionRoles tbody tr.fila-asignacion').forEach(function(tr) {
                const rolFila = (tr.getAttribute('data-rol') || '').toUpperCase();
                const texto = (tr.innerText || '').toLowerCase();
                const okRol = (rolSel === 'TODOS' || rolFila === rolSel.toUpperCase());
                const okTxt = (!q || texto.indexOf(q) !== -1);
                tr.style.display = (okRol && okTxt) ? '' : 'none';
            });
        }

        function verificarBotonAlcanceFila(idPersonal) {
            const sel = document.getElementById('rolPer_' + idPersonal);
            const btn = document.getElementById('btnAlcance_' + idPersonal);
            const tr = document.getElementById('filaPer_' + idPersonal);
            if (!sel || !btn || !tr) return;
            const opt = sel.options[sel.selectedIndex];
            const alcance = opt ? (opt.getAttribute('data-alcance') || 'PROPIO') : 'PROPIO';
            if (alcance === 'MULTIPLES') {
                btn.style.display = 'inline-flex';
                const csv = (tr.getAttribute('data-alcance-csv') || '').trim();
                const cant = csv ? csv.split(',').filter(Boolean).length : 0;
                document.getElementById('lblCantSrv_' + idPersonal).innerText = cant > 0 ? ('Servicios (' + cant + ')') : 'Servicios';
            } else {
                btn.style.display = 'none';
            }
        }

        function abrirModalAlcanceServicios(idPersonal, nombreCompleto) {
            idPersonalAlcanceActivo = idPersonal;
            document.getElementById('subtituloModalAlcance').innerText = 'Colaborador(a): ' + nombreCompleto;
            const tr = document.getElementById('filaPer_' + idPersonal);
            const csv = tr ? (tr.getAttribute('data-alcance-csv') || '') : '';
            const activos = csv.split(',').map(function(x) { return x.trim(); }).filter(Boolean);

            document.querySelectorAll('.chk-alcance-srv').forEach(function(chk) {
                chk.checked = activos.indexOf(chk.value) !== -1;
            });
            document.getElementById('modalAlcanceServicios').style.display = 'flex';
        }

        function cerrarModalAlcance() {
            document.getElementById('modalAlcanceServicios').style.display = 'none';
        }

        function confirmarSeleccionAlcance() {
            if (!idPersonalAlcanceActivo) return;
            const elegidos = [];
            document.querySelectorAll('.chk-alcance-srv:checked').forEach(function(chk) {
                elegidos.push(chk.value);
            });
            const tr = document.getElementById('filaPer_' + idPersonalAlcanceActivo);
            if (tr) {
                tr.setAttribute('data-alcance-csv', elegidos.join(','));
            }
            verificarBotonAlcanceFila(idPersonalAlcanceActivo);
            cerrarModalAlcance();
        }

        function guardarAsignacionPersonal(idPersonal) {
            const cargo = document.getElementById('cargoPer_' + idPersonal).value;
            const rol = document.getElementById('rolPer_' + idPersonal).value;
            const tr = document.getElementById('filaPer_' + idPersonal);
            const alcanceCsv = tr ? (tr.getAttribute('data-alcance-csv') || '') : '';
            const btn = document.getElementById('btnGuardarPer_' + idPersonal);

            btn.disabled = true;
            btn.innerHTML = '<i class="fa fa-spinner fa-spin"></i>';

            $.ajax({
                url: 'Controlador',
                type: 'POST',
                data: {
                    accion: 'asignarrolpersonal',
                    ajax: '1',
                    idPersonal: idPersonal,
                    cargo: cargo,
                    rol: rol,
                    serviciosAlcance: alcanceCsv
                },
                dataType: 'json',
                success: function(res) {
                    btn.disabled = false;
                    if (res && res.success) {
                        tr.setAttribute('data-rol', res.rolAsignado || rol);
                        btn.style.background = '#dcfce7';
                        btn.style.color = '#166534';
                        btn.style.borderColor = '#86efac';
                        btn.innerHTML = '<i class="fa fa-check-double"></i> ¡Asignado!';
                        recalcularConteoMiembrosEnVivo();
                        mostrarToast(res.msg || 'Rol y cargo actualizados correctamente.');
                        setTimeout(function() {
                            btn.style.background = '';
                            btn.style.color = '';
                            btn.style.borderColor = '';
                            btn.innerHTML = '<i class="fa fa-check"></i> Asignar';
                        }, 1800);
                    } else {
                        btn.innerHTML = '<i class="fa fa-check"></i> Asignar';
                        alert((res && res.msg) ? res.msg : 'Error al asignar el rol.');
                    }
                },
                error: function() {
                    btn.disabled = false;
                    btn.innerHTML = '<i class="fa fa-check"></i> Asignar';
                    alert('Error de conexión al guardar la asignación.');
                }
            });
        }

        function recalcularConteoMiembrosEnVivo() {
            const conteos = {};
            document.querySelectorAll('#tablaAsignacionRoles tbody tr.fila-asignacion').forEach(function(tr) {
                const r = (tr.getAttribute('data-rol') || '').toUpperCase();
                conteos[r] = (conteos[r] || 0) + 1;
            });
            document.querySelectorAll('.dc-role-item').forEach(function(btn) {
                const nom = (btn.dataset.nombre || '').toUpperCase();
                const badge = btn.querySelector('.dc-role-count');
                if (badge) badge.innerText = conteos[nom] || 0;
            });
        }

        document.addEventListener('DOMContentLoaded', function() {
            elegirColorEdit('${rolSeleccionado.colorHex}');
            document.querySelectorAll('#tablaAsignacionRoles tbody tr.fila-asignacion').forEach(function(tr) {
                const idStr = tr.id.replace('filaPer_', '');
                verificarBotonAlcanceFila(parseInt(idStr, 10));
            });
        });
    </script>
</body>
</html>
