<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    if(session.getAttribute("username") == null) {
        response.sendRedirect("index.jsp");
        return;
    }
    // Opcional: verificar si tiene id_personal y rol.
    Object id_personal = session.getAttribute("id_personal");
    int idRol = 0;
    if(session.getAttribute("id_rol") != null) {
        idRol = (Integer) session.getAttribute("id_rol");
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <title>Completar Perfil - SIGPE-INEN</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link rel="stylesheet" href="css/estilos.css">
    <style>
        .camera-container {
            position: relative;
            width: 320px;
            height: 240px;
            background: #e9ecef;
            border-radius: 8px;
            overflow: hidden;
            margin: 0 auto;
            border: 2px solid var(--inen-dark-blue);
        }
        #videoElement {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transform: scaleX(-1);
        }
        .silhouette-overlay {
            position: absolute;
            top: 0; left: 0; width: 100%; height: 100%;
            background-image: url('data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 320 240"><path d="M160 30 C120 30 120 90 160 90 C200 90 200 30 160 30 Z M100 240 C100 150 220 150 220 240" fill="none" stroke="rgba(255,255,255,0.7)" stroke-width="4" stroke-dasharray="10,5"/></svg>');
            pointer-events: none;
            z-index: 10;
        }
        #canvasElement { display: none; width: 320px; height: 240px; }
        #photoPreview { display: none; width: 320px; height: 240px; object-fit: cover; border-radius: 8px; margin: 0 auto; border: 2px solid #28a745; }
    </style>
</head>
<body class="bg-light">

    <nav class="navbar navbar-dark bg-inen shadow-sm">
        <div class="container">
            <a class="navbar-brand fw-bold" href="#">SIGPE-INEN - Ficha de Personal</a>
            <span class="text-white"><i class="bi bi-person-circle"></i> <%= session.getAttribute("username") %></span>
        </div>
    </nav>

    <div class="container my-5">
        
        <% if(request.getAttribute("error") != null) { %>
            <div class="alert alert-danger fw-bold shadow-sm mb-4"><i class="bi bi-exclamation-triangle"></i> <%= request.getAttribute("error") %></div>
        <% } %>

        <div class="row justify-content-center">
            <div class="col-lg-10">
                <div class="card shadow-lg border-0 rounded-3">
                    <div class="card-header bg-white text-center py-4 border-bottom-0">
                        <h3 class="fw-bold text-dark mb-1">¡Bienvenido a SIGPE-INEN!</h3>
                        <p class="text-muted mb-0">Antes de ingresar al sistema, es obligatorio completar su perfil profesional e institucional.</p>
                    </div>
                    <div class="card-body p-5 pt-2">
                        <form action="Controlador" method="POST" id="formPerfil">
                            <input type="hidden" name="accion" value="GuardarPerfilCompleto">
                            <input type="hidden" name="id_personal" value="<%= id_personal %>">
                            <input type="hidden" name="fotoBase64" id="fotoBase64" value="">

                            <!-- SECCION 1: FOTO DE PERFIL -->
                            <h5 class="text-primary border-bottom pb-2 mb-4"><i class="bi bi-camera"></i> 1. Fotografía Institucional</h5>
                            <div class="row mb-4">
                                <div class="col-md-12 text-center">
                                    <p class="text-secondary small">Tómese una foto con la cámara (use la silueta guía) o suba un archivo de imagen formal.</p>
                                    
                                    <!-- Opciones de Foto -->
                                    <ul class="nav nav-pills justify-content-center mb-3" id="pills-tab" role="tablist">
                                        <li class="nav-item" role="presentation">
                                            <button class="nav-link active" id="pills-camera-tab" data-bs-toggle="pill" data-bs-target="#pills-camera" type="button" role="tab"><i class="bi bi-camera-video"></i> Usar Cámara</button>
                                        </li>
                                        <li class="nav-item" role="presentation">
                                            <button class="nav-link" id="pills-upload-tab" data-bs-toggle="pill" data-bs-target="#pills-upload" type="button" role="tab"><i class="bi bi-upload"></i> Subir Archivo</button>
                                        </li>
                                    </ul>

                                    <div class="tab-content" id="pills-tabContent">
                                        <!-- Tab Cámara -->
                                        <div class="tab-pane fade show active" id="pills-camera" role="tabpanel">
                                            <div id="cameraWrapper">
                                                <div class="camera-container mb-3">
                                                    <video id="videoElement" autoplay playsinline></video>
                                                    <div class="silhouette-overlay"></div>
                                                </div>
                                                <button type="button" class="btn btn-primary-inen" id="btnCapturar">
                                                    <i class="bi bi-camera-fill"></i> Tomar Fotografía
                                                </button>
                                            </div>
                                        </div>
                                        <!-- Tab Archivo -->
                                        <div class="tab-pane fade" id="pills-upload" role="tabpanel">
                                            <div class="d-flex justify-content-center">
                                                <div class="mb-3" style="max-width: 400px; width: 100%;">
                                                    <input class="form-control" type="file" id="fileUpload" accept="image/png, image/jpeg, image/jpg">
                                                </div>
                                            </div>
                                        </div>
                                    </div>

                                    <!-- Preview Comun -->
                                    <canvas id="canvasElement"></canvas>
                                    <img id="photoPreview" alt="Tu Foto" class="mt-3">
                                    <br>
                                    <button type="button" class="btn btn-outline-danger mt-3" id="btnReintentar" style="display: none;">
                                        <i class="bi bi-arrow-counterclockwise"></i> Cambiar Foto
                                    </button>
                                </div>
                            </div>

                            <!-- SECCION 2: DATOS PERSONALES -->
                            <h5 class="text-primary border-bottom pb-2 mb-4 mt-5"><i class="bi bi-person-lines-fill"></i> 2. Datos Personales Complementarios</h5>
                            <div class="row g-3 mb-4">
                                <div class="col-md-4">
                                    <label class="form-label">Género</label>
                                    <select class="form-select" name="cbGenero" required>
                                        <option value="" selected disabled>Seleccione...</option>
                                        <option value="M">Masculino</option>
                                        <option value="F">Femenino</option>
                                    </select>
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label">Celular de Emergencia</label>
                                    <input type="text" class="form-control" name="txtCelEmergencia" required>
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label">Talla Chaqueta / Pantalón</label>
                                    <div class="input-group">
                                        <input type="text" class="form-control" placeholder="Ej: S, M" name="txtTallaChaqueta">
                                        <span class="input-group-text">/</span>
                                        <input type="text" class="form-control" placeholder="Ej: S, M" name="txtTallaPantalon">
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label">Dirección Actual</label>
                                    <input type="text" class="form-control" name="txtDireccion" required>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label">Distrito</label>
                                    <input type="text" class="form-control" name="txtDistrito" required>
                                </div>
                            </div>

                            <!-- SECCION 3: DATOS ACADEMICOS -->
                            <% if (idRol != 1) { // Si NO es administrativo, pedir datos academicos %>
                            <h5 class="text-primary border-bottom pb-2 mb-4 mt-5"><i class="bi bi-mortarboard-fill"></i> 3. Datos Académicos</h5>
                            <div class="row g-3 mb-4">
                                <div class="col-md-3">
                                    <label class="form-label">Nro. Colegiatura (CEP/CMP)</label>
                                    <input type="text" class="form-control" name="txtNroCep" required>
                                </div>
                                <div class="col-md-3">
                                    <label class="form-label">Grado Académico</label>
                                    <select class="form-select" name="cbGrado" required>
                                        <option value="BACHILLER">Bachiller</option>
                                        <option value="LICENCIADO" selected>Licenciado(a)</option>
                                        <option value="MAGISTER">Magíster</option>
                                        <option value="DOCTOR">Doctor</option>
                                    </select>
                                </div>
                                <div class="col-md-3">
                                    <label class="form-label">Especialidad</label>
                                    <input type="text" class="form-control" name="txtEspecialidad" placeholder="Ej: Cuidados Intensivos">
                                </div>
                                <div class="col-md-3">
                                    <label class="form-label">Estado Especialidad</label>
                                    <select class="form-select" name="cbEstadoEsp">
                                        <option value="ESTUDIANDO">Estudiando</option>
                                        <option value="EGRESADO">Egresado</option>
                                        <option value="TITULADO" selected>Titulado</option>
                                    </select>
                                </div>
                            </div>
                            <% } else { %>
                                <!-- Campos ocultos vacíos para administrativos para evitar NullPointer -->
                                <input type="hidden" name="txtNroCep" value="">
                                <input type="hidden" name="cbGrado" value="">
                                <input type="hidden" name="txtEspecialidad" value="">
                                <input type="hidden" name="cbEstadoEsp" value="">
                            <% } %>

                            <!-- SECCION 4: DATOS LABORALES -->
                            <h5 class="text-primary border-bottom pb-2 mb-4 mt-5"><i class="bi bi-briefcase-fill"></i> <%= (idRol != 1) ? "4" : "3" %>. Datos Laborales</h5>
                            <div class="row g-3 mb-5">
                                <div class="col-md-4">
                                    <label class="form-label">Cargo Institucional</label>
                                    <select class="form-select" name="cbCargo" required>
                                        <% if (idRol == 1) { %>
                                            <option value="ADMINISTRATIVO" selected>Administrativo</option>
                                        <% } else { %>
                                            <option value="ENFERMERO" selected>Enfermero(a)</option>
                                            <option value="ENFERMERO_ESPECIALISTA">Enfermero(a) Especialista</option>
                                            <option value="TECNICO">Técnico(a) de Enfermería</option>
                                        <% } %>
                                    </select>
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label">Condición Laboral</label>
                                    <select class="form-select" name="cbCondicion" required>
                                        <option value="CAS" selected>CAS</option>
                                        <option value="NOMBRADO">Nombrado</option>
                                        <option value="TERCERO">Tercero</option>
                                    </select>
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label">Fecha de Ingreso al INEN</label>
                                    <input type="date" class="form-control" name="txtFechaIngreso" required>
                                </div>
                            </div>

                            <div class="d-grid gap-2 d-md-flex justify-content-md-end">
                                <button type="submit" class="btn btn-success btn-lg px-5" id="btnFinalizar" disabled>
                                    <i class="bi bi-save2"></i> Guardar y Entrar al Sistema
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Scripts para Camara Web -->
    <script>
        const video = document.getElementById('videoElement');
        const canvas = document.getElementById('canvasElement');
        const photoPreview = document.getElementById('photoPreview');
        const cameraWrapper = document.getElementById('cameraWrapper');
        const btnCapturar = document.getElementById('btnCapturar');
        const btnReintentar = document.getElementById('btnReintentar');
        const fotoBase64 = document.getElementById('fotoBase64');
        const btnFinalizar = document.getElementById('btnFinalizar');
        const fileUpload = document.getElementById('fileUpload');
        const tabContent = document.getElementById('pills-tabContent');
        let stream;

        // Iniciar camara
        async function initCamera() {
            try {
                stream = await navigator.mediaDevices.getUserMedia({ video: true });
                video.srcObject = stream;
            } catch (err) {
                console.error("Error accediendo a la camara: ", err);
            }
        }
        
        initCamera();

        // Procesar subida de archivo
        fileUpload.addEventListener('change', function(e) {
            const file = e.target.files[0];
            if (file) {
                const reader = new FileReader();
                reader.onload = function(event) {
                    const dataUrl = event.target.result;
                    fotoBase64.value = dataUrl;
                    photoPreview.src = dataUrl;
                    
                    tabContent.style.display = 'none';
                    photoPreview.style.display = 'block';
                    btnReintentar.style.display = 'inline-block';
                    btnFinalizar.disabled = false;
                };
                reader.readAsDataURL(file);
            }
        });

        // Capturar Foto
        btnCapturar.addEventListener('click', () => {
            const context = canvas.getContext('2d');
            context.drawImage(video, 0, 0, canvas.width, canvas.height);
            
            // Obtener Base64
            const dataUrl = canvas.toDataURL('image/jpeg', 0.8);
            fotoBase64.value = dataUrl;
            
            // Mostrar Preview
            photoPreview.src = dataUrl;
            photoPreview.style.display = 'block';
            tabContent.style.display = 'none';
            btnReintentar.style.display = 'inline-block';
            
            // Habilitar el submit
            btnFinalizar.disabled = false;
        });

        // Reintentar Foto
        btnReintentar.addEventListener('click', () => {
            photoPreview.style.display = 'none';
            tabContent.style.display = 'block';
            btnReintentar.style.display = 'none';
            fotoBase64.value = '';
            fileUpload.value = ''; // Resetear file input
            btnFinalizar.disabled = true;
        });
    </script>

</body>
</html>
