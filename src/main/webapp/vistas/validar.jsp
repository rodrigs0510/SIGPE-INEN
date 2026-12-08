<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Validación de Solicitudes de Registro | SIGPE-INEN</title>
    <link href="css/sigpe.css?v=8" rel="stylesheet" type="text/css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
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

        /* .sg-sidebar handled by menu_lateral.jsp */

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

        
        /* Topbar institucional estandarizada */
        .top-inst-bar {
            background: #ffffff;
            border-bottom: 1px solid #e2e8f0;
            padding: 0.6rem 1.8rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 1rem;
            flex-shrink: 0;
            min-height: 64px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.03);
            position: sticky;
            top: 0;
            z-index: 40;
        }
        .top-inst-left { display: flex; align-items: center; gap: 1rem; }
        .top-inst-logo { height: 48px; width: auto; max-width: 140px; display: block; object-fit: contain; }
        .top-inst-titles { line-height: 1.25; }
        .top-inst-titles .t1 { font-size: 0.95rem; font-weight: 700; color: #0b4f8a; letter-spacing: 0.02em; }
        .top-inst-titles .t2 { font-size: 0.72rem; font-weight: 600; color: #0284c7; letter-spacing: 0.08em; }
        .top-inst-titles .t3 { font-size: 0.68rem; color: #64748b; }
        .top-inst-user { display: flex; align-items: center; gap: 0.75rem; }
        .top-inst-user-badge { display: inline-flex; align-items: center; gap: 0.65rem; background: #f8fafc; border: 1px solid #cbd5e1; padding: 0.35rem 0.85rem; border-radius: 20px; }
        .top-inst-avatar { width: 32px; height: 32px; border-radius: 50%; background: #0284c7; color: #ffffff; display: flex; align-items: center; justify-content: center; font-size: 0.85rem; flex-shrink: 0; }
        .top-inst-user-badge .user-name { font-weight: 700; font-size: 0.82rem; color: #0f172a; line-height: 1.2; white-space: nowrap; }
        .top-inst-user-badge .user-role { font-weight: 700; font-size: 0.66rem; color: #0284c7; text-transform: uppercase; line-height: 1.2; }

        .topbar-inen {
            flex-shrink: 0;
            position: sticky;
            top: 0;
            z-index: 40;
            background: #ffffff;
            border-bottom: 1px solid #e2e8f0;
            box-shadow: 0 1px 3px rgba(0,0,0,0.03);
        }

        .main-view-content {
            width: 100%;
            max-width: 100%;
            padding: 1.5rem 2rem 3rem 2rem;
            box-sizing: border-box;
            overflow-x: hidden !important;
        }

        .val-badge-doc {
            font-family: monospace;
            font-size: 0.85rem;
            font-weight: 700;
            background: #f1f5f9;
            color: #004884;
            padding: 0.25rem 0.55rem;
            border-radius: 6px;
            border: 1px solid #cbd5e1;
            display: inline-block;
        }

        .val-badge-marcaje {
            font-family: monospace;
            font-weight: 800;
            color: #0369a1;
            background: #e0f2fe;
            padding: 0.22rem 0.55rem;
            border-radius: 6px;
            border: 1px solid #bae6fd;
            display: inline-flex;
            align-items: center;
            gap: 0.35rem;
        }

        .btn-revisar-ficha {
            background-color: #004884;
            color: #ffffff;
            border: none;
            border-radius: 8px;
            padding: 0.55rem 1.15rem;
            font-weight: 700;
            font-size: 0.85rem;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.45rem;
            box-shadow: 0 2px 6px rgba(0,72,132,0.2);
            transition: all 0.15s ease-in-out;
            white-space: nowrap;
        }
        .btn-revisar-ficha:hover {
            background-color: #003366;
            transform: translateY(-1px);
            box-shadow: 0 4px 12px rgba(0,72,132,0.3);
        }

        /* Modal Sobrepuesto (Ficha de Postulante Institucional) */
        .ficha-modal-overlay {
            position: fixed;
            top: 0; left: 0; right: 0; bottom: 0;
            background: rgba(0, 24, 48, 0.78);
            backdrop-filter: blur(5px);
            z-index: 9990;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 1.25rem;
            animation: fadeIn 0.2s ease-out;
        }

        .ficha-modal-card {
            background: #ffffff;
            border-radius: 18px;
            max-width: 1060px;
            width: 100%;
            height: 94vh;
            max-height: 94vh;
            display: flex;
            flex-direction: column;
            box-shadow: 0 25px 65px rgba(0,0,0,0.45);
            overflow: hidden;
            border: 1px solid #cbd5e1;
        }

        .ficha-modal-header {
            background: #f8fafc;
            border-bottom: 2px solid #e2e8f0;
            padding: 1.15rem 1.75rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 1rem;
            flex-shrink: 0;
        }

        .ficha-modal-body {
            padding: 1.5rem 1.75rem;
            overflow-y: auto;
            flex: 1;
            background: #f8fafc;
        }

        .ficha-modal-footer {
            background: #ffffff;
            border-top: 2px solid #e2e8f0;
            padding: 1rem 1.75rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 1rem;
            flex-shrink: 0;
        }

        /* Estilo de Tarjetas y Secciones con Formato Ordenado */
        .seccion-edicion-card {
            background: #ffffff;
            border: 1.5px solid #e2e8f0;
            border-radius: 14px;
            padding: 1.25rem 1.5rem;
            margin-bottom: 1.25rem;
            box-shadow: 0 2px 8px rgba(0,0,0,0.02);
        }

        .sec-card-header {
            display: flex;
            align-items: center;
            gap: 0.75rem;
            margin-bottom: 1.15rem;
            padding-bottom: 0.65rem;
            border-bottom: 1.5px solid #f1f5f9;
        }

        .sec-step-pill {
            width: 28px;
            height: 28px;
            border-radius: 50%;
            background: #004884;
            color: #ffffff;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 800;
            font-size: 0.85rem;
            flex-shrink: 0;
            box-shadow: 0 2px 5px rgba(0,72,132,0.25);
        }

        .sec-step-title {
            font-size: 0.98rem;
            font-weight: 800;
            color: #004884;
            line-height: 1.2;
        }

        .sec-step-desc {
            font-size: 0.76rem;
            color: #64748b;
            font-weight: 500;
            margin-top: 1px;
        }

        /* Grillas Rígidas y Ordenadas */
        .grid-cols-3 {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 0.9rem 1.2rem;
        }

        .grid-cols-2 {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 0.9rem 1.2rem;
        }

        .grid-cols-1-2 {
            display: grid;
            grid-template-columns: 1fr 2fr;
            gap: 0.9rem 1.2rem;
        }

        .grid-cols-2-1 {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 0.9rem 1.2rem;
        }

        .grid-cols-4 {
            display: grid;
            grid-template-columns: 1fr 2fr 1.2fr 1.2fr;
            gap: 0.9rem 1.2rem;
        }

        @media (max-width: 820px) {
            .grid-cols-3, .grid-cols-2, .grid-cols-1-2, .grid-cols-2-1, .grid-cols-4 {
                grid-template-columns: 1fr !important;
            }
        }

        .form-campo {
            display: flex;
            flex-direction: column;
            gap: 0.3rem;
        }

        .form-campo-lbl {
            font-size: 0.74rem;
            font-weight: 700;
            color: #004884;
            text-transform: uppercase;
            letter-spacing: 0.35px;
            display: flex;
            align-items: center;
            gap: 0.35rem;
            margin-bottom: 2px;
        }

        .form-campo-lbl i {
            color: #0284c7;
            font-size: 0.82rem;
        }

        .input-icon-wrap {
            position: relative;
            display: flex;
            align-items: center;
            width: 100%;
        }

        .input-icon-wrap i.prefix-ico {
            position: absolute;
            left: 12px;
            color: #0284c7;
            font-size: 0.88rem;
            pointer-events: none;
            z-index: 2;
        }

        .form-control-inen {
            width: 100%;
            height: 38px;
            border-radius: 8px;
            border: 1.5px solid #cbd5e1;
            padding: 0 0.75rem 0 2.25rem;
            font-size: 0.88rem;
            font-weight: 600;
            color: #0f172a;
            background: #ffffff;
            box-sizing: border-box;
            transition: border-color 0.15s, box-shadow 0.15s;
        }

        .form-control-inen.no-ico {
            padding: 0 0.75rem;
        }

        .form-control-inen:focus {
            border-color: #0284c7;
            box-shadow: 0 0 0 3px rgba(2,132,199,0.18);
            outline: none;
            background: #ffffff;
        }

        select.form-control-inen {
            cursor: pointer;
        }

        textarea.form-control-inen {
            height: auto;
            min-height: 80px;
            padding: 0.65rem 0.85rem;
            line-height: 1.4;
            resize: vertical;
        }

        .doc-adjunto-box {
            display: flex;
            align-items: center;
            justify-content: space-between;
            background: #ffffff;
            border: 1.5px solid #cbd5e1;
            border-radius: 10px;
            padding: 0.85rem 1.15rem;
        }

        .btn-cotejar-doc {
            background: #0284c7;
            color: #ffffff;
            border: none;
            border-radius: 7px;
            padding: 0.5rem 1rem;
            font-size: 0.82rem;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.45rem;
            transition: background 0.15s;
            box-shadow: 0 2px 6px rgba(2,132,199,0.25);
        }
        .btn-cotejar-doc:hover {
            background: #0369a1;
        }

        .btn-aprobar-exp {
            background: #059669;
            color: #ffffff;
            border: none;
            border-radius: 9px;
            padding: 0.75rem 1.5rem;
            font-size: 0.92rem;
            font-weight: 800;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            box-shadow: 0 4px 14px rgba(5,150,105,0.3);
            transition: all 0.15s;
        }
        .btn-aprobar-exp:hover {
            background: #047857;
            transform: translateY(-1px);
        }

        .btn-guardar-rev {
            background: #0284c7;
            color: #ffffff;
            border: none;
            border-radius: 9px;
            padding: 0.75rem 1.3rem;
            font-size: 0.9rem;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.45rem;
            box-shadow: 0 3px 10px rgba(2,132,199,0.22);
            transition: all 0.15s;
        }
        .btn-guardar-rev:hover {
            background: #0369a1;
            transform: translateY(-1px);
        }

        .badge-regimen-limpio {
            display: inline-flex;
            align-items: center;
            background: #f0f9ff;
            color: #0369a1;
            border: 1px solid #bae6fd;
            padding: 0.28rem 0.7rem;
            border-radius: 999px;
            font-size: 0.78rem;
            font-weight: 800;
            letter-spacing: 0.2px;
            white-space: nowrap;
        }

        .pill-revisado {
            background: #e0f2fe;
            color: #0369a1;
            border: 1px solid #7dd3fc;
            font-weight: 800;
            font-size: 0.76rem;
            padding: 0.28rem 0.72rem;
            border-radius: 999px;
            display: inline-flex;
            align-items: center;
            gap: 0.35rem;
        }

        .doc-visor-overlay {
            position: fixed;
            top: 0; left: 0; right: 0; bottom: 0;
            background: rgba(0, 15, 30, 0.85);
            backdrop-filter: blur(4px);
            z-index: 9999;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 1.5rem;
        }

        .doc-visor-card {
            background: #ffffff;
            border-radius: 16px;
            max-width: 900px;
            width: 100%;
            height: 88vh;
            display: flex;
            flex-direction: column;
            overflow: hidden;
            box-shadow: 0 25px 65px rgba(0,0,0,0.5);
        }

        @media (max-width: 768px) {
            .main-view-content {
                padding: 1rem 0.85rem 2.5rem 0.85rem !important;
            }
            .card-bandeja-wrap {
                padding: 1rem 0.85rem !important;
                border-radius: 12px !important;
            }
            .buscador-bandeja-wrap {
                width: 100% !important;
            }
            /* Convertir tabla de postulantes en tarjetas móviles limpias sin recorte horizontal */
            #tablaPostulantes,
            #tablaPostulantes tbody {
                display: block;
                width: 100%;
            }
            #tablaPostulantes thead {
                display: none;
            }
            #tablaPostulantes tr.fila-postulante {
                display: flex;
                flex-direction: column;
                gap: 0.6rem;
                background: #ffffff !important;
                border: 1.5px solid #dbe5f0 !important;
                border-radius: 14px;
                padding: 0.95rem;
                margin-bottom: 0.85rem;
                box-shadow: 0 3px 10px rgba(15, 23, 42, 0.04);
            }
            #tablaPostulantes tr.fila-postulante td {
                display: flex;
                align-items: center;
                justify-content: space-between;
                padding: 0 !important;
                border: none !important;
                text-align: left !important;
                width: 100%;
                gap: 0.5rem;
            }
            #tablaPostulantes tr.fila-postulante td.td-colab {
                padding-bottom: 0.6rem !important;
                border-bottom: 1px solid #f1f5f9 !important;
            }
            #tablaPostulantes tr.fila-postulante td[data-label]::before {
                content: attr(data-label);
                font-size: 0.7rem;
                font-weight: 700;
                color: #64748b;
                text-transform: uppercase;
                letter-spacing: 0.3px;
                flex-shrink: 0;
            }
            #tablaPostulantes tr.fila-postulante td.td-accion {
                padding-top: 0.45rem !important;
                border-top: 1px solid #f1f5f9 !important;
            }
            #tablaPostulantes tr.fila-postulante .btn-revisar-ficha {
                width: 100%;
                justify-content: center;
                padding: 0.68rem 1rem;
                font-size: 0.88rem;
            }

            /* Modal optimizado al 100% para celulares */
            .ficha-modal-overlay {
                padding: 0 !important;
            }
            .ficha-modal-card {
                height: 100dvh !important;
                max-height: 100dvh !important;
                border-radius: 0 !important;
                border: none !important;
            }
            .ficha-modal-header {
                padding: 0.85rem 1rem;
                flex-wrap: nowrap;
            }
            .ficha-modal-body {
                padding: 0.9rem;
            }
            .ficha-modal-footer {
                padding: 0.8rem 0.95rem;
                flex-direction: column-reverse;
                align-items: stretch;
                gap: 0.55rem;
            }
            .ficha-modal-footer > div {
                display: flex;
                flex-direction: column;
                gap: 0.5rem;
                width: 100%;
            }
            .btn-aprobar-exp, .btn-guardar-rev, .btn-cerrar-modal-sec {
                width: 100%;
                justify-content: center;
                padding: 0.7rem 1rem;
            }
            .seccion-edicion-card {
                padding: 0.95rem;
            }
            .doc-adjunto-box {
                flex-direction: column;
                align-items: stretch;
                gap: 0.65rem;
            }
            .btn-cotejar-doc {
                justify-content: center;
            }
        }
    </style>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
</head>
<body>
    <div class="dashboard-layout">
        <jsp:include page="menu_lateral.jsp">
            <jsp:param name="activo" value="validar"/>
        </jsp:include>

        <div class="main-view-container">
            <!-- Barra Superior Limpia y Minimalista -->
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
                <!-- Encabezado de la Pantalla -->
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 1.35rem; flex-wrap: wrap; gap: 0.85rem;">
                    <div>
                        <h2 style="margin: 0; color: #004884; font-size: 1.4rem; font-weight: 800;">
                            Revisión de Solicitudes y Entrega de Credenciales
                        </h2>
                        <small style="color: #64748b; font-weight: 600;">
                            Verificación conjunta de fichas registradas, cotejo documental y generación automática de usuario y contraseña
                        </small>
                    </div>
                    <a href="Controlador?accion=registro" target="_blank" style="background-color: #f1f5f9; color: #004884; text-decoration: none; padding: 0.55rem 1rem; border-radius: 8px; font-weight: 700; font-size: 0.84rem; border: 1.5px solid #cbd5e1; display: inline-flex; align-items: center; gap: 0.45rem;">
                        <i class="fa fa-external-link-alt"></i> Formulario de Registro
                    </a>
                </div>

                <!-- Notificaciones de Éxito / Info -->
                <c:if test="${not empty mensajeExito}">
                    <div style="background-color: #d1fae5; border: 1.5px solid #34d399; color: #065f46; padding: 0.85rem 1.25rem; border-radius: 10px; margin-bottom: 1.25rem; display: flex; align-items: center; gap: 0.85rem; box-shadow: 0 4px 12px rgba(5, 150, 105, 0.08);">
                        <i class="fa fa-check-circle" style="font-size: 1.35rem; color: #059669;"></i>
                        <div>
                            <strong style="display: block; font-size: 0.92rem;">Operación completada con éxito</strong>
                            <span style="font-size: 0.86rem;">${mensajeExito}</span>
                        </div>
                    </div>
                </c:if>

                <c:if test="${not empty mensajeInfo}">
                    <div style="background-color: #fef3c7; border: 1.5px solid #fcd34d; color: #92400e; padding: 0.85rem 1.25rem; border-radius: 10px; margin-bottom: 1.25rem; display: flex; align-items: center; gap: 0.85rem;">
                        <i class="fa fa-info-circle" style="font-size: 1.35rem; color: #d97706;"></i>
                        <span style="font-size: 0.88rem; font-weight: 600;">${mensajeInfo}</span>
                    </div>
                </c:if>

                <!-- TABLA LIMPIA EN PC Y TARJETAS APILADAS EN CELULAR -->
                <div class="card-bandeja-wrap" style="background: #ffffff; border-radius: 14px; border: 1px solid #e2e8f0; padding: 1.5rem; box-shadow: 0 4px 20px rgba(0,0,0,0.02); width: 100%; box-sizing: border-box; overflow: hidden;">
                    <!-- Cabecera de la Tabla y Filtro Rápido -->
                    <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 1.25rem; border-bottom: 2px solid #f1f5f9; padding-bottom: 0.85rem; flex-wrap: wrap; gap: 0.85rem;">
                        <div style="display: flex; align-items: center; gap: 0.75rem; flex-wrap: wrap;">
                            <h3 style="color: #004884; font-size: 1.12rem; font-weight: 800; margin: 0; display: flex; align-items: center; gap: 0.5rem;">
                                <i class="fa fa-users" style="color: #008dd2;"></i> Solicitudes en Revisión
                            </h3>
                            <span style="background: #e0f2fe; color: #004884; font-size: 0.8rem; font-weight: 800; padding: 0.24rem 0.75rem; border-radius: 20px;">
                                ${listaPendientes != null ? listaPendientes.size() : 0} en bandeja
                            </span>
                        </div>
                        <div class="buscador-bandeja-wrap" style="position: relative; width: 300px;">
                            <i class="fa fa-search" style="position: absolute; left: 12px; top: 11px; color: #94a3b8; font-size: 0.85rem;"></i>
                            <input type="text" id="filtroTablaPendientes" placeholder="Filtrar por nombre, DNI, cargo..." onkeyup="filtrarTablaPostulantes()" style="width: 100%; height: 36px; border-radius: 8px; border: 1.5px solid #cbd5e1; padding: 0 0.75rem 0 2.25rem; font-size: 0.85rem; box-sizing: border-box;">
                        </div>
                    </div>

                    <!-- Tabla con diseño 100% responsive sin scroll horizontal -->
                    <div style="width: 100%; overflow: hidden;">
                        <table id="tablaPostulantes" style="width: 100%; border-collapse: collapse; text-align: left; font-size: 0.88rem;">
                            <thead>
                                <tr style="border-bottom: 2px solid #e2e8f0; color: #64748b; font-size: 0.78rem; font-weight: 700; text-transform: uppercase; letter-spacing: 0.5px; background: #f8fafc;">
                                    <th style="padding: 0.85rem 1rem;">Colaborador Postulante</th>
                                    <th style="padding: 0.85rem 0.75rem;">Documento</th>
                                    <th style="padding: 0.85rem 0.75rem;">Cargo Solicitado</th>
                                    <th style="padding: 0.85rem 0.75rem;">Régimen</th>
                                    <th style="padding: 0.85rem 0.75rem; text-align: center;">Estado</th>
                                    <th style="padding: 0.85rem 1rem; text-align: center;">Acción</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${listaPendientes}" var="p">
                                    <tr class="fila-postulante" style="border-bottom: 1px solid #f1f5f9; transition: background 0.15s;" onmouseover="this.style.background='#f8fafc'" onmouseout="this.style.background='transparent'">
                                        <!-- Colaborador con Foto Integrada -->
                                        <td class="td-colab" style="padding: 0.85rem 1rem;">
                                            <div style="display: flex; align-items: center; gap: 0.85rem; min-width: 0;">
                                                <div style="width: 44px; height: 44px; border-radius: 8px; background: #e0f2fe; border: 1.5px solid #0284c7; overflow: hidden; display: flex; align-items: center; justify-content: center; color: #004884; flex-shrink: 0;">
                                                    <c:choose>
                                                        <c:when test="${not empty p.fotoPerfil && p.fotoPerfil != 'default_nurse.png' && p.fotoPerfil != 'foto_perfil.png'}">
                                                            <img src="${p.fotoPerfil}" alt="Foto" style="width: 100%; height: 100%; object-fit: cover;" onerror="this.style.display='none'; this.nextElementSibling.style.display='inline-block';">
                                                            <i class="fa fa-user" style="display: none; font-size: 1.15rem;"></i>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <i class="fa fa-user" style="font-size: 1.15rem;"></i>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </div>
                                                <div style="min-width: 0;">
                                                    <div class="col-nombre" style="font-weight: 800; color: #0f172a; font-size: 0.93rem; text-transform: uppercase; line-height: 1.25;">
                                                        ${p.nombres} ${p.apellidos}
                                                    </div>
                                                    <div class="col-carrera" style="color: #64748b; font-size: 0.76rem; font-weight: 600; margin-top: 2px;">
                                                        ${p.gradoAcademico} • ${p.carrera}
                                                    </div>
                                                </div>
                                            </div>
                                        </td>
                                        <!-- Documento -->
                                        <td data-label="Documento" style="padding: 0.85rem 0.75rem;">
                                            <span class="val-badge-doc col-doc">${p.tipoDocumento}: ${p.dni}</span>
                                        </td>
                                        <!-- Cargo -->
                                        <td data-label="Cargo" style="padding: 0.85rem 0.75rem; font-weight: 800; color: #004884;">
                                            <span class="col-cargo">${p.cargo}</span>
                                        </td>
                                        <!-- Régimen limpio (sin badge de marcaje debajo) -->
                                        <td data-label="Régimen" style="padding: 0.85rem 0.75rem;">
                                            <span class="badge-regimen-limpio">${p.regimen}</span>
                                        </td>
                                        <!-- Estado -->
                                        <td data-label="Estado" style="padding: 0.85rem 0.75rem; text-align: center;">
                                            <c:choose>
                                                <c:when test="${p.estadoValidacion == 'REVISADO'}">
                                                    <span class="pill-revisado">
                                                        <i class="fa fa-clipboard-check"></i> REVISADO
                                                    </span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="pill-estado pill-pendiente">
                                                        <i class="fa fa-clock"></i> PENDIENTE
                                                    </span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <!-- Acción: Botón para abrir cuadro sobrepuesto -->
                                        <td class="td-accion" style="padding: 0.85rem 1rem; text-align: center;">
                                            <button type="button" 
                                                    class="btn-revisar-ficha"
                                                    data-id="${p.idPersonal}"
                                                    data-nombre="${p.nombres}"
                                                    data-apellidos="${p.apellidos}"
                                                    data-tipodoc="${p.tipoDocumento}"
                                                    data-dni="${p.dni}"
                                                    data-sexo="${p.sexo}"
                                                    data-fechanac="${p.fechaNacimiento}"
                                                    data-celular="${p.celularPersonal}"
                                                    data-emergencia="${p.celularEmergencia}"
                                                    data-correo="${p.correo}"
                                                    data-direccion="${p.direccion}"
                                                    data-distrito="${p.distrito}"
                                                    data-regimen="${p.regimen}"
                                                    data-marcaje="${p.codigoMarcaje}"
                                                    data-cargo="${p.cargo}"
                                                    data-fechainicio="${p.fechaInicioLaboral}"
                                                    data-laboroant="${p.laboroAnteriormente}"
                                                    data-servant="${p.servicioAnterior}"
                                                    data-convocatoria="${p.numeroConvocatoria}"
                                                    data-remuneracion="${p.remuneracionMensual}"
                                                    data-usuario="${p.nombreUsuario}"
                                                    data-estado="${p.estadoValidacion}"
                                                    data-carrera="${p.carrera}"
                                                    data-grado="${p.gradoAcademico}"
                                                    data-cep="${p.colegiaturaCep}"
                                                    data-esthab="${p.estadoHabilitacion}"
                                                    data-vigencia="${p.vigenciaHabilitacion}"
                                                    data-tieneesp="${p.tieneEspecialidad}"
                                                    data-esp1="${p.especialidad1}"
                                                    data-estadoesp1="${p.estadoEspecialidad1}"
                                                    data-rne1="${p.rneEspecialidad1}"
                                                    data-tieneesp2="${p.tieneEspecialidad2}"
                                                    data-esp2="${p.especialidad2}"
                                                    data-estadoesp2="${p.estadoEspecialidad2}"
                                                    data-rne2="${p.rneEspecialidad2}"
                                                    data-tienemaestria="${p.tieneMaestria}"
                                                    data-mencionmaestria="${p.mencionMaestria}"
                                                    data-estadomaestria="${p.estadoMaestria}"
                                                    data-tienedoctorado="${p.tieneDoctorado}"
                                                    data-menciondoctorado="${p.mencionDoctorado}"
                                                    data-estadodoctorado="${p.estadoDoctorado}"
                                                    data-archsunedu="${p.archivoSunedu}"
                                                    data-archhab="${p.archivoHabilitacion}"
                                                    data-fotoperfil="${p.fotoPerfil}"
                                                    data-idservicio="${p.idServicio}"
                                                    data-comentarios="${p.comentariosEntrevista}"
                                                    onclick="abrirModalFicha(this)">
                                                <i class="fa fa-id-card"></i> Revisar Ficha
                                            </button>
                                        </td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty listaPendientes}">
                                    <tr>
                                        <td colspan="6" style="padding: 3.5rem 1.5rem; text-align: center; color: #64748b;">
                                            <div style="width: 65px; height: 65px; border-radius: 50%; background: #d1fae5; color: #059669; display: flex; align-items: center; justify-content: center; font-size: 2.2rem; margin: 0 auto 1.15rem auto;">
                                                <i class="fa fa-check"></i>
                                            </div>
                                            <strong style="color: #0f172a; font-size: 1.15rem; display: block; margin-bottom: 0.35rem;">¡Bandeja completamente al día!</strong>
                                            No hay solicitudes pendientes de validación en este momento.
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

    <!-- MODAL SOBREPUESTO: EXPEDIENTE COMPLETO Y EDICIÓN DE INFORMACIÓN CON FORMATO -->
    <div class="ficha-modal-overlay" id="modalFichaSobrepuesta" style="display: none;">
        <div class="ficha-modal-card">
            <!-- Cabecera del Cuadro Sobrepuesto -->
            <div class="ficha-modal-header">
                <div style="display: flex; align-items: center; gap: 1rem;">
                    <div style="width: 58px; height: 58px; border-radius: 12px; background: #e0f2fe; border: 2.5px solid #0284c7; overflow: hidden; display: flex; align-items: center; justify-content: center; flex-shrink: 0; color: #004884; box-shadow: 0 4px 10px rgba(2,132,199,0.15);">
                        <img id="modalFotoPostulante" src="" alt="Foto" style="width: 100%; height: 100%; object-fit: cover; display: none;" onerror="this.style.display='none'; document.getElementById('modalIcoPostulante').style.display='block';">
                        <i class="fa fa-user" id="modalIcoPostulante" style="font-size: 1.6rem; color: #0284c7;"></i>
                    </div>
                    <div>
                        <div style="display: flex; align-items: center; gap: 0.65rem; margin-bottom: 2px;">
                            <h3 id="modalTituloNombre" style="margin: 0; color: #004884; font-size: 1.22rem; font-weight: 800; text-transform: uppercase;">
                                Postulante
                            </h3>
                            <span class="pill-estado pill-pendiente" style="font-size: 0.72rem; padding: 0.2rem 0.6rem;">PENDIENTE</span>
                        </div>
                        <div style="font-size: 0.8rem; color: #64748b; font-weight: 600; display: flex; align-items: center; gap: 0.5rem; flex-wrap: wrap;">
                            <span>Expediente N° <strong id="modalTxtId" style="color:#004884;">-</strong></span>
                            <span>•</span>
                            <span>DNI: <strong id="modalTxtDniBadge" style="font-family:monospace; color:#0f172a;">-</strong></span>
                            <span>•</span>
                            <span>Cargo Registrado: <strong id="modalTxtCargoBadge" style="color:#0284c7;">-</strong></span>
                        </div>
                    </div>
                </div>
                <button type="button" onclick="cerrarModalFicha()" style="background: transparent; border: none; font-size: 1.5rem; color: #94a3b8; cursor: pointer; padding: 0.25rem 0.5rem; transition: color 0.15s;" onmouseover="this.style.color='#0f172a'" onmouseout="this.style.color='#94a3b8'">
                    <i class="fa fa-times"></i>
                </button>
            </div>

            <!-- Cuerpo del Cuadro: Información ordenada tal como se llenó, editable por la administración -->
            <form id="formValidarExpediente" action="Controlador" method="POST" class="ficha-modal-body">
                <input type="hidden" name="accion" value="cambiarestado">
                <input type="hidden" name="id" id="fIdPersonal">
                <input type="hidden" name="estado" id="fNuevoEstado" value="APROBADO">

                <!-- 1. IDENTIFICACIÓN Y DATOS PERSONALES (PASO 1) -->
                <div class="seccion-edicion-card">
                    <div class="sec-card-header">
                        <span class="sec-step-pill">1</span>
                        <div>
                            <div class="sec-step-title">Identificación y Datos Personales</div>
                            <div class="sec-step-desc">Fotografía de perfil, documento de identidad y nombres completos del postulante</div>
                        </div>
                    </div>

                    <div style="display: flex; gap: 1.5rem; align-items: flex-start; flex-wrap: wrap;">
                        <!-- Mini recuadro de foto -->
                        <div style="flex: 0 0 100px; text-align: center;">
                            <div style="width: 90px; height: 90px; border-radius: 12px; background: #f1f5f9; border: 2px dashed #94a3b8; overflow: hidden; display: flex; align-items: center; justify-content: center; margin: 0 auto 0.35rem auto;">
                                <img id="fFotoGrande" src="" alt="Foto" style="width: 100%; height: 100%; object-fit: cover; display: none;">
                                <i id="fIcoFotoGrande" class="fa fa-user" style="font-size: 2.4rem; color: #94a3b8;"></i>
                            </div>
                            <span style="font-size: 0.68rem; font-weight: 700; color: #64748b; text-transform: uppercase;">Foto Perfil</span>
                        </div>

                        <!-- Campos de Identidad -->
                        <div style="flex: 1; min-width: 280px;">
                            <div class="grid-cols-3">
                                <div class="form-campo">
                                    <label class="form-campo-lbl"><i class="fa fa-id-card"></i> Tipo Documento *</label>
                                    <div class="input-icon-wrap">
                                        <i class="fa fa-id-card prefix-ico"></i>
                                        <select name="tipoDocumento" id="fTipoDoc" class="form-control-inen">
                                            <option value="DNI">DNI</option>
                                            <option value="CARNET EXT.">CARNET EXT.</option>
                                            <option value="PASAPORTE">PASAPORTE</option>
                                        </select>
                                    </div>
                                </div>
                                <div class="form-campo">
                                    <label class="form-campo-lbl"><i class="fa fa-hashtag"></i> N° Documento *</label>
                                    <div class="input-icon-wrap">
                                        <i class="fa fa-hashtag prefix-ico"></i>
                                        <input type="text" name="dni" id="fDni" class="form-control-inen" required>
                                    </div>
                                </div>
                                <div class="form-campo">
                                    <label class="form-campo-lbl"><i class="fa fa-calendar-alt"></i> Fecha Nacimiento *</label>
                                    <div class="input-icon-wrap">
                                        <i class="fa fa-calendar-alt prefix-ico"></i>
                                        <input type="date" name="fechaNacimiento" id="fFechaNac" class="form-control-inen">
                                    </div>
                                </div>
                            </div>

                            <div class="grid-cols-3" style="margin-top: 0.85rem;">
                                <div class="form-campo">
                                    <label class="form-campo-lbl"><i class="fa fa-user"></i> Apellidos *</label>
                                    <div class="input-icon-wrap">
                                        <i class="fa fa-user prefix-ico"></i>
                                        <input type="text" name="apellidos" id="fApellidos" class="form-control-inen" required style="text-transform: uppercase;">
                                    </div>
                                </div>
                                <div class="form-campo">
                                    <label class="form-campo-lbl"><i class="fa fa-user"></i> Nombres *</label>
                                    <div class="input-icon-wrap">
                                        <i class="fa fa-user prefix-ico"></i>
                                        <input type="text" name="nombres" id="fNombres" class="form-control-inen" required style="text-transform: uppercase;">
                                    </div>
                                </div>
                                <div class="form-campo">
                                    <label class="form-campo-lbl"><i class="fa fa-venus-mars"></i> Género / Sexo *</label>
                                    <div class="input-icon-wrap">
                                        <i class="fa fa-venus-mars prefix-ico"></i>
                                        <select name="sexo" id="fSexo" class="form-control-inen">
                                            <option value="FEMENINO">FEMENINO</option>
                                            <option value="MASCULINO">MASCULINO</option>
                                        </select>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- 2. CONTACTO Y DOMICILIO (PASO 2) -->
                <div class="seccion-edicion-card">
                    <div class="sec-card-header">
                        <span class="sec-step-pill">2</span>
                        <div>
                            <div class="sec-step-title">Contacto y Dirección</div>
                            <div class="sec-step-desc">Teléfonos personales, de emergencia, correo institucional y domicilio</div>
                        </div>
                    </div>
                    <div class="grid-cols-3">
                        <div class="form-campo">
                            <label class="form-campo-lbl"><i class="fa fa-phone"></i> Celular Personal *</label>
                            <div class="input-icon-wrap">
                                <i class="fa fa-phone prefix-ico"></i>
                                <input type="text" name="celularPersonal" id="fCelular" class="form-control-inen" required>
                            </div>
                        </div>
                        <div class="form-campo">
                            <label class="form-campo-lbl"><i class="fa fa-phone-alt"></i> Celular de Emergencia *</label>
                            <div class="input-icon-wrap">
                                <i class="fa fa-phone-alt prefix-ico"></i>
                                <input type="text" name="celularEmergencia" id="fEmergencia" class="form-control-inen" required>
                            </div>
                        </div>
                        <div class="form-campo">
                            <label class="form-campo-lbl"><i class="fa fa-envelope"></i> Correo Electrónico *</label>
                            <div class="input-icon-wrap">
                                <i class="fa fa-envelope prefix-ico"></i>
                                <input type="email" name="correo" id="fCorreo" class="form-control-inen" placeholder="usuario@correo.com">
                            </div>
                        </div>
                    </div>
                    <div class="grid-cols-1-2" style="margin-top: 0.85rem;">
                        <div class="form-campo">
                            <label class="form-campo-lbl"><i class="fa fa-map-pin"></i> Distrito de Residencia *</label>
                            <div class="input-icon-wrap">
                                <i class="fa fa-map-pin prefix-ico"></i>
                                <input type="text" name="distrito" id="fDistrito" class="form-control-inen" required style="text-transform: uppercase;">
                            </div>
                        </div>
                        <div class="form-campo">
                            <label class="form-campo-lbl"><i class="fa fa-home"></i> Dirección Domiciliaria *</label>
                            <div class="input-icon-wrap">
                                <i class="fa fa-home prefix-ico"></i>
                                <input type="text" name="direccion" id="fDireccion" class="form-control-inen" required style="text-transform: uppercase;">
                            </div>
                        </div>
                    </div>
                </div>

                <!-- 3. INFORMACIÓN LABORAL EN EL INEN (PASO 3) -->
                <div class="seccion-edicion-card">
                    <div class="sec-card-header">
                        <span class="sec-step-pill">3</span>
                        <div>
                            <div class="sec-step-title">Información Laboral en el INEN</div>
                            <div class="sec-step-desc">Cargo hospitalario, régimen laboral, marcaje biométrico y servicio asignado</div>
                        </div>
                    </div>
                    <div class="grid-cols-3">
                        <div class="form-campo">
                            <label class="form-campo-lbl"><i class="fa fa-briefcase"></i> Cargo / Plaza *</label>
                            <div class="input-icon-wrap">
                                <i class="fa fa-briefcase prefix-ico"></i>
                                <select name="cargo" id="fCargo" class="form-control-inen" onchange="actualizarRemuneracionSegunCargoModal()">
                                    <option value="ENFERMERA/O">ENFERMERA/O</option>
                                    <option value="ENFERMERA/O ESPECIALISTA">ENFERMERA/O ESPECIALISTA</option>
                                    <option value="TECNICA/O EN ENFERMERIA">TECNICA/O EN ENFERMERIA</option>
                                    <option value="AUXILIAR ENFERMERA/O">AUXILIAR ENFERMERA/O</option>
                                    <option value="AUXILIAR ASISTENCIAL">AUXILIAR ASISTENCIAL</option>
                                    <option value="ASISTENTE ADMINISTRATIVA/O">ASISTENTE ADMINISTRATIVA/O</option>
                                    <option value="AUXILIAR ADMINISTRATIVA/O">AUXILIAR ADMINISTRATIVA/O</option>
                                    <option value="TECNICA/O EN ADMINISTRACION">TECNICA/O EN ADMINISTRACION</option>
                                    <option value="DIGITADOR/A">DIGITADOR/A</option>
                                    <option value="SECRETARIA/O">SECRETARIA/O</option>
                                    <option value="OTRO">OTRO</option>
                                </select>
                            </div>
                        </div>
                        <div class="form-campo">
                            <label class="form-campo-lbl"><i class="fa fa-file-contract"></i> Régimen Laboral *</label>
                            <div class="input-icon-wrap">
                                <i class="fa fa-file-contract prefix-ico"></i>
                                <select name="regimen" id="fRegimen" class="form-control-inen">
                                    <option value="CAS REGULAR">CAS REGULAR</option>
                                    <option value="CAS INDETERMINADO">CAS INDETERMINADO</option>
                                    <option value="NOMBRADO">NOMBRADO (A)</option>
                                    <option value="PLAZA 276">PLAZA 276</option>
                                    <option value="TERCERO">TERCERO (LOCACIÓN DE SERVICIOS)</option>
                                    <option value="DESTACADO">DESTACADO (A)</option>
                                    <option value="RESIDENTE">RESIDENTE</option>
                                    <option value="CAS COVID 19">CAS COVID 19</option>
                                    <option value="OTRO">OTRO</option>
                                </select>
                            </div>
                        </div>
                        <div class="form-campo">
                            <label class="form-campo-lbl"><i class="fa fa-fingerprint"></i> Código de Marcaje</label>
                            <div class="input-icon-wrap">
                                <i class="fa fa-fingerprint prefix-ico"></i>
                                <input type="text" name="codigoMarcaje" id="fMarcaje" class="form-control-inen" placeholder="Ej: 8208 o Sin Marcaje">
                            </div>
                        </div>
                    </div>
                    <div class="grid-cols-2-1" style="margin-top: 0.85rem;">
                        <div class="form-campo">
                            <label class="form-campo-lbl"><i class="fa fa-hospital-user"></i> Servicio Hospitalario Asignado *</label>
                            <div class="input-icon-wrap">
                                <i class="fa fa-hospital-user prefix-ico"></i>
                                <select name="idServicio" id="fIdServicio" class="form-control-inen">
                                    <c:forEach items="${servicios}" var="srv">
                                        <option value="${srv.idServicio}">${srv.nombre}</option>
                                    </c:forEach>
                                </select>
                            </div>
                        </div>
                        <div class="form-campo">
                            <label class="form-campo-lbl"><i class="fa fa-calendar-check"></i> Fecha Inicio Laboral</label>
                            <div class="input-icon-wrap">
                                <i class="fa fa-calendar-check prefix-ico"></i>
                                <input type="date" name="fechaInicioLaboral" id="fFechaInicio" class="form-control-inen">
                            </div>
                        </div>
                    </div>
                    <div class="grid-cols-1-2" style="margin-top: 0.85rem;">
                        <div class="form-campo">
                            <label class="form-campo-lbl"><i class="fa fa-history"></i> ¿Laboró antes en INEN? *</label>
                            <div class="input-icon-wrap">
                                <i class="fa fa-history prefix-ico"></i>
                                <select name="laboroAnteriormente" id="fLaboroAnt" class="form-control-inen">
                                    <option value="NO">NO</option>
                                    <option value="SI">SÍ</option>
                                </select>
                            </div>
                        </div>
                        <div class="form-campo">
                            <label class="form-campo-lbl"><i class="fa fa-door-open"></i> Servicio Anterior (si laboró antes)</label>
                            <div class="input-icon-wrap">
                                <i class="fa fa-door-open prefix-ico"></i>
                                <input type="text" name="servicioAnterior" id="fServAnt" class="form-control-inen" placeholder="NINGUNO" style="text-transform: uppercase;">
                            </div>
                        </div>
                    </div>
                    <div class="grid-cols-2" style="margin-top: 0.85rem;">
                        <div class="form-campo">
                            <label class="form-campo-lbl"><i class="fa fa-book"></i> N° de Convocatoria CAS / RJ de Ingreso</label>
                            <div class="input-icon-wrap">
                                <i class="fa fa-book prefix-ico"></i>
                                <input type="text" name="numeroConvocatoria" id="fConvocatoria" class="form-control-inen" placeholder="Ej: CAS N° 015-2025-INEN" style="text-transform: uppercase;">
                            </div>
                        </div>
                        <div class="form-campo">
                            <label class="form-campo-lbl"><i class="fa fa-coins"></i> Monto Remuneración Interna (S/)</label>
                            <div class="input-icon-wrap">
                                <i class="fa fa-coins prefix-ico"></i>
                                <input type="number" step="0.01" min="0" name="remuneracionMensual" id="fRemuneracion" class="form-control-inen" placeholder="Auto: 4500 / 3500 / 2300">
                            </div>
                        </div>
                    </div>
                </div>

                <!-- 4. FORMACIÓN ACADÉMICA - SUNEDU (PASO 4) -->
                <div class="seccion-edicion-card">
                    <div class="sec-card-header">
                        <span class="sec-step-pill">4</span>
                        <div>
                            <div class="sec-step-title">Formación Académica (Registro SUNEDU)</div>
                            <div class="sec-step-desc">Grado académico, profesión, especialidades asistenciales y posgrados</div>
                        </div>
                    </div>
                    <div class="grid-cols-1-2">
                        <div class="form-campo">
                            <label class="form-campo-lbl"><i class="fa fa-graduation-cap"></i> Grado Académico *</label>
                            <div class="input-icon-wrap">
                                <i class="fa fa-graduation-cap prefix-ico"></i>
                                <select name="gradoAcademico" id="fGrado" class="form-control-inen">
                                    <option value="LICENCIADO">LICENCIADO</option>
                                    <option value="TITULADO">TITULADO</option>
                                    <option value="BACHILLER">BACHILLER</option>
                                    <option value="TECNICO TITULADO">TECNICO TITULADO</option>
                                    <option value="EGRESADO">EGRESADO</option>
                                    <option value="ESTUDIANTE">ESTUDIANTE</option>
                                </select>
                            </div>
                        </div>
                        <div class="form-campo">
                            <label class="form-campo-lbl"><i class="fa fa-user-graduate"></i> Carrera / Profesión *</label>
                            <div class="input-icon-wrap">
                                <i class="fa fa-user-graduate prefix-ico"></i>
                                <input type="text" name="carrera" id="fCarrera" class="form-control-inen" required style="text-transform: uppercase;">
                            </div>
                        </div>
                    </div>

                    <!-- Especialidad 1 -->
                    <div style="margin-top: 1rem; padding: 0.85rem 1rem; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 10px;">
                        <div style="font-size: 0.76rem; font-weight: 800; color: #0284c7; text-transform: uppercase; margin-bottom: 0.6rem; display: flex; align-items: center; gap: 0.4rem;">
                            <i class="fa fa-award"></i> Primera Especialidad (RNE 1)
                        </div>
                        <div class="grid-cols-4">
                            <div class="form-campo">
                                <label class="form-campo-lbl">¿Tiene Esp.?</label>
                                <select name="tieneEspecialidad" id="fTieneEsp" class="form-control-inen no-ico">
                                    <option value="NO">NO</option>
                                    <option value="SI">SÍ</option>
                                </select>
                            </div>
                            <div class="form-campo">
                                <label class="form-campo-lbl">Especialidad 1</label>
                                <input type="text" name="especialidad1" id="fEsp1" class="form-control-inen no-ico" placeholder="Nombre especialidad" style="text-transform: uppercase;">
                            </div>
                            <div class="form-campo">
                                <label class="form-campo-lbl">Situación</label>
                                <select name="estadoEspecialidad1" id="fEstadoEsp1" class="form-control-inen no-ico">
                                    <option value="TITULADO">TITULADO</option>
                                    <option value="EGRESADO">EGRESADO</option>
                                    <option value="ESTUDIANTE">ESTUDIANTE</option>
                                </select>
                            </div>
                            <div class="form-campo">
                                <label class="form-campo-lbl">RNE N° 1</label>
                                <input type="text" name="rneEspecialidad1" id="fRne1" class="form-control-inen no-ico" placeholder="Ej: 12345">
                            </div>
                        </div>
                    </div>

                    <!-- Especialidad 2 -->
                    <div style="margin-top: 0.75rem; padding: 0.85rem 1rem; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 10px;">
                        <div style="font-size: 0.76rem; font-weight: 800; color: #0284c7; text-transform: uppercase; margin-bottom: 0.6rem; display: flex; align-items: center; gap: 0.4rem;">
                            <i class="fa fa-award"></i> Segunda Especialidad (RNE 2)
                        </div>
                        <div class="grid-cols-4">
                            <div class="form-campo">
                                <label class="form-campo-lbl">¿Segunda Esp.?</label>
                                <select name="tieneEspecialidad2" id="fTieneEsp2" class="form-control-inen no-ico">
                                    <option value="NO">NO</option>
                                    <option value="SI">SÍ</option>
                                </select>
                            </div>
                            <div class="form-campo">
                                <label class="form-campo-lbl">Especialidad 2</label>
                                <input type="text" name="especialidad2" id="fEsp2" class="form-control-inen no-ico" placeholder="Nombre segunda esp." style="text-transform: uppercase;">
                            </div>
                            <div class="form-campo">
                                <label class="form-campo-lbl">Situación</label>
                                <select name="estadoEspecialidad2" id="fEstadoEsp2" class="form-control-inen no-ico">
                                    <option value="TITULADO">TITULADO</option>
                                    <option value="EGRESADO">EGRESADO</option>
                                    <option value="ESTUDIANTE">ESTUDIANTE</option>
                                </select>
                            </div>
                            <div class="form-campo">
                                <label class="form-campo-lbl">RNE N° 2</label>
                                <input type="text" name="rneEspecialidad2" id="fRne2" class="form-control-inen no-ico" placeholder="Ej: 67890">
                            </div>
                        </div>
                    </div>

                    <!-- Posgrados (Maestría y Doctorado) -->
                    <div style="margin-top: 0.75rem; padding: 0.85rem 1rem; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 10px;">
                        <div style="font-size: 0.76rem; font-weight: 800; color: #0284c7; text-transform: uppercase; margin-bottom: 0.6rem; display: flex; align-items: center; gap: 0.4rem;">
                            <i class="fa fa-book-reader"></i> Posgrados (Maestría y Doctorado)
                        </div>
                        <div class="grid-cols-2">
                            <div style="display: flex; gap: 0.5rem; align-items: flex-end;">
                                <div class="form-campo" style="flex: 0 0 100px;">
                                    <label class="form-campo-lbl">¿Maestría?</label>
                                    <select name="tieneMaestria" id="fTieneMaestria" class="form-control-inen no-ico">
                                        <option value="NO">NO</option>
                                        <option value="SI">SÍ</option>
                                    </select>
                                </div>
                                <div class="form-campo" style="flex: 1;">
                                    <label class="form-campo-lbl">Mención de Maestría</label>
                                    <input type="text" name="mencionMaestria" id="fMencionMaestria" class="form-control-inen no-ico" placeholder="Mención o NINGUNA" style="text-transform: uppercase;">
                                </div>
                            </div>
                            <div style="display: flex; gap: 0.5rem; align-items: flex-end;">
                                <div class="form-campo" style="flex: 0 0 100px;">
                                    <label class="form-campo-lbl">¿Doctorado?</label>
                                    <select name="tieneDoctorado" id="fTieneDoctorado" class="form-control-inen no-ico">
                                        <option value="NO">NO</option>
                                        <option value="SI">SÍ</option>
                                    </select>
                                </div>
                                <div class="form-campo" style="flex: 1;">
                                    <label class="form-campo-lbl">Mención de Doctorado</label>
                                    <input type="text" name="mencionDoctorado" id="fMencionDoctorado" class="form-control-inen no-ico" placeholder="Mención o NINGUNA" style="text-transform: uppercase;">
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- 5. COLEGIATURA Y HABILITACIÓN CEP (PASO 5 - ENFERMERÍA) -->
                <div class="seccion-edicion-card" id="secColegiaturaCep">
                    <div class="sec-card-header">
                        <span class="sec-step-pill" style="background: #059669;">5</span>
                        <div>
                            <div class="sec-step-title" style="color: #065f46;">Colegiatura y Habilitación CEP (Colegio de Enfermeros)</div>
                            <div class="sec-step-desc">Número de colegiatura, condición de habilitación y fecha de vigencia oficial</div>
                        </div>
                    </div>
                    <div class="grid-cols-3">
                        <div class="form-campo">
                            <label class="form-campo-lbl"><i class="fa fa-certificate" style="color: #059669;"></i> N° Colegiatura CEP *</label>
                            <div class="input-icon-wrap">
                                <i class="fa fa-certificate prefix-ico" style="color: #059669;"></i>
                                <input type="text" name="colegiaturaCep" id="fCep" class="form-control-inen" placeholder="Ej: 84920">
                            </div>
                        </div>
                        <div class="form-campo">
                            <label class="form-campo-lbl"><i class="fa fa-shield-alt" style="color: #059669;"></i> Condición Actual *</label>
                            <div class="input-icon-wrap">
                                <i class="fa fa-shield-alt prefix-ico" style="color: #059669;"></i>
                                <select name="estadoHabilitacion" id="fEstHab" class="form-control-inen">
                                    <option value="HABIL">HABIL</option>
                                    <option value="POR VENCER">POR VENCER</option>
                                    <option value="NO HABIL">NO HABIL</option>
                                </select>
                            </div>
                        </div>
                        <div class="form-campo">
                            <label class="form-campo-lbl"><i class="fa fa-calendar-alt" style="color: #059669;"></i> Vigencia Habilitación</label>
                            <div class="input-icon-wrap">
                                <i class="fa fa-calendar-alt prefix-ico" style="color: #059669;"></i>
                                <input type="date" name="vigenciaHabilitacion" id="fVigencia" class="form-control-inen">
                            </div>
                        </div>
                    </div>
                </div>

                <!-- 6. DOCUMENTOS PROBATORIOS DIGITALES (PASO 6 - COTEJO DE CONSTANCIAS) -->
                <div class="seccion-edicion-card" style="background: #f8fafc; border: 1.5px solid #cbd5e1;">
                    <div class="sec-card-header">
                        <span class="sec-step-pill" style="background: #475569;">6</span>
                        <div>
                            <div class="sec-step-title" style="color: #1e293b;">Documentos Probatorios Adjuntados (Cotejo en Línea)</div>
                            <div class="sec-step-desc">Constancias PDF subidas durante el registro para verificación del expediente</div>
                        </div>
                    </div>
                    <div class="grid-cols-2">
                        <!-- Constancia SUNEDU -->
                        <div class="doc-adjunto-box" style="background: #ffffff; border: 1.5px solid #bae6fd;">
                            <div style="display: flex; align-items: center; gap: 0.85rem;">
                                <div style="width: 42px; height: 42px; border-radius: 9px; background: #e0f2fe; color: #0284c7; display: flex; align-items: center; justify-content: center; font-size: 1.25rem; flex-shrink: 0;">
                                    <i class="fa fa-graduation-cap"></i>
                                </div>
                                <div>
                                    <strong style="display: block; font-size: 0.86rem; color: #004884;">Constancia SUNEDU</strong>
                                    <span id="lblSuneduArch" style="font-size: 0.76rem; color: #64748b; font-family: monospace;">constancia_sunedu.pdf</span>
                                </div>
                            </div>
                            <button type="button" class="btn-cotejar-doc" onclick="abrirVisorDoc('sunedu')">
                                <i class="fa fa-eye"></i> Cotejar SUNEDU
                            </button>
                        </div>

                        <!-- Constancia CEP -->
                        <div class="doc-adjunto-box" id="boxDocCepFicha" style="background: #ffffff; border: 1.5px solid #bbf7d0;">
                            <div style="display: flex; align-items: center; gap: 0.85rem;">
                                <div style="width: 42px; height: 42px; border-radius: 9px; background: #dcfce7; color: #059669; display: flex; align-items: center; justify-content: center; font-size: 1.25rem; flex-shrink: 0;">
                                    <i class="fa fa-certificate"></i>
                                </div>
                                <div>
                                    <strong style="display: block; font-size: 0.86rem; color: #065f46;">Habilidad CEP</strong>
                                    <span id="lblCepArch" style="font-size: 0.76rem; color: #64748b; font-family: monospace;">constancia_cep.pdf</span>
                                </div>
                            </div>
                            <button type="button" class="btn-cotejar-doc" style="background: #059669;" onclick="abrirVisorDoc('cep')">
                                <i class="fa fa-eye"></i> Cotejar Habilidad
                            </button>
                        </div>
                    </div>
                </div>

                <!-- 7. COMENTARIOS DE REVISIÓN Y GENERACIÓN AUTOMÁTICA DE CREDENCIALES (SIN SELECTOR DE ROL) -->
                <div class="seccion-edicion-card" style="background: #f0f9ff; border: 2px solid #0284c7; box-shadow: 0 4px 15px rgba(2, 132, 199, 0.08);">
                    <div class="sec-card-header" style="border-bottom-color: #bae6fd;">
                        <span class="sec-step-pill" style="background: #0284c7;">7</span>
                        <div>
                            <div class="sec-step-title" style="color: #004884;">Revisión Conjunta y Credenciales Institucionales Automáticas</div>
                            <div class="sec-step-desc" style="color: #0369a1;">Al aprobar la ficha, el sistema generará automáticamente su usuario y contraseña (los roles y permisos se gestionan en su módulo independiente)</div>
                        </div>
                    </div>

                    <div class="grid-cols-2" style="margin-bottom: 1rem; background: #ffffff; border: 1.5px dashed #38bdf8; border-radius: 10px; padding: 0.85rem 1rem;">
                        <div>
                            <span style="display:block; font-size:0.7rem; font-weight:700; color:#64748b; text-transform:uppercase;">Usuario que se otorgará automáticamente</span>
                            <strong id="lblPreviewUsuarioAuto" style="font-family:monospace; font-size:1.05rem; color:#004884;">-</strong>
                        </div>
                        <div>
                            <span style="display:block; font-size:0.7rem; font-weight:700; color:#64748b; text-transform:uppercase;">Contraseña inicial automática</span>
                            <strong id="lblPreviewClaveAuto" style="font-family:monospace; font-size:1.05rem; color:#059669;">Se generará al aprobar</strong>
                        </div>
                    </div>

                    <div class="form-campo">
                        <label class="form-campo-lbl" style="color: #334155;">
                            <i class="fa fa-comment-dots"></i> Comentario de Revisión / Observaciones del Expediente
                        </label>
                        <textarea name="comentarios" id="fComentarios" rows="3" class="form-control-inen" style="height: auto; padding: 0.75rem; resize: vertical;" placeholder="Deje aquí su comentario de la revisión conjunta, verificación de datos o conformidad del registro..."></textarea>
                    </div>
                </div>
            </form>

            <!-- Botonera Inferior: Solo Cerrar, Guardar Revisión y Aprobar (Sin Rechazar) -->
            <div class="ficha-modal-footer">
                <button type="button" onclick="cerrarModalFicha()" class="btn-cerrar-modal-sec" style="background: #f1f5f9; color: #475569; border: 1.5px solid #cbd5e1; padding: 0.72rem 1.25rem; border-radius: 9px; font-weight: 700; cursor: pointer; font-size: 0.88rem;">
                    Cerrar
                </button>
                <div style="display: flex; gap: 0.75rem; align-items: center;">
                    <button type="button" class="btn-guardar-rev" onclick="guardarRevisionSinAprobar()">
                        <i class="fa fa-save"></i> Guardar Revisión y Comentario
                    </button>
                    <button type="button" class="btn-aprobar-exp" onclick="confirmarAprobacionFicha()">
                        <i class="fa fa-key"></i> Aprobar y Generar Credenciales
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- SUB-MODAL VISOR DE DOCUMENTOS PROBATORIOS -->
    <div class="doc-visor-overlay" id="modalVisorDoc" style="display: none;">
        <div class="doc-visor-card">
            <div style="display: flex; justify-content: space-between; align-items: center; padding: 1rem 1.5rem; background: #f8fafc; border-bottom: 1.5px solid #e2e8f0;">
                <div>
                    <h4 id="visorDocTitulo" style="margin: 0; color: #004884; font-size: 1.15rem; font-weight: 800; display: flex; align-items: center; gap: 0.5rem;">
                        <i class="fa fa-file-pdf" style="color: #0284c7;"></i> Visor Documental
                    </h4>
                    <small id="visorDocSubtitulo" style="color: #64748b;">Cotejo Oficial de Expediente</small>
                </div>
                <button type="button" onclick="cerrarVisorDoc()" style="background: transparent; border: none; font-size: 1.4rem; color: #94a3b8; cursor: pointer;">
                    <i class="fa fa-times"></i>
                </button>
            </div>
            <div id="visorDocContenido" style="flex: 1; background: #ffffff; display: flex; align-items: center; justify-content: center; overflow: hidden;">
                <!-- Contenido dinámico iframe / img -->
            </div>
            <div style="padding: 0.85rem 1.5rem; background: #f8fafc; border-top: 1.5px solid #e2e8f0; display: flex; justify-content: space-between; align-items: center;">
                <span style="font-size: 0.82rem; color: #059669; font-weight: 700;">
                    <i class="fa fa-shield-alt"></i> Verificación probatoria institucional
                </span>
                <button type="button" onclick="cerrarVisorDoc()" style="background: #004884; color: #ffffff; border: none; padding: 0.5rem 1.25rem; border-radius: 7px; font-weight: 700; cursor: pointer; font-size: 0.85rem;">
                    Cerrar Vista Previa
                </button>
            </div>
        </div>
    </div>

    <!-- MODAL DE CREDENCIALES GENERADAS TRAS APROBACIÓN -->
    <c:if test="${not empty aprobadoReciente}">
        <div class="ficha-modal-overlay" id="modalCredenciales">
            <div style="background: #ffffff; border-radius: 20px; max-width: 520px; width: 100%; padding: 2.25rem; box-shadow: 0 25px 60px rgba(0,0,0,0.35); text-align: center;">
                <div style="width: 70px; height: 70px; border-radius: 50%; background: #d1fae5; color: #059669; display: flex; align-items: center; justify-content: center; font-size: 2.4rem; margin: 0 auto 1.15rem auto;">
                    <i class="fa fa-key"></i>
                </div>
                <h3 style="color: #004884; font-size: 1.4rem; font-weight: 800; margin: 0 0 0.35rem 0;">
                    ¡Expediente Aprobado con Éxito!
                </h3>
                <p style="color: #64748b; font-size: 0.88rem; margin: 0 0 1.35rem 0; line-height: 1.4;">
                    El personal ha sido validado e incorporado al sistema. Entregue las siguientes credenciales institucionales:
                </p>

                <div style="background: #f8fafc; border: 2px dashed #008dd2; border-radius: 14px; padding: 1.25rem 1.5rem; margin-bottom: 1.35rem; text-align: left;">
                    <div style="display:flex; justify-content:space-between; padding:0.5rem 0; border-bottom:1px solid #e2e8f0;">
                        <span style="color:#64748b; font-weight:600;">Colaborador:</span>
                        <strong style="color:#0f172a; text-transform:uppercase;">${aprobadoReciente.nombres} ${aprobadoReciente.apellidos}</strong>
                    </div>
                    <div style="display:flex; justify-content:space-between; padding:0.5rem 0; border-bottom:1px solid #e2e8f0; gap:0.5rem;">
                        <span style="color:#64748b; font-weight:600;">Cargo:</span>
                        <strong style="color:#004884; text-align:right;">${aprobadoReciente.cargo}</strong>
                    </div>
                    <div style="display:flex; justify-content:space-between; align-items:center; padding:0.6rem 0; border-bottom:1px solid #e2e8f0;">
                        <span style="color:#64748b; font-weight:600;">Usuario Generado:</span>
                        <span style="font-family:monospace; font-size:1.15rem; font-weight:800; color:#004884; background:#e0f2fe; padding:0.2rem 0.65rem; border-radius:6px;" id="credUsuario">${usuarioProv}</span>
                    </div>
                    <div style="display:flex; justify-content:space-between; align-items:center; padding:0.6rem 0;">
                        <span style="color:#64748b; font-weight:600;">Contraseña Inicial:</span>
                        <span style="font-family:monospace; font-size:1.15rem; font-weight:800; color:#004884; background:#e0f2fe; padding:0.2rem 0.65rem; border-radius:6px;" id="credClave">${claveProv}</span>
                    </div>
                </div>

                <div style="display: flex; gap: 0.6rem; justify-content: center; flex-wrap: wrap;">
                    <button type="button" onclick="copiarCredenciales()" style="background: #004884; color: #ffffff; border: none; padding: 0.7rem 1.15rem; border-radius: 8px; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center; gap: 0.45rem; font-size: 0.86rem;">
                        <i class="fa fa-copy"></i> Copiar Credenciales
                    </button>
                    <c:if test="${not empty aprobadoReciente.celularPersonal}">
                        <a id="btnWhatsappCred" href="https://wa.me/51${aprobadoReciente.celularPersonal}?text=Hola%20${aprobadoReciente.nombres}%2C%20su%20ficha%20en%20SIGPE-INEN%20fue%20aprobada.%20Usuario%3A%20${usuarioProv}%20%7C%20Contrase%C3%B1a%3A%20${claveProv}" target="_blank" style="background: #16a34a; color: #ffffff; text-decoration: none; padding: 0.7rem 1.15rem; border-radius: 8px; font-weight: 700; display: inline-flex; align-items: center; gap: 0.45rem; font-size: 0.86rem;">
                            <i class="fa-brands fa-whatsapp"></i> Enviar por WhatsApp
                        </a>
                    </c:if>
                    <button type="button" onclick="cerrarModalCredenciales()" style="background: #f1f5f9; color: #475569; border: 1.5px solid #cbd5e1; padding: 0.7rem 1.15rem; border-radius: 8px; font-weight: 700; cursor: pointer; font-size: 0.86rem;">
                        Cerrar
                    </button>
                </div>
            </div>
        </div>
    </c:if>

    <!-- SCRIPTS DE COMPORTAMIENTO, BÚSQUEDA Y MODAL SOBREPUESTO -->
    <script>
        let rutaSuneduActual = '';
        let rutaCepActual = '';

        function filtrarTablaPostulantes() {
            const input = document.getElementById('filtroTablaPendientes').value.toUpperCase();
            const filas = document.querySelectorAll('#tablaPostulantes tbody tr.fila-postulante');
            filas.forEach(f => {
                const texto = f.innerText.toUpperCase();
                f.style.display = texto.includes(input) ? '' : 'none';
            });
        }

        function setVal(id, val, defaultVal = '') {
            const el = document.getElementById(id);
            if (el) {
                el.value = (val !== undefined && val !== null && val !== 'null') ? val : defaultVal;
            }
        }

        function setText(id, val, defaultVal = '-') {
            const el = document.getElementById(id);
            if (el) {
                el.innerText = (val !== undefined && val !== null && val !== 'null') ? val : defaultVal;
            }
        }

        function abrirModalFicha(btn) {
            try {
                const d = btn.dataset;
                setVal('fIdPersonal', d.id);
                setText('modalTxtId', d.id);
                setText('modalTituloNombre', (d.nombre || '') + ' ' + (d.apellidos || ''));
                setText('modalTxtDniBadge', d.dni || '-');
                setText('modalTxtCargoBadge', d.cargo || '-');

                // Foto de perfil (cabecera y tarjeta paso 1)
                const imgFoto = document.getElementById('modalFotoPostulante');
                const icoFoto = document.getElementById('modalIcoPostulante');
                const imgFotoG = document.getElementById('fFotoGrande');
                const icoFotoG = document.getElementById('fIcoFotoGrande');
                const tieneFoto = (d.fotoperfil && d.fotoperfil !== 'default_nurse.png' && d.fotoperfil !== 'foto_perfil.png' && d.fotoperfil !== 'null' && d.fotoperfil.trim() !== '');

                if (imgFoto && icoFoto) {
                    if (tieneFoto) {
                        imgFoto.src = d.fotoperfil;
                        imgFoto.style.display = 'block';
                        icoFoto.style.display = 'none';
                    } else {
                        imgFoto.style.display = 'none';
                        icoFoto.style.display = 'block';
                    }
                }
                if (imgFotoG && icoFotoG) {
                    if (tieneFoto) {
                        imgFotoG.src = d.fotoperfil;
                        imgFotoG.style.display = 'block';
                        icoFotoG.style.display = 'none';
                    } else {
                        imgFotoG.style.display = 'none';
                        icoFotoG.style.display = 'block';
                    }
                }

                // 1. Identificación
                setVal('fTipoDoc', d.tipodoc, 'DNI');
                setVal('fDni', d.dni, '');
                setVal('fNombres', d.nombre, '');
                setVal('fApellidos', d.apellidos, '');
                setVal('fSexo', d.sexo, 'FEMENINO');
                setVal('fFechaNac', d.fechanac, '');

                // 2. Contacto
                setVal('fCelular', d.celular, '');
                setVal('fEmergencia', d.emergencia, '');
                setVal('fCorreo', d.correo, '');
                setVal('fDistrito', d.distrito, 'LIMA');
                setVal('fDireccion', d.direccion, '');

                // 3. Laboral, Convocatoria y Remuneración
                setVal('fCargo', d.cargo, 'ENFERMERA/O');
                setVal('fRegimen', d.regimen, 'CAS REGULAR');
                setVal('fMarcaje', (d.marcaje && d.marcaje !== 'NINGUNO' && d.marcaje !== 'null') ? d.marcaje : '', '');
                if (d.idservicio) setVal('fIdServicio', d.idservicio, '1');
                setVal('fFechaInicio', d.fechainicio, '');
                setVal('fLaboroAnt', d.laboroant, 'NO');
                setVal('fServAnt', d.servant, 'NINGUNO');
                setVal('fConvocatoria', (d.convocatoria && d.convocatoria !== 'null') ? d.convocatoria : 'SIN ESPECIFICAR', 'SIN ESPECIFICAR');
                setVal('fRemuneracion', (d.remuneracion && parseFloat(d.remuneracion) > 0) ? parseFloat(d.remuneracion).toFixed(2) : '', '');
                if (!document.getElementById('fRemuneracion').value) {
                    actualizarRemuneracionSegunCargoModal();
                }

                // 4. Formación
                setVal('fGrado', d.grado, 'LICENCIADO');
                setVal('fCarrera', d.carrera, 'ENFERMERÍA');
                setVal('fTieneEsp', d.tieneesp, 'NO');
                setVal('fEsp1', d.esp1, '');
                setVal('fEstadoEsp1', d.estadoesp1, 'TITULADO');
                setVal('fRne1', (d.rne1 && d.rne1 !== 'NINGUNO' && d.rne1 !== 'null') ? d.rne1 : '', '');
                setVal('fTieneEsp2', d.tieneesp2, 'NO');
                setVal('fEsp2', d.esp2, '');
                setVal('fEstadoEsp2', d.estadoesp2, 'TITULADO');
                setVal('fRne2', (d.rne2 && d.rne2 !== 'NINGUNO' && d.rne2 !== 'null') ? d.rne2 : '', '');
                setVal('fTieneMaestria', d.tienemaestria, 'NO');
                setVal('fMencionMaestria', (d.mencionmaestria && d.mencionmaestria !== 'NINGUNA' && d.mencionmaestria !== 'null') ? d.mencionmaestria : '', '');
                setVal('fTieneDoctorado', d.tienedoctorado, 'NO');
                setVal('fMencionDoctorado', (d.menciondoctorado && d.menciondoctorado !== 'NINGUNA' && d.menciondoctorado !== 'null') ? d.menciondoctorado : '', '');

                // 5. Colegiatura CEP
                const cargoUpper = (d.cargo || '').toUpperCase();
                const carreraUpper = (d.carrera || '').toUpperCase();
                const esEnfermeria = cargoUpper.includes('ENFERMER') || carreraUpper.includes('ENFERMER');
                const secCep = document.getElementById('secColegiaturaCep');
                const boxDocCep = document.getElementById('boxDocCepFicha');
                if (esEnfermeria && d.cep && d.cep !== '0000' && d.cep !== 'NO APLICA' && d.cep !== 'null') {
                    if (secCep) secCep.style.display = 'block';
                    if (boxDocCep) boxDocCep.style.display = 'flex';
                    setVal('fCep', (d.cep && d.cep !== '0000') ? d.cep : '', '');
                    setVal('fEstHab', d.esthab, 'HABIL');
                    setVal('fVigencia', d.vigencia, '');
                } else {
                    if (secCep) secCep.style.display = 'none';
                    if (boxDocCep) boxDocCep.style.display = 'none';
                }

                // 6. Documentos
                rutaSuneduActual = (d.archsunedu && d.archsunedu !== 'null') ? d.archsunedu : '';
                rutaCepActual = (d.archhab && d.archhab !== 'null') ? d.archhab : '';
                setText('lblSuneduArch', rutaSuneduActual ? rutaSuneduActual.split('/').pop() : 'constancia_sunedu.pdf');
                setText('lblCepArch', rutaCepActual ? rutaCepActual.split('/').pop() : 'constancia_cep.pdf');

                // 7. Vista previa de Usuario y Contraseña automáticos (sin selector de Rol)
                const nomTrim = (d.nombre || 'U').trim().toUpperCase();
                const apePrim = ((d.apellidos || '').trim().split(/\s+/)[0] || 'INEN').toUpperCase().replace(/[^A-Z0-9]/g, '');
                const userPrev = (d.usuario && d.usuario.trim() !== '') ? d.usuario.trim().toUpperCase() : (nomTrim.charAt(0) + apePrim);
                const dniDigits = (d.dni || '').replace(/[^0-9]/g, '');
                const ult4 = dniDigits.length >= 4 ? dniDigits.slice(-4) : '2026';
                setText('lblPreviewUsuarioAuto', userPrev);
                setText('lblPreviewClaveAuto', 'Inen' + ult4 + '** (automática al aprobar)');

                // Comentarios de Revisión
                setVal('fComentarios', d.comentarios, '');

                // Mostrar modal y bloquear scroll de la página de fondo
                const modal = document.getElementById('modalFichaSobrepuesta');
                if (modal) {
                    modal.style.display = 'flex';
                    document.body.style.overflow = 'hidden';
                }
            } catch (err) {
                console.error("Error abriendo modal:", err);
                const modal = document.getElementById('modalFichaSobrepuesta');
                if (modal) {
                    modal.style.display = 'flex';
                    document.body.style.overflow = 'hidden';
                }
            }
        }

        function cerrarModalFicha() {
            const modal = document.getElementById('modalFichaSobrepuesta');
            if (modal) modal.style.display = 'none';
            document.body.style.overflow = '';
        }

        function abrirVisorDoc(tipo) {
            const modal = document.getElementById('modalVisorDoc');
            const tit = document.getElementById('visorDocTitulo');
            const sub = document.getElementById('visorDocSubtitulo');
            const cont = document.getElementById('visorDocContenido');

            if (tipo === 'sunedu') {
                tit.innerHTML = '<i class="fa fa-graduation-cap" style="color: #0284c7;"></i> Constancia SUNEDU';
                sub.innerText = 'Registro Nacional de Grados Académicos y Títulos Profesionales';
                if (rutaSuneduActual && (rutaSuneduActual.toLowerCase().endsWith('.pdf') || rutaSuneduActual.startsWith('uploads/'))) {
                    cont.innerHTML = '<iframe src="' + rutaSuneduActual + '" style="width:100%; height:100%; border:none;"></iframe>';
                } else {
                    cont.innerHTML = '<img src="img/ejemplo_sunedu.png" alt="Constancia SUNEDU" style="max-width:100%; max-height:100%; object-fit:contain;">';
                }
            } else if (tipo === 'cep') {
                tit.innerHTML = '<i class="fa fa-certificate" style="color: #059669;"></i> Constancia de Habilitación CEP';
                sub.innerText = 'Colegio de Enfermeros del Perú • Verificación de Vigencia';
                if (rutaCepActual && (rutaCepActual.toLowerCase().endsWith('.pdf') || rutaCepActual.startsWith('uploads/'))) {
                    cont.innerHTML = '<iframe src="' + rutaCepActual + '" style="width:100%; height:100%; border:none;"></iframe>';
                } else {
                    cont.innerHTML = '<div style="padding:3rem; text-align:center; color:#059669;"><i class="fa fa-file-pdf" style="font-size:4rem; margin-bottom:1rem;"></i><h5 style="margin:0; font-size:1.15rem;">Certificado de Habilidad CEP Digital</h5><p style="color:#64748b; font-size:0.85rem; margin-top:0.5rem;">Documento PDF adjuntado en el expediente del postulante.</p></div>';
                }
            }
            modal.style.display = 'flex';
        }

        function cerrarVisorDoc() {
            document.getElementById('modalVisorDoc').style.display = 'none';
        }

        function actualizarRemuneracionSegunCargoModal() {
            const cargo = (document.getElementById('fCargo').value || '').toUpperCase();
            const inpRem = document.getElementById('fRemuneracion');
            if (!inpRem) return;
            if (cargo.includes('ESPECIALISTA')) {
                inpRem.value = '4500.00';
            } else if (cargo === 'ENFERMERA/O') {
                inpRem.value = '3500.00';
            } else if (cargo.includes('TECNICA/O EN ENFERMER') || cargo.includes('AUXILIAR ENFERMER') || cargo.includes('AUXILIAR ASISTENCIAL')) {
                inpRem.value = '2300.00';
            }
        }

        function guardarRevisionSinAprobar() {
            document.getElementById('fNuevoEstado').value = 'REVISADO';
            document.getElementById('formValidarExpediente').submit();
        }

        function confirmarAprobacionFicha() {
            const nom = document.getElementById('fNombres').value + ' ' + document.getElementById('fApellidos').value;
            const msg = '¿Confirmar APROBACIÓN del registro de ' + nom + '?\n\n' +
                        '• Se guardarán los datos editados y el comentario de revisión.\n' +
                        '• Se generarán automáticamente su Usuario y Contraseña para entregárselos de inmediato.';
            if (confirm(msg)) {
                document.getElementById('fNuevoEstado').value = 'APROBADO';
                document.getElementById('formValidarExpediente').submit();
            }
        }

        function copiarCredenciales() {
            const u = document.getElementById('credUsuario').innerText;
            const c = document.getElementById('credClave').innerText;
            const urlLogin = window.location.origin + '${pageContext.request.contextPath}/login.jsp';
            const texto = 'CREDENCIALES DE ACCESO SIGPE-INEN\nUsuario: ' + u + '\nContraseña: ' + c + '\nEnlace: ' + urlLogin;
            
            navigator.clipboard.writeText(texto).then(() => {
                alert('¡Credenciales copiadas al portapapeles con éxito!\n\nPuede entregárselas al colaborador.');
            }).catch(err => {
                prompt('Copie manualmente las credenciales:', texto);
            });
        }

        function cerrarModalCredenciales() {
            const m = document.getElementById('modalCredenciales');
            if (m) m.style.display = 'none';
        }

        window.addEventListener('click', function(e) {
            const modalFicha = document.getElementById('modalFichaSobrepuesta');
            if (e.target === modalFicha) {
                cerrarModalFicha();
            }
            const modalDoc = document.getElementById('modalVisorDoc');
            if (e.target === modalDoc) {
                cerrarVisorDoc();
            }
        });

        document.addEventListener('keydown', function(e) {
            if (e.key === 'Escape') {
                cerrarModalFicha();
                cerrarVisorDoc();
            }
        });
    </script>
</body>
</html>
