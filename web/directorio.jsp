<%@page import="Modelo.Personal"%>
<%@page import="java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("username") == null || (Integer) session.getAttribute("id_rol") != 1) {
        response.sendRedirect("index.jsp");
        return;
    }
    List<Personal> lista = (List<Personal>) request.getAttribute("listaDirectorio");
    String user = (String) session.getAttribute("username");
    String initial = user != null && user.length() > 0 ? user.substring(0, 1).toUpperCase() : "U";
%>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <title>Directorio - SIGPE-INEN</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@300;400;500;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.datatables.net/1.13.6/css/dataTables.bootstrap5.min.css">
    <link rel="stylesheet" href="css/estilos.css">
    <style>
        .avatar-circle {
            width: 45px;
            height: 45px;
            border-radius: 50%;
            object-fit: cover;
            border: 2px solid var(--inen-light-blue);
        }
        .avatar-placeholder {
            width: 45px;
            height: 45px;
            border-radius: 50%;
            background-color: var(--inen-light-blue);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
            font-size: 1.2rem;
        }
        .table-custom th {
            background-color: #f8f9fa;
            color: #495057;
            font-weight: 600;
            text-transform: uppercase;
            font-size: 0.85rem;
            letter-spacing: 0.5px;
        }
    </style>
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
                    <a href="#personalSubmenu" data-bs-toggle="collapse" aria-expanded="true" class="dropdown-toggle">
                        <i class="bi bi-people"></i> Gestión de Personal
                    </a>
                    <ul class="collapse list-unstyled show" id="personalSubmenu">
                        <li><a href="Controlador?accion=ListarPendientes" class="ms-3"><i class="bi bi-person-plus"></i> Nuevas Solicitudes</a></li>
                        <li class="active"><a href="Controlador?accion=ListarDirectorio" class="ms-3"><i class="bi bi-person-lines-fill"></i> Lista de Empleados</a></li>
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
                    <h4 class="m-0 text-secondary fw-bold">Directorio de Personal</h4>
                </div>
                
                <div class="dropdown">
                    <div class="user-profile" data-bs-toggle="dropdown" aria-expanded="false">
                        <div class="user-avatar"><%= initial %></div>
                        <span class="fw-semibold text-secondary"><%= user %></span>
                        <i class="bi bi-chevron-down ms-2 text-muted"></i>
                    </div>
                    <ul class="dropdown-menu dropdown-menu-end shadow border-0 mt-2">
                        <li><a class="dropdown-item py-2" href="#"><i class="bi bi-person me-2"></i> Mi Perfil</a></li>
                        <li><hr class="dropdown-divider"></li>
                        <li><a class="dropdown-item text-danger py-2" href="Controlador?accion=Salir"><i class="bi bi-box-arrow-right me-2"></i> Cerrar Sesión</a></li>
                    </ul>
                </div>
            </nav>

            <div class="container-fluid p-4">
                <div class="card shadow-sm border-0 rounded-3">
                    <div class="card-body p-4">
                        
                        <div class="table-responsive">
                            <table id="directorioTable" class="table table-hover align-middle table-custom">
                                <thead>
                                    <tr>
                                        <th class="text-center">Foto</th>
                                        <th>Documento</th>
                                        <th>Nombres Completos</th>
                                        <th>Cargo / Rol</th>
                                        <th>Celular</th>
                                        <th class="text-center">Acciones</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%
                                        if(lista != null) {
                                            for(Personal p : lista) {
                                                String primerLetra = p.getNombres().substring(0,1).toUpperCase();
                                                String nombreCompleto = p.getApellidos().toUpperCase() + ", " + p.getNombres();
                                    %>
                                    <tr>
                                        <td class="text-center">
                                            <% if (p.getFoto_perfil() != null && !p.getFoto_perfil().isEmpty()) { %>
                                                <img src="<%= p.getFoto_perfil() %>" alt="Avatar" class="avatar-circle shadow-sm">
                                            <% } else { %>
                                                <div class="avatar-placeholder shadow-sm mx-auto"><%= primerLetra %></div>
                                            <% } %>
                                        </td>
                                        <td>
                                            <span class="text-muted small fw-bold"><%= p.getTipo_doc() %></span><br>
                                            <span class="fw-semibold"><%= p.getNro_doc() %></span>
                                        </td>
                                        <td class="fw-bold text-dark"><%= nombreCompleto %></td>
                                        <td><span class="badge bg-inen"><%= p.getCargo() %></span></td>
                                        <td>
                                            <% if(p.getCelular() != null && !p.getCelular().isEmpty()){ %>
                                                <i class="bi bi-telephone-fill text-muted me-1"></i> <%= p.getCelular() %>
                                            <% } else { %>
                                                <span class="text-muted fst-italic">No registrado</span>
                                            <% } %>
                                        </td>
                                        <td class="text-center">
                                            <button class="btn btn-sm btn-outline-primary fw-semibold" data-bs-toggle="modal" data-bs-target="#fichaModal<%= p.getId_personal() %>" title="Ver Perfil Completo">
                                                <i class="bi bi-eye"></i> Ver Ficha
                                            </button>
                                        </td>
                                    </tr>
                                    
                                    <!-- Modal de Ficha -->
                                    <div class="modal fade" id="fichaModal<%= p.getId_personal() %>" tabindex="-1" aria-hidden="true">
                                      <div class="modal-dialog modal-dialog-centered">
                                        <div class="modal-content border-0 shadow">
                                          <div class="modal-header bg-inen text-white">
                                            <h5 class="modal-title"><i class="bi bi-person-badge"></i> Ficha Institucional</h5>
                                            <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                                          </div>
                                          <div class="modal-body text-center p-4">
                                              <!-- Foto Modal -->
                                              <div class="mb-3">
                                                  <% if (p.getFoto_perfil() != null && !p.getFoto_perfil().isEmpty()) { %>
                                                      <img src="<%= p.getFoto_perfil() %>" alt="Avatar" class="avatar-circle shadow" style="width: 100px; height: 100px;">
                                                  <% } else { %>
                                                      <div class="avatar-placeholder shadow mx-auto" style="width: 100px; height: 100px; font-size: 2.5rem;"><%= primerLetra %></div>
                                                  <% } %>
                                              </div>
                                              
                                              <h4 class="fw-bold text-dark mb-0"><%= nombreCompleto %></h4>
                                              <p class="text-primary fw-semibold mb-3"><%= p.getCargo() %></p>
                                              
                                              <ul class="list-group list-group-flush text-start">
                                                  <li class="list-group-item"><strong>Documento:</strong> <%= p.getTipo_doc() %> <%= p.getNro_doc() %></li>
                                                  <li class="list-group-item"><strong>Celular:</strong> <%= (p.getCelular() != null && !p.getCelular().isEmpty()) ? p.getCelular() : "No registrado" %></li>
                                                  <li class="list-group-item"><strong>Correo:</strong> <%= (p.getCorreo() != null && !p.getCorreo().isEmpty()) ? p.getCorreo() : "No registrado" %></li>
                                                  <li class="list-group-item"><strong>Fecha Nacimiento:</strong> <%= p.getFecha_nac() %></li>
                                                  <li class="list-group-item"><strong>Estado en SIGPE:</strong> <span class="badge bg-success"><i class="bi bi-check-circle"></i> ACTIVO</span></li>
                                              </ul>
                                          </div>
                                          <div class="modal-footer bg-light">
                                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cerrar</button>
                                            <button type="button" class="btn btn-primary-inen" onclick="window.print()"><i class="bi bi-printer"></i> Imprimir Ficha</button>
                                          </div>
                                        </div>
                                      </div>
                                    </div>
                                    <%
                                            }
                                        }
                                    %>
                                </tbody>
                            </table>
                        </div>
                        
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Scripts -->
    <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.datatables.net/1.13.6/js/jquery.dataTables.min.js"></script>
    <script src="https://cdn.datatables.net/1.13.6/js/dataTables.bootstrap5.min.js"></script>
    <script>
        $(document).ready(function() {
            $('#directorioTable').DataTable({
                "language": {
                    "url": "//cdn.datatables.net/plug-ins/1.13.6/i18n/es-ES.json"
                },
                "pageLength": 10,
                "ordering": true,
                "info": true
            });
        });
    </script>
</body>
</html>
