<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Directorio de Personal | SIGPE-INEN</title>
    <link href="css/sigpe.css?v=5" rel="stylesheet" type="text/css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        .badge-cargo {
            background-color: #004884;
            color: #ffffff;
            font-size: 0.78rem;
            font-weight: 700;
            padding: 0.25rem 0.65rem;
            border-radius: 6px;
            display: inline-block;
        }

        .badge-marcaje {
            font-family: monospace;
            font-weight: 800;
            color: #0369a1;
            background: #e0f2fe;
            padding: 0.2rem 0.5rem;
            border-radius: 6px;
            border: 1px solid #bae6fd;
        }

        .badge-cep {
            font-family: monospace;
            font-weight: 800;
            color: #004884;
            background: #f1f5f9;
            padding: 0.2rem 0.5rem;
            border-radius: 6px;
            border: 1px solid #cbd5e1;
        }

        /* Modal Ficha Completa de Personal */
        .ficha-modal-overlay {
            position: fixed;
            top: 0; left: 0; right: 0; bottom: 0;
            background: rgba(0, 24, 48, 0.65);
            backdrop-filter: blur(5px);
            z-index: 9999;
            display: none;
            align-items: center;
            justify-content: center;
            padding: 1.5rem;
        }

        .ficha-modal-card {
            background: #ffffff;
            border-radius: 20px;
            max-width: 680px;
            width: 100%;
            padding: 2.25rem;
            box-shadow: 0 25px 60px rgba(0,0,0,0.3);
            max-height: 90vh;
            overflow-y: auto;
            position: relative;
            animation: fadeIn 0.3s ease-out;
        }

        .ficha-section-block {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 1rem 1.25rem;
            margin-bottom: 1rem;
        }

        .ficha-sec-title {
            font-weight: 800;
            color: #004884;
            font-size: 0.85rem;
            margin-bottom: 0.65rem;
            display: flex;
            align-items: center;
            gap: 0.4rem;
            border-bottom: 1px solid #e2e8f0;
            padding-bottom: 0.4rem;
        }

        .ficha-row-item {
            display: flex;
            justify-content: space-between;
            padding: 0.35rem 0;
            font-size: 0.85rem;
        }
        .ficha-row-label {
            color: #64748b;
            font-weight: 600;
        }
        .ficha-row-val {
            color: #0f172a;
            font-weight: 700;
            text-align: right;
        }
    </style>
</head>
<body>
    <div class="dashboard-layout">
        <jsp:include page="menu_lateral.jsp">
            <jsp:param name="activo" value="directorio"/>
        </jsp:include>

        <!-- Área Principal de Contenido -->
        <div class="main-view-container">
            <header class="topbar-inen">
                <div style="font-size: 0.9rem; color: #64748b; font-weight: 600;">
                    <i class="fa fa-hospital" style="color: #008dd2;"></i> Instituto Nacional de Enfermedades Neoplásicas • Directorio Oficial
                </div>
                <div class="user-pill-dropdown">
                    <div style="width: 32px; height: 32px; border-radius: 50%; background: #004884; color: #ffffff; display: flex; align-items: center; justify-content: center;">
                        <i class="fa fa-user"></i>
                    </div>
                    <span>${sessionScope.nombreCompleto != null ? sessionScope.nombreCompleto : 'Personal INEN'} (${sessionScope.rol})</span>
                    <i class="fa fa-chevron-down" style="font-size: 0.75rem; color: #64748b;"></i>
                </div>
            </header>

            <main class="main-view-content">
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 2rem;">
                    <div style="display: flex; align-items: center; gap: 0.85rem;">
                        <div style="width: 46px; height: 46px; border-radius: 12px; background: linear-gradient(135deg, #004884, #008dd2); color: #ffffff; display: flex; align-items: center; justify-content: center; font-size: 1.35rem; box-shadow: 0 4px 12px rgba(0,72,132,0.25);">
                            <i class="fa fa-users"></i>
                        </div>
                        <div>
                            <h2 style="margin: 0; color: #004884; font-size: 1.55rem; font-weight: 800;">
                                Directorio Institucional de Personal
                            </h2>
                            <small style="color: #64748b; font-weight: 600;">Personal con expedientes validados y activos en el departamento</small>
                        </div>
                    </div>
                    <div style="display: flex; gap: 0.65rem; flex-wrap: wrap;">
                        <a href="Controlador?accion=exportarexcel&filtro=${filtroActual}" style="background-color: #16a34a; color: #ffffff; text-decoration: none; padding: 0.65rem 1.15rem; border-radius: 10px; font-weight: 700; font-size: 0.88rem; display: inline-flex; align-items: center; gap: 0.5rem; box-shadow: 0 4px 12px rgba(22,163,74,0.22);">
                            <i class="fa fa-file-excel"></i> Exportar Excel (Apache POI)
                        </a>
                        <a href="Controlador?accion=mificha" style="background-color: #0284c7; color: #ffffff; text-decoration: none; padding: 0.65rem 1.15rem; border-radius: 10px; font-weight: 700; font-size: 0.88rem; display: inline-flex; align-items: center; gap: 0.5rem; box-shadow: 0 4px 12px rgba(2,132,199,0.2);">
                            <i class="fa fa-user-cog"></i> Mi Ficha / Renovar CEP
                        </a>
                        <a href="Controlador?accion=registro" target="_blank" style="background-color: #004884; color: #ffffff; text-decoration: none; padding: 0.65rem 1.25rem; border-radius: 10px; font-weight: 700; font-size: 0.88rem; display: inline-flex; align-items: center; gap: 0.5rem; box-shadow: 0 4px 12px rgba(0,72,132,0.2);">
                            <i class="fa fa-user-plus"></i> Nueva Ficha de Registro
                        </a>
                    </div>
                </div>

                <!-- Alertas de Gestión de Roles / Directorio -->
                <c:if test="${not empty mensajeExito}">
                    <div style="background: #dcfce7; border: 1.5px solid #86efac; color: #166534; padding: 0.9rem 1.25rem; border-radius: 12px; margin-bottom: 1.25rem; font-weight: 700; display: flex; align-items: center; gap: 0.6rem;">
                        <i class="fa fa-check-circle" style="font-size: 1.2rem;"></i>
                        <span>${mensajeExito}</span>
                    </div>
                </c:if>
                <c:if test="${not empty error}">
                    <div style="background: #fee2e2; border: 1.5px solid #fca5a5; color: #991b1b; padding: 0.9rem 1.25rem; border-radius: 12px; margin-bottom: 1.25rem; font-weight: 700; display: flex; align-items: center; gap: 0.6rem;">
                        <i class="fa fa-exclamation-circle" style="font-size: 1.2rem;"></i>
                        <span>${error}</span>
                    </div>
                </c:if>

                <!-- Resumen por los 3 Grupos Ocupacionales del Departamento de Enfermería (Google Guava Multimap) -->
                <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 1rem; margin-bottom: 1.35rem;">
                    <div style="background: #ffffff; border: 1px solid #bfdbfe; border-left: 5px solid #004884; border-radius: 12px; padding: 0.95rem 1.2rem; display: flex; justify-content: space-between; align-items: center;">
                        <div>
                            <div style="font-size: 0.75rem; font-weight: 800; color: #64748b; text-transform: uppercase;">1. Licenciados(as) en Enfermería</div>
                            <div style="font-size: 0.78rem; color: #0284c7; font-weight: 600;">Enfermera/o y Especialistas</div>
                        </div>
                        <span style="font-size: 1.55rem; font-weight: 900; color: #004884;">${totalGrupoLicenciado != null ? totalGrupoLicenciado : 0}</span>
                    </div>
                    <div style="background: #ffffff; border: 1px solid #bae6fd; border-left: 5px solid #0284c7; border-radius: 12px; padding: 0.95rem 1.2rem; display: flex; justify-content: space-between; align-items: center;">
                        <div>
                            <div style="font-size: 0.75rem; font-weight: 800; color: #64748b; text-transform: uppercase;">2. Técnicos(as) en Enfermería</div>
                            <div style="font-size: 0.78rem; color: #0369a1; font-weight: 600;">Personal Técnico Asistencial</div>
                        </div>
                        <span style="font-size: 1.55rem; font-weight: 900; color: #0284c7;">${totalGrupoTecnico != null ? totalGrupoTecnico : 0}</span>
                    </div>
                    <div style="background: #ffffff; border: 1px solid #bbf7d0; border-left: 5px solid #16a34a; border-radius: 12px; padding: 0.95rem 1.2rem; display: flex; justify-content: space-between; align-items: center;">
                        <div>
                            <div style="font-size: 0.75rem; font-weight: 800; color: #64748b; text-transform: uppercase;">3. Personal Administrativo</div>
                            <div style="font-size: 0.78rem; color: #15803d; font-weight: 600;">Gestión y Soporte del Departamento</div>
                        </div>
                        <span style="font-size: 1.55rem; font-weight: 900; color: #16a34a;">${totalGrupoAdministrativo != null ? totalGrupoAdministrativo : 0}</span>
                    </div>
                </div>

                <!-- Barra de Búsqueda y Filtros Rápidos -->
                <div style="background: #ffffff; border-radius: 14px; border: 1px solid #e2e8f0; padding: 1.25rem; margin-bottom: 1.5rem; box-shadow: 0 4px 15px rgba(0,0,0,0.02);">
                    <form action="Controlador" method="GET" style="display: flex; gap: 0.75rem; align-items: center; flex-wrap: wrap;">
                        <input type="hidden" name="accion" value="directorio">
                        <div style="flex: 1; min-width: 280px; position: relative;">
                            <i class="fa fa-search" style="position: absolute; left: 14px; top: 50%; transform: translateY(-50%); color: #64748b;"></i>
                            <input type="text" name="filtro" value="${filtroActual}" placeholder="Buscar por Nombre, DNI, Cargo, Nivel o Servicio..." style="width: 100%; height: 44px; border-radius: 8px; border: 1.5px solid #cbd5e1; padding-left: 2.5rem; padding-right: 1rem; font-size: 0.9rem; outline: none;">
                        </div>
                        <button type="submit" style="background-color: #008dd2; color: #ffffff; border: none; border-radius: 8px; padding: 0 1.5rem; height: 44px; font-weight: 700; font-size: 0.9rem; cursor: pointer; display: inline-flex; align-items: center; gap: 0.4rem;">
                            <i class="fa fa-filter"></i> Filtrar
                        </button>
                        <a href="Controlador?accion=directorio" style="background-color: #f1f5f9; color: #475569; text-decoration: none; border-radius: 8px; padding: 0 1.25rem; height: 44px; font-weight: 600; font-size: 0.9rem; display: flex; align-items: center;">
                            Limpiar
                        </a>
                    </form>
                </div>

                <!-- Tabla de Personal Aprobado -->
                <div style="background: #ffffff; border-radius: 16px; border: 1px solid #e2e8f0; padding: 1.75rem; box-shadow: 0 4px 20px rgba(0,0,0,0.03);">
                    <div style="overflow-x: auto;">
                        <table style="width: 100%; border-collapse: collapse; text-align: left; font-size: 0.88rem;">
                            <thead>
                                <tr style="border-bottom: 1.5px solid #e2e8f0; color: #64748b; font-size: 0.8rem; font-weight: 700; text-transform: uppercase; letter-spacing: 0.5px;">
                                    <th style="padding: 0.75rem 0.5rem;">ID</th>
                                    <th style="padding: 0.75rem 0.5rem;">Documento</th>
                                    <th style="padding: 0.75rem 0.5rem;">Colaborador</th>
                                    <th style="padding: 0.75rem 0.5rem;">Cargo y Nivel / Rol</th>
                                    <th style="padding: 0.75rem 0.5rem;">Servicio y Régimen</th>
                                    <th style="padding: 0.75rem 0.5rem;">Colegiatura y Vigencia CEP</th>
                                    <th style="padding: 0.75rem 0.5rem;">Estado</th>
                                    <th style="padding: 0.75rem 0.5rem; text-align: center;">Acciones</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${listaPersonal}" var="per">
                                    <tr style="border-bottom: 1px solid #f1f5f9; transition: background 0.2s;" onmouseover="this.style.background='#f8fafc'" onmouseout="this.style.background='transparent'">
                                        <td style="padding: 0.85rem 0.5rem; color: #64748b; font-weight: 700;">#${per.idPersonal}</td>
                                        <td style="padding: 0.85rem 0.5rem;">
                                            <span style="font-family: monospace; font-size: 0.88rem; font-weight: 700; color: #004884;">${per.dni}</span>
                                        </td>
                                        <td style="padding: 0.85rem 0.5rem;">
                                            <div style="display: flex; align-items: center; gap: 0.65rem;">
                                                <div style="width: 42px; height: 42px; border-radius: 8px; background: #e0f2fe; border: 2px solid #0284c7; display: flex; align-items: center; justify-content: center; overflow: hidden; flex-shrink: 0; color: #004884;">
                                                    <c:choose>
                                                        <c:when test="${not empty per.fotoPerfil && per.fotoPerfil != 'default_nurse.png' && per.fotoPerfil != 'foto_perfil.png'}">
                                                            <img src="${per.fotoPerfil}" alt="Foto" style="width: 100%; height: 100%; object-fit: cover;" onerror="this.style.display='none'; this.nextElementSibling.style.display='block';">
                                                            <i class="fa fa-user-nurse" style="display: none;"></i>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <i class="fa fa-user-nurse"></i>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </div>
                                                <div>
                                                    <div style="font-weight: 800; color: #1e293b; text-transform: uppercase;">${per.apellidos}, ${per.nombres}</div>
                                                    <small style="color: #64748b; font-size: 0.76rem;">${per.gradoAcademico} • ${per.carrera}</small>
                                                    <c:if test="${not empty per.universidadInstituto && per.universidadInstituto != 'NO ESPECIFICADO' && per.universidadInstituto != 'NO APLICA'}">
                                                        <div style="font-size: 0.71rem; color: #0284c7; font-weight: 600;">${per.universidadInstituto}</div>
                                                    </c:if>
                                                </div>
                                            </div>
                                        </td>
                                        <td style="padding: 0.85rem 0.5rem;">
                                            <span class="badge-cargo">${per.cargo}</span>
                                            <div style="margin-top: 4px;">
                                                <c:choose>
                                                    <c:when test="${per.rolSistema == 'DIRECTORA'}">
                                                        <span style="background:#fef3c7; color:#b45309; border:1px solid #fcd34d; padding:0.15rem 0.5rem; border-radius:6px; font-size:0.72rem; font-weight:800;"><i class="fa fa-crown"></i> Nivel: DIRECTORA</span>
                                                    </c:when>
                                                    <c:when test="${per.rolSistema == 'SUPERVISORA II'}">
                                                        <span style="background:#f3e8ff; color:#6b21a8; border:1px solid #d8b4fe; padding:0.15rem 0.5rem; border-radius:6px; font-size:0.72rem; font-weight:800;"><i class="fa fa-user-shield"></i> Nivel: SUPERVISORA II</span>
                                                    </c:when>
                                                    <c:when test="${per.rolSistema == 'SUPERVISORA I'}">
                                                        <span style="background:#e0f2fe; color:#0369a1; border:1px solid #7dd3fc; padding:0.15rem 0.5rem; border-radius:6px; font-size:0.72rem; font-weight:800;"><i class="fa fa-user-check"></i> Nivel: SUPERVISORA I</span>
                                                    </c:when>
                                                    <c:when test="${per.rolSistema == 'ADMINISTRATIVO'}">
                                                        <span style="background:#dcfce7; color:#166534; border:1px solid #86efac; padding:0.15rem 0.5rem; border-radius:6px; font-size:0.72rem; font-weight:800;"><i class="fa fa-shield-alt"></i> Nivel: ADMINISTRATIVO</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span style="background:#f1f5f9; color:#475569; border:1px solid #cbd5e1; padding:0.15rem 0.5rem; border-radius:6px; font-size:0.72rem; font-weight:700;">Nivel: ${per.rolSistema}</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>
                                        </td>
                                        <td style="padding: 0.85rem 0.5rem;">
                                            <div style="font-size: 0.8rem; font-weight: 800; color: #004884; margin-bottom: 2px;">
                                                <i class="fa fa-hospital" style="color: #0284c7;"></i> ${per.nombreServicio}
                                            </div>
                                            <div style="font-size: 0.78rem; font-weight: 600; color: #334155;">${per.regimen}
                                                <c:if test="${not empty per.codigoMarcaje && per.codigoMarcaje != '0000' && per.codigoMarcaje != 'NINGUNO'}">
                                                    • <span class="badge-marcaje"><i class="fa fa-fingerprint"></i> ${per.codigoMarcaje}</span>
                                                </c:if>
                                            </div>
                                        </td>
                                        <td style="padding: 0.85rem 0.5rem;">
                                            <c:choose>
                                                <c:when test="${per.colegiaturaCep == '0000' || empty per.colegiaturaCep}">
                                                    <span style="color: #94a3b8; font-size: 0.8rem; font-family: monospace; font-weight: 700;">NO APLICA</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <div style="display: flex; flex-direction: column; gap: 0.25rem;">
                                                        <div style="display: flex; align-items: center; gap: 0.4rem; flex-wrap: wrap;">
                                                            <span class="badge-cep">CEP ${per.colegiaturaCep}</span>
                                                            <span class="celda-estado-hab" data-vigencia="${per.vigenciaHabilitacion}" data-esthab="${per.estadoHabilitacion}"></span>
                                                        </div>
                                                        <small class="celda-texto-vigencia" data-vigencia="${per.vigenciaHabilitacion}" style="font-size: 0.74rem; color: #475569; font-weight: 600;"></small>
                                                    </div>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td style="padding: 0.85rem 0.5rem;">
                                            <span class="pill-estado pill-aprobado">
                                                <i class="fa fa-check-circle"></i> Activo
                                            </span>
                                        </td>
                                        <td style="padding: 0.85rem 0.5rem; text-align: center;">
                                            <div style="display: flex; gap: 0.35rem; justify-content: center; flex-wrap: wrap;">
                                                <button type="button" 
                                                        class="btn-ver-directorio"
                                                        data-id="${per.idPersonal}"
                                                        data-nombre="${per.apellidos}, ${per.nombres}"
                                                        data-tipodoc="${per.tipoDocumento}"
                                                        data-dni="${per.dni}"
                                                        data-sexo="${per.sexo}"
                                                        data-fechanac="${per.fechaNacimiento}"
                                                        data-celular="${per.celularPersonal}"
                                                        data-emergencia="${per.celularEmergencia}"
                                                        data-celinst="${per.celularInstitucional}"
                                                        data-correo="${per.correo}"
                                                        data-direccion="${per.direccion}"
                                                        data-distrito="${per.distrito}"
                                                        data-regimen="${per.regimen}"
                                                        data-marcaje="${per.codigoMarcaje}"
                                                        data-cargo="${per.cargo}"
                                                        data-grupo="${per.grupoOcupacional}"
                                                        data-rol="${per.rolSistema}"
                                                        data-idservicio="${per.idServicio}"
                                                        data-fechainicio="${per.fechaInicioLaboral}"
                                                        data-carrera="${per.carrera}"
                                                        data-grado="${per.gradoAcademico}"
                                                        data-univ="${per.universidadInstituto}"
                                                        data-idiomas="${per.idiomas}"
                                                        data-cep="${per.colegiaturaCep}"
                                                        data-esthab="${per.estadoHabilitacion}"
                                                        data-vigencia="${per.vigenciaHabilitacion}"
                                                        data-tieneesp="${per.tieneEspecialidad}"
                                                        data-esp1="${per.especialidad1}"
                                                        data-estadoesp1="${per.estadoEspecialidad1}"
                                                        data-cicloesp1="${per.cicloEspecialidad1}"
                                                        data-tramesp1="${per.tramiteCepEsp1}"
                                                        data-rne1="${per.rneEspecialidad1}"
                                                        data-tieneesp2="${per.tieneEspecialidad2}"
                                                        data-esp2="${per.especialidad2}"
                                                        data-estadoesp2="${per.estadoEspecialidad2}"
                                                        data-cicloesp2="${per.cicloEspecialidad2}"
                                                        data-tramesp2="${per.tramiteCepEsp2}"
                                                        data-rne2="${per.rneEspecialidad2}"
                                                        data-tienemaestria="${per.tieneMaestria}"
                                                        data-mencionmaestria="${per.mencionMaestria}"
                                                        data-estadomaestria="${per.estadoMaestria}"
                                                        data-tienedoctorado="${per.tieneDoctorado}"
                                                        data-menciondoctorado="${per.mencionDoctorado}"
                                                        data-estadodoctorado="${per.estadoDoctorado}"
                                                        data-servicio="${per.nombreServicio}"
                                                        data-laboroant="${per.laboroAnteriormente}"
                                                        data-servant="${per.servicioAnterior}"
                                                        data-estadocivil="${per.estadoCivil}"
                                                        data-hijos="${per.numeroHijos}"
                                                        data-chaqueta="${per.tallaChaqueta}"
                                                        data-pantalon="${per.tallaPantalon}"
                                                        data-riesgo="${per.esPersonalRiesgo}"
                                                        data-comorbilidad="${per.diagnosticoComorbilidad}"
                                                        data-locker="${per.tieneLocker}"
                                                        data-numlocker="${per.numeroLocker}"
                                                        data-condlocker="${per.condicionLocker}"
                                                        data-ubilocker="${per.ubicacionLocker}"
                                                        data-archsunedu="${per.archivoSunedu}"
                                                        data-archhab="${per.archivoHabilitacion}"
                                                        data-fotoperfil="${per.fotoPerfil}"
                                                        style="background-color: #e0f2fe; color: #0284c7; border: 1px solid #bae6fd; border-radius: 8px; padding: 0.4rem 0.7rem; font-size: 0.78rem; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center; gap: 0.3rem;"
                                                        onclick="abrirModalFicha(this)">
                                                    <i class="fa fa-id-badge"></i> Ficha
                                                </button>

                                                <a href="Controlador?accion=fichacontrol&idPersonal=${per.idPersonal}"
                                                   style="background-color: #dcfce7; color: #166534; border: 1px solid #86efac; border-radius: 8px; padding: 0.4rem 0.7rem; font-size: 0.78rem; font-weight: 700; text-decoration: none; display: inline-flex; align-items: center; gap: 0.3rem;">
                                                    <i class="fa fa-calendar-check"></i> Control
                                                </a>

                                                <c:if test="${sessionScope.rol == 'ADMINISTRATIVO' || sessionScope.rol == 'DIRECTORA'}">
                                                    <button type="button"
                                                            data-id="${per.idPersonal}"
                                                            data-nombre="${per.apellidos}, ${per.nombres}"
                                                            data-cargo="${per.cargo}"
                                                            data-grupo="${per.grupoOcupacional}"
                                                            data-rol="${per.rolSistema}"
                                                            data-idservicio="${per.idServicio}"
                                                            style="background-color: #004884; color: #ffffff; border: none; border-radius: 8px; padding: 0.4rem 0.7rem; font-size: 0.78rem; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center; gap: 0.3rem;"
                                                            onclick="abrirModalNivelRol(this)">
                                                        <i class="fa fa-user-gear"></i> Nivel / Rol
                                                    </button>
                                                </c:if>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty listaPersonal}">
                                    <tr>
                                        <td colspan="8" style="padding: 3rem 1.5rem; text-align: center; color: #64748b;">
                                            <div style="width: 60px; height: 60px; border-radius: 50%; background: #f1f5f9; color: #94a3b8; display: flex; align-items: center; justify-content: center; font-size: 2rem; margin: 0 auto 1rem auto;">
                                                <i class="fa fa-search"></i>
                                            </div>
                                            <strong style="color: #0f172a; font-size: 1.05rem; display: block; margin-bottom: 0.25rem;">Sin registros</strong>
                                            No se encontraron colaboradores aprobados en el directorio.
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

    <!-- MODAL POPUP FICHA TÉCNICA COMPLETA DE PERSONAL -->
    <div class="ficha-modal-overlay" id="modalFichaDirectorio">
        <div class="ficha-modal-card">
            <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 1.25rem; border-bottom: 2px solid #e2e8f0; padding-bottom: 1rem;">
                <div style="display: flex; align-items: center; gap: 1rem;">
                    <div style="width: 82px; height: 82px; border-radius: 12px; background: #e0f2fe; color: #004884; display: flex; align-items: center; justify-content: center; font-size: 2rem; border: 2.5px solid #008dd2; overflow: hidden; flex-shrink: 0;">
                        <img id="mfImgFoto" src="" alt="Foto Personal" style="width: 100%; height: 100%; object-fit: cover; display: none;" onerror="this.style.display='none'; document.getElementById('mfIcoFoto').style.display='block';">
                        <i class="fa fa-user-nurse" id="mfIcoFoto"></i>
                    </div>
                    <div>
                        <h3 id="mfNombre" style="color: #004884; margin: 0 0 0.25rem 0; font-size: 1.25rem; font-weight: 800; text-transform: uppercase;">-</h3>
                        <div style="display: flex; gap: 0.5rem; align-items: center; flex-wrap: wrap;">
                            <span id="mfCargo" class="badge-cargo">-</span>
                            <span class="pill-estado pill-aprobado"><i class="fa fa-check-circle"></i> APROBADO / ACTIVO</span>
                        </div>
                    </div>
                </div>
                <button type="button" onclick="cerrarModalFicha()" style="background: transparent; border: none; font-size: 1.35rem; color: #94a3b8; cursor: pointer;">
                    <i class="fa fa-times"></i>
                </button>
            </div>

            <!-- Bloques Informativos -->
            <div class="ficha-section-block">
                <div class="ficha-sec-title"><i class="fa fa-id-card"></i> 1. Identificación y Personales</div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Documento:</span>
                    <span class="ficha-row-val" id="mfDocumento">-</span>
                </div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Sexo:</span>
                    <span class="ficha-row-val" id="mfSexo">-</span>
                </div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Fecha de Nacimiento:</span>
                    <span class="ficha-row-val" id="mfFechaNac">-</span>
                </div>
            </div>

            <div class="ficha-section-block">
                <div class="ficha-sec-title"><i class="fa fa-phone"></i> 2. Datos de Contacto y Dirección</div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Celular Personal:</span>
                    <span class="ficha-row-val" id="mfCelular" style="color: #0284c7;">-</span>
                </div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Contacto Emergencia:</span>
                    <span class="ficha-row-val" id="mfEmergencia" style="color: #dc2626;">-</span>
                </div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Correo Electrónico:</span>
                    <span class="ficha-row-val" id="mfCorreo">-</span>
                </div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Celular Institucional:</span>
                    <span class="ficha-row-val" id="mfCelInst">-</span>
                </div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Distrito:</span>
                    <span class="ficha-row-val" id="mfDistrito">-</span>
                </div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Dirección:</span>
                    <span class="ficha-row-val" id="mfDireccion">-</span>
                </div>
            </div>

            <div class="ficha-section-block">
                <div class="ficha-sec-title"><i class="fa fa-hospital-user"></i> 3. Información Laboral INEN</div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Régimen Laboral:</span>
                    <span class="ficha-row-val" id="mfRegimen">-</span>
                </div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Código de Marcaje:</span>
                    <span class="ficha-row-val" id="mfMarcaje" style="font-family: monospace; color: #0369a1;">-</span>
                </div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Fecha de Inicio Laboral:</span>
                    <span class="ficha-row-val" id="mfFechaInicio">-</span>
                </div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">¿Laboró antes en INEN?:</span>
                    <span class="ficha-row-val" id="mfLaboroAnt">-</span>
                </div>
                <div class="ficha-row-item" id="mfRowServAnt" style="display: none;">
                    <span class="ficha-row-label">Servicio Anterior:</span>
                    <span class="ficha-row-val" id="mfServAnt" style="color: #004884;">-</span>
                </div>
            </div>

            <div class="ficha-section-block">
                <div class="ficha-sec-title"><i class="fa fa-graduation-cap"></i> 4. Formación Académica (SUNEDU) e Idiomas</div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Grado Académico:</span>
                    <span class="ficha-row-val" id="mfGrado">-</span>
                </div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Carrera / Profesión:</span>
                    <span class="ficha-row-val" id="mfCarrera">-</span>
                </div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Universidad / Instituto:</span>
                    <span class="ficha-row-val" id="mfUniv" style="color: #004884;">-</span>
                </div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Idiomas Adicionales:</span>
                    <span class="ficha-row-val" id="mfIdiomas">-</span>
                </div>
                <div class="ficha-row-item" id="mfRowMaestria" style="display: none;">
                    <span class="ficha-row-label">Maestría:</span>
                    <span class="ficha-row-val" id="mfMaestria" style="color: #0284c7;">-</span>
                </div>
                <div class="ficha-row-item" id="mfRowDoctorado" style="display: none;">
                    <span class="ficha-row-label">Doctorado:</span>
                    <span class="ficha-row-val" id="mfDoctorado" style="color: #004884;">-</span>
                </div>
                <div class="ficha-row-item" id="mfRowPdfSunedu" style="align-items: center;">
                    <span class="ficha-row-label">Constancia SUNEDU (PDF):</span>
                    <span class="ficha-row-val" style="display: flex; align-items: center; gap: 0.5rem;">
                        <span id="mfLblPdfSunedu" style="font-family: monospace; font-size: 0.78rem; color: #0369a1;">-</span>
                        <button type="button" id="mfBtnVerSunedu" onclick="abrirDocumentoPdfDirectorio('sunedu')" style="background: #0284c7; color: #ffffff; border: none; border-radius: 6px; padding: 0.28rem 0.65rem; font-size: 0.75rem; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center; gap: 0.3rem;">
                            <i class="fa fa-file-pdf"></i> Ver PDF
                        </button>
                    </span>
                </div>
            </div>

            <div class="ficha-section-block" id="mfBoxEsp">
                <div class="ficha-sec-title"><i class="fa fa-award"></i> 5. Especialidad(es) de Enfermería</div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Especialidad 1:</span>
                    <span class="ficha-row-val" id="mfEsp1">-</span>
                </div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Situación / Ciclo:</span>
                    <span class="ficha-row-val" id="mfEstadoEsp1">-</span>
                </div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Registro RNE 1:</span>
                    <span class="ficha-row-val" id="mfRne1" style="font-family: monospace;">-</span>
                </div>
                <div class="ficha-row-item" id="mfRowEsp2" style="display: none; border-top: 1px dashed #cbd5e1; margin-top: 0.35rem; padding-top: 0.35rem;">
                    <span class="ficha-row-label">Especialidad 2:</span>
                    <span class="ficha-row-val" id="mfEsp2" style="color: #0284c7;">-</span>
                </div>
            </div>

            <div class="ficha-section-block" id="mfBoxCep">
                <div class="ficha-sec-title"><i class="fa fa-certificate"></i> 6. Colegiatura y Habilitación CEP</div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Colegio Profesional:</span>
                    <span class="ficha-row-val">COLEGIO DE ENFERMEROS DEL PERÚ (CEP)</span>
                </div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">N° Colegiatura CEP:</span>
                    <span class="ficha-row-val" id="mfCep" style="font-family: monospace; color: #004884;">-</span>
                </div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Estado y Vigencia:</span>
                    <span class="ficha-row-val" id="mfEstHab" style="font-weight: 800;">-</span>
                </div>
                <div class="ficha-row-item" style="align-items: center;">
                    <span class="ficha-row-label">Constancia CEP (PDF):</span>
                    <span class="ficha-row-val" style="display: flex; align-items: center; gap: 0.5rem;">
                        <span id="mfLblPdfCep" style="font-family: monospace; font-size: 0.78rem; color: #059669;">-</span>
                        <button type="button" id="mfBtnVerCep" onclick="abrirDocumentoPdfDirectorio('cep')" style="background: #059669; color: #ffffff; border: none; border-radius: 6px; padding: 0.28rem 0.65rem; font-size: 0.75rem; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center; gap: 0.3rem;">
                            <i class="fa fa-file-pdf"></i> Ver PDF
                        </button>
                    </span>
                </div>
            </div>

            <div class="ficha-section-block">
                <div class="ficha-sec-title"><i class="fa fa-heartbeat"></i> 7. Información Complementaria de Perfil (Bienestar, Riesgo y Locker)</div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Estado Civil y N° Hijos:</span>
                    <span class="ficha-row-val" id="mfFamiliar">-</span>
                </div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Talla Uniforme (Chompa / Pantalón):</span>
                    <span class="ficha-row-val" id="mfTallas">-</span>
                </div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Situación de Riesgo INEN:</span>
                    <span class="ficha-row-val" id="mfRiesgo">-</span>
                </div>
                <div class="ficha-row-item">
                    <span class="ficha-row-label">Asignación de Locker:</span>
                    <span class="ficha-row-val" id="mfLocker">-</span>
                </div>
            </div>

            <div style="display: flex; justify-content: flex-end; gap: 0.75rem; margin-top: 1.5rem;">
                <button type="button" onclick="window.print()" style="background: #008dd2; color: #ffffff; border: none; padding: 0.65rem 1.25rem; border-radius: 8px; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center; gap: 0.4rem;">
                    <i class="fa fa-print"></i> Imprimir Ficha
                </button>
                <button type="button" onclick="cerrarModalFicha()" style="background: #f1f5f9; color: #475569; border: 1px solid #cbd5e1; padding: 0.65rem 1.25rem; border-radius: 8px; font-weight: 700; cursor: pointer;">
                    Cerrar
                </button>
            </div>
        </div>
    </div>

    <!-- MODAL DE GESTIÓN DE NIVEL JERÁRQUICO (ROL) Y SERVICIO -->
    <div class="ficha-modal-overlay" id="modalNivelRolDirectorio" style="z-index: 10040;">
        <div class="ficha-modal-card" style="max-width: 540px; width: 95%;">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 1rem; border-bottom: 2px solid #e2e8f0; padding-bottom: 0.75rem;">
                <div>
                    <h4 style="margin: 0; color: #004884; font-size: 1.15rem; font-weight: 800; display: flex; align-items: center; gap: 0.5rem;">
                        <i class="fa fa-user-gear" style="color: #0284c7;"></i> Asignación de Nivel Jerárquico y Servicio
                    </h4>
                    <small style="color: #64748b; font-weight: 600;">Escalafón y permisos del sistema SIGPE-INEN</small>
                </div>
                <button type="button" onclick="cerrarModalNivelRol()" style="background: transparent; border: none; font-size: 1.35rem; color: #94a3b8; cursor: pointer;">
                    <i class="fa fa-times"></i>
                </button>
            </div>

            <form action="Controlador" method="POST">
                <input type="hidden" name="accion" value="actualizarnivelrol">
                <input type="hidden" name="idPersonalRol" id="inputIdPersonalRol" value="">

                <div style="background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 10px; padding: 0.85rem 1rem; margin-bottom: 1.1rem;">
                    <div style="font-size: 0.75rem; font-weight: 800; color: #64748b; text-transform: uppercase;">Colaborador Seleccionado</div>
                    <div id="lblNombrePersonalRol" style="font-size: 1.05rem; font-weight: 800; color: #004884; margin-top: 0.2rem;">-</div>
                </div>

                <div style="margin-bottom: 1rem;">
                    <label style="display: block; font-size: 0.82rem; font-weight: 800; color: #0f172a; margin-bottom: 0.35rem;">Cargo Base en el Departamento</label>
                    <select name="cboCargoBase" id="cboCargoBaseRol" style="width: 100%; height: 42px; border-radius: 8px; border: 1.5px solid #cbd5e1; padding: 0 0.75rem; font-size: 0.88rem; font-weight: 700; color: #0f172a;">
                        <option value="ENFERMERA/O">ENFERMERA/O</option>
                        <option value="ENFERMERA/O ESPECIALISTA">ENFERMERA/O ESPECIALISTA</option>
                        <option value="TECNICA/O EN ENFERMERIA">TECNICA/O EN ENFERMERIA</option>
                        <option value="ASISTENTE ADMINISTRATIVA/O">ASISTENTE ADMINISTRATIVA/O</option>
                    </select>
                </div>

                <div style="margin-bottom: 1rem;">
                    <label style="display: block; font-size: 0.82rem; font-weight: 800; color: #004884; margin-bottom: 0.35rem;">Nivel Jerárquico / Rol en el Sistema</label>
                    <select name="cboNivelRol" id="cboNivelRolSelect" style="width: 100%; height: 42px; border-radius: 8px; border: 2px solid #0284c7; padding: 0 0.75rem; font-size: 0.88rem; font-weight: 800; color: #004884; background: #f0f9ff;">
                        <option value="TECNICO">TECNICO — Acceso a Mi Cuenta y Mi Ficha de Control</option>
                        <option value="LICENCIADO">LICENCIADO — Acceso a Mi Cuenta y Mi Ficha de Control</option>
                        <option value="SUPERVISORA I">SUPERVISORA I — Supervisión de Servicio y Rol de Turnos</option>
                        <option value="SUPERVISORA II">SUPERVISORA II — Supervisión General de Áreas y Turnos</option>
                        <option value="DIRECTORA">DIRECTORA — Dirección del Departamento de Enfermería</option>
                        <option value="ADMINISTRATIVO">ADMINISTRATIVO — Acceso Total al Sistema</option>
                    </select>
                </div>

                <div style="margin-bottom: 1.25rem;">
                    <label style="display: block; font-size: 0.82rem; font-weight: 800; color: #0f172a; margin-bottom: 0.35rem;">Servicio Hospitalario Asignado</label>
                    <select name="cboServicioAsignado" id="cboServicioAsignadoRol" style="width: 100%; height: 42px; border-radius: 8px; border: 1.5px solid #cbd5e1; padding: 0 0.75rem; font-size: 0.88rem; font-weight: 700; color: #0f172a;">
                        <c:forEach items="${servicios}" var="srv">
                            <option value="${srv.idServicio}">${srv.nombre}</option>
                        </c:forEach>
                    </select>
                </div>

                <div style="display: flex; justify-content: flex-end; gap: 0.65rem; border-top: 1px solid #e2e8f0; padding-top: 1rem;">
                    <button type="button" onclick="cerrarModalNivelRol()" style="background: #f1f5f9; color: #475569; border: 1px solid #cbd5e1; padding: 0.6rem 1.15rem; border-radius: 8px; font-weight: 700; cursor: pointer;">
                        Cancelar
                    </button>
                    <button type="submit" style="background: #004884; color: #ffffff; border: none; padding: 0.6rem 1.25rem; border-radius: 8px; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center; gap: 0.4rem;">
                        <i class="fa fa-save"></i> Guardar Nivel y Servicio
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- MODAL VISOR DE DOCUMENTOS PDF / CONSTANCIAS EN EL DIRECTORIO -->
    <div class="ficha-modal-overlay" id="modalVisorPdfDir" style="z-index: 10050;">
        <div class="ficha-modal-card" style="max-width: 820px; width: 95%;">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 0.85rem; border-bottom: 1.5px solid #e2e8f0; padding-bottom: 0.65rem;">
                <h4 id="visorPdfTitulo" style="margin: 0; color: #004884; font-size: 1.1rem; font-weight: 800; display: flex; align-items: center; gap: 0.5rem;">
                    <i class="fa fa-file-pdf" style="color: #dc2626;"></i> Visor de Documento Institucional
                </h4>
                <button type="button" onclick="document.getElementById('modalVisorPdfDir').style.display='none'" style="background: transparent; border: none; font-size: 1.35rem; color: #94a3b8; cursor: pointer;">
                    <i class="fa fa-times"></i>
                </button>
            </div>
            <div id="visorPdfContenedor" style="background: #f8fafc; border: 1px solid #cbd5e1; border-radius: 10px; min-height: 440px; overflow: hidden; display: flex; align-items: center; justify-content: center;">
            </div>
            <div style="display: flex; justify-content: flex-end; gap: 0.65rem; margin-top: 0.9rem;">
                <a id="btnDescargarPdfDir" href="#" target="_blank" style="background: #0284c7; color: #ffffff; text-decoration: none; padding: 0.5rem 1rem; border-radius: 7px; font-weight: 700; font-size: 0.82rem; display: none; align-items: center; gap: 0.35rem;">
                    <i class="fa fa-external-link-alt"></i> Abrir en pestaña nueva
                </a>
                <button type="button" onclick="document.getElementById('modalVisorPdfDir').style.display='none'" style="background: #004884; color: #ffffff; border: none; padding: 0.5rem 1.2rem; border-radius: 7px; font-weight: 700; font-size: 0.82rem; cursor: pointer;">
                    Cerrar Visor
                </button>
            </div>
        </div>
    </div>

    <!-- Script de Vigencia Automática, Apertura de Ficha Modal y Visor de PDFs -->
    <script>
        let actualArchivoSunedu = '';
        let actualArchivoCep = '';
        let actualDatosModal = {};

        function evaluarVigenciaFecha(fechaIso) {
            if (!fechaIso || fechaIso.trim() === '') {
                return {
                    vencido: false,
                    porVencer: false,
                    badgeHtml: '<span style="background:#dcfce7; color:#166534; padding:0.15rem 0.5rem; border-radius:6px; font-size:0.72rem; font-weight:800;"><i class="fa fa-check-circle"></i> HABILITADO</span>',
                    textoLateral: 'Vigencia activa'
                };
            }
            const partes = fechaIso.trim().split('-');
            if (partes.length !== 3) {
                return {
                    vencido: false,
                    porVencer: false,
                    badgeHtml: '<span style="background:#dcfce7; color:#166534; padding:0.15rem 0.5rem; border-radius:6px; font-size:0.72rem; font-weight:800;"><i class="fa fa-check-circle"></i> HABILITADO</span>',
                    textoLateral: 'Vence: ' + fechaIso
                };
            }
            const fechaVig = new Date(parseInt(partes[0], 10), parseInt(partes[1], 10) - 1, parseInt(partes[2], 10), 23, 59, 59);
            const hoy = new Date();
            const fechaFormateada = partes[2] + '/' + partes[1] + '/' + partes[0];
            const diffDias = Math.ceil((fechaVig - hoy) / (1000 * 60 * 60 * 24));

            if (diffDias < 0) {
                return {
                    vencido: true,
                    porVencer: false,
                    badgeHtml: '<span style="background:#fee2e2; color:#dc2626; border:1px solid #fca5a5; padding:0.15rem 0.5rem; border-radius:6px; font-size:0.72rem; font-weight:800;"><i class="fa fa-exclamation-triangle"></i> ¡VENCIDO!</span>',
                    textoLateral: 'Venció el: ' + fechaFormateada + ' (Alerta: Inhabilitado)'
                };
            } else if (diffDias <= 30) {
                return {
                    vencido: false,
                    porVencer: true,
                    badgeHtml: '<span style="background:#dcfce7; color:#166534; padding:0.15rem 0.5rem; border-radius:6px; font-size:0.72rem; font-weight:800;"><i class="fa fa-check-circle"></i> HABILITADO</span> ' +
                               '<span style="background:#fef3c7; color:#b45309; border:1px solid #fcd34d; padding:0.12rem 0.45rem; border-radius:6px; font-size:0.68rem; font-weight:800;"><i class="fa fa-bell"></i> Por vencer</span>',
                    textoLateral: 'Vence el: ' + fechaFormateada
                };
            } else {
                return {
                    vencido: false,
                    porVencer: false,
                    badgeHtml: '<span style="background:#dcfce7; color:#166534; padding:0.15rem 0.5rem; border-radius:6px; font-size:0.72rem; font-weight:800;"><i class="fa fa-check-circle"></i> HABILITADO</span>',
                    textoLateral: 'Vence el: ' + fechaFormateada
                };
            }
        }

        document.addEventListener('DOMContentLoaded', function() {
            document.querySelectorAll('.celda-estado-hab').forEach(function(el) {
                const info = evaluarVigenciaFecha(el.getAttribute('data-vigencia'));
                el.innerHTML = info.badgeHtml;
            });
            document.querySelectorAll('.celda-texto-vigencia').forEach(function(el) {
                const info = evaluarVigenciaFecha(el.getAttribute('data-vigencia'));
                el.innerText = info.textoLateral;
                if (info.vencido) {
                    el.style.color = '#dc2626';
                    el.style.fontWeight = '700';
                }
            });
        });

        function abrirModalFicha(btn) {
            const d = btn.dataset;
            actualDatosModal = d;
            actualArchivoSunedu = d.archsunedu || 'constancia_sunedu.pdf';
            actualArchivoCep = d.archhab || 'constancia_cep.pdf';

            // Foto de perfil en el encabezado del modal
            const imgFoto = document.getElementById('mfImgFoto');
            const icoFoto = document.getElementById('mfIcoFoto');
            if (d.fotoperfil && d.fotoperfil !== 'default_nurse.png' && d.fotoperfil !== 'foto_perfil.png') {
                imgFoto.src = d.fotoperfil;
                imgFoto.style.display = 'block';
                icoFoto.style.display = 'none';
            } else {
                imgFoto.style.display = 'none';
                icoFoto.style.display = 'block';
            }

            document.getElementById('mfNombre').innerText = d.nombre;
            document.getElementById('mfCargo').innerText = d.cargo;
            document.getElementById('mfDocumento').innerText = (d.tipodoc || 'DNI') + ': ' + d.dni;
            document.getElementById('mfSexo').innerText = d.sexo || '-';
            document.getElementById('mfFechaNac').innerText = d.fechanac || 'No registrada';

            document.getElementById('mfCelular').innerText = d.celular || 'No registrado';
            document.getElementById('mfEmergencia').innerText = d.emergencia || 'No registrado';
            document.getElementById('mfCorreo').innerText = d.correo || 'No registrado';
            document.getElementById('mfCelInst').innerText = (d.celinst && d.celinst !== '000000000' && d.celinst !== 'NO TIENE') ? d.celinst : 'NO TIENE';
            document.getElementById('mfDistrito').innerText = d.distrito || 'LIMA';
            document.getElementById('mfDireccion').innerText = d.direccion || 'No registrada';

            document.getElementById('mfRegimen').innerText = d.regimen;
            document.getElementById('mfMarcaje').innerText = (d.marcaje && d.marcaje !== '0000' && d.marcaje !== 'NINGUNO') ? d.marcaje : '0000';
            document.getElementById('mfFechaInicio').innerText = d.fechainicio || 'No registrada';

            document.getElementById('mfLaboroAnt').innerText = d.laboroant === 'SI' ? 'SÍ' : 'NO (PERSONAL NUEVO)';
            if (d.laboroant === 'SI' && d.servant && d.servant !== 'NINGUNO' && d.servant !== 'PERSONAL NUEVO') {
                document.getElementById('mfRowServAnt').style.display = 'flex';
                document.getElementById('mfServAnt').innerText = d.servant;
            } else {
                document.getElementById('mfRowServAnt').style.display = 'none';
            }

            document.getElementById('mfCarrera').innerText = d.carrera;
            document.getElementById('mfGrado').innerText = d.grado;
            document.getElementById('mfUniv').innerText = (d.univ && d.univ !== 'NO ESPECIFICADO') ? d.univ : 'NO APLICA';
            document.getElementById('mfIdiomas').innerText = (d.idiomas && d.idiomas !== 'NINGUNO') ? d.idiomas : 'NINGUNO';
            document.getElementById('mfLblPdfSunedu').innerText = actualArchivoSunedu.split('/').pop();

            // Evaluación automática de Vigencia CEP con alerta si ya venció
            document.getElementById('mfCep').innerText = (d.cep && d.cep !== '0000') ? 'CEP ' + d.cep : '0000 (No Aplica)';
            const infoVig = evaluarVigenciaFecha(d.vigencia);
            document.getElementById('mfEstHab').innerHTML = infoVig.badgeHtml + ' <span style="margin-left:6px; font-weight:700; color:' + (infoVig.vencido ? '#dc2626' : '#334155') + ';">' + infoVig.textoLateral + '</span>';
            document.getElementById('mfLblPdfCep').innerText = actualArchivoCep.split('/').pop();

            if (d.cep === '0000' || d.grupo === 'TECNICO' || d.grupo === 'ADMINISTRATIVO') {
                document.getElementById('mfBoxCep').style.display = 'none';
                document.getElementById('mfRowPdfSunedu').style.display = 'none';
            } else {
                document.getElementById('mfBoxCep').style.display = 'block';
                document.getElementById('mfRowPdfSunedu').style.display = 'flex';
            }

            // Maestría
            if (d.tienemaestria === 'SI') {
                document.getElementById('mfRowMaestria').style.display = 'flex';
                document.getElementById('mfMaestria').innerText = d.mencionmaestria + ' (' + (d.estadomaestria || 'MAGÍSTER') + ')';
            } else {
                document.getElementById('mfRowMaestria').style.display = 'none';
            }

            // Doctorado
            if (d.tienedoctorado === 'SI') {
                document.getElementById('mfRowDoctorado').style.display = 'flex';
                document.getElementById('mfDoctorado').innerText = d.menciondoctorado + ' (' + (d.estadodoctorado || 'DOCTOR') + ')';
            } else {
                document.getElementById('mfRowDoctorado').style.display = 'none';
            }

            if (d.tieneesp === 'SI') {
                document.getElementById('mfBoxEsp').style.display = 'block';
                document.getElementById('mfEsp1').innerText = d.esp1 || '-';
                let sit1 = d.estadoesp1 || '-';
                if (d.cicloesp1) sit1 += ' (' + d.cicloesp1 + ')';
                if (d.tramesp1 && d.tramesp1 !== 'NO APLICA') sit1 += ' • Trámite CEP: ' + d.tramesp1;
                document.getElementById('mfEstadoEsp1').innerText = sit1;
                document.getElementById('mfRne1').innerText = d.rne1 || 'En trámite / Estudiante';

                if (d.tieneesp2 === 'SI' && d.esp2) {
                    document.getElementById('mfRowEsp2').style.display = 'flex';
                    let sit2 = d.estadoesp2 || 'TITULADO';
                    if (d.cicloesp2) sit2 += ' (' + d.cicloesp2 + ')';
                    if (d.tramesp2 && d.tramesp2 !== 'NO APLICA') sit2 += ' • Trámite CEP: ' + d.tramesp2;
                    document.getElementById('mfEsp2').innerText = d.esp2 + ' (' + sit2 + (d.rne2 ? ' • RNE: ' + d.rne2 : '') + ')';
                } else {
                    document.getElementById('mfRowEsp2').style.display = 'none';
                }
            } else {
                document.getElementById('mfBoxEsp').style.display = 'none';
            }

            // Información Complementaria de Perfil
            document.getElementById('mfFamiliar').innerText = (d.estadocivil || 'NO ESPECIFICADO') + ' • Hijos: ' + (d.hijos || '0');
            document.getElementById('mfTallas').innerText = 'Chompa: ' + (d.chaqueta || 'NO ESPECIFICADO') + ' / Pantalón: ' + (d.pantalon || 'NO ESPECIFICADO');
            document.getElementById('mfRiesgo').innerText = (d.riesgo === 'SI') ? ('SÍ — ' + (d.comorbilidad || 'VALIDADO SALUD OCUPACIONAL')) : 'NO (Sin comorbilidad registrada)';
            document.getElementById('mfLocker').innerText = (d.locker === 'SI')
                ? ('Locker N° ' + (d.numlocker || '-') + ' (' + (d.condlocker || '-') + ' • ' + (d.ubilocker || '-') + ')')
                : 'No cuenta con locker asignado';

            document.getElementById('modalFichaDirectorio').style.display = 'flex';
        }

        function cerrarModalFicha() {
            document.getElementById('modalFichaDirectorio').style.display = 'none';
        }

        function abrirDocumentoPdfDirectorio(tipo) {
            const ruta = (tipo === 'sunedu') ? actualArchivoSunedu : actualArchivoCep;
            const titulo = (tipo === 'sunedu')
                ? 'Constancia de Inscripción SUNEDU — ' + (actualDatosModal.nombre || '')
                : 'Constancia de Habilitación CEP — ' + (actualDatosModal.nombre || '');

            document.getElementById('visorPdfTitulo').innerHTML = '<i class="fa fa-file-pdf" style="color:#dc2626;"></i> ' + titulo;
            const cont = document.getElementById('visorPdfContenedor');
            const btnExt = document.getElementById('btnDescargarPdfDir');

            if (ruta && ruta.startsWith('uploads/')) {
                cont.innerHTML = '<iframe src="' + ruta + '" style="width:100%; height:480px; border:none;"></iframe>';
                btnExt.href = ruta;
                btnExt.style.display = 'inline-flex';
            } else if (tipo === 'sunedu') {
                cont.innerHTML = '<div style="padding:1rem; text-align:center;"><img src="img/ejemplo_sunedu.png" alt="Constancia SUNEDU" style="max-width:100%; max-height:440px; border-radius:8px;"></div>';
                btnExt.style.display = 'none';
            } else {
                const info = evaluarVigenciaFecha(actualDatosModal.vigencia);
                cont.innerHTML =
                    '<div style="padding:2rem; max-width:540px; text-align:center; background:#ffffff; border:2px solid #059669; border-radius:12px; margin:1rem;">' +
                    '<div style="font-size:2.4rem; color:#059669; margin-bottom:0.5rem;"><i class="fa fa-certificate"></i></div>' +
                    '<h3 style="margin:0 0 0.35rem; color:#004884;">COLEGIO DE ENFERMEROS DEL PERÚ</h3>' +
                    '<p style="margin:0 0 1rem; color:#64748b; font-size:0.85rem;">Constancia Institucional de Habilitación Profesional</p>' +
                    '<div style="text-align:left; background:#f8fafc; padding:1rem; border-radius:8px; font-size:0.85rem; line-height:1.6;">' +
                    '<div><strong>Licenciada(o):</strong> ' + (actualDatosModal.nombre || '-') + '</div>' +
                    '<div><strong>N.° Colegiatura CEP:</strong> ' + (actualDatosModal.cep || '-') + '</div>' +
                    '<div><strong>Estado Actual:</strong> ' + info.badgeHtml + '</div>' +
                    '<div><strong>Vigencia registrada:</strong> ' + (actualDatosModal.vigencia || 'Vigente') + '</div>' +
                    '</div></div>';
                btnExt.style.display = 'none';
            }

            document.getElementById('modalVisorPdfDir').style.display = 'flex';
        }

        function abrirModalNivelRol(btn) {
            const d = btn.dataset;
            document.getElementById('inputIdPersonalRol').value = d.id;
            document.getElementById('lblNombrePersonalRol').innerText = d.nombre;

            const cboCargo = document.getElementById('cboCargoBaseRol');
            if (cboCargo && d.cargo) {
                cboCargo.value = d.cargo;
            }
            const cboRol = document.getElementById('cboNivelRolSelect');
            if (cboRol && d.rol) {
                cboRol.value = d.rol;
            }
            const cboSrv = document.getElementById('cboServicioAsignadoRol');
            if (cboSrv && d.idservicio) {
                cboSrv.value = d.idservicio;
            }
            document.getElementById('modalNivelRolDirectorio').style.display = 'flex';
        }

        function cerrarModalNivelRol() {
            document.getElementById('modalNivelRolDirectorio').style.display = 'none';
        }
    </script>
</body>
</html>