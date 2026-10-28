<%@page import="java.util.List"%>
<%@page import="Modelo.Personal"%>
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
    <title>Validar Personal - SIGPE-INEN</title>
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
                <li>
                    <a href="dashboard.jsp"><i class="bi bi-house-door"></i> Inicio</a>
                </li>
                <li class="active">
                    <a href="#personalSubmenu" data-bs-toggle="collapse" aria-expanded="false" class="dropdown-toggle">
                        <i class="bi bi-people"></i> Gestión de Personal
                    </a>
                    <ul class="collapse list-unstyled show" id="personalSubmenu">
                        <li class="active"><a href="Controlador?accion=ListarPendientes" class="ms-3"><i class="bi bi-person-plus"></i> Nuevas Solicitudes</a></li>
                        <li><a href="#" class="ms-3"><i class="bi bi-person-lines-fill"></i> Lista de Empleados</a></li>
                    </ul>
                </li>
                <li><a href="#"><i class="bi bi-calendar3"></i> Programación de Turnos</a></li>
                <li><a href="#"><i class="bi bi-clipboard-check"></i> Asistencia e Incidencias</a></li>
                <li><a href="#"><i class="bi bi-file-earmark-bar-graph"></i> Reportes</a></li>
            </ul>
        </nav>

        <!-- Contenido Principal -->
        <div id="content">
            <!-- Topbar -->
            <nav class="top-navbar">
                <div class="d-flex align-items-center">
                    <h4 class="m-0 text-secondary fw-bold">Validación de Nuevos Registros</h4>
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

            <div class="container-fluid p-4">
                <p class="text-secondary">Al aceptar a un personal, el sistema generará automáticamente un usuario y contraseña usando su número de documento.</p>

                <% if(request.getAttribute("error") != null) { %>
                    <div class="alert alert-danger fw-bold"><i class="bi bi-exclamation-triangle"></i> <%= request.getAttribute("error") %></div>
                <% } %>
                <% if(request.getAttribute("success") != null) { %>
                    <div class="alert alert-success fw-bold"><i class="bi bi-check-circle"></i> <%= request.getAttribute("success") %></div>
                <% } %>

                <div class="card shadow-sm border-0 mt-3">
                    <div class="card-body">
                        <div class="table-responsive">
                            <table class="table table-hover align-middle">
                                <thead class="table-light">
                                    <tr>
                                        <th>Doc.</th>
                                        <th>Nombres y Apellidos</th>
                                        <th>Fecha Nac.</th>
                                        <th>Celular</th>
                                        <th>Correo</th>
                                        <th>Asignar Rol</th>
                                        <th>Acción</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%
                                        List<Personal> lista = (List<Personal>) request.getAttribute("listaPendientes");
                                        if(lista != null && !lista.isEmpty()) {
                                            for(Personal p : lista) {
                                    %>
                                    <tr>
                                        <td><span class="badge bg-secondary"><%= p.getTipo_doc() %></span><br><strong><%= p.getNro_doc() %></strong></td>
                                        <td><%= p.getNombres() %> <%= p.getApellidos() %></td>
                                        <td><%= p.getFecha_nac() %></td>
                                        <td><%= p.getCelular() != null ? p.getCelular() : "-" %></td>
                                        <td><%= p.getCorreo() != null ? p.getCorreo() : "-" %></td>
                                        <td>
                                            <form action="Controlador" method="POST" class="d-flex align-items-center gap-2 m-0">
                                                <input type="hidden" name="accion" value="AceptarRegistro">
                                                <input type="hidden" name="id_personal" value="<%= p.getId_personal() %>">
                                                <input type="hidden" name="nro_doc" value="<%= p.getNro_doc() %>">
                                                
                                                <select name="id_rol" class="form-select form-select-sm" required style="width: 150px;">
                                                    <option value="" selected disabled>Asignar Rol...</option>
                                                    <option value="5">Asistencial (Enf/Téc)</option>
                                                    <option value="4">Supervisora I</option>
                                                    <option value="3">Supervisora II</option>
                                                    <option value="2">Directora</option>
                                                    <option value="1">Administrativo</option>
                                                </select>
                                        </td>
                                        <td>
                                                <div class="d-flex gap-1">
                                                    <button type="submit" class="btn btn-success btn-sm" title="Aceptar y Crear Usuario"><i class="bi bi-check2"></i></button>
                                                    <button type="button" class="btn btn-outline-primary btn-sm" data-bs-toggle="modal" data-bs-target="#modalEditar<%= p.getId_personal() %>" title="Editar Solicitud"><i class="bi bi-pencil"></i></button>
                                                    <a href="Controlador?accion=RechazarRegistro&id_personal=<%= p.getId_personal() %>" class="btn btn-outline-danger btn-sm" title="Rechazar y Eliminar" onclick="return confirm('¿Está seguro de rechazar y eliminar esta solicitud?');">
                                                        <i class="bi bi-trash"></i>
                                                    </a>
                                                </div>
                                            </form>
                                        </td>
                                    </tr>
                                    <%
                                            }
                                        } else {
                                    %>
                                    <tr>
                                        <td colspan="7" class="text-center text-muted py-4">
                                            <i class="bi bi-inbox fs-2 d-block mb-2 text-secondary"></i>
                                            No hay solicitudes pendientes en este momento.
                                        </td>
                                    </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Modales de Edición -->
    <%
        if(lista != null && !lista.isEmpty()) {
            for(Personal p : lista) {
    %>
    <div class="modal fade" id="modalEditar<%= p.getId_personal() %>" tabindex="-1" aria-labelledby="modalLabel<%= p.getId_personal() %>" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content">
                <form action="Controlador" method="POST">
                    <div class="modal-header bg-inen text-white">
                        <h5 class="modal-title" id="modalLabel<%= p.getId_personal() %>"><i class="bi bi-pencil-square"></i> Editar Solicitud</h5>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <input type="hidden" name="accion" value="EditarRegistro">
                        <input type="hidden" name="id_personal" value="<%= p.getId_personal() %>">
                        
                        <div class="mb-3">
                            <label class="form-label text-secondary fw-semibold">Tipo y Nro Documento</label>
                            <div class="input-group">
                                <select class="form-select" name="txtTipoDoc" style="max-width: 120px;">
                                    <option value="DNI" <%= p.getTipo_doc().equals("DNI")?"selected":"" %>>DNI</option>
                                    <option value="CE" <%= p.getTipo_doc().equals("CE")?"selected":"" %>>CE</option>
                                    <option value="PASAPORTE" <%= p.getTipo_doc().equals("PASAPORTE")?"selected":"" %>>PASAPORTE</option>
                                </select>
                                <input type="text" class="form-control" name="txtNroDoc" value="<%= p.getNro_doc() %>" required>
                            </div>
                        </div>
                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label text-secondary fw-semibold">Nombres</label>
                                <input type="text" class="form-control" name="txtNombres" value="<%= p.getNombres() %>" required>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label text-secondary fw-semibold">Apellidos</label>
                                <input type="text" class="form-control" name="txtApellidos" value="<%= p.getApellidos() %>" required>
                            </div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label text-secondary fw-semibold">Fecha de Nacimiento</label>
                            <input type="date" class="form-control" name="txtFechaNac" value="<%= p.getFecha_nac() %>" required>
                        </div>
                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label text-secondary fw-semibold">Celular</label>
                                <input type="text" class="form-control" name="txtCelular" value="<%= p.getCelular() %>">
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label text-secondary fw-semibold">Correo Institucional</label>
                                <input type="email" class="form-control" name="txtCorreo" value="<%= p.getCorreo() %>">
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                        <button type="submit" class="btn btn-primary-inen"><i class="bi bi-save"></i> Guardar Cambios</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
    <%
            }
        }
    %>

    <!-- Bootstrap 5 JS Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
