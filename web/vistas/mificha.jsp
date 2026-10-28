<%@page import="Modelo.Personal"%>
<%@page import="Modelo.Servicio"%>
<%@page import="java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    Personal p = (Personal) request.getAttribute("personal");
    if (p == null) {
        response.sendRedirect("Controlador?accion=inicio");
        return;
    }
    List<String> patologiasInen = (List<String>) request.getAttribute("patologiasInen");
    List<Servicio> servicios = (List<Servicio>) request.getAttribute("servicios");
    boolean esLicenciado = "LICENCIADO".equalsIgnoreCase(p.getGrupoOcupacional());
    String estadoHab = p.getEstadoHabilitacion() != null ? p.getEstadoHabilitacion().toUpperCase() : "HABIL";
    String msgExito = (String) request.getAttribute("mensajeExito");
    String msgError = (String) request.getAttribute("error");

    String fotoSrc = p.getFotoPerfil();
    boolean tieneFotoCustom = fotoSrc != null && !fotoSrc.trim().isEmpty() && !fotoSrc.equals("default_nurse.png");
    if (tieneFotoCustom && !fotoSrc.startsWith("http") && !fotoSrc.startsWith("data:")) {
        fotoSrc = request.getContextPath() + "/" + fotoSrc;
    }
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Mi Ficha Institucional y Autogestión — SIGPE-INEN</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css">
        <style>
            body {
                font-family: 'Inter', sans-serif;
                background-color: #f1f5f9;
            }
            .mificha-hero {
                background: linear-gradient(135deg, #002855 0%, #00458b 55%, #0284c7 100%);
                border-radius: 16px;
                padding: 1.35rem 1.6rem;
                color: #ffffff;
                display: flex;
                align-items: center;
                gap: 1.35rem;
                box-shadow: 0 10px 25px rgba(0, 40, 85, 0.18);
                margin-bottom: 1.25rem;
            }
            .mificha-avatar {
                width: 88px;
                height: 88px;
                border-radius: 14px;
                border: 3px solid #ffffff;
                background: #ffffff;
                overflow: hidden;
                display: flex;
                align-items: center;
                justify-content: center;
                flex-shrink: 0;
                box-shadow: 0 4px 12px rgba(0,0,0,0.2);
            }
            .mificha-avatar img {
                width: 100%;
                height: 100%;
                object-fit: cover;
            }
            .mificha-chip {
                background: rgba(255, 255, 255, 0.16);
                border: 1px solid rgba(255, 255, 255, 0.28);
                border-radius: 8px;
                padding: 0.25rem 0.65rem;
                font-size: 0.78rem;
                font-weight: 600;
                color: #f8fafc;
                display: inline-flex;
                align-items: center;
                gap: 0.35rem;
            }
            .card-section-inst {
                background: #ffffff;
                border: 1px solid #e2e8f0;
                border-radius: 14px;
                box-shadow: 0 4px 14px rgba(15, 23, 42, 0.04);
                margin-bottom: 1.25rem;
                overflow: hidden;
            }
            .card-section-header {
                background: #f8fafc;
                border-bottom: 1px solid #e2e8f0;
                padding: 0.85rem 1.25rem;
                display: flex;
                align-items: center;
                justify-content: space-between;
                flex-wrap: wrap;
                gap: 0.5rem;
            }
            .card-section-header h5 {
                margin: 0;
                font-size: 0.95rem;
                font-weight: 800;
                color: #003060;
                text-transform: uppercase;
                letter-spacing: 0.3px;
                display: flex;
                align-items: center;
                gap: 0.5rem;
            }
            .form-label-sm-inst {
                font-size: 0.76rem;
                font-weight: 700;
                color: #1e293b;
                margin-bottom: 0.25rem;
                text-transform: uppercase;
                letter-spacing: 0.2px;
            }
            .cep-alert-banner {
                border-radius: 12px;
                padding: 0.9rem 1.15rem;
                display: flex;
                align-items: center;
                justify-content: space-between;
                gap: 1rem;
                flex-wrap: wrap;
                margin-bottom: 1rem;
            }
            .cep-alert-banner.habil {
                background: #ecfdf5;
                border: 1.5px solid #6ee7b7;
                color: #065f46;
            }
            .cep-alert-banner.por-vencer {
                background: #fffbeb;
                border: 1.5px solid #fcd34d;
                color: #92400e;
            }
            .cep-alert-banner.no-habil {
                background: #fef2f2;
                border: 1.5px solid #fca5a5;
                color: #991b1b;
            }
        </style>
    </head>
    <body>
        <div class="d-flex">
            <jsp:include page="menu_lateral.jsp">
                <jsp:param name="page" value="mificha" />
            </jsp:include>

            <main class="flex-grow-1 p-4" style="min-height: 100vh; max-width: 100%; overflow-x: hidden;">
                <div class="container-fluid" style="max-width: 1180px;">

                    <% if (msgExito != null && !msgExito.isEmpty()) { %>
                    <div class="alert alert-success border-0 shadow-sm rounded-3 d-flex align-items-center gap-2 mb-3">
                        <i class="bi bi-check-circle-fill fs-5"></i>
                        <span class="fw-semibold"><%= msgExito %></span>
                    </div>
                    <% } %>

                    <% if (msgError != null && !msgError.isEmpty()) { %>
                    <div class="alert alert-danger border-0 shadow-sm rounded-3 d-flex align-items-center gap-2 mb-3">
                        <i class="bi bi-exclamation-triangle-fill fs-5"></i>
                        <span class="fw-semibold"><%= msgError %></span>
                    </div>
                    <% } %>

                    <!-- CABECERA INSTITUCIONAL DEL PERFIL -->
                    <div class="mificha-hero">
                        <div class="mificha-avatar">
                            <% if (tieneFotoCustom) { %>
                            <img src="<%= fotoSrc %>" alt="Foto Carnet" onerror="this.style.display='none'; this.nextElementSibling.style.display='block';">
                            <i class="bi bi-person-badge text-secondary fs-1" style="display:none;"></i>
                            <% } else { %>
                            <i class="bi bi-person-badge text-secondary fs-1"></i>
                            <% } %>
                        </div>
                        <div class="flex-grow-1">
                            <div class="d-flex align-items-center gap-2 flex-wrap mb-1">
                                <h4 class="fw-bold mb-0 text-white"><%= p.getNombreCompletoApellidosNombres() %></h4>
                                <span class="badge bg-info text-dark fw-bold px-2 py-1"><%= p.getCargo() %></span>
                                <span class="badge bg-light text-primary fw-bold px-2 py-1">GRUPO: <%= p.getGrupoOcupacional() %></span>
                            </div>
                            <div class="d-flex flex-wrap gap-2 mt-2">
                                <span class="mificha-chip"><i class="bi bi-card-heading"></i> <%= p.getTipoDocumento() %>: <%= p.getDni() %></span>
                                <span class="mificha-chip"><i class="bi bi-file-earmark-medical"></i> Contrato: <%= p.getRegimen() %></span>
                                <span class="mificha-chip"><i class="bi bi-fingerprint"></i> Cód. Marcaje: <%= "0000".equals(p.getCodigoMarcaje()) ? "0000 (No aplica - Tercero)" : p.getCodigoMarcaje() %></span>
                                <span class="mificha-chip"><i class="bi bi-mortarboard"></i> <%= p.getGradoAcademico() %> — <%= p.getCarrera() %></span>
                            </div>
                        </div>
                    </div>

                    <!-- ========================================================================= -->
                    <!-- SECCIÓN 1 (SOLO LICENCIADOS): AUTOGESTIÓN DE HABILITACIÓN PROFESIONAL CEP -->
                    <!-- ========================================================================= -->
                    <% if (esLicenciado) { %>
                    <div class="card-section-inst">
                        <div class="card-section-header">
                            <h5><i class="bi bi-shield-check text-primary"></i> 1. Autogestión de Constancia de Habilitación Profesional (CEP)</h5>
                            <span class="badge bg-primary-subtle text-primary border border-primary-subtle">Exclusivo Licenciados en Enfermería</span>
                        </div>
                        <div class="p-3 p-md-4">
                            <% if ("NO HABIL".equals(estadoHab)) { %>
                            <div class="cep-alert-banner no-habil">
                                <div class="d-flex align-items-center gap-3">
                                    <i class="bi bi-exclamation-octagon-fill fs-3"></i>
                                    <div>
                                        <div class="fw-bold">¡HABILITACIÓN PROFESIONAL CEP VENCIDA / NO HÁBIL!</div>
                                        <div class="small">Su habilitación registró vencimiento el <strong><%= p.getVigenciaHabilitacion() != null && !p.getVigenciaHabilitacion().isEmpty() ? p.getVigenciaHabilitacion() : "Sin fecha" %></strong>. Adjunte su nueva Constancia CEP en PDF y actualice la fecha de vigencia.</div>
                                    </div>
                                </div>
                                <span class="badge bg-danger px-3 py-2">NO HÁBIL</span>
                            </div>
                            <% } else if ("POR VENCER".equals(estadoHab)) { %>
                            <div class="cep-alert-banner por-vencer">
                                <div class="d-flex align-items-center gap-3">
                                    <i class="bi bi-clock-history fs-3"></i>
                                    <div>
                                        <div class="fw-bold">¡ATENCIÓN! Su Habilitación CEP está próxima a vencer (<%= p.getDiasParaVencimientoCep() %> días restantes)</div>
                                        <div class="small">Vence el <strong><%= p.getVigenciaHabilitacion() %></strong>. Puede renovar y subir su nueva constancia PDF desde este panel en cualquier momento.</div>
                                    </div>
                                </div>
                                <span class="badge bg-warning text-dark px-3 py-2">POR VENCER</span>
                            </div>
                            <% } else { %>
                            <div class="cep-alert-banner habil">
                                <div class="d-flex align-items-center gap-3">
                                    <i class="bi bi-patch-check-fill fs-3"></i>
                                    <div>
                                        <div class="fw-bold">Habilitación Profesional CEP Vigente y Verificada</div>
                                        <div class="small">Colegiatura N.° <strong><%= p.getColegiaturaCep() %></strong> &bull; Vigente hasta: <strong><%= p.getVigenciaHabilitacion() != null && !p.getVigenciaHabilitacion().isEmpty() ? p.getVigenciaHabilitacion() : "Registrado" %></strong></div>
                                    </div>
                                </div>
                                <span class="badge bg-success px-3 py-2">HÁBIL</span>
                            </div>
                            <% } %>

                            <form action="Controlador" method="POST" enctype="multipart/form-data" class="row g-3 align-items-end">
                                <input type="hidden" name="accion" value="renovarcolegiatura">
                                <div class="col-md-3">
                                    <label class="form-label-sm-inst">N.° de Colegiatura CEP (6 dígitos)</label>
                                    <input type="text" name="txtColegiaturaCep" class="form-control form-control-sm fw-bold" value="<%= p.getColegiaturaCep() %>" maxlength="6" required onblur="if(this.value.length===5) this.value='0'+this.value;">
                                </div>
                                <div class="col-md-3">
                                    <label class="form-label-sm-inst">Nueva Fecha Vigente Hasta *</label>
                                    <input type="date" name="txtVigenciaHab" class="form-control form-control-sm fw-semibold" value="<%= p.getVigenciaHabilitacion() %>" required>
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label-sm-inst">Subir Nueva Constancia de Habilitación CEP (PDF)</label>
                                    <input type="file" name="fileHabilitacion" accept="application/pdf" class="form-control form-control-sm">
                                </div>
                                <div class="col-md-2 d-grid">
                                    <button type="submit" class="btn btn-sm btn-primary fw-bold py-2">
                                        <i class="bi bi-cloud-upload-fill me-1"></i> Actualizar CEP
                                    </button>
                                </div>
                            </form>
                        </div>
                    </div>
                    <% } %>

                    <!-- ========================================================================= -->
                    <!-- SECCIÓN 2: FICHA COMPLEMENTARIA (BIENESTAR, SALUD OCUPACIONAL Y LOCKER)   -->
                    <!-- ========================================================================= -->
                    <form action="Controlador" method="POST">
                        <input type="hidden" name="accion" value="actualizarcomplementaria">

                        <!-- BLOQUE A: CONTACTO, DOMICILIO E IDIOMAS -->
                        <div class="card-section-inst">
                            <div class="card-section-header">
                                <h5><i class="bi bi-telephone-forward-fill text-primary"></i> Datos de Contacto, Domicilio e Idiomas</h5>
                                <span class="text-muted small">Actualización directa en su cuenta</span>
                            </div>
                            <div class="p-3 p-md-4">
                                <div class="row g-3">
                                    <div class="col-md-3">
                                        <label class="form-label-sm-inst">Celular Personal (9 dígitos) *</label>
                                        <input type="text" name="txtCelPersonal" class="form-control form-control-sm" value="<%= p.getCelularPersonal() %>" maxlength="9" required oninput="this.value=this.value.replace(/[^0-9]/g,'')">
                                    </div>
                                    <div class="col-md-3">
                                        <label class="form-label-sm-inst">Celular de Emergencia (Familiar) *</label>
                                        <input type="text" name="txtCelEmergencia" class="form-control form-control-sm" value="<%= p.getCelularEmergencia() %>" maxlength="9" required oninput="this.value=this.value.replace(/[^0-9]/g,'')">
                                    </div>
                                    <div class="col-md-3">
                                        <label class="form-label-sm-inst">¿Celular Institucional?</label>
                                        <% boolean tieneInst = p.getCelularInstitucional() != null && !p.getCelularInstitucional().equals("000000000") && !p.getCelularInstitucional().contains("NO CUENTA"); %>
                                        <select name="txtTieneCelInst" id="selTieneCelInstFicha" class="form-select form-select-sm" onchange="toggleCelInstFicha()">
                                            <option value="NO" <%= !tieneInst ? "selected" : "" %>>NO (000000000)</option>
                                            <option value="SI" <%= tieneInst ? "selected" : "" %>>SÍ (SUPERVISORAS / JEFATURA)</option>
                                        </select>
                                    </div>
                                    <div class="col-md-3">
                                        <label class="form-label-sm-inst">N.° Celular Institucional</label>
                                        <input type="text" name="txtCelInstitucional" id="inpCelInstFicha" class="form-control form-control-sm" value="<%= tieneInst ? p.getCelularInstitucional() : "000000000" %>" maxlength="9" <%= !tieneInst ? "readonly" : "" %>>
                                    </div>
                                    <div class="col-md-4">
                                        <label class="form-label-sm-inst">Correo Electrónico *</label>
                                        <input type="email" name="txtCorreo" class="form-control form-control-sm" value="<%= p.getCorreo() %>" required>
                                    </div>
                                    <div class="col-md-3">
                                        <label class="form-label-sm-inst">Distrito de Residencia *</label>
                                        <input type="text" name="cboDistrito" class="form-control form-control-sm" value="<%= p.getDistrito() %>" style="text-transform:uppercase;" oninput="this.value=this.value.toUpperCase()" required>
                                    </div>
                                    <div class="col-md-5">
                                        <label class="form-label-sm-inst">Dirección Actual (En Mayúsculas) *</label>
                                        <input type="text" name="txtDireccion" class="form-control form-control-sm" value="<%= p.getDireccion() %>" style="text-transform:uppercase;" oninput="this.value=this.value.toUpperCase()" required>
                                    </div>
                                    <div class="col-md-12">
                                        <label class="form-label-sm-inst">Idiomas y Nivel (Ej. ESPAÑOL (NATIVO), QUECHUA (INTERMEDIO), INGLES (BASICO))</label>
                                        <input type="text" name="txtIdiomas" class="form-control form-control-sm" value="<%= p.getIdiomas() %>" style="text-transform:uppercase;" oninput="this.value=this.value.toUpperCase()">
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- BLOQUE B: INFORMACIÓN COMPLEMENTARIA (ESTADO CIVIL, HIJOS Y TALLAS DE UNIFORME) -->
                        <div class="card-section-inst">
                            <div class="card-section-header">
                                <h5><i class="bi bi-person-heart text-primary"></i> Información Complementaria: Datos Familiares y Tallas de Uniforme</h5>
                                <span class="badge bg-secondary-subtle text-secondary border">Información Complementaria de Perfil</span>
                            </div>
                            <div class="p-3 p-md-4">
                                <div class="row g-3">
                                    <div class="col-md-3">
                                        <label class="form-label-sm-inst">Estado Civil</label>
                                        <select name="cboEstadoCivil" class="form-select form-select-sm">
                                            <% String ec = p.getEstadoCivil() != null ? p.getEstadoCivil() : "SOLTERO(A)"; %>
                                            <option value="SOLTERO(A)" <%= "SOLTERO(A)".equals(ec) ? "selected" : "" %>>SOLTERO(A)</option>
                                            <option value="CASADO(A)" <%= "CASADO(A)".equals(ec) ? "selected" : "" %>>CASADO(A)</option>
                                            <option value="CONVIVIENTE" <%= "CONVIVIENTE".equals(ec) ? "selected" : "" %>>CONVIVIENTE</option>
                                            <option value="DIVORCIADO(A)" <%= "DIVORCIADO(A)".equals(ec) ? "selected" : "" %>>DIVORCIADO(A)</option>
                                            <option value="VIUDO(A)" <%= "VIUDO(A)".equals(ec) ? "selected" : "" %>>VIUDO(A)</option>
                                        </select>
                                    </div>
                                    <div class="col-md-3">
                                        <label class="form-label-sm-inst">N.° de Hijos</label>
                                        <input type="number" name="txtNumeroHijos" class="form-control form-control-sm" min="0" max="15" value="<%= p.getNumeroHijos() %>">
                                    </div>
                                    <div class="col-md-3">
                                        <label class="form-label-sm-inst">Talla de Chompa o Chaqueta</label>
                                        <select name="cboTallaChaqueta" class="form-select form-select-sm">
                                            <% String tc = p.getTallaChaqueta() != null ? p.getTallaChaqueta() : "M"; %>
                                            <option value="XS" <%= "XS".equals(tc) ? "selected" : "" %>>XS</option>
                                            <option value="S" <%= "S".equals(tc) ? "selected" : "" %>>S</option>
                                            <option value="M" <%= "M".equals(tc) || "POR COMPLETAR".equals(tc) ? "selected" : "" %>>M</option>
                                            <option value="L" <%= "L".equals(tc) ? "selected" : "" %>>L</option>
                                            <option value="XL" <%= "XL".equals(tc) ? "selected" : "" %>>XL</option>
                                            <option value="XXL" <%= "XXL".equals(tc) ? "selected" : "" %>>XXL</option>
                                        </select>
                                    </div>
                                    <div class="col-md-3">
                                        <label class="form-label-sm-inst">Talla de Pantalón</label>
                                        <select name="cboTallaPantalon" class="form-select form-select-sm">
                                            <% String tp = p.getTallaPantalon() != null ? p.getTallaPantalon() : "30"; %>
                                            <option value="26" <%= "26".equals(tp) ? "selected" : "" %>>TALLA 26</option>
                                            <option value="28" <%= "28".equals(tp) ? "selected" : "" %>>TALLA 28</option>
                                            <option value="30" <%= "30".equals(tp) || "POR COMPLETAR".equals(tp) ? "selected" : "" %>>TALLA 30</option>
                                            <option value="32" <%= "32".equals(tp) ? "selected" : "" %>>TALLA 32</option>
                                            <option value="34" <%= "34".equals(tp) ? "selected" : "" %>>TALLA 34</option>
                                            <option value="36" <%= "36".equals(tp) ? "selected" : "" %>>TALLA 36</option>
                                            <option value="38" <%= "38".equals(tp) ? "selected" : "" %>>TALLA 38</option>
                                            <option value="40" <%= "40".equals(tp) ? "selected" : "" %>>TALLA 40</option>
                                            <option value="42" <%= "42".equals(tp) ? "selected" : "" %>>TALLA 42</option>
                                        </select>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- BLOQUE C: SALUD OCUPACIONAL INEN (PERSONAL DE RIESGO Y COMORBILIDAD) -->
                        <div class="card-section-inst">
                            <div class="card-section-header">
                                <h5><i class="bi bi-heart-pulse-fill text-danger"></i> Salud Ocupacional INEN: Personal en Situación de Riesgo y Comorbilidad</h5>
                                <span class="badge bg-danger-subtle text-danger border border-danger-subtle">Validado por Salud Ocupacional INEN</span>
                            </div>
                            <div class="p-3 p-md-4">
                                <p class="text-muted small mb-3">
                                    Considera al personal <strong>mayor de 65 años</strong>, al personal con <strong>diagnóstico de comorbilidad</strong> y al <strong>personal gestante o lactante</strong> validado por Salud Ocupacional del INEN.
                                </p>
                                <% boolean esRiesgoActual = "SI".equalsIgnoreCase(p.getEsPersonalRiesgo()); %>
                                <div class="row g-3 align-items-end">
                                    <div class="col-md-4">
                                        <label class="form-label-sm-inst">¿Es considerado Personal en Situación de Riesgo por el INEN?</label>
                                        <select name="txtEsPersonalRiesgo" id="selEsPersonalRiesgo" class="form-select form-select-sm fw-bold" onchange="toggleComorbilidadInen()">
                                            <option value="NO" <%= !esRiesgoActual ? "selected" : "" %>>NO</option>
                                            <option value="SI" <%= esRiesgoActual ? "selected" : "" %>>SÍ (DETALLAR PATOLOGÍA / CONDICIÓN)</option>
                                        </select>
                                    </div>

                                    <div class="col-md-5" id="colPatologiaInen" style="<%= esRiesgoActual ? "" : "display:none;" %>">
                                        <label class="form-label-sm-inst">Diagnóstico de Comorbilidad / Condición Médica INEN *</label>
                                        <select name="cboDiagnosticoComorbilidad" id="cboDiagnosticoComorbilidad" class="form-select form-select-sm" onchange="toggleOtraComorbilidad()">
                                            <%
                                                String diagActual = p.getDiagnosticoComorbilidad() != null ? p.getDiagnosticoComorbilidad() : "NINGUNO";
                                                if (patologiasInen != null) {
                                                    for (String pat : patologiasInen) {
                                                        boolean sel = pat.equalsIgnoreCase(diagActual) || (diagActual.startsWith("OTRO:") && "OTRO".equals(pat));
                                            %>
                                            <option value="<%= pat %>" <%= sel ? "selected" : "" %>><%= pat %></option>
                                            <%      }
                                                }
                                            %>
                                        </select>
                                    </div>

                                    <div class="col-md-3" id="colOtraComorbilidad" style="<%= (esRiesgoActual && diagActual.startsWith("OTRO")) ? "" : "display:none;" %>">
                                        <label class="form-label-sm-inst">Especifique Diagnóstico (Mayúsculas)</label>
                                        <input type="text" name="txtOtraComorbilidad" id="txtOtraComorbilidad" class="form-control form-control-sm" value="<%= diagActual.startsWith("OTRO:") ? diagActual.substring(5).trim() : "" %>" placeholder="DETALLAR DIAGNÓSTICO" style="text-transform:uppercase;" oninput="this.value=this.value.toUpperCase()">
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- BLOQUE D: ASIGNACIÓN DE LOCKER EN EL INEN -->
                        <div class="card-section-inst">
                            <div class="card-section-header">
                                <h5><i class="bi bi-safe2-fill text-primary"></i> Control de Asignación de Locker en el INEN</h5>
                                <span class="badge bg-info-subtle text-info-emphasis border">Bienestar de Personal</span>
                            </div>
                            <div class="p-3 p-md-4">
                                <% boolean tieneLockerActual = "SI".equalsIgnoreCase(p.getTieneLocker()); %>
                                <div class="row g-3 align-items-end">
                                    <div class="col-md-3">
                                        <label class="form-label-sm-inst">¿Cuenta con Locker asignado?</label>
                                        <select name="txtTieneLocker" id="selTieneLocker" class="form-select form-select-sm fw-bold" onchange="toggleCamposLocker()">
                                            <option value="NO" <%= !tieneLockerActual ? "selected" : "" %>>NO CUENTA CON LOCKER</option>
                                            <option value="SI" <%= tieneLockerActual ? "selected" : "" %>>SÍ CUENTA CON LOCKER</option>
                                        </select>
                                    </div>

                                    <div class="col-md-2" id="colNumLocker" style="<%= tieneLockerActual ? "" : "display:none;" %>">
                                        <label class="form-label-sm-inst">N.° de Locker *</label>
                                        <input type="text" name="txtNumeroLocker" class="form-control form-control-sm" value="<%= !"NINGUNO".equals(p.getNumeroLocker()) ? p.getNumeroLocker() : "" %>" placeholder="Ej. L-104" style="text-transform:uppercase;" oninput="this.value=this.value.toUpperCase()">
                                    </div>

                                    <div class="col-md-3" id="colCondLocker" style="<%= tieneLockerActual ? "" : "display:none;" %>">
                                        <label class="form-label-sm-inst">Condición de Uso del Locker *</label>
                                        <select name="cboCondicionLocker" class="form-select form-select-sm">
                                            <option value="USO UNICO" <%= "USO UNICO".equalsIgnoreCase(p.getCondicionLocker()) ? "selected" : "" %>>USO ÚNICO (PERSONAL)</option>
                                            <option value="USO COMPARTIDO" <%= "USO COMPARTIDO".equalsIgnoreCase(p.getCondicionLocker()) ? "selected" : "" %>>USO COMPARTIDO</option>
                                        </select>
                                    </div>

                                    <div class="col-md-4" id="colUbicLocker" style="<%= tieneLockerActual ? "" : "display:none;" %>">
                                        <label class="form-label-sm-inst">Servicio donde se ubica el Locker *</label>
                                        <select name="cboUbicacionLocker" class="form-select form-select-sm">
                                            <option value="VESTIDORES CENTRALES ENFERMERÍA" <%= "VESTIDORES CENTRALES ENFERMERÍA".equalsIgnoreCase(p.getUbicacionLocker()) ? "selected" : "" %>>VESTIDORES CENTRALES ENFERMERÍA</option>
                                            <% if (servicios != null) {
                                                for (Servicio s : servicios) {
                                                    boolean selServ = s.getNombreServicio().equalsIgnoreCase(p.getUbicacionLocker());
                                            %>
                                            <option value="<%= s.getNombreServicio() %>" <%= selServ ? "selected" : "" %>><%= s.getNombreServicio() %></option>
                                            <%  }
                                               } %>
                                        </select>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="d-flex justify-content-end gap-2 mb-4">
                            <a href="Controlador?accion=inicio" class="btn btn-outline-secondary fw-semibold px-4">Cancelar</a>
                            <button type="submit" class="btn btn-success fw-bold px-4 shadow-sm">
                                <i class="bi bi-floppy-fill me-2"></i>Guardar Ficha Complementaria
                            </button>
                        </div>
                    </form>

                </div>
            </main>
        </div>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
        <script>
            function toggleCelInstFicha() {
                const sel = document.getElementById('selTieneCelInstFicha').value;
                const inp = document.getElementById('inpCelInstFicha');
                if (sel === 'SI') {
                    inp.readOnly = false;
                    if (inp.value === '000000000') inp.value = '';
                    inp.focus();
                } else {
                    inp.value = '000000000';
                    inp.readOnly = true;
                }
            }

            function toggleComorbilidadInen() {
                const esRiesgo = document.getElementById('selEsPersonalRiesgo').value === 'SI';
                document.getElementById('colPatologiaInen').style.display = esRiesgo ? 'block' : 'none';
                if (!esRiesgo) {
                    document.getElementById('colOtraComorbilidad').style.display = 'none';
                } else {
                    toggleOtraComorbilidad();
                }
            }

            function toggleOtraComorbilidad() {
                const pat = document.getElementById('cboDiagnosticoComorbilidad').value;
                document.getElementById('colOtraComorbilidad').style.display = (pat === 'OTRO') ? 'block' : 'none';
            }

            function toggleCamposLocker() {
                const tiene = document.getElementById('selTieneLocker').value === 'SI';
                document.getElementById('colNumLocker').style.display = tiene ? 'block' : 'none';
                document.getElementById('colCondLocker').style.display = tiene ? 'block' : 'none';
                document.getElementById('colUbicLocker').style.display = tiene ? 'block' : 'none';
            }
        </script>
    </body>
</html>
