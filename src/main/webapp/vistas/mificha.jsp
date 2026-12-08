<%@page import="Modelo.Personal"%>
<%@page import="Modelo.Servicio"%>
<%@page import="java.util.List"%>
<%@page import="java.time.LocalDate"%>
<%@page import="java.time.Period"%>
<%@page import="java.time.format.DateTimeFormatter"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%
    Personal p = (Personal) request.getAttribute("personal");
    if (p == null) {
        response.sendRedirect("Controlador?accion=directorio");
        return;
    }
    List<String> patologiasInen = (List<String>) request.getAttribute("patologiasInen");
    List<Servicio> servicios = (List<Servicio>) request.getAttribute("servicios");
    boolean esLicenciado = "LICENCIADO".equalsIgnoreCase(p.getGrupoOcupacional());
    String msgExito = (String) request.getAttribute("mensajeExito");
    String msgError = (String) request.getAttribute("error");

    String fotoSrc = p.getFotoPerfil();
    boolean tieneFotoCustom = fotoSrc != null && !fotoSrc.trim().isEmpty()
            && !fotoSrc.equals("default_nurse.png") && !fotoSrc.equals("foto_perfil.png");
    if (tieneFotoCustom && !fotoSrc.startsWith("http") && !fotoSrc.startsWith("data:")) {
        fotoSrc = request.getContextPath() + "/" + fotoSrc;
    }

    // Calculo de edad si existe fecha de nacimiento valida
    String edadTexto = "";
    if (p.getFechaNacimiento() != null && !p.getFechaNacimiento().trim().isEmpty()) {
        try {
            LocalDate fn = LocalDate.parse(p.getFechaNacimiento().trim());
            int edad = Period.between(fn, LocalDate.now()).getYears();
            edadTexto = " (" + edad + " anos)";
        } catch (Exception ignored) {}
    }

    // Calculo de tiempo de servicio si existe fecha de inicio valida
    String tiempoServicioTexto = "";
    if (p.getFechaInicioLaboral() != null && !p.getFechaInicioLaboral().trim().isEmpty()) {
        try {
            LocalDate fi = LocalDate.parse(p.getFechaInicioLaboral().trim());
            Period per = Period.between(fi, LocalDate.now());
            if (per.getYears() > 0) {
                tiempoServicioTexto = " (" + per.getYears() + " an." + (per.getMonths() > 0 ? " " + per.getMonths() + " m." : "") + ")";
            } else if (per.getMonths() > 0) {
                tiempoServicioTexto = " (" + per.getMonths() + " meses)";
            }
        } catch (Exception ignored) {}
    }

    // Sanitizar distrito y direccion
    String distritoActual = (p.getDistrito() != null && !p.getDistrito().trim().isEmpty()) ? p.getDistrito().trim().toUpperCase() : "SURQUILLO";
    String direccionActual = (p.getDireccion() != null && !p.getDireccion().trim().isEmpty()) ? p.getDireccion().trim() : "-";

    // Distritos comunes de Lima para el modal de edicion
    String[] distritosLima = {
        "SURQUILLO", "MIRAFLORES", "SAN BORJA", "SAN ISIDRO", "SANTIAGO DE SURCO",
        "LA VICTORIA", "CHORRILLOS", "BARRANCO", "SAN LUIS", "LINCE",
        "JESUS MARIA", "MAGDALENA DEL MAR", "PUEBLO LIBRE", "SAN MIGUEL",
        "LIMA", "BRENA", "RIMAC", "EL AGUSTINO", "SAN JUAN DE LURIGANCHO",
        "SAN JUAN DE MIRAFLORES", "VILLA MARIA DEL TRIUNFO", "VILLA EL SALVADOR",
        "ATE", "SANTA ANITA", "LA MOLINA", "INDEPENDENCIA", "LOS OLIVOS",
        "SAN MARTIN DE PORRES", "COMAS", "CALLAO", "BELLAVISTA", "LA PERLA"
    };
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mi Cuenta · Ficha del Colaborador | SIGPE-INEN</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="css/sigpe.css?v=11" rel="stylesheet" type="text/css">
    <style>
        :root {
            --inen-blue-dark: #002b56;
            --inen-blue-primary: #004990;
            --inen-blue-mid: #0067b1;
            --inen-blue-light: #3bb4da;
            --inen-blue-soft: #e0f2fe;
            --inen-blue-badge: #c4e9f5;
            --inen-border: #e2e8f0;
            --inen-text-main: #0f172a;
            --inen-text-muted: #64748b;
            --inen-bg: #f8fafc;
            --inen-card: #ffffff;
            --inen-success: #059669;
            --inen-success-soft: #ecfdf5;
            --inen-warning: #d97706;
            --inen-danger: #dc2626;
        }

        * { box-sizing: border-box; }
        body {
            font-family: 'Poppins', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            background-color: var(--inen-bg);
            color: var(--inen-text-main);
            margin: 0;
            padding: 0;
            overflow-x: hidden;
        }

        .dashboard-layout {
            display: flex;
            min-height: 100vh;
            width: 100%;
        }

        .main-view-container {
            flex: 1;
            min-width: 0;
            display: flex;
            flex-direction: column;
            height: 100vh;
            overflow-y: auto;
            background: var(--inen-bg);
        }

        /* Barra Superior Institucional */
        .top-inst-bar {
            background: #ffffff;
            border-bottom: 1px solid var(--inen-border);
            padding: 0.75rem 1.75rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 1rem;
            position: sticky;
            top: 0;
            z-index: 40;
            box-shadow: 0 1px 3px rgba(15, 23, 42, 0.04);
        }

        .top-inst-left {
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .top-inst-logo {
            height: 42px;
            width: auto;
            object-fit: contain;
        }

        .top-inst-titles h1 {
            font-size: 0.96rem;
            font-weight: 700;
            color: var(--inen-blue-dark);
            margin: 0;
            line-height: 1.2;
            letter-spacing: -0.01em;
        }

        .top-inst-titles p {
            font-size: 0.76rem;
            color: var(--inen-text-muted);
            margin: 0;
            font-weight: 500;
        }

        .top-inst-user {
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .top-inst-user-badge {
            display: flex;
            align-items: center;
            gap: 0.75rem;
            background: #f1f5f9;
            padding: 0.4rem 0.85rem;
            border-radius: 999px;
            border: 1px solid #e2e8f0;
        }

        .top-inst-avatar {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            background: var(--inen-blue-mid);
            color: #ffffff;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.85rem;
            font-weight: 700;
            overflow: hidden;
        }

        .top-inst-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .user-name {
            font-size: 0.82rem;
            font-weight: 700;
            color: var(--inen-text-main);
            display: block;
            line-height: 1.2;
        }

        .user-role {
            font-size: 0.7rem;
            font-weight: 600;
            color: var(--inen-blue-mid);
            display: block;
            text-transform: uppercase;
        }

        .top-inst-logout {
            display: inline-flex;
            align-items: center;
            gap: 0.45rem;
            padding: 0.45rem 0.95rem;
            border-radius: 8px;
            background: #fee2e2;
            color: #b91c1c;
            border: 1px solid #fecaca;
            font-size: 0.8rem;
            font-weight: 600;
            text-decoration: none;
            transition: all 0.2s;
        }

        .top-inst-logout:hover {
            background: #fecaca;
            color: #991b1b;
        }

        /* Contenedor Principal de la Ficha */
        .ficha-wrap {
            padding: 1.5rem 2rem 3rem;
            max-width: 1240px;
            width: 100%;
            margin: 0 auto;
        }

        /* Alertas */
        .alert-box {
            padding: 0.95rem 1.25rem;
            border-radius: 10px;
            display: flex;
            align-items: center;
            gap: 0.85rem;
            margin-bottom: 1.35rem;
            font-size: 0.88rem;
            font-weight: 600;
        }

        .alert-success {
            background: #ecfdf5;
            color: #047857;
            border: 1px solid #a7f3d0;
        }

        .alert-error {
            background: #fef2f2;
            color: #b91c1c;
            border: 1px solid #fecaca;
        }

        /* Hero Profile Card */
        .hero-profile-card {
            background: #ffffff;
            border: 1px solid var(--inen-border);
            border-radius: 16px;
            padding: 1.5rem 1.85rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 1.5rem;
            flex-wrap: wrap;
            box-shadow: 0 4px 16px rgba(15, 23, 42, 0.04);
            margin-bottom: 1.75rem;
            position: relative;
            overflow: hidden;
        }

        .hero-profile-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 6px;
            height: 100%;
            background: linear-gradient(180deg, var(--inen-blue-primary) 0%, var(--inen-blue-light) 100%);
        }

        .hero-profile-left {
            display: flex;
            align-items: center;
            gap: 1.35rem;
        }

        .hero-avatar {
            width: 86px;
            height: 86px;
            border-radius: 16px;
            background: var(--inen-blue-soft);
            color: var(--inen-blue-primary);
            border: 3px solid var(--inen-blue-badge);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2.2rem;
            overflow: hidden;
            flex-shrink: 0;
            box-shadow: 0 4px 12px rgba(0, 103, 177, 0.12);
        }

        .hero-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .hero-info h2 {
            margin: 0 0 0.35rem;
            font-size: 1.35rem;
            font-weight: 800;
            color: var(--inen-blue-dark);
            line-height: 1.25;
            letter-spacing: -0.01em;
        }

        .hero-tags {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            flex-wrap: wrap;
        }

        .tag-pill {
            font-size: 0.74rem;
            font-weight: 700;
            padding: 0.28rem 0.75rem;
            border-radius: 999px;
            text-transform: uppercase;
            letter-spacing: 0.02em;
            display: inline-flex;
            align-items: center;
            gap: 0.35rem;
        }

        .tag-primary {
            background: var(--inen-blue-soft);
            color: var(--inen-blue-primary);
            border: 1px solid var(--inen-blue-badge);
        }

        .tag-regimen {
            background: #f1f5f9;
            color: #475569;
            border: 1px solid #cbd5e1;
        }

        .tag-status-active {
            background: #ecfdf5;
            color: #047857;
            border: 1px solid #a7f3d0;
        }

        .hero-actions {
            display: flex;
            align-items: center;
            gap: 0.75rem;
            flex-wrap: wrap;
        }

        .btn-hero {
            padding: 0.55rem 1.05rem;
            border-radius: 10px;
            font-size: 0.84rem;
            font-weight: 600;
            border: none;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            transition: all 0.2s;
            text-decoration: none;
        }

        .btn-hero-print {
            background: #f8fafc;
            color: #334155;
            border: 1px solid #cbd5e1;
        }

        .btn-hero-print:hover {
            background: #e2e8f0;
            color: #0f172a;
        }

        .btn-hero-edit {
            background: var(--inen-blue-primary);
            color: #ffffff;
            box-shadow: 0 2px 8px rgba(0, 73, 144, 0.25);
        }

        .btn-hero-edit:hover {
            background: var(--inen-blue-mid);
        }

        .btn-hero-cep {
            background: #0284c7;
            color: #ffffff;
        }

        .btn-hero-cep:hover {
            background: #0369a1;
        }

        /* Rejilla de Secciones de la Ficha */
        .ficha-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 1.4rem;
        }

        @media (max-width: 990px) {
            .ficha-grid {
                grid-template-columns: 1fr;
            }
            .ficha-wrap {
                padding: 1.15rem 1rem 2.5rem;
            }
            .hero-profile-card {
                padding: 1.25rem;
            }
            .hero-avatar {
                width: 72px;
                height: 72px;
                font-size: 1.8rem;
            }
        }

        /* Tarjeta de Seccion */
        .ficha-card {
            background: #ffffff;
            border: 1px solid var(--inen-border);
            border-radius: 14px;
            box-shadow: 0 2px 10px rgba(15, 23, 42, 0.03);
            overflow: hidden;
            display: flex;
            flex-direction: column;
        }

        .ficha-card-full {
            grid-column: 1 / -1;
        }

        .ficha-card-head {
            background: #f8fafc;
            border-bottom: 1px solid var(--inen-border);
            padding: 0.85rem 1.35rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 0.75rem;
        }

        .ficha-card-head h3 {
            margin: 0;
            font-size: 0.92rem;
            font-weight: 700;
            color: var(--inen-blue-dark);
            display: flex;
            align-items: center;
            gap: 0.55rem;
        }

        .ficha-card-head h3 i {
            color: var(--inen-blue-mid);
            font-size: 1.05rem;
        }

        .ficha-card-body {
            padding: 1.25rem 1.35rem;
            display: flex;
            flex-direction: column;
            gap: 0.9rem;
            flex: 1;
        }

        /* Sub-grid de campos clave-valor */
        .fields-grid-2 {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 0.85rem 1.15rem;
        }

        .fields-grid-3 {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 0.85rem 1.15rem;
        }

        @media (max-width: 600px) {
            .fields-grid-2, .fields-grid-3 {
                grid-template-columns: 1fr;
            }
        }

        .field-item {
            display: flex;
            flex-direction: column;
            gap: 0.22rem;
        }

        .field-label {
            font-size: 0.72rem;
            font-weight: 700;
            color: var(--inen-text-muted);
            text-transform: uppercase;
            letter-spacing: 0.025em;
        }

        .field-value {
            font-size: 0.86rem;
            font-weight: 600;
            color: var(--inen-text-main);
            background: #f8fafc;
            border: 1px solid var(--inen-border);
            border-radius: 8px;
            padding: 0.45rem 0.75rem;
            min-height: 38px;
            display: flex;
            align-items: center;
            word-break: break-word;
        }

        .field-value-highlight {
            background: var(--inen-blue-soft);
            color: var(--inen-blue-dark);
            border-color: var(--inen-blue-badge);
            font-weight: 700;
        }

        /* Documentos probatorios */
        .doc-chip-wrap {
            display: flex;
            gap: 0.75rem;
            flex-wrap: wrap;
            margin-top: 0.35rem;
        }

        .doc-chip {
            display: inline-flex;
            align-items: center;
            gap: 0.55rem;
            padding: 0.55rem 0.95rem;
            background: #ffffff;
            border: 1px solid #cbd5e1;
            border-radius: 9px;
            font-size: 0.82rem;
            font-weight: 600;
            color: #1e293b;
            text-decoration: none;
            transition: all 0.2s;
            box-shadow: 0 1px 3px rgba(15, 23, 42, 0.04);
        }

        .doc-chip:hover {
            border-color: var(--inen-blue-mid);
            background: var(--inen-blue-soft);
            color: var(--inen-blue-dark);
        }

        .doc-chip i {
            font-size: 1.1rem;
            color: #ef4444;
        }

        .doc-chip-none {
            color: #94a3b8;
            font-style: italic;
            font-size: 0.82rem;
        }

        /* Observaciones de entrevista */
        .memo-box {
            background: #f0fdf4;
            border: 1px solid #bbf7d0;
            border-left: 5px solid #22c55e;
            padding: 1rem 1.25rem;
            border-radius: 10px;
            font-size: 0.88rem;
            color: #14532d;
            line-height: 1.5;
            font-weight: 500;
        }

        /* Modal Styles */
        .sg-modal-backdrop {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100vw;
            height: 100vh;
            background: rgba(15, 23, 42, 0.6);
            backdrop-filter: blur(3px);
            z-index: 100;
            align-items: center;
            justify-content: center;
            padding: 1rem;
        }

        .sg-modal-backdrop.show {
            display: flex;
        }

        .sg-modal-card {
            background: #ffffff;
            border-radius: 16px;
            max-width: 650px;
            width: 100%;
            max-height: 90vh;
            display: flex;
            flex-direction: column;
            overflow: hidden;
            box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.2), 0 10px 10px -5px rgba(0, 0, 0, 0.1);
            animation: modalFadeIn 0.25s ease-out;
        }

        @keyframes modalFadeIn {
            from { opacity: 0; transform: translateY(12px) scale(0.98); }
            to { opacity: 1; transform: translateY(0) scale(1); }
        }

        .sg-modal-head {
            background: #f8fafc;
            border-bottom: 1px solid var(--inen-border);
            padding: 1.1rem 1.5rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .sg-modal-head h3 {
            margin: 0;
            font-size: 1.05rem;
            font-weight: 700;
            color: var(--inen-blue-dark);
        }

        .sg-modal-close {
            background: transparent;
            border: none;
            font-size: 1.25rem;
            color: #64748b;
            cursor: pointer;
            padding: 0.25rem;
            line-height: 1;
            transition: color 0.15s;
        }

        .sg-modal-close:hover {
            color: #0f172a;
        }

        .sg-modal-body {
            padding: 1.5rem;
            overflow-y: auto;
            flex: 1;
        }

        .sg-modal-foot {
            background: #f8fafc;
            border-top: 1px solid var(--inen-border);
            padding: 1rem 1.5rem;
            display: flex;
            align-items: center;
            justify-content: flex-end;
            gap: 0.75rem;
        }

        .btn-modal-cancel {
            background: #ffffff;
            border: 1px solid #cbd5e1;
            color: #475569;
            padding: 0.55rem 1.15rem;
            border-radius: 9px;
            font-weight: 600;
            font-size: 0.86rem;
            cursor: pointer;
        }

        .btn-modal-submit {
            background: var(--inen-blue-primary);
            border: none;
            color: #ffffff;
            padding: 0.55rem 1.25rem;
            border-radius: 9px;
            font-weight: 600;
            font-size: 0.86rem;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
        }

        .btn-modal-submit:hover {
            background: var(--inen-blue-mid);
        }

        .form-row {
            margin-bottom: 1rem;
            display: flex;
            flex-direction: column;
            gap: 0.35rem;
        }

        .form-row label {
            font-size: 0.76rem;
            font-weight: 700;
            color: #475569;
            text-transform: uppercase;
        }

        .form-control-input, .form-control-select {
            height: 42px;
            padding: 0 0.85rem;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            font-size: 0.88rem;
            color: #0f172a;
            font-family: inherit;
            background: #ffffff;
            outline: none;
            transition: border-color 0.15s, box-shadow 0.15s;
        }

        .form-control-input:focus, .form-control-select:focus {
            border-color: var(--inen-blue-mid);
            box-shadow: 0 0 0 3px rgba(0, 103, 177, 0.15);
        }

        /* Estilos de Impresion A4 Oficial */
        @media print {
            body {
                background: #ffffff !important;
                color: #000000 !important;
                font-size: 11pt !important;
            }

            .sg-sidebar, .sg-mobile-backdrop, .top-inst-bar, .hero-actions, .sg-modal-backdrop, .doc-chip {
                display: none !important;
            }

            .main-view-container {
                height: auto !important;
                overflow: visible !important;
                background: #ffffff !important;
            }

            .ficha-wrap {
                padding: 0 !important;
                max-width: 100% !important;
            }

            .hero-profile-card {
                border: 1px solid #94a3b8 !important;
                box-shadow: none !important;
                border-radius: 8px !important;
                margin-bottom: 1.25rem !important;
            }

            .hero-profile-card::before {
                display: none !important;
            }

            .ficha-card {
                border: 1px solid #94a3b8 !important;
                box-shadow: none !important;
                border-radius: 6px !important;
                page-break-inside: avoid;
            }

            .field-value {
                background: #ffffff !important;
                border: 1px solid #e2e8f0 !important;
            }

            .print-official-header {
                display: block !important;
                text-align: center;
                border-bottom: 2px solid #0f172a;
                padding-bottom: 0.75rem;
                margin-bottom: 1.25rem;
            }

            .print-signatures {
                display: flex !important;
                justify-content: space-around;
                margin-top: 3.5rem;
                page-break-inside: avoid;
            }

            .print-sig-col {
                text-align: center;
                width: 260px;
                border-top: 1px solid #0f172a;
                padding-top: 0.45rem;
                font-size: 9pt;
                font-weight: 600;
            }
        }

        .print-official-header, .print-signatures {
            display: none;
        }
    </style>
</head>
<body>
    <div class="dashboard-layout">
        <!-- Menu Lateral Unificado con los 4 Modulos -->
        <jsp:include page="menu_lateral.jsp">
            <jsp:param name="activo" value="mificha"/>
        </jsp:include>

        <div class="main-view-container">
            <!-- Barra Superior Institucional Estandarizada INEN -->
            <header class="top-inst-bar">
                <div class="top-inst-left">
                    <img src="${pageContext.request.contextPath}/img/logo_inen_header.png" alt="Logo INEN" class="top-inst-logo" onerror="this.style.display='none';">
                    <div class="top-inst-titles">
                        <h1>INSTITUTO NACIONAL DE ENFERMEDADES NEOPLÁSICAS</h1>
                        <p>Departamento de Enfermería · SIGPE-INEN</p>
                    </div>
                </div>
                <div class="top-inst-user">
                    <div class="top-inst-user-badge">
                        <div class="top-inst-avatar">
                            <% if (tieneFotoCustom) { %>
                            <img src="<%= fotoSrc %>" alt="Foto" onerror="this.style.display='none'; this.nextElementSibling.style.display='inline-block';">
                            <i class="fa fa-user" style="display:none;"></i>
                            <% } else { %>
                            <i class="fa fa-user"></i>
                            <% } %>
                        </div>
                        <div style="display:flex; flex-direction:column; line-height:1.2;">
                            <span class="user-name"><%= p.getNombreCompletoApellidosNombres() %></span>
                            <span class="user-role"><%= p.getCargo() %></span>
                        </div>
                    </div>
                    <a href="Controlador?accion=logout" class="top-inst-logout" title="Cerrar sesión">
                        <i class="fa fa-sign-out-alt"></i>
                        <span>Cerrar sesión</span>
                    </a>
                </div>
            </header>

            <main class="ficha-wrap">

                <!-- Cabecera Formal de Impresion -->
                <div class="print-official-header">
                    <h2 style="margin:0 0 0.25rem; font-size:14pt; color:#002b56;">INSTITUTO NACIONAL DE ENFERMEDADES NEOPLÁSICAS</h2>
                    <h3 style="margin:0 0 0.25rem; font-size:11pt; font-weight:600; color:#334155;">DEPARTAMENTO DE ENFERMERÍA</h3>
                    <h4 style="margin:0; font-size:10pt; font-weight:700; color:#0f172a; text-transform:uppercase;">FICHA INSTITUCIONAL DEL SERVIDOR / EXPEDIENTE DE PERSONAL</h4>
                </div>

                <!-- Mensajes del Sistema -->
                <% if (msgExito != null && !msgExito.trim().isEmpty()) { %>
                <div class="alert-box alert-success">
                    <i class="fa fa-circle-check" style="font-size:1.25rem;"></i>
                    <span><%= msgExito %></span>
                </div>
                <% } %>

                <% if (msgError != null && !msgError.trim().isEmpty()) { %>
                <div class="alert-box alert-error">
                    <i class="fa fa-circle-exclamation" style="font-size:1.25rem;"></i>
                    <span><%= msgError %></span>
                </div>
                <% } %>

                <!-- ======================================================================= -->
                <!-- HERO PROFILE CARD: IDENTIDAD Y ACCIONES RÁPIDAS                         -->
                <!-- ======================================================================= -->
                <div class="hero-profile-card">
                    <div class="hero-profile-left">
                        <div class="hero-avatar">
                            <% if (tieneFotoCustom) { %>
                            <img src="<%= fotoSrc %>" alt="Foto de Perfil" onerror="this.style.display='none'; this.nextElementSibling.style.display='flex';">
                            <i class="fa fa-user-nurse" style="display:none;"></i>
                            <% } else { %>
                            <i class="fa fa-user-nurse"></i>
                            <% } %>
                        </div>
                        <div class="hero-info">
                            <h2><%= p.getNombreCompletoApellidosNombres() %></h2>
                            <div class="hero-tags">
                                <span class="tag-pill tag-primary">
                                    <i class="fa fa-id-badge"></i> <%= p.getCargo() %>
                                </span>
                                <span class="tag-pill tag-regimen">
                                    <i class="fa fa-briefcase"></i> <%= p.getRegimen() %>
                                </span>
                                <span class="tag-pill tag-regimen">
                                    <i class="fa fa-fingerprint"></i> MARCAJE: <%= p.getCodigoMarcaje() %>
                                </span>
                                <span class="tag-pill tag-status-active">
                                    <i class="fa fa-circle-check"></i> CUENTA ACTIVA
                                </span>
                            </div>
                        </div>
                    </div>

                    <div class="hero-actions">
                        <button type="button" class="btn-hero btn-hero-print" onclick="window.print()" title="Imprimir ficha">
                            <i class="fa fa-print"></i> Imprimir Ficha
                        </button>
                        <button type="button" class="btn-hero btn-hero-edit" onclick="abrirModalContacto()" title="Actualizar datos de contacto">
                            <i class="fa fa-user-pen"></i> Actualizar Contacto
                        </button>
                        <% if (esLicenciado) { %>
                        <button type="button" class="btn-hero btn-hero-cep" onclick="abrirModalCep()" title="Renovar constancia de habilitacion CEP">
                            <i class="fa fa-certificate"></i> Renovar CEP
                        </button>
                        <% } %>
                    </div>
                </div>

                <!-- ======================================================================= -->
                <!-- REJILLA PRINCIPAL DE LA FICHA (8 SECCIONES DE INFORMACIÓN REGISTRADA)   -->
                <!-- ======================================================================= -->
                <div class="ficha-grid">

                    <!-- SECCIÓN 1: IDENTIFICACIÓN Y DATOS PERSONALES -->
                    <div class="ficha-card">
                        <div class="ficha-card-head">
                            <h3><i class="fa fa-id-card"></i> 1. Identificación y Datos Personales</h3>
                        </div>
                        <div class="ficha-card-body">
                            <div class="fields-grid-2">
                                <div class="field-item">
                                    <span class="field-label">Tipo de Documento</span>
                                    <div class="field-value"><%= p.getTipoDocumento() %></div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">N.° de Documento</span>
                                    <div class="field-value field-value-highlight"><%= p.getDni() %></div>
                                </div>
                            </div>
                            <div class="fields-grid-2">
                                <div class="field-item">
                                    <span class="field-label">Apellidos Completos</span>
                                    <div class="field-value"><%= p.getApellidos() %></div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">Nombres Completos</span>
                                    <div class="field-value"><%= p.getNombres() %></div>
                                </div>
                            </div>
                            <div class="fields-grid-3">
                                <div class="field-item">
                                    <span class="field-label">Género</span>
                                    <div class="field-value"><%= p.getSexo() %></div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">Fecha Nacimiento</span>
                                    <div class="field-value"><%= p.getFechaNacimiento() != null ? p.getFechaNacimiento() : "-" %><%= edadTexto %></div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">Estado Civil</span>
                                    <div class="field-value"><%= p.getEstadoCivil() %> (Hijos: <%= p.getNumeroHijos() %>)</div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- SECCIÓN 2: CONTACTO Y DOMICILIO -->
                    <div class="ficha-card">
                        <div class="ficha-card-head">
                            <h3><i class="fa fa-address-book"></i> 2. Contacto y Residencia Domiciliaria</h3>
                        </div>
                        <div class="ficha-card-body">
                            <div class="fields-grid-2">
                                <div class="field-item">
                                    <span class="field-label">Celular Personal</span>
                                    <div class="field-value"><i class="fa fa-mobile-screen" style="margin-right:6px; color:#0284c7;"></i> <%= p.getCelularPersonal() %></div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">Celular de Emergencia</span>
                                    <div class="field-value"><i class="fa fa-phone-volume" style="margin-right:6px; color:#e11d48;"></i> <%= p.getCelularEmergencia() %></div>
                                </div>
                            </div>
                            <div class="fields-grid-2">
                                <div class="field-item">
                                    <span class="field-label">Correo Electrónico</span>
                                    <div class="field-value"><i class="fa fa-envelope" style="margin-right:6px; color:#64748b;"></i> <%= p.getCorreo() %></div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">Celular Institucional</span>
                                    <div class="field-value"><%= p.getCelularInstitucional() != null && !p.getCelularInstitucional().equals("000000000") ? p.getCelularInstitucional() : "NO TIENE" %></div>
                                </div>
                            </div>
                            <div class="fields-grid-2">
                                <div class="field-item">
                                    <span class="field-label">Distrito de Residencia</span>
                                    <div class="field-value"><i class="fa fa-location-dot" style="margin-right:6px; color:#059669;"></i> <%= distritoActual %></div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">Dirección Actual</span>
                                    <div class="field-value" title="<%= direccionActual %>"><%= direccionActual %></div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- SECCIÓN 3: INFORMACIÓN LABORAL E INSTITUCIONAL -->
                    <div class="ficha-card">
                        <div class="ficha-card-head">
                            <h3><i class="fa fa-hospital-user"></i> 3. Información Laboral e Institucional</h3>
                        </div>
                        <div class="ficha-card-body">
                            <div class="fields-grid-2">
                                <div class="field-item">
                                    <span class="field-label">Plaza o Cargo Oficial</span>
                                    <div class="field-value field-value-highlight"><%= p.getCargo() %></div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">Grupo Ocupacional</span>
                                    <div class="field-value"><%= p.getGrupoOcupacional() %></div>
                                </div>
                            </div>
                            <div class="fields-grid-3">
                                <div class="field-item">
                                    <span class="field-label">Régimen Laboral</span>
                                    <div class="field-value"><%= p.getRegimen() %></div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">Código de Marcaje</span>
                                    <div class="field-value"><%= "0000".equals(p.getCodigoMarcaje()) ? "TERCERO (0000)" : p.getCodigoMarcaje() %></div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">Fecha de Ingreso</span>
                                    <div class="field-value"><%= p.getFechaInicioLaboral() != null ? p.getFechaInicioLaboral() : "-" %><%= tiempoServicioTexto %></div>
                                </div>
                            </div>
                            <div class="fields-grid-2">
                                <div class="field-item">
                                    <span class="field-label">Servicio Asignado</span>
                                    <div class="field-value"><%= p.getNombreServicio() != null ? p.getNombreServicio() : "DEPARTAMENTO DE ENFERMERÍA" %></div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">¿Laboró antes en otro servicio?</span>
                                    <div class="field-value"><%= p.getLaboroAnteriormente() %> (Previo: <%= p.getServicioAnterior() != null ? p.getServicioAnterior() : "-" %>)</div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- SECCIÓN 4: DOTACIÓN INSTITUCIONAL, UNIFORME Y CASILLERO -->
                    <div class="ficha-card">
                        <div class="ficha-card-head">
                            <h3><i class="fa fa-shirt"></i> 4. Dotación Institucional, Uniforme y Casillero</h3>
                        </div>
                        <div class="ficha-card-body">
                            <div class="fields-grid-2">
                                <div class="field-item">
                                    <span class="field-label">Talla de Chaqueta</span>
                                    <div class="field-value"><i class="fa fa-vest" style="margin-right:6px; color:#0284c7;"></i> TALLA <%= p.getTallaChaqueta() %></div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">Talla de Pantalón</span>
                                    <div class="field-value"><i class="fa fa-tag" style="margin-right:6px; color:#0284c7;"></i> TALLA <%= p.getTallaPantalon() %></div>
                                </div>
                            </div>
                            <div class="fields-grid-3">
                                <div class="field-item">
                                    <span class="field-label">¿Tiene Casillero?</span>
                                    <div class="field-value"><%= p.getTieneLocker() %></div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">N.° de Casillero</span>
                                    <div class="field-value"><%= !"NINGUNO".equals(p.getNumeroLocker()) ? p.getNumeroLocker() : "NO TIENE" %></div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">Condición del Casillero</span>
                                    <div class="field-value"><%= p.getCondicionLocker() %></div>
                                </div>
                            </div>
                            <div class="field-item">
                                <span class="field-label">Ubicación Asignada del Casillero</span>
                                <div class="field-value"><i class="fa fa-door-closed" style="margin-right:6px; color:#64748b;"></i> <%= p.getUbicacionLocker() %></div>
                            </div>
                        </div>
                    </div>

                    <!-- SECCIÓN 5: FORMACIÓN ACADÉMICA E IDIOMAS -->
                    <div class="ficha-card">
                        <div class="ficha-card-head">
                            <h3><i class="fa fa-graduation-cap"></i> 5. Formación Académica e Idiomas</h3>
                        </div>
                        <div class="ficha-card-body">
                            <div class="fields-grid-2">
                                <div class="field-item">
                                    <span class="field-label">Nivel de Instrucción / Grado</span>
                                    <div class="field-value field-value-highlight"><%= p.getGradoAcademico() %></div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">Carrera Profesional / Técnica</span>
                                    <div class="field-value"><%= p.getCarrera() %></div>
                                </div>
                            </div>
                            <div class="field-item">
                                <span class="field-label">Universidad o Instituto de Procedencia</span>
                                <div class="field-value"><i class="fa fa-building-columns" style="margin-right:6px; color:#0284c7;"></i> <%= p.getUniversidadInstituto() %></div>
                            </div>
                            <div class="field-item">
                                <span class="field-label">Idiomas Dominados</span>
                                <div class="field-value"><i class="fa fa-language" style="margin-right:6px; color:#059669;"></i> <%= p.getIdiomas() != null && !p.getIdiomas().isEmpty() ? p.getIdiomas() : "SOLO ESPANOL" %></div>
                            </div>
                        </div>
                    </div>

                    <!-- SECCIÓN 6: POSGRADOS Y ESPECIALIDADES -->
                    <div class="ficha-card">
                        <div class="ficha-card-head">
                            <h3><i class="fa fa-award"></i> 6. Posgrados y Segunda Especialidad</h3>
                        </div>
                        <div class="ficha-card-body">
                            <div class="field-item">
                                <span class="field-label">Segunda Especialidad 1</span>
                                <div class="field-value">
                                    <% if ("SI".equalsIgnoreCase(p.getTieneEspecialidad()) && !"NINGUNA".equalsIgnoreCase(p.getEspecialidad1())) { %>
                                        <%= p.getEspecialidad1() %> &mdash; <strong><%= p.getEstadoEspecialidad1() %></strong> (RNE: <%= p.getRneEspecialidad1() %>)
                                    <% } else { %>
                                        <span style="color:#64748b;">No registra segunda especialidad</span>
                                    <% } %>
                                </div>
                            </div>
                            <% if ("SI".equalsIgnoreCase(p.getTieneEspecialidad2()) && !"NINGUNA".equalsIgnoreCase(p.getEspecialidad2())) { %>
                            <div class="field-item">
                                <span class="field-label">Segunda Especialidad 2 (Adicional)</span>
                                <div class="field-value">
                                    <%= p.getEspecialidad2() %> &mdash; <strong><%= p.getEstadoEspecialidad2() %></strong> (RNE: <%= p.getRneEspecialidad2() %>)
                                </div>
                            </div>
                            <% } %>
                            <div class="fields-grid-2">
                                <div class="field-item">
                                    <span class="field-label">Estudios de Maestría</span>
                                    <div class="field-value">
                                        <% if ("SI".equalsIgnoreCase(p.getTieneMaestria()) && !"NINGUNA".equalsIgnoreCase(p.getMencionMaestria())) { %>
                                            <%= p.getMencionMaestria() %> (<%= p.getEstadoMaestria() %>)
                                        <% } else { %>
                                            <span style="color:#64748b;">No registra maestría</span>
                                        <% } %>
                                    </div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">Estudios de Doctorado</span>
                                    <div class="field-value">
                                        <% if ("SI".equalsIgnoreCase(p.getTieneDoctorado()) && !"NINGUNA".equalsIgnoreCase(p.getMencionDoctorado())) { %>
                                            <%= p.getMencionDoctorado() %> (<%= p.getEstadoDoctorado() %>)
                                        <% } else { %>
                                            <span style="color:#64748b;">No registra doctorado</span>
                                        <% } %>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- SECCIÓN 7: COLEGIATURA CEP Y DOCUMENTOS PROBATORIOS -->
                    <div class="ficha-card">
                        <div class="ficha-card-head">
                            <h3><i class="fa fa-certificate"></i> 7. Colegiatura y Documentos Probatorios</h3>
                        </div>
                        <div class="ficha-card-body">
                            <% if (esLicenciado) { %>
                            <div class="fields-grid-3">
                                <div class="field-item">
                                    <span class="field-label">Colegiatura CEP</span>
                                    <div class="field-value field-value-highlight">CEP <%= p.getColegiaturaCep() %></div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">Habilitación CEP</span>
                                    <div class="field-value"><%= p.getEstadoHabilitacion() %></div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">Vigencia</span>
                                    <div class="field-value"><%= p.getVigenciaHabilitacion() != null ? p.getVigenciaHabilitacion() : "-" %></div>
                                </div>
                            </div>
                            <% } else { %>
                            <div class="field-item">
                                <span class="field-label">Colegiatura Profesional</span>
                                <div class="field-value" style="color:#64748b;">NO APLICA PARA EL GRUPO <%= p.getGrupoOcupacional() %></div>
                            </div>
                            <% } %>

                            <div class="field-item" style="margin-top:0.25rem;">
                                <span class="field-label">Expediente Digital (Documentos Adjuntos)</span>
                                <div class="doc-chip-wrap">
                                    <% if (p.getArchivoSunedu() != null && !p.getArchivoSunedu().isEmpty() && !p.getArchivoSunedu().equals("sunedu_constancia.pdf")) { %>
                                    <a href="${pageContext.request.contextPath}/<%= p.getArchivoSunedu() %>" target="_blank" class="doc-chip" title="Ver Constancia SUNEDU">
                                        <i class="fa fa-file-pdf"></i>
                                        <span>Constancia SUNEDU</span>
                                    </a>
                                    <% } else { %>
                                    <span class="doc-chip-none"><i class="fa fa-circle-info"></i> Constancia SUNEDU no adjunta</span>
                                    <% } %>

                                    <% if (p.getArchivoHabilitacion() != null && !p.getArchivoHabilitacion().isEmpty() && !p.getArchivoHabilitacion().equals("constancia_cep.pdf")) { %>
                                    <a href="${pageContext.request.contextPath}/<%= p.getArchivoHabilitacion() %>" target="_blank" class="doc-chip" title="Ver Constancia CEP">
                                        <i class="fa fa-file-pdf"></i>
                                        <span>Constancia CEP</span>
                                    </a>
                                    <% } else if (esLicenciado) { %>
                                    <span class="doc-chip-none"><i class="fa fa-circle-info"></i> Constancia CEP no adjunta</span>
                                    <% } %>

                                    <% if (p.getArchivoDni() != null && !p.getArchivoDni().isEmpty() && !p.getArchivoDni().equals("documento_identidad.pdf")) { %>
                                    <a href="${pageContext.request.contextPath}/<%= p.getArchivoDni() %>" target="_blank" class="doc-chip" title="Ver Documento de Identidad">
                                        <i class="fa fa-file-pdf"></i>
                                        <span>Documento Identidad</span>
                                    </a>
                                    <% } %>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- SECCIÓN 8: SALUD OCUPACIONAL Y FACTORES DE RIESGO -->
                    <div class="ficha-card">
                        <div class="ficha-card-head">
                            <h3><i class="fa fa-heart-pulse"></i> 8. Salud Ocupacional y Factores de Riesgo</h3>
                        </div>
                        <div class="ficha-card-body">
                            <div class="fields-grid-2">
                                <div class="field-item">
                                    <span class="field-label">¿Personal en Situación de Riesgo?</span>
                                    <div class="field-value">
                                        <% if ("SI".equalsIgnoreCase(p.getEsPersonalRiesgo())) { %>
                                        <span style="color:#b91c1c; font-weight:700;"><i class="fa fa-triangle-exclamation"></i> SÍ (COMORBILIDAD)</span>
                                        <% } else { %>
                                        <span style="color:#059669; font-weight:600;"><i class="fa fa-circle-check"></i> NO (SIN FACTORES DE RIESGO)</span>
                                        <% } %>
                                    </div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">Diagnóstico / Comorbilidad Registrada</span>
                                    <div class="field-value"><%= p.getDiagnosticoComorbilidad() %></div>
                                </div>
                            </div>
                            <div style="font-size:0.75rem; color:#64748b; margin-top:0.35rem; line-height:1.4;">
                                <i class="fa fa-shield-heart" style="color:#0284c7;"></i> Información protegida conforme al protocolo de salud y bioseguridad ocupacional del INEN.
                            </div>
                        </div>
                    </div>

                    <!-- SECCIÓN 9: SEGURIDAD DE LA CUENTA Y OBSERVACIONES ADMINISTRATIVAS (ANCHO COMPLETO) -->
                    <div class="ficha-card ficha-card-full">
                        <div class="ficha-card-head">
                            <h3><i class="fa fa-user-shield"></i> 9. Cuenta de Acceso y Observaciones Administrativas</h3>
                        </div>
                        <div class="ficha-card-body">
                            <div class="fields-grid-3">
                                <div class="field-item">
                                    <span class="field-label">Nombre de Usuario del Sistema</span>
                                    <div class="field-value field-value-highlight"><i class="fa fa-user" style="margin-right:6px;"></i> <%= p.getNombreUsuario() != null ? p.getNombreUsuario() : session.getAttribute("usuario") %></div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">Rol y Permisos Asignados</span>
                                    <div class="field-value"><i class="fa fa-lock" style="margin-right:6px; color:#64748b;"></i> <%= p.getRolSistema() != null ? p.getRolSistema() : session.getAttribute("rol") %></div>
                                </div>
                                <div class="field-item">
                                    <span class="field-label">Estado de Validación del Registro</span>
                                    <div class="field-value" style="color:#047857; font-weight:700;"><i class="fa fa-check-double" style="margin-right:6px;"></i> <%= p.getEstadoRegistro() %></div>
                                </div>
                            </div>

                            <div class="field-item" style="margin-top:0.4rem;">
                                <span class="field-label">Comentarios y Observaciones de Entrevista (Registrados por Personal Administrativo)</span>
                                <div class="memo-box">
                                    <i class="fa fa-comment-dots" style="margin-right:6px; color:#16a34a;"></i>
                                    <%= (p.getComentariosEntrevista() != null && !p.getComentariosEntrevista().trim().isEmpty()) 
                                            ? p.getComentariosEntrevista() 
                                            : "Sin observaciones adicionales registradas por el personal administrativo." %>
                                </div>
                            </div>
                        </div>
                    </div>

                </div>

                <!-- Firmas Oficiales para Impresión -->
                <div class="print-signatures">
                    <div class="print-sig-col">
                        FIRMA DEL SERVIDOR / TRABAJADOR<br>
                        DNI: <%= p.getDni() %>
                    </div>
                    <div class="print-sig-col">
                        VB.° JEFATURA DE PERSONAL / ADMINISTRACIÓN<br>
                        DEPARTAMENTO DE ENFERMERÍA - INEN
                    </div>
                </div>

            </main>
        </div>
    </div>

    <!-- ======================================================================= -->
    <!-- MODAL: ACTUALIZAR DATOS DE CONTACTO Y RESIDENCIA                       -->
    <!-- ======================================================================= -->
    <div id="modalContacto" class="sg-modal-backdrop" onclick="if(event.target===this) cerrarModalContacto()">
        <div class="sg-modal-card">
            <div class="sg-modal-head">
                <h3><i class="fa fa-user-pen" style="color:var(--inen-blue-mid); margin-right:8px;"></i> Actualizar Datos de Contacto</h3>
                <button type="button" class="sg-modal-close" onclick="cerrarModalContacto()">&times;</button>
            </div>
            <form action="Controlador" method="POST" id="formActualizarContacto">
                <input type="hidden" name="accion" value="actualizarficha">
                <div class="sg-modal-body">
                    <div class="fields-grid-2">
                        <div class="form-row">
                            <label>Celular Personal *</label>
                            <input type="tel" name="txtCelularPersonal" class="form-control-input" value="<%= p.getCelularPersonal() %>" required maxlength="9" pattern="9[0-9]{8}" placeholder="9 dígitos">
                        </div>
                        <div class="form-row">
                            <label>Celular de Emergencia *</label>
                            <input type="tel" name="txtCelularEmergencia" class="form-control-input" value="<%= p.getCelularEmergencia() %>" required maxlength="9" pattern="9[0-9]{8}" placeholder="9 dígitos">
                        </div>
                    </div>
                    <div class="fields-grid-2">
                        <div class="form-row">
                            <label>Correo Electrónico *</label>
                            <input type="email" name="txtCorreo" class="form-control-input" value="<%= p.getCorreo() %>" required placeholder="correo@ejemplo.com">
                        </div>
                        <div class="form-row">
                            <label>Celular Institucional (Opcional)</label>
                            <input type="text" name="txtCelularInstitucional" class="form-control-input" value="<%= p.getCelularInstitucional() != null ? p.getCelularInstitucional() : "" %>" placeholder="No tiene o 9 dígitos">
                        </div>
                    </div>
                    <div class="fields-grid-2">
                        <div class="form-row">
                            <label>Distrito de Residencia *</label>
                            <select name="txtDistrito" class="form-control-select" required>
                                <% for (String d : distritosLima) { %>
                                <option value="<%= d %>" <%= d.equalsIgnoreCase(distritoActual) ? "selected" : "" %>><%= d %></option>
                                <% } %>
                            </select>
                        </div>
                        <div class="form-row">
                            <label>Dirección Actual *</label>
                            <input type="text" name="txtDireccion" class="form-control-input" value="<%= direccionActual %>" required placeholder="Av / Jr / Calle y N°" style="text-transform:uppercase;">
                        </div>
                    </div>
                    <div class="fields-grid-2">
                        <div class="form-row">
                            <label>Estado Civil</label>
                            <select name="cboEstadoCivil" class="form-control-select">
                                <option value="SOLTERO(A)" <%= "SOLTERO(A)".equalsIgnoreCase(p.getEstadoCivil()) ? "selected" : "" %>>SOLTERO(A)</option>
                                <option value="CASADO(A)" <%= "CASADO(A)".equalsIgnoreCase(p.getEstadoCivil()) ? "selected" : "" %>>CASADO(A)</option>
                                <option value="CONVIVIENTE" <%= "CONVIVIENTE".equalsIgnoreCase(p.getEstadoCivil()) ? "selected" : "" %>>CONVIVIENTE</option>
                                <option value="DIVORCIADO(A)" <%= "DIVORCIADO(A)".equalsIgnoreCase(p.getEstadoCivil()) ? "selected" : "" %>>DIVORCIADO(A)</option>
                                <option value="VIUDO(A)" <%= "VIUDO(A)".equalsIgnoreCase(p.getEstadoCivil()) ? "selected" : "" %>>VIUDO(A)</option>
                            </select>
                        </div>
                        <div class="form-row">
                            <label>N.° de Hijos</label>
                            <input type="number" name="txtNumeroHijos" class="form-control-input" value="<%= p.getNumeroHijos() %>" min="0" max="15">
                        </div>
                    </div>
                </div>
                <div class="sg-modal-foot">
                    <button type="button" class="btn-modal-cancel" onclick="cerrarModalContacto()">Cancelar</button>
                    <button type="submit" class="btn-modal-submit">
                        <i class="fa fa-save"></i> Guardar Cambios
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- ======================================================================= -->
    <!-- MODAL: RENOVAR HABILITACIÓN CEP (LICENCIADOS)                           -->
    <!-- ======================================================================= -->
    <% if (esLicenciado) { %>
    <div id="modalCep" class="sg-modal-backdrop" onclick="if(event.target===this) cerrarModalCep()">
        <div class="sg-modal-card" style="max-width:520px;">
            <div class="sg-modal-head">
                <h3><i class="fa fa-certificate" style="color:var(--inen-blue-mid); margin-right:8px;"></i> Renovar Habilitación CEP</h3>
                <button type="button" class="sg-modal-close" onclick="cerrarModalCep()">&times;</button>
            </div>
            <form action="Controlador" method="POST" enctype="multipart/form-data">
                <input type="hidden" name="accion" value="renovarcolegiatura">
                <div class="sg-modal-body">
                    <div class="form-row">
                        <label>N.° de Colegiatura CEP *</label>
                        <input type="text" name="txtColegiaturaCep" class="form-control-input" value="<%= p.getColegiaturaCep() %>" required placeholder="Número de CEP">
                    </div>
                    <div class="form-row">
                        <label>Nueva Fecha de Vigencia de Habilitación *</label>
                        <input type="date" name="txtVigenciaHab" class="form-control-input" value="<%= p.getVigenciaHabilitacion() != null ? p.getVigenciaHabilitacion() : "" %>" required>
                    </div>
                    <div class="form-row">
                        <label>Subir Nueva Constancia CEP (PDF o Imagen)</label>
                        <input type="file" name="fileHabilitacion" class="form-control-input" accept=".pdf,image/*">
                        <small style="color:#64748b; font-size:0.75rem;">Adjunte la constancia emitida por el Colegio de Enfermeros del Perú.</small>
                    </div>
                </div>
                <div class="sg-modal-foot">
                    <button type="button" class="btn-modal-cancel" onclick="cerrarModalCep()">Cancelar</button>
                    <button type="submit" class="btn-modal-submit">
                        <i class="fa fa-cloud-arrow-up"></i> Actualizar Habilitación
                    </button>
                </div>
            </form>
        </div>
    </div>
    <% } %>

    <script>
        function abrirModalContacto() {
            document.getElementById('modalContacto').classList.add('show');
        }

        function cerrarModalContacto() {
            document.getElementById('modalContacto').classList.remove('show');
        }

        function abrirModalCep() {
            var m = document.getElementById('modalCep');
            if (m) m.classList.add('show');
        }

        function cerrarModalCep() {
            var m = document.getElementById('modalCep');
            if (m) m.classList.remove('show');
        }
    </script>
</body>
</html>
