<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Inicio • Panel Principal | SIGPE-INEN</title>
    <!-- Estilos base y FontAwesome -->
    <link href="css/sigpe.css?v=8" rel="stylesheet" type="text/css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
        :root {
            --inen-blue-dark: #002b56;
            --inen-blue-primary: #00458b;
            --inen-blue-accent: #0284c7;
            --inen-cyan: #38bdf8;
            --inen-bg-soft: #f8fafc;
            --inen-border: #e2e8f0;
            --inen-text-main: #0f172a;
            --inen-text-muted: #64748b;
        }

        body {
            background-color: #f1f5f9;
            font-family: 'Segoe UI', -apple-system, BlinkMacSystemFont, Roboto, sans-serif;
            color: var(--inen-text-main);
            margin: 0;
            padding: 0;
        }

        .dashboard-layout {
            display: flex;
            min-height: 100vh;
            width: 100%;
        }

        .main-view-container {
            flex: 1;
            display: flex;
            flex-direction: column;
            background-color: #f8fafc;
            min-width: 0;
        }

        .topbar-inen {
            background: #ffffff;
            border-bottom: 1px solid var(--inen-border);
            padding: 0.85rem 1.75rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            min-height: 58px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.03);
            position: sticky;
            top: 0;
            z-index: 40;
        }

        .main-view-content {
            padding: 1.75rem 2rem 2.5rem;
            flex: 1;
        }

        /* 1. Hero Card Institucional */
        .hero-welcome-card {
            background: linear-gradient(135deg, #00284d 0%, #00458b 55%, #0284c7 100%);
            border-radius: 18px;
            padding: 1.75rem 2rem;
            color: #ffffff;
            box-shadow: 0 10px 25px -5px rgba(0, 43, 86, 0.25);
            margin-bottom: 1.75rem;
            position: relative;
            overflow: hidden;
        }

        .hero-welcome-card::after {
            content: "";
            position: absolute;
            right: -20px;
            bottom: -30px;
            width: 280px;
            height: 280px;
            background: radial-gradient(circle, rgba(255,255,255,0.12) 0%, rgba(255,255,255,0) 70%);
            border-radius: 50%;
            pointer-events: none;
        }

        .hero-title-area {
            position: relative;
            z-index: 2;
        }

        .hero-badge-tag {
            background: rgba(255, 255, 255, 0.16);
            backdrop-filter: blur(6px);
            border: 1px solid rgba(255, 255, 255, 0.25);
            padding: 0.3rem 0.75rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 700;
            display: inline-flex;
            align-items: center;
            gap: 0.4rem;
            letter-spacing: 0.4px;
            text-transform: uppercase;
            margin-bottom: 0.75rem;
        }

        .hero-welcome-card h1 {
            margin: 0 0 0.35rem;
            font-size: 1.7rem;
            font-weight: 800;
            letter-spacing: -0.3px;
        }

        .hero-welcome-card p {
            margin: 0 0 1.25rem;
            font-size: 0.95rem;
            color: #dbeafe;
            max-width: 780px;
            line-height: 1.45;
        }

        .hero-chips-bar {
            display: flex;
            align-items: center;
            gap: 0.75rem;
            flex-wrap: wrap;
        }

        .hero-chip-item {
            background: rgba(255, 255, 255, 0.12);
            border: 1px solid rgba(255, 255, 255, 0.22);
            padding: 0.35rem 0.8rem;
            border-radius: 8px;
            font-size: 0.8rem;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            gap: 0.45rem;
        }

        .hero-chip-item i {
            color: #38bdf8;
        }

        .live-dot {
            width: 8px;
            height: 8px;
            border-radius: 50%;
            background-color: #4ade80;
            box-shadow: 0 0 8px #4ade80;
            display: inline-block;
            animation: pulseDot 1.8s infinite;
        }

        @keyframes pulseDot {
            0%, 100% { opacity: 1; transform: scale(1); }
            50% { opacity: 0.4; transform: scale(0.85); }
        }

        /* 2. Cuadrícula de Métricas Clave (KPIs) */
        .kpi-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 1.25rem;
            margin-bottom: 1.75rem;
        }

        @media (max-width: 1200px) {
            .kpi-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media (max-width: 650px) {
            .kpi-grid {
                grid-template-columns: 1fr;
            }
        }

        .kpi-card {
            background: #ffffff;
            border-radius: 14px;
            border: 1.5px solid var(--inen-border);
            padding: 1.25rem 1.35rem;
            box-shadow: 0 3px 12px rgba(15, 23, 42, 0.03);
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            transition: transform 0.2s, box-shadow 0.2s, border-color 0.2s;
            position: relative;
            overflow: hidden;
        }

        .kpi-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 24px rgba(15, 23, 42, 0.08);
            border-color: #cbd5e1;
        }

        .kpi-top-row {
            display: flex;
            align-items: flex-start;
            justify-content: space-between;
            margin-bottom: 0.75rem;
        }

        .kpi-icon-box {
            width: 46px;
            height: 46px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.3rem;
            flex-shrink: 0;
        }

        .kpi-blue { background: #e0f2fe; color: #00458b; }
        .kpi-amber { background: #fef3c7; color: #d97706; }
        .kpi-green { background: #dcfce7; color: #166534; }
        .kpi-sky { background: #e0f2fe; color: #0284c7; }

        .kpi-val {
            font-size: 1.85rem;
            font-weight: 800;
            color: #0f172a;
            line-height: 1.1;
            margin-bottom: 0.2rem;
            font-family: 'Segoe UI', sans-serif;
        }

        .kpi-label {
            font-size: 0.82rem;
            font-weight: 700;
            color: #475569;
            margin-bottom: 0.25rem;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }

        .kpi-sub {
            font-size: 0.78rem;
            color: #64748b;
            font-weight: 500;
            margin-bottom: 0.75rem;
        }

        .kpi-link {
            font-size: 0.78rem;
            font-weight: 700;
            color: var(--inen-blue-accent);
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.35rem;
            border-top: 1px solid #f1f5f9;
            padding-top: 0.6rem;
            transition: color 0.15s;
        }

        .kpi-link:hover {
            color: var(--inen-blue-dark);
            text-decoration: none;
        }

        /* 3. Accesos Rápidos a Módulos Principales (Quick Launchers) */
        .section-heading-clean {
            font-size: 1.05rem;
            font-weight: 800;
            color: var(--inen-blue-dark);
            margin: 0 0 1rem;
            display: flex;
            align-items: center;
            gap: 0.55rem;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }

        .launcher-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 1.25rem;
            margin-bottom: 2rem;
        }

        @media (max-width: 1200px) {
            .launcher-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media (max-width: 650px) {
            .launcher-grid {
                grid-template-columns: 1fr;
            }
        }

        .launcher-card {
            background: #ffffff;
            border-radius: 14px;
            border: 1.5px solid var(--inen-border);
            padding: 1.35rem;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            transition: all 0.22s ease-in-out;
            box-shadow: 0 4px 14px rgba(15, 23, 42, 0.03);
            position: relative;
        }

        .launcher-card:hover {
            transform: translateY(-4px);
            border-color: #93c5fd;
            box-shadow: 0 10px 28px rgba(0, 69, 139, 0.1);
        }

        .launcher-icon-circle {
            width: 48px;
            height: 48px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.35rem;
            margin-bottom: 0.9rem;
            transition: transform 0.2s;
        }

        .launcher-card:hover .launcher-icon-circle {
            transform: scale(1.08);
        }

        .launcher-card h3 {
            margin: 0 0 0.4rem;
            font-size: 1.02rem;
            font-weight: 800;
            color: #0f172a;
        }

        .launcher-card p {
            margin: 0 0 1.15rem;
            font-size: 0.81rem;
            color: var(--inen-text-muted);
            line-height: 1.45;
            flex: 1;
        }

        .btn-launcher-action {
            width: 100%;
            border-radius: 9px;
            padding: 0.55rem 0.9rem;
            font-size: 0.82rem;
            font-weight: 700;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 0.45rem;
            text-decoration: none !important;
            transition: all 0.18s;
            border: none;
            cursor: pointer;
        }

        .btn-primary-action {
            background: var(--inen-blue-primary);
            color: #ffffff;
        }
        .btn-primary-action:hover {
            background: var(--inen-blue-dark);
            color: #ffffff;
        }

        .btn-outline-action {
            background: #f8fafc;
            color: var(--inen-blue-primary);
            border: 1.5px solid #cbd5e1;
        }
        .btn-outline-action:hover {
            background: #eff6ff;
            border-color: #93c5fd;
            color: var(--inen-blue-primary);
        }

        /* 4. Paneles Inferiores de Control (2 Columnas) */
        .bottom-split-grid {
            display: grid;
            grid-template-columns: 1.15fr 0.85fr;
            gap: 1.25rem;
        }

        @media (max-width: 991.98px) {
            .bottom-split-grid {
                grid-template-columns: 1fr;
            }
        }

        .dashboard-panel-card {
            background: #ffffff;
            border-radius: 14px;
            border: 1.5px solid var(--inen-border);
            box-shadow: 0 4px 16px rgba(15, 23, 42, 0.03);
            overflow: hidden;
            display: flex;
            flex-direction: column;
        }

        .panel-card-header {
            background: #f8fafc;
            border-bottom: 1px solid var(--inen-border);
            padding: 0.85rem 1.25rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .panel-card-header h4 {
            margin: 0;
            font-size: 0.88rem;
            font-weight: 800;
            color: var(--inen-blue-dark);
            display: flex;
            align-items: center;
            gap: 0.45rem;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }

        .panel-card-body {
            padding: 1.25rem;
            flex: 1;
        }

        /* Distribución de dotación */
        .dotacion-item {
            margin-bottom: 0.9rem;
        }
        .dotacion-item:last-child {
            margin-bottom: 0;
        }
        .dotacion-meta {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 0.35rem;
            font-size: 0.82rem;
            font-weight: 700;
        }
        .dotacion-bar-bg {
            height: 9px;
            background: #e2e8f0;
            border-radius: 6px;
            overflow: hidden;
        }
        .dotacion-bar-fill {
            height: 100%;
            border-radius: 6px;
            transition: width 0.4s ease-out;
        }

        /* Horarios de turnos */
        .turnos-schedule-box {
            background: #f8fafc;
            border: 1px dashed #cbd5e1;
            border-radius: 10px;
            padding: 0.85rem;
            margin-top: 1.15rem;
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 0.5rem;
            text-align: center;
        }
        @media (max-width: 600px) {
            .turnos-schedule-box {
                grid-template-columns: repeat(2, 1fr);
            }
        }
        .shift-pill-cell {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            padding: 0.45rem 0.3rem;
        }
        .shift-name {
            font-size: 0.72rem;
            font-weight: 800;
            color: var(--inen-blue-dark);
        }
        .shift-time {
            font-size: 0.72rem;
            font-weight: 600;
            color: #64748b;
        }

        /* Solicitudes pendientes compactas */
        .pending-row-item {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 0.65rem 0;
            border-bottom: 1px solid #f1f5f9;
            gap: 0.75rem;
        }
        .pending-row-item:last-child {
            border-bottom: none;
            padding-bottom: 0;
        }
        .pending-avatar {
            width: 38px;
            height: 38px;
            border-radius: 8px;
            background: #e0f2fe;
            color: #00458b;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 800;
            font-size: 0.85rem;
            flex-shrink: 0;
        }
        .pending-name {
            font-size: 0.83rem;
            font-weight: 700;
            color: #0f172a;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
            max-width: 170px;
        }
        .pending-sub {
            font-size: 0.72rem;
            color: #64748b;
            font-weight: 600;
        }

        /* Enlaces Institucionales Oficiales */
        .portal-link-item {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 0.65rem 0.85rem;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 9px;
            margin-bottom: 0.5rem;
            text-decoration: none !important;
            color: #0f172a;
            font-size: 0.82rem;
            font-weight: 700;
            transition: all 0.18s;
        }
        .portal-link-item:hover {
            background: #eff6ff;
            border-color: #93c5fd;
            color: var(--inen-blue-primary);
        }
    </style>
</head>
<body>

    <div class="dashboard-layout">
        <!-- Menú lateral unificado con Inicio seleccionado -->
        <jsp:include page="menu_lateral.jsp">
            <jsp:param name="activo" value="inicio"/>
        </jsp:include>

        <!-- Contenedor Principal de la Vista -->
        <div class="main-view-container">
            <!-- Barra Superior Institucional -->
            <header class="topbar-inen">
                <div style="font-size: 0.88rem; color: #475569; font-weight: 600; display:flex; align-items:center; gap:0.5rem;">
                    <i class="fa fa-hospital-alt" style="color: #008dd2;"></i>
                    <span>Instituto Nacional de Enfermedades Neoplásicas • Portal Principal SIGPE-INEN</span>
                </div>
                <div class="user-pill-dropdown">
                    <div style="width: 32px; height: 32px; border-radius: 50%; background: #00458b; color: #ffffff; display: flex; align-items: center; justify-content: center; font-size:0.85rem;">
                        <i class="fa fa-user-shield"></i>
                    </div>
                    <span><c:out value="${sessionScope.nombreCompleto != null ? sessionScope.nombreCompleto : 'Personal INEN'}"/> (<c:out value="${sessionScope.rol}"/>)</span>
                </div>
            </header>

            <!-- Contenido Principal del Inicio -->
            <main class="main-view-content">

                <!-- 1. Hero Card Institucional de Bienvenida -->
                <div class="hero-welcome-card">
                    <div class="hero-title-area">
                        <div class="hero-badge-tag">
                            <span class="live-dot"></span>
                            <span>Departamento de Enfermería • INEN</span>
                        </div>
                        <h1>¡Bienvenido(a), <c:out value="${sessionScope.nombreCompleto != null ? sessionScope.nombreCompleto : 'Personal Asistencial'}"/>!</h1>
                        <p>
                            Sistema Integrado de Gestión del Personal de Enfermería (SIGPE-INEN). Administre expedientes oficiales, supervise la dotación por servicios oncológicos y programe el rol de turnos asistenciales del instituto.
                        </p>

                        <div class="hero-chips-bar">
                            <div class="hero-chip-item">
                                <i class="fa fa-calendar-day"></i>
                                <span id="lblFechaActualHoy">Cargando fecha...</span>
                            </div>
                            <div class="hero-chip-item">
                                <i class="fa fa-clock"></i>
                                <span id="lblTurnoActivoHoy">Turno Asistencial: Activo</span>
                            </div>
                            <div class="hero-chip-item">
                                <i class="fa fa-user-check"></i>
                                <span>Rol: <c:out value="${sessionScope.rol}"/></span>
                            </div>
                            <div class="hero-chip-item">
                                <i class="fa fa-database"></i>
                                <span>Base de Datos Conectada</span>
                            </div>
                        </div>
                    </div>
                </div>

                <c:set var="rolInicio" value="${sessionScope.rol != null ? sessionScope.rol : 'TECNICO'}"/>
                <c:set var="esSupervisorInicio" value="${rolInicio == 'ADMINISTRATIVO' || rolInicio == 'DIRECTORA' || rolInicio == 'SUPERVISORA II' || rolInicio == 'SUPERVISORA I'}"/>
                <c:set var="esAdminInicio" value="${rolInicio == 'ADMINISTRATIVO' || rolInicio == 'DIRECTORA'}"/>

                <c:if test="${esSupervisorInicio}">
                    <!-- 2. Cuadrícula de Métricas Clave (KPIs Hospitalarios) -->
                    <div class="kpi-grid">
                        <!-- KPI 1: Personal Activo -->
                        <div class="kpi-card">
                            <div>
                                <div class="kpi-top-row">
                                    <div class="kpi-label">Personal Activo</div>
                                    <div class="kpi-icon-box kpi-blue">
                                        <i class="fa fa-user-nurse"></i>
                                    </div>
                                </div>
                                <div class="kpi-val">${totalActivos}</div>
                                <div class="kpi-sub">Colaboradores con expediente activo</div>
                            </div>
                            <a href="Controlador?accion=directorio" class="kpi-link">
                                <span>Ver Directorio Oficial</span> <i class="fa fa-arrow-right"></i>
                            </a>
                        </div>

                        <!-- KPI 2: Solicitudes Pendientes -->
                        <div class="kpi-card">
                            <div>
                                <div class="kpi-top-row">
                                    <div class="kpi-label">Solicitudes Pendientes</div>
                                    <div class="kpi-icon-box kpi-amber">
                                        <i class="fa fa-clock-rotate-left"></i>
                                    </div>
                                </div>
                                <div class="kpi-val">${totalPendientes}</div>
                                <div class="kpi-sub">
                                    <c:choose>
                                        <c:when test="${totalPendientes > 0}">
                                            <span class="badge" style="background:#fef3c7; color:#b45309; border:1px solid #fde68a;">Requiere Validación</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge" style="background:#dcfce7; color:#15803d; border:1px solid #bbf7d0;">Bandeja al día</span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </div>
                            <c:choose>
                                <c:when test="${esAdminInicio}">
                                    <a href="Controlador?accion=validar" class="kpi-link" style="color:#d97706;">
                                        <span>Revisar Solicitudes</span> <i class="fa fa-arrow-right"></i>
                                    </a>
                                </c:when>
                                <c:otherwise>
                                    <a href="Controlador?accion=fichacontrol" class="kpi-link">
                                        <span>Ver Ficha de Control</span> <i class="fa fa-arrow-right"></i>
                                    </a>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <!-- KPI 3: Servicios Hospitalarios -->
                        <div class="kpi-card">
                            <div>
                                <div class="kpi-top-row">
                                    <div class="kpi-label">Servicios INEN</div>
                                    <div class="kpi-icon-box kpi-green">
                                        <i class="fa fa-hospital"></i>
                                    </div>
                                </div>
                                <div class="kpi-val">${totalServicios}</div>
                                <div class="kpi-sub">Áreas críticas, pisos y consultorios</div>
                            </div>
                            <a href="Controlador?accion=servicios" class="kpi-link" style="color:#15803d;">
                                <span>Ver Rol de Turnos</span> <i class="fa fa-arrow-right"></i>
                            </a>
                        </div>

                        <!-- KPI 4: Colegiatura CEP -->
                        <div class="kpi-card">
                            <div>
                                <div class="kpi-top-row">
                                    <div class="kpi-label">Habilitaciones CEP</div>
                                    <div class="kpi-icon-box kpi-sky">
                                        <i class="fa fa-certificate"></i>
                                    </div>
                                </div>
                                <div class="kpi-val">${totalHabilitadosCep}</div>
                                <div class="kpi-sub">Colegiaturas registradas en el sistema</div>
                            </div>
                            <a href="Controlador?accion=directorio" class="kpi-link">
                                <span>Verificar Padrón Oficial</span> <i class="fa fa-arrow-right"></i>
                            </a>
                        </div>
                    </div>
                </c:if>

                <!-- 3. Módulos y Accesos Rápidos Principales según el Nivel / Rol -->
                <div class="section-heading-clean">
                    <i class="fa fa-th-large text-primary"></i> Apartados Disponibles para su Nivel (${rolInicio})
                </div>

                <div class="launcher-grid">
                    <!-- Apartado A: Mi Ficha de Control (Disponible para TODOS los roles) -->
                    <div class="launcher-card">
                        <div>
                            <div class="launcher-icon-circle" style="background:#dcfce7; color:#166534;">
                                <i class="fa fa-calendar-check"></i>
                            </div>
                            <h3>Mi Ficha de Control</h3>
                            <p>Consulte el servicio asignado, sus fechas programadas del mes y su hora de ingreso y salida.</p>
                        </div>
                        <a href="Controlador?accion=fichacontrol" class="btn-launcher-action btn-primary-action" style="background:#059669;">
                            <i class="fa fa-clock"></i> Ver Ficha de Control
                        </a>
                    </div>

                    <!-- Apartado B: Mi Cuenta / Mi Ficha Personal (Disponible para TODOS los roles) -->
                    <div class="launcher-card">
                        <div>
                            <div class="launcher-icon-circle" style="background:#e0f2fe; color:#0284c7;">
                                <i class="fa fa-id-card"></i>
                            </div>
                            <h3>Mi Cuenta</h3>
                            <p>Revise su expediente personal, complete sus datos complementarios (tallas, salud ocupacional, locker) y colegiatura.</p>
                        </div>
                        <a href="Controlador?accion=mificha" class="btn-launcher-action btn-primary-action">
                            <i class="fa fa-user-circle"></i> Ingresar a Mi Cuenta
                        </a>
                    </div>

                    <c:if test="${esSupervisorInicio}">
                        <!-- Apartado C: Directorio Institucional -->
                        <div class="launcher-card">
                            <div>
                                <div class="launcher-icon-circle" style="background:#eff6ff; color:#00458b;">
                                    <i class="fa fa-users"></i>
                                </div>
                                <h3>Directorio y Roles</h3>
                                <p>Consulte el padrón del personal activo, cargos, niveles jerárquicos (Supervisora I, II, Directora) y servicios.</p>
                            </div>
                            <a href="Controlador?accion=directorio" class="btn-launcher-action btn-outline-action">
                                <i class="fa fa-users"></i> Ver Directorio
                            </a>
                        </div>

                        <!-- Apartado D: Rol de Turnos o Solicitudes de Registro -->
                        <c:choose>
                            <c:when test="${esAdminInicio}">
                                <div class="launcher-card">
                                    <div>
                                        <div class="launcher-icon-circle" style="background:#fffbeb; color:#b45309;">
                                            <i class="fa fa-shield-alt"></i>
                                        </div>
                                        <h3>Solicitudes de Registro</h3>
                                        <p>Bandeja de revisión de nuevas fichas enviadas para aprobar su ingreso al directorio y asignar su nivel.</p>
                                    </div>
                                    <a href="Controlador?accion=validar" class="btn-launcher-action btn-outline-action" style="color:#b45309; border-color:#fde68a; background:#fffbeb;">
                                        <i class="fa fa-clipboard-check"></i> Solicitudes (${totalPendientes})
                                    </a>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="launcher-card">
                                    <div>
                                        <div class="launcher-icon-circle" style="background:#ecfdf5; color:#047857;">
                                            <i class="fa fa-calendar-alt"></i>
                                        </div>
                                        <h3>Rol de Turnos</h3>
                                        <p>Programación mensual de turnos asistenciales por servicio hospitalario y supervisión de dotación.</p>
                                    </div>
                                    <a href="Controlador?accion=servicios" class="btn-launcher-action btn-outline-action">
                                        <i class="fa fa-calendar-alt"></i> Programar Turnos
                                    </a>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </c:if>
                </div>

                <!-- 4. Paneles de Supervisión y Control (2 Columnas) -->
                <div class="bottom-split-grid">
                    <!-- Panel Izquierdo: Estructura de Dotación del Personal -->
                    <div class="dashboard-panel-card">
                        <div class="panel-card-header">
                            <h4><i class="fa fa-chart-pie text-primary"></i> Estructura del Personal en el INEN</h4>
                            <span class="badge bg-primary text-white" style="font-size:0.7rem;">${totalActivos} Registrados</span>
                        </div>
                        <div class="panel-card-body">
                            <!-- Licenciadas en Enfermería -->
                            <div class="dotacion-item">
                                <div class="dotacion-meta">
                                    <span style="color:#003060;"><i class="fa fa-user-nurse me-1 text-primary"></i> Licenciados(as) en Enfermería</span>
                                    <span>${totalLicenciados}</span>
                                </div>
                                <div class="dotacion-bar-bg">
                                    <div class="dotacion-bar-fill" style="background:#00458b; width: ${(totalActivos > 0) ? (totalLicenciados * 100 / totalActivos) : 0}%;"></div>
                                </div>
                            </div>

                            <!-- Especialistas en Enfermería -->
                            <div class="dotacion-item">
                                <div class="dotacion-meta">
                                    <span style="color:#0284c7;"><i class="fa fa-award me-1" style="color:#0284c7;"></i> Enfermeras(os) Especialistas</span>
                                    <span>${totalEspecialistas}</span>
                                </div>
                                <div class="dotacion-bar-bg">
                                    <div class="dotacion-bar-fill" style="background:#0284c7; width: ${(totalActivos > 0) ? (totalEspecialistas * 100 / totalActivos) : 0}%;"></div>
                                </div>
                            </div>

                            <!-- Técnicos de Enfermería -->
                            <div class="dotacion-item">
                                <div class="dotacion-meta">
                                    <span style="color:#059669;"><i class="fa fa-user-md me-1 text-success"></i> Técnicos(as) en Enfermería</span>
                                    <span>${totalTecnicos}</span>
                                </div>
                                <div class="dotacion-bar-bg">
                                    <div class="dotacion-bar-fill" style="background:#10b981; width: ${(totalActivos > 0) ? (totalTecnicos * 100 / totalActivos) : 0}%;"></div>
                                </div>
                            </div>

                            <!-- Administrativos -->
                            <div class="dotacion-item">
                                <div class="dotacion-meta">
                                    <span style="color:#64748b;"><i class="fa fa-user-tie me-1 text-secondary"></i> Personal Administrativo</span>
                                    <span>${totalAdmin}</span>
                                </div>
                                <div class="dotacion-bar-bg">
                                    <div class="dotacion-bar-fill" style="background:#94a3b8; width: ${(totalActivos > 0) ? (totalAdmin * 100 / totalActivos) : 0}%;"></div>
                                </div>
                            </div>

                            <!-- Horarios Oficiales de Turnos del INEN -->
                            <div class="turnos-schedule-box">
                                <div class="shift-pill-cell">
                                    <div class="shift-name">MAÑANA (M)</div>
                                    <div class="shift-time">07:00 - 13:00</div>
                                </div>
                                <div class="shift-pill-cell">
                                    <div class="shift-name">TARDE (T)</div>
                                    <div class="shift-time">13:00 - 19:00</div>
                                </div>
                                <div class="shift-pill-cell">
                                    <div class="shift-name">NOCHE (N)</div>
                                    <div class="shift-time">19:00 - 07:00</div>
                                </div>
                                <div class="shift-pill-cell">
                                    <div class="shift-name">ADMIN (A)</div>
                                    <div class="shift-time">08:00 - 16:30</div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Panel Derecho: Bandeja de Pendientes o Enlaces Oficiales -->
                    <div class="dashboard-panel-card">
                        <div class="panel-card-header">
                            <h4>
                                <c:choose>
                                    <c:when test="${sessionScope.rol == 'ADMINISTRATIVO'}">
                                        <i class="fa fa-inbox text-warning"></i> Solicitudes por Validar
                                    </c:when>
                                    <c:otherwise>
                                        <i class="fa fa-globe text-primary"></i> Portales Oficiales
                                    </c:otherwise>
                                </c:choose>
                            </h4>
                            <c:if test="${sessionScope.rol == 'ADMINISTRATIVO'}">
                                <a href="Controlador?accion=validar" class="fw-bold text-primary text-decoration-none" style="font-size:0.75rem;">
                                    Ver todas (${totalPendientes}) →
                                </a>
                            </c:if>
                        </div>
                        <div class="panel-card-body">
                            <c:choose>
                                <c:when test="${sessionScope.rol == 'ADMINISTRATIVO'}">
                                    <c:choose>
                                        <c:when test="${not empty listaPendientes}">
                                            <div style="display:flex; flex-direction:column;">
                                                <c:forEach items="${listaPendientes}" var="pend" end="3">
                                                    <div class="pending-row-item">
                                                        <div style="display:flex; align-items:center; gap:0.65rem; min-width:0;">
                                                            <div class="pending-avatar">
                                                                <i class="fa fa-user"></i>
                                                            </div>
                                                            <div style="min-width:0;">
                                                                <div class="pending-name">${pend.apellidos}, ${pend.nombres}</div>
                                                                <div class="pending-sub">DNI ${pend.dni} &bull; ${pend.cargo}</div>
                                                            </div>
                                                        </div>
                                                        <a href="Controlador?accion=validar" class="btn btn-sm btn-outline-primary py-0 px-2 fw-bold" style="font-size:0.75rem; border-radius:6px; white-space:nowrap;">
                                                            Revisar
                                                        </a>
                                                    </div>
                                                </c:forEach>
                                            </div>
                                        </c:when>
                                        <c:otherwise>
                                            <div class="text-center py-4" style="color:#059669;">
                                                <i class="fa fa-circle-check fs-1 mb-2"></i>
                                                <div class="fw-bold" style="font-size:0.9rem;">¡Bandeja al día!</div>
                                                <div class="text-muted small">No hay expedientes pendientes de validación en este momento.</div>
                                            </div>
                                        </c:otherwise>
                                    </c:choose>
                                </c:when>
                                <c:otherwise>
                                    <div class="p-3 bg-light rounded-3 border mb-3">
                                        <div class="fw-bold text-dark mb-1" style="font-size:0.85rem;"><i class="fa fa-id-card-clip text-primary me-1"></i> Mi Expediente Institucional</div>
                                        <p class="text-muted small mb-2">Verifique periódicamente que su colegiatura CEP y constancias académicas se encuentren al día.</p>
                                        <a href="Controlador?accion=mificha" class="btn btn-sm btn-primary fw-bold" style="font-size:0.75rem; border-radius:6px;">
                                            Ver Mi Ficha Completa
                                        </a>
                                    </div>
                                </c:otherwise>
                            </c:choose>

                            <!-- Enlaces Oficiales de Consulta Médica y Regulatoria -->
                            <div class="mt-3">
                                <div class="text-muted fw-bold mb-2" style="font-size:0.74rem; text-transform:uppercase; letter-spacing:0.3px;">Portales Institucionales de Consulta</div>
                                <a href="https://enlinea.sunedu.gob.pe/" target="_blank" rel="noopener noreferrer" class="portal-link-item">
                                    <span style="display:flex; align-items:center; gap:0.5rem;">
                                        <i class="fa fa-graduation-cap text-primary"></i> SUNEDU en Línea (Grados y Títulos)
                                    </span>
                                    <i class="fa fa-arrow-up-right-from-square text-muted" style="font-size:0.72rem;"></i>
                                </a>
                                <a href="https://cep.org.pe/" target="_blank" rel="noopener noreferrer" class="portal-link-item">
                                    <span style="display:flex; align-items:center; gap:0.5rem;">
                                        <i class="fa fa-shield-halved text-success"></i> Colegio de Enfermeros del Perú (CEP)
                                    </span>
                                    <i class="fa fa-arrow-up-right-from-square text-muted" style="font-size:0.72rem;"></i>
                                </a>
                                <a href="https://portal.inen.sld.pe/" target="_blank" rel="noopener noreferrer" class="portal-link-item">
                                    <span style="display:flex; align-items:center; gap:0.5rem;">
                                        <i class="fa fa-hospital text-danger"></i> Portal Web Oficial del INEN
                                    </span>
                                    <i class="fa fa-arrow-up-right-from-square text-muted" style="font-size:0.72rem;"></i>
                                </a>
                            </div>
                        </div>
                    </div>
                </div>

            </main>
        </div>
    </div>

    <!-- Script para Fecha Actual en vivo y Turno Asistencial -->
    <script>
        (function () {
            // Formatear Fecha Actual en español
            const fecha = new Date();
            const opcionesFecha = { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' };
            let fechaStr = fecha.toLocaleDateString('es-PE', opcionesFecha);
            if (fechaStr) {
                fechaStr = fechaStr.charAt(0).toUpperCase() + fechaStr.slice(1);
            }
            const lblFecha = document.getElementById('lblFechaActualHoy');
            if (lblFecha) lblFecha.textContent = fechaStr;

            // Calcular Turno Asistencial actual del INEN
            const hora = fecha.getHours();
            let turno = "Turno Noche (19:00 - 07:00)";
            if (hora >= 7 && hora < 13) {
                turno = "Turno Mañana (07:00 - 13:00)";
            } else if (hora >= 13 && hora < 19) {
                turno = "Turno Tarde (13:00 - 19:00)";
            }
            const lblTurno = document.getElementById('lblTurnoActivoHoy');
            if (lblTurno) lblTurno.textContent = turno;
        })();
    </script>
</body>
</html>
