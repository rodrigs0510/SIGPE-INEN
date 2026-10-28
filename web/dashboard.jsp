<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    if(session.getAttribute("username") == null) {
        response.sendRedirect("index.jsp");
        return;
    }
    String user = (String) session.getAttribute("username");
    String initial = user != null && user.length() > 0 ? user.substring(0, 1).toUpperCase() : "U";
%>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <title>Panel de Administración - SIGPE-INEN</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@300;400;500;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/estilos.css">
</head>
<body>

    <div class="wrapper">
        <!-- Sidebar -->
        <nav id="sidebar">
            <div class="sidebar-header">
                <img src="img/logo.png" alt="Logo INEN" style="max-width: 80%; background: white; padding: 10px; border-radius: 8px;">
            </div>
            
            <ul class="list-unstyled components">
                <li class="active">
                    <a href="dashboard.jsp"><i class="bi bi-house-door"></i> Inicio</a>
                </li>
                <li>
                    <a href="#personalSubmenu" data-bs-toggle="collapse" aria-expanded="false" class="dropdown-toggle">
                        <i class="bi bi-people"></i> Gestión de Personal
                    </a>
                    <ul class="collapse list-unstyled" id="personalSubmenu">
                        <li><a href="Controlador?accion=ListarPendientes" class="ms-3"><i class="bi bi-person-plus"></i> Nuevas Solicitudes</a></li>
                        <li><a href="Controlador?accion=ListarDirectorio" class="ms-3"><i class="bi bi-person-lines-fill"></i> Lista de Empleados</a></li>
                    </ul>
                </li>
                <li>
                    <a href="#"><i class="bi bi-calendar3"></i> Programación de Turnos</a>
                </li>
                <li>
                    <a href="#"><i class="bi bi-clipboard-check"></i> Asistencia e Incidencias</a>
                </li>
                <li>
                    <a href="#"><i class="bi bi-file-earmark-bar-graph"></i> Reportes</a>
                </li>
            </ul>
        </nav>

        <!-- Contenido Principal -->
        <div id="content">
            <!-- Topbar -->
            <nav class="top-navbar">
                <div class="d-flex align-items-center">
                    <h4 class="m-0 text-secondary fw-bold">Panel Principal</h4>
                </div>
                
                <!-- Perfil de Usuario -->
                <div class="dropdown">
                    <div class="user-profile" data-bs-toggle="dropdown" aria-expanded="false">
                        <div class="user-avatar"><%= initial %></div>
                        <span class="fw-semibold text-secondary"><%= user %></span>
                        <i class="bi bi-chevron-down ms-2 text-muted"></i>
                    </div>
                    <ul class="dropdown-menu dropdown-menu-end shadow border-0 mt-2">
                        <li><h6 class="dropdown-header">Conectado como Administrador</h6></li>
                        <li><a class="dropdown-item py-2" href="#"><i class="bi bi-person me-2"></i> Mi Perfil</a></li>
                        <li><a class="dropdown-item py-2" href="#"><i class="bi bi-gear me-2"></i> Configuración</a></li>
                        <li><hr class="dropdown-divider"></li>
                        <li><a class="dropdown-item text-danger py-2" href="Controlador?accion=Salir"><i class="bi bi-box-arrow-right me-2"></i> Cerrar Sesión</a></li>
                    </ul>
                </div>
            </nav>

            <!-- Grid de Módulos (Cards) -->
            <div class="container-fluid p-4">
                <div class="row">
                    <!-- Modulo 1 -->
                    <div class="col-md-4 mb-4">
                        <div class="card module-card h-100 text-center p-4">
                            <div class="module-icon">
                                <i class="bi bi-person-plus-fill"></i>
                            </div>
                            <h5 class="fw-bold text-dark">Nuevos Registros</h5>
                            <p class="text-muted small">Aprueba y asigna roles al personal recién registrado.</p>
                            <a href="Controlador?accion=ListarPendientes" class="btn btn-primary-inen mt-auto">Validar Solicitudes</a>
                        </div>
                    </div>
                    
                    <!-- Modulo 2 -->
                    <div class="col-md-4 mb-4">
                        <div class="card module-card h-100 text-center p-4">
                            <div class="module-icon">
                                <i class="bi bi-calendar-week-fill"></i>
                            </div>
                            <h5 class="fw-bold text-dark">Turnos y Horarios</h5>
                            <p class="text-muted small">Gestiona la programación mensual de Licenciados y Técnicos.</p>
                            <a href="#" class="btn btn-outline-inen mt-auto">Próximamente</a>
                        </div>
                    </div>

                    <!-- Modulo 3 -->
                    <div class="col-md-4 mb-4">
                        <div class="card module-card h-100 text-center p-4">
                            <div class="module-icon">
                                <i class="bi bi-geo-alt-fill"></i>
                            </div>
                            <h5 class="fw-bold text-dark">Control de Asistencia</h5>
                            <p class="text-muted small">Supervisa el registro de ingreso/salida por geocercas.</p>
                            <a href="#" class="btn btn-outline-inen mt-auto">Próximamente</a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Bootstrap 5 JS Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
