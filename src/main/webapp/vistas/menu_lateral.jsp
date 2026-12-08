<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%-- Menú lateral unificado, normalizado y 100% responsivo (PC, Tablet y Móvil) para SIGPE-INEN --%>
<style>
    @import url('https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap');
    @import url('https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css');

    .sg-sidebar, .sg-sidebar * {
        box-sizing: border-box !important;
        -webkit-font-smoothing: antialiased;
    }

    .sg-sidebar {
        width: 244px !important;
        min-width: 244px !important;
        max-width: 244px !important;
        flex: 0 0 244px !important;
        background: linear-gradient(180deg, #0a2f57 0%, #08294d 100%) !important;
        color: #dbe7f5 !important;
        display: flex !important;
        flex-direction: column !important;
        height: 100vh !important;
        position: sticky !important;
        top: 0 !important;
        left: 0 !important;
        transition: width .2s ease, min-width .2s ease, max-width .2s ease, flex-basis .2s ease, transform .25s ease !important;
        overflow: hidden !important;
        z-index: 50 !important;
        font-family: 'Poppins', 'Segoe UI', sans-serif !important;
        font-size: 13px !important;
        line-height: 1.4 !important;
        margin: 0 !important;
        border: 0 !important;
    }

    .sg-sidebar.collapsed {
        width: 64px !important;
        min-width: 64px !important;
        max-width: 64px !important;
        flex: 0 0 64px !important;
        flex-basis: 64px !important;
    }

    .sg-side-top {
        display: flex !important;
        align-items: center !important;
        gap: .6rem !important;
        padding: .85rem .9rem !important;
        border-bottom: 1px solid rgba(255,255,255,.1) !important;
        height: 58px !important;
        min-height: 58px !important;
        max-height: 58px !important;
        flex: 0 0 58px !important;
        box-sizing: border-box !important;
    }

    .sg-toggle {
        background: rgba(255,255,255,.08) !important;
        border: none !important;
        color: #fff !important;
        cursor: pointer !important;
        width: 34px !important;
        height: 34px !important;
        border-radius: 8px !important;
        flex: 0 0 34px !important;
        font-size: .95rem !important;
        display: flex !important;
        align-items: center !important;
        justify-content: center !important;
        padding: 0 !important;
        outline: none !important;
        transition: background .15s ease !important;
    }
    .sg-toggle:hover {
        background: rgba(255,255,255,.18) !important;
    }

    .sg-brand {
        font-family: 'Poppins', 'Segoe UI', sans-serif !important;
        font-weight: 700 !important;
        font-size: .95rem !important;
        letter-spacing: .4px !important;
        color: #fff !important;
        white-space: nowrap !important;
        text-decoration: none !important;
        line-height: 1.2 !important;
    }
    .sg-brand small {
        display: block !important;
        font-weight: 500 !important;
        font-size: .66rem !important;
        color: #93b4d6 !important;
        letter-spacing: 0 !important;
    }

    .sg-nav {
        list-style: none !important;
        margin: 0 !important;
        padding: .6rem .5rem !important;
        flex: 1 1 auto !important;
        overflow-y: auto !important;
        overflow-x: hidden !important;
    }

    .sg-sec-title {
        font-family: 'Poppins', 'Segoe UI', sans-serif !important;
        font-size: 0.65rem !important;
        font-weight: 800 !important;
        text-transform: uppercase !important;
        letter-spacing: 0.6px !important;
        color: #7da2c8 !important;
        padding: 0.45rem 0.8rem 0.25rem !important;
        white-space: nowrap !important;
        list-style: none !important;
        line-height: 1.2 !important;
    }

    .sg-nav li {
        list-style: none !important;
        margin: 0 !important;
        padding: 0 !important;
    }

    .sg-nav li a {
        display: flex !important;
        align-items: center !important;
        gap: .8rem !important;
        padding: .62rem .8rem !important;
        margin-bottom: .2rem !important;
        color: #c5d6ea !important;
        text-decoration: none !important;
        border-radius: 9px !important;
        font-family: 'Poppins', 'Segoe UI', sans-serif !important;
        font-size: .84rem !important;
        font-weight: 500 !important;
        white-space: nowrap !important;
        line-height: 1.2 !important;
        transition: background .15s, color .15s !important;
    }
    .sg-nav li a i {
        width: 18px !important;
        text-align: center !important;
        font-size: .95rem !important;
        flex: 0 0 18px !important;
    }
    .sg-nav li a:hover {
        background: rgba(255,255,255,.1) !important;
        color: #fff !important;
    }
    .sg-nav li.activo a {
        background: #0284c7 !important;
        color: #fff !important;
        font-weight: 600 !important;
        box-shadow: 0 3px 10px rgba(2,132,199,.35) !important;
    }
    .sg-nav .sg-sep {
        height: 1px !important;
        background: rgba(255,255,255,.1) !important;
        margin: .5rem .4rem !important;
        list-style: none !important;
    }

    @media (min-width: 901px) {
        .sg-sidebar.collapsed .sg-label,
        .sg-sidebar.collapsed .sg-brand,
        .sg-sidebar.collapsed .sg-sec-title,
        .sg-sidebar.collapsed .sg-user-info {
            display: none !important;
        }
        .sg-sidebar.collapsed .sg-nav li a {
            justify-content: center !important;
            padding: .65rem 0 !important;
        }
        .sg-sidebar.collapsed .sg-side-top {
            justify-content: center !important;
            padding: .85rem 0 !important;
        }
        .sg-sidebar.collapsed .sg-side-user-card {
            justify-content: center !important;
            padding: 0.45rem 0 !important;
            background: transparent !important;
            border-color: transparent !important;
        }
        .sg-sidebar.collapsed .sg-logout-link {
            justify-content: center !important;
            padding: 0.55rem 0 !important;
        }
        /* En escritorio ocultamos la barra de estado superior para dejar UNA SOLA barra de navegación limpia */
        .top-inst-bar {
            display: none !important;
        }
    }

    /* Tarjeta de usuario unificada dentro de la única barra lateral */
    .sg-side-footer {
        margin-top: auto !important;
        padding: 0.75rem 0.65rem 1rem !important;
        border-top: 1px solid rgba(255,255,255,0.1) !important;
        display: flex !important;
        flex-direction: column !important;
        gap: 0.45rem !important;
    }
    .sg-side-user-card {
        display: flex !important;
        align-items: center !important;
        gap: 0.65rem !important;
        padding: 0.5rem 0.65rem !important;
        border-radius: 10px !important;
        background: rgba(255, 255, 255, 0.06) !important;
        border: 1px solid rgba(255, 255, 255, 0.1) !important;
        min-width: 0 !important;
    }
    .sg-side-avatar {
        width: 34px !important;
        height: 34px !important;
        border-radius: 50% !important;
        background: #0284c7 !important;
        color: #ffffff !important;
        display: flex !important;
        align-items: center !important;
        justify-content: center !important;
        font-size: 0.85rem !important;
        font-weight: 700 !important;
        flex: 0 0 34px !important;
        overflow: hidden !important;
        border: 1.5px solid rgba(255,255,255,0.35) !important;
    }
    .sg-side-avatar img {
        width: 100% !important;
        height: 100% !important;
        object-fit: cover !important;
    }
    .sg-user-info {
        min-width: 0 !important;
        flex: 1 1 auto !important;
        line-height: 1.25 !important;
    }
    .sg-user-name {
        font-size: 0.76rem !important;
        font-weight: 700 !important;
        color: #ffffff !important;
        white-space: nowrap !important;
        overflow: hidden !important;
        text-overflow: ellipsis !important;
    }
    .sg-user-role {
        font-size: 0.64rem !important;
        font-weight: 600 !important;
        color: #7dd3fc !important;
        text-transform: uppercase !important;
        white-space: nowrap !important;
        overflow: hidden !important;
        text-overflow: ellipsis !important;
    }
    .sg-logout-link {
        display: flex !important;
        align-items: center !important;
        gap: 0.75rem !important;
        color: #fecaca !important;
        background: rgba(239, 68, 68, 0.12) !important;
        border: 1px solid rgba(248, 113, 113, 0.25) !important;
        text-decoration: none !important;
        padding: 0.52rem 0.75rem !important;
        border-radius: 8px !important;
        font-size: 0.82rem !important;
        font-weight: 600 !important;
        transition: all 0.2s !important;
    }
    .sg-logout-link:hover {
        background: rgba(239, 68, 68, 0.24) !important;
        color: #ffffff !important;
    }

    /* Botón hamburguesa móvil en la barra superior (oculto en PC) */
    .sg-mob-open-btn {
        display: none !important;
        width: 36px !important;
        height: 36px !important;
        border-radius: 9px !important;
        border: 1px solid #cbd5e1 !important;
        background: #f8fafc !important;
        color: #0b4f8a !important;
        align-items: center !important;
        justify-content: center !important;
        font-size: 1rem !important;
        cursor: pointer !important;
        flex-shrink: 0 !important;
        padding: 0 !important;
        transition: background 0.15s !important;
    }
    .sg-mob-open-btn:hover {
        background: #e2e8f0 !important;
    }

    /* Fondo oscuro cuando se abre el menú en móvil */
    .sg-mobile-backdrop {
        display: none;
        position: fixed;
        inset: 0;
        background: rgba(15, 23, 42, 0.55);
        backdrop-filter: blur(3px);
        z-index: 1990;
    }
    .sg-mobile-backdrop.open {
        display: block;
    }

    /* Cabecera superior institucional unificada en todas las vistas */
    .top-inst-bar, .top-inst-bar * {
        font-family: 'Poppins', 'Segoe UI', sans-serif !important;
        box-sizing: border-box !important;
    }
    .top-inst-bar i.fa, .top-inst-bar i.fas, .top-inst-bar i.far {
        font-family: "Font Awesome 6 Free" !important;
        font-weight: 900 !important;
    }
    /* En escritorio la navegación es única en el menú lateral; la barra superior solo actúa como barra compacta en móvil */
    .top-inst-bar {
        background: #ffffff !important;
        border-bottom: 1px solid #e2e8f0 !important;
        padding: 0.6rem 1.8rem !important;
        display: none !important;
        align-items: center !important;
        justify-content: space-between !important;
        gap: 1rem !important;
        flex-shrink: 0 !important;
        height: 66px !important;
        min-height: 66px !important;
        max-height: 66px !important;
        box-shadow: 0 1px 3px rgba(0,0,0,0.03) !important;
        position: sticky !important;
        top: 0 !important;
        z-index: 40 !important;
        width: 100% !important;
        margin: 0 !important;
    }
    .top-inst-left {
        display: flex !important;
        align-items: center !important;
        gap: 0.85rem !important;
        min-width: 0 !important;
        flex: 1 1 auto !important;
    }
    .top-inst-logo {
        height: 48px !important;
        width: auto !important;
        max-width: 140px !important;
        display: block !important;
        object-fit: contain !important;
        flex-shrink: 0 !important;
    }
    .top-inst-titles {
        line-height: 1.25 !important;
        text-align: left !important;
        min-width: 0 !important;
    }
    .top-inst-titles .t1 {
        font-size: 0.95rem !important;
        font-weight: 700 !important;
        color: #0b4f8a !important;
        letter-spacing: 0.02em !important;
        margin: 0 !important;
        line-height: 1.25 !important;
    }
    .top-inst-titles .t2 {
        font-size: 0.72rem !important;
        font-weight: 600 !important;
        color: #0284c7 !important;
        letter-spacing: 0.08em !important;
        margin: 0 !important;
        line-height: 1.25 !important;
    }
    .top-inst-titles .t3 {
        font-size: 0.68rem !important;
        font-weight: 400 !important;
        color: #64748b !important;
        margin: 0 !important;
        line-height: 1.25 !important;
    }
    .top-inst-user {
        display: flex !important;
        align-items: center !important;
        gap: 0.6rem !important;
        flex-shrink: 0 !important;
    }
    .top-inst-user-badge {
        display: inline-flex !important;
        align-items: center !important;
        gap: 0.65rem !important;
        background: #f8fafc !important;
        border: 1px solid #cbd5e1 !important;
        padding: 0.35rem 0.9rem !important;
        border-radius: 999px !important;
    }
    .top-inst-avatar {
        width: 32px !important;
        height: 32px !important;
        border-radius: 50% !important;
        background: #0284c7 !important;
        color: #ffffff !important;
        display: flex !important;
        align-items: center !important;
        justify-content: center !important;
        font-size: 0.85rem !important;
        flex-shrink: 0 !important;
    }
    .top-inst-user-badge .user-name {
        font-weight: 700 !important;
        font-size: 0.8rem !important;
        color: #0f172a !important;
        line-height: 1.2 !important;
        white-space: nowrap !important;
    }
    .top-inst-user-badge .user-role {
        font-weight: 700 !important;
        font-size: 0.65rem !important;
        color: #0284c7 !important;
        text-transform: uppercase !important;
        line-height: 1.2 !important;
    }
    .top-inst-logout {
        display: inline-flex !important;
        align-items: center !important;
        gap: 0.4rem !important;
        background: #fef2f2 !important;
        color: #dc2626 !important;
        border: 1px solid #fecaca !important;
        padding: 0.42rem 0.85rem !important;
        border-radius: 999px !important;
        font-size: 0.76rem !important;
        font-weight: 700 !important;
        text-decoration: none !important;
        white-space: nowrap !important;
        transition: background 0.15s, border-color 0.15s, color 0.15s !important;
    }
    .top-inst-logout:hover {
        background: #fee2e2 !important;
        border-color: #fca5a5 !important;
        color: #b91c1c !important;
    }

    /* =====================================================================
       DISEÑO MULTIPLATAFORMA: TABLET Y MÓVIL (<= 900px y <= 640px)
       ===================================================================== */
    @media (max-width: 900px) {
        /* 1. El menú lateral pasa a ser un cajón deslizable (Drawer) sin quitar ancho a la pantalla */
        .sg-sidebar,
        .sg-sidebar.collapsed {
            position: fixed !important;
            top: 0 !important;
            left: 0 !important;
            bottom: 0 !important;
            height: 100dvh !important;
            width: 265px !important;
            min-width: 265px !important;
            max-width: 82vw !important;
            flex: none !important;
            z-index: 2000 !important;
            transform: translateX(-105%) !important;
            box-shadow: 10px 0 35px rgba(0, 0, 0, 0.35) !important;
        }
        .sg-sidebar.mobile-open {
            transform: translateX(0) !important;
        }
        .sg-sidebar .sg-label,
        .sg-sidebar .sg-brand,
        .sg-sidebar .sg-sec-title {
            display: block !important;
        }

        /* 2. Mostrar botón hamburguesa en la barra superior */
        .sg-mob-open-btn {
            display: inline-flex !important;
        }

        /* 3. En móvil dejamos solo la barra superior compacta con botón menú + logo INEN (sin repetir usuario ni cerrar sesión) */
        .top-inst-bar {
            display: flex !important;
            padding: 0.45rem 0.9rem !important;
            height: 54px !important;
            min-height: 54px !important;
            max-height: 54px !important;
            gap: 0.6rem !important;
        }
        .top-inst-user {
            display: none !important;
        }
        .top-inst-left {
            gap: 0.65rem !important;
        }
        .top-inst-logo {
            height: 32px !important;
            max-width: 92px !important;
        }
        .top-inst-titles .t1 {
            font-size: 0.76rem !important;
            line-height: 1.15 !important;
            display: -webkit-box !important;
            -webkit-line-clamp: 1 !important;
            -webkit-box-orient: vertical !important;
            overflow: hidden !important;
        }
        .top-inst-titles .t2 {
            font-size: 0.63rem !important;
            letter-spacing: 0.04em !important;
        }
        .top-inst-titles .t3 {
            display: none !important;
        }

        /* 4. Contenedores principales ocupan el 100% del ancho móvil */
        .dashboard-layout, .sg-shell {
            width: 100% !important;
            max-width: 100vw !important;
            overflow-x: hidden !important;
        }
        .main-view-container, .sg-main {
            width: 100% !important;
            max-width: 100vw !important;
        }
        .main-view-content, .account-container, .services-container {
            padding: 1rem 0.85rem 2.5rem 0.85rem !important;
        }
    }

    @media (max-width: 640px) {
        /* En celulares compactamos el bloque de usuario y botón de salida para que jamás se desborde */
        .top-inst-logo {
            height: 28px !important;
            max-width: 78px !important;
        }
        .top-inst-titles .t1 {
            font-size: 0.68rem !important;
        }
        .top-inst-titles .t2 {
            font-size: 0.58rem !important;
        }
        .top-inst-user {
            gap: 0.35rem !important;
        }
        .top-inst-user-badge {
            padding: 0.2rem 0.45rem 0.2rem 0.2rem !important;
            gap: 0.35rem !important;
        }
        .top-inst-avatar {
            width: 28px !important;
            height: 28px !important;
            font-size: 0.75rem !important;
        }
        .top-inst-user-badge .user-name {
            max-width: 78px !important;
            font-size: 0.68rem !important;
        }
        .top-inst-user-badge .user-role {
            font-size: 0.54rem !important;
        }
        .top-inst-logout {
            width: 34px !important;
            height: 34px !important;
            padding: 0 !important;
            justify-content: center !important;
            border-radius: 50% !important;
        }
        .top-inst-logout span {
            display: none !important;
        }

        /* Adaptar grillas, cabeceras y tarjetas en todas las vistas para celulares */
        .hero-welcome-card,
        .control-header-card,
        .account-warm-header {
            padding: 1.1rem 1rem !important;
            border-radius: 14px !important;
        }
        .dir-header-row,
        .dir-toolbar-card,
        .page-header-row {
            flex-direction: column !important;
            align-items: stretch !important;
            gap: 0.75rem !important;
        }
        .dir-top-actions {
            width: 100% !important;
            display: flex !important;
            flex-wrap: wrap !important;
            gap: 0.5rem !important;
        }
        .dir-top-actions a,
        .dir-top-actions button {
            flex: 1 1 auto !important;
            justify-content: center !important;
            text-align: center !important;
            padding: 0.55rem 0.75rem !important;
            font-size: 0.78rem !important;
        }
        .dir-search-form {
            max-width: 100% !important;
            min-width: 0 !important;
            width: 100% !important;
        }
        .dir-group-pills {
            display: grid !important;
            grid-template-columns: 1fr 1fr !important;
            gap: 0.4rem !important;
            width: 100% !important;
        }
        .dir-group-pill {
            justify-content: space-between !important;
            width: 100% !important;
            padding: 0.42rem 0.65rem !important;
            font-size: 0.74rem !important;
        }

        /* Modales en celular */
        .ficha-modal-overlay {
            padding: 0.5rem !important;
        }
        .ficha-modal-card {
            width: 100% !important;
            max-width: 100% !important;
            max-height: 92dvh !important;
            border-radius: 14px !important;
        }
        .fm-header {
            padding: 0.9rem 1rem !important;
        }
        .fm-photo {
            width: 48px !important;
            height: 48px !important;
            font-size: 1.25rem !important;
        }
        .fm-name {
            font-size: 0.92rem !important;
        }
        .fm-tabs-bar {
            padding: 0.4rem 0.75rem 0 0.75rem !important;
        }
        .fm-tab-btn {
            padding: 0.45rem 0.65rem !important;
            font-size: 0.72rem !important;
        }
        .fm-body {
            padding: 0.85rem 0.9rem !important;
        }
        .fm-footer {
            padding: 0.75rem 0.9rem !important;
            flex-direction: column !important;
            gap: 0.5rem !important;
            align-items: stretch !important;
        }
        .fm-footer > div {
            display: grid !important;
            grid-template-columns: 1fr 1fr !important;
            width: 100% !important;
        }
        .fm-footer button {
            justify-content: center !important;
        }
    }

    @media print {
        .sg-sidebar, .sg-mobile-backdrop, .top-inst-bar { display: none !important; }
    }
</style>

<c:set var="rolMenu" value="${sessionScope.rol != null ? sessionScope.rol : 'TECNICO EN ENFERMERIA'}"/>
<c:set var="esSupervisorOMas" value="${rolMenu == 'ADMINISTRATIVO' || rolMenu == 'DIRECTORA DEL DEPARTAMENTO' || rolMenu == 'DIRECTORA' || rolMenu == 'SUPERVISOR GENERAL' || rolMenu == 'SUPERVISORA II' || rolMenu == 'SUPERVISORA I'}"/>
<c:set var="esAdminODirectora" value="${rolMenu == 'ADMINISTRATIVO' || rolMenu == 'DIRECTORA DEL DEPARTAMENTO' || rolMenu == 'DIRECTORA'}"/>
<c:set var="verDirectorio" value="${sessionScope.permisosRol != null ? sessionScope.permisosRol.permDirectorio : esSupervisorOMas}"/>
<c:set var="verSolicitudes" value="${sessionScope.permisosRol != null ? sessionScope.permisosRol.permSolicitudes : esAdminODirectora}"/>
<c:set var="verRoles" value="${sessionScope.permisosRol != null ? sessionScope.permisosRol.permRoles : esAdminODirectora}"/>
<c:set var="verAsignacion" value="${sessionScope.permisosRol != null ? sessionScope.permisosRol.permAsignacion : esAdminODirectora}"/>
<c:set var="verTurnos" value="${sessionScope.permisosRol != null ? sessionScope.permisosRol.permTurnos : true}"/>
<c:set var="verVacaciones" value="${sessionScope.permisosRol != null ? sessionScope.permisosRol.permVacaciones : true}"/>
<c:set var="verMarcaje" value="${sessionScope.permisosRol != null ? sessionScope.permisosRol.permMarcaje : true}"/>

<div id="sgMobileBackdrop" class="sg-mobile-backdrop"></div>

<aside id="sgSidebar" class="sg-sidebar">
    <div class="sg-side-top">
        <button type="button" class="sg-toggle" id="sgToggle" title="Mostrar / ocultar menú"><i class="fa fa-bars"></i></button>
        <a href="Controlador?accion=directorio" class="sg-brand" style="text-decoration:none;">SIGPE-INEN<small>Departamento de Enfermería</small></a>
    </div>

    <ul class="sg-nav">
        <li class="sg-sec-title">Módulos del Sistema</li>

        <!-- 1. DIRECTORIO DE PERSONAL -->
        <c:if test="${verDirectorio}">
            <li class="${param.activo == 'directorio' || param.activo == 'listar' ? 'activo' : ''}">
                <a href="Controlador?accion=directorio" title="Directorio de Personal">
                    <i class="fa fa-users"></i>
                    <span class="sg-label">Directorio</span>
                </a>
            </li>
        </c:if>

        <!-- 2. SOLICITUDES DE REGISTRO -->
        <c:if test="${verSolicitudes}">
            <li class="${param.activo == 'validar' || param.activo == 'solicitudes' ? 'activo' : ''}">
                <a href="Controlador?accion=validar" title="Solicitudes de Registro">
                    <i class="fa fa-user-check"></i>
                    <span class="sg-label">Solicitudes</span>
                </a>
            </li>
        </c:if>

        <!-- 3. ROLES Y ACCESOS (ESTILO DISCORD) -->
        <c:if test="${verRoles}">
            <li class="${param.activo == 'roles' ? 'activo' : ''}">
                <a href="Controlador?accion=roles" title="Roles y Accesos">
                    <i class="fa fa-user-shield"></i>
                    <span class="sg-label">Roles y Accesos</span>
                </a>
            </li>
        </c:if>

        <!-- 4. ASIGNACIÓN DE PERSONAL -->
        <c:if test="${verAsignacion}">
            <li class="${param.activo == 'asignacion' ? 'activo' : ''}">
                <a href="Controlador?accion=asignacion" title="Asignación de Personal">
                    <i class="fa fa-hospital-user"></i>
                    <span class="sg-label">Asignación</span>
                </a>
            </li>
        </c:if>

        <!-- 5. ROL DE TURNOS -->
        <c:if test="${verTurnos}">
            <li class="${param.activo == 'turnos' || param.activo == 'servicios' ? 'activo' : ''}">
                <a href="Controlador?accion=turnos" title="Rol de Turnos">
                    <i class="fa fa-calendar-alt"></i>
                    <span class="sg-label">Rol de Turnos</span>
                </a>
            </li>
        </c:if>

        <!-- 6. PROGRAMACION DE VACACIONES -->
        <c:if test="${verVacaciones}">
            <li class="${param.activo == 'vacaciones' ? 'activo' : ''}">
                <a href="Controlador?accion=vacaciones" title="Programación de Vacaciones">
                    <i class="fa fa-umbrella-beach"></i>
                    <span class="sg-label">Vacaciones</span>
                </a>
            </li>
        </c:if>

        <!-- 6. CONSULTA MARCAJE -->
        <c:if test="${verMarcaje}">
            <li class="${param.activo == 'marcaje' ? 'activo' : ''}">
                <a href="Controlador?accion=marcaje" title="Consulta Marcaje">
                    <i class="fa fa-fingerprint"></i>
                    <span class="sg-label">Marcaje</span>
                </a>
            </li>
        </c:if>

        <!-- 7. MI CUENTA -->
        <li class="${param.activo == 'mificha' || param.page == 'mificha' || param.activo == 'micuenta' ? 'activo' : ''}">
            <a href="Controlador?accion=mificha" title="Mi Cuenta">
                <i class="fa fa-id-card"></i>
                <span class="sg-label">Mi Cuenta</span>
            </a>
        </li>

        <!-- 8. MONITOREO Y SALUD DEL SISTEMA (Solo Administrador / Directora - Semana 16) -->
        <c:if test="${esAdminODirectora}">
            <li class="sg-sep"></li>
            <li class="sg-sec-title">Operación y Salud</li>
            <li class="${param.activo == 'monitoreo' ? 'activo' : ''}">
                <a href="Controlador?accion=monitoreo" title="Monitoreo de Rendimiento, Logs y Salud">
                    <i class="fa fa-heartbeat"></i>
                    <span class="sg-label">Monitoreo y Salud</span>
                </a>
            </li>
        </c:if>
    </ul>

    <div class="sg-side-footer">
        <div class="sg-side-user-card" title="${sessionScope.nombreCompleto}">
            <div class="sg-side-avatar">
                <c:choose>
                    <c:when test="${not empty sessionScope.fotoPerfil && sessionScope.fotoPerfil != 'default_nurse.png' && sessionScope.fotoPerfil != 'foto_perfil.png'}">
                        <img src="${sessionScope.fotoPerfil}" alt="Perfil" onerror="this.style.display='none'; this.nextElementSibling.style.display='inline-block';">
                        <i class="fa fa-user" style="display:none;"></i>
                    </c:when>
                    <c:otherwise>
                        <i class="fa fa-user"></i>
                    </c:otherwise>
                </c:choose>
            </div>
            <div class="sg-user-info">
                <div class="sg-user-name"><c:out value="${sessionScope.nombreCompleto != null ? sessionScope.nombreCompleto : 'Personal INEN'}"/></div>
                <div class="sg-user-role"><c:out value="${sessionScope.rol != null ? sessionScope.rol : 'PERSONAL'}"/></div>
            </div>
        </div>
        <a href="Controlador?accion=logout" class="sg-logout-link" title="Cerrar sesión">
            <i class="fa fa-sign-out-alt" style="font-size:1rem; min-width:18px; text-align:center;"></i>
            <span class="sg-label">Cerrar Sesión</span>
        </a>
    </div>
</aside>

<script>
    (function () {
        var sb = document.getElementById('sgSidebar');
        var backdrop = document.getElementById('sgMobileBackdrop');
        var key = 'sigpe.menu';
        var guardado = null;
        try { guardado = localStorage.getItem(key); } catch (e) { }

        function esPantallaMovil() {
            return window.innerWidth <= 900;
        }

        function cerrarMenuMovil() {
            if (sb) sb.classList.remove('mobile-open');
            if (backdrop) backdrop.classList.remove('open');
        }

        function abrirMenuMovil() {
            if (sb) sb.classList.add('mobile-open');
            if (backdrop) backdrop.classList.add('open');
        }

        if (!esPantallaMovil()) {
            var contraido = guardado === 'contraido';
            sb.classList.toggle('collapsed', contraido);
        } else {
            sb.classList.remove('collapsed');
            cerrarMenuMovil();
        }

        var btnToggle = document.getElementById('sgToggle');
        if (btnToggle) {
            btnToggle.addEventListener('click', function () {
                if (esPantallaMovil()) {
                    cerrarMenuMovil();
                } else {
                    var c = sb.classList.toggle('collapsed');
                    try { localStorage.setItem(key, c ? 'contraido' : 'expandido'); } catch (e) { }
                }
            });
        }

        if (backdrop) {
            backdrop.addEventListener('click', cerrarMenuMovil);
        }

        document.addEventListener('DOMContentLoaded', function () {
            var topLeft = document.querySelector('.top-inst-left');
            if (topLeft && !topLeft.querySelector('.sg-mob-open-btn')) {
                var mobBtn = document.createElement('button');
                mobBtn.type = 'button';
                mobBtn.className = 'sg-mob-open-btn';
                mobBtn.title = 'Abrir menú';
                mobBtn.innerHTML = '<i class="fa fa-bars"></i>';
                mobBtn.addEventListener('click', function () {
                    if (sb.classList.contains('mobile-open')) {
                        cerrarMenuMovil();
                    } else {
                        abrirMenuMovil();
                    }
                });
                topLeft.insertBefore(mobBtn, topLeft.firstChild);
            }
        });

        window.addEventListener('resize', function () {
            if (!esPantallaMovil()) {
                cerrarMenuMovil();
            }
        });
    })();
</script>
