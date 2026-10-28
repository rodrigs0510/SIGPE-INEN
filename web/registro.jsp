<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SIGPE-INEN | Registro de Personal</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Iconos Bootstrap -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <!-- Estilos Personalizados INEN -->
    <link href="css/estilos.css" rel="stylesheet">
</head>
<body>
<div class="centrar-auth">
    <div class="auth-card registro-card my-4" style="max-width: 600px;">
        <div class="logo-container mb-3">
            <img src="img/logo.png" alt="Logo INEN" style="max-width: 180px;">
        </div>
        
        <h3 class="system-title">Solicitud de Acceso</h3>
        <p class="system-subtitle mb-4">Complete sus datos básicos. Su solicitud pasará a estado PENDIENTE de aprobación por Administración.</p>

        <% if(request.getAttribute("error") != null) { %>
            <div class="alert alert-danger text-center fw-bold"><%= request.getAttribute("error") %></div>
        <% } %>
        <% if(request.getAttribute("success") != null) { %>
            <div class="alert alert-success text-center fw-bold"><%= request.getAttribute("success") %></div>
        <% } %>

        <form action="Controlador" method="POST">
            <input type="hidden" name="accion" value="Registrar">
            
            <div class="row">
                <div class="col-md-4 mb-3">
                    <label class="form-label text-secondary fw-semibold">Tipo Doc.</label>
                    <select class="form-select" name="txtTipoDoc" required>
                        <option value="DNI" selected>DNI</option>
                        <option value="CE">CE</option>
                        <option value="PASAPORTE">Pasaporte</option>
                    </select>
                </div>
                <div class="col-md-8 mb-3">
                    <label class="form-label text-secondary fw-semibold">Número de Documento</label>
                    <input type="text" class="form-control" name="txtNroDoc" required>
                </div>
            </div>

            <div class="row">
                <div class="col-md-6 mb-3">
                    <label class="form-label text-secondary fw-semibold">Nombres</label>
                    <input type="text" class="form-control" name="txtNombres" required>
                </div>
                <div class="col-md-6 mb-3">
                    <label class="form-label text-secondary fw-semibold">Apellidos</label>
                    <input type="text" class="form-control" name="txtApellidos" required>
                </div>
            </div>

            <div class="row">
                <div class="col-md-12 mb-3">
                    <label class="form-label text-secondary fw-semibold">Fecha Nacimiento</label>
                    <input type="date" class="form-control" name="txtFechaNac" required>
                </div>
            </div>
            <div class="row">
                <div class="col-md-6 mb-3">
                    <label class="form-label text-secondary fw-semibold">Celular</label>
                    <input type="text" class="form-control" name="txtCelular" required>
                </div>
                <div class="col-md-6 mb-3">
                    <label class="form-label text-secondary fw-semibold">Correo</label>
                    <input type="email" class="form-control" name="txtCorreo">
                </div>
            </div>

            <hr>
            <div class="d-flex justify-content-between">
                <a href="index.jsp" class="btn btn-light"><i class="bi bi-arrow-left me-2"></i>Volver al Login</a>
                <button type="submit" class="btn btn-primary-inen"><i class="bi bi-send-check me-2"></i>Enviar Solicitud</button>
            </div>
            
        </form>
    </div>
</div>
    <!-- Bootstrap 5 JS Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
