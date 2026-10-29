<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Validación de Registros | SIGPE-INEN</title>
    <link href="css/sigpe.css?v=6" rel="stylesheet" type="text/css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        .val-badge-doc {
            font-family: monospace;
            font-size: 0.85rem;
            font-weight: 700;
            background: #f1f5f9;
            color: #004884;
            padding: 0.2rem 0.5rem;
            border-radius: 6px;
            border: 1px solid #cbd5e1;
        }

        .val-badge-marcaje {
            font-family: monospace;
            font-weight: 800;
            color: #0369a1;
            background: #e0f2fe;
            padding: 0.2rem 0.55rem;
            border-radius: 6px;
            border: 1px solid #bae6fd;
        }

        .credenciales-modal-overlay, .doc-modal-overlay {
            position: fixed;
            top: 0; left: 0; right: 0; bottom: 0;
            background: rgba(0, 24, 48, 0.75);
            backdrop-filter: blur(6px);
            z-index: 9999;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 1.5rem;
            animation: fadeIn 0.3s ease-out;
        }

        .credenciales-card {
            background: #ffffff;
            border-radius: 20px;
            max-width: 550px;
            width: 100%;
            padding: 2.25rem;
            box-shadow: 0 25px 60px rgba(0,0,0,0.3);
            text-align: center;
            position: relative;
        }

        .doc-modal-card {
            background: #ffffff;
            border-radius: 16px;
            max-width: 820px;
            width: 100%;
            padding: 1.75rem;
            box-shadow: 0 25px 60px rgba(0,0,0,0.4);
            max-height: 90vh;
            overflow-y: auto;
        }

        .cred-box {
            background: #f8fafc;
            border: 2px dashed #008dd2;
            border-radius: 14px;
            padding: 1.25rem 1.5rem;
            margin: 1.5rem 0;
            text-align: left;
        }

        .cred-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 0.6rem 0;
            border-bottom: 1px solid #e2e8f0;
        }
        .cred-row:last-child {
            border-bottom: none;
        }

        .cred-val {
            font-family: monospace;
            font-size: 1.15rem;
            font-weight: 800;
            color: #004884;
            background: #e0f2fe;
            padding: 0.25rem 0.75rem;
            border-radius: 6px;
            letter-spacing: 1px;
        }

        .info-pill-item {
            display: flex;
            justify-content: space-between;
            padding: 0.45rem 0;
            border-bottom: 1px dashed #e2e8f0;
            font-size: 0.835rem;
        }
        .info-pill-item:last-child {
            border-bottom: none;
        }
        .info-label {
            color: #64748b;
            font-weight: 600;
        }
        .info-value {
            color: #0f172a;
            font-weight: 700;
            text-align: right;
        }

        .doc-item-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            background: #ffffff;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            padding: 0.6rem 0.85rem;
            margin-top: 0.5rem;
            font-size: 0.82rem;
        }
    </style>
</head>
<body>
    <div class="dashboard-layout">
        <jsp:include page="menu_lateral.jsp">
            <jsp:param name="activo" value="validar"/>
        </jsp:include>

        <!-- Área Principal de Contenido -->
        <div class="main-view-container">
            <header class="topbar-inen">
                <div style="font-size: 0.9rem; color: #64748b; font-weight: 600;">
                    <i class="fa fa-hospital-alt" style="color: #008dd2;"></i> Departamento de Enfermería • Módulo de Validación Administrativa
                </div>
                <div class="user-pill-dropdown">
                    <div style="width: 32px; height: 32px; border-radius: 50%; background: #004884; color: #ffffff; display: flex; align-items: center; justify-content: center;">
                        <i class="fa fa-user-shield"></i>
                    </div>
                    <span>${sessionScope.nombreCompleto != null ? sessionScope.nombreCompleto : 'Administrador INEN'}</span>
                    <i class="fa fa-chevron-down" style="font-size: 0.75rem; color: #64748b;"></i>
                </div>
            </header>

            <main class="main-view-content">
                <!-- Título Principal de la Pantalla -->
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 1.75rem;">
                    <div style="display: flex; align-items: center; gap: 0.85rem;">
                        <div style="width: 46px; height: 46px; border-radius: 12px; background: linear-gradient(135deg, #004884, #008dd2); color: #ffffff; display: flex; align-items: center; justify-content: center; font-size: 1.35rem; box-shadow: 0 4px 12px rgba(0,72,132,0.25);">
                            <i class="fa fa-user-check"></i>
                        </div>
                        <div>
                            <h2 style="margin: 0; color: #004884; font-size: 1.55rem; font-weight: 800;">
                                Validación de Expedientes (Administrativo)
                            </h2>
                            <small style="color: #64748b; font-weight: 600;">
                                Cotejo de constancias SUNEDU, habilitación CEP y asignación de credenciales provisionales
                            </small>
                        </div>
                    </div>
                    <div>
                        <a href="Controlador?accion=registro" target="_blank" style="background-color: #f1f5f9; color: #004884; text-decoration: none; padding: 0.6rem 1rem; border-radius: 8px; font-weight: 700; font-size: 0.85rem; border: 1.5px solid #cbd5e1; display: inline-flex; align-items: center; gap: 0.5rem;">
                            <i class="fa fa-external-link-alt"></i> Ver Formulario de Registro
                        </a>
                    </div>
                </div>

                <!-- Notificaciones de Éxito / Info -->
                <c:if test="${not empty mensajeExito}">
                    <div style="background-color: #d1fae5; border: 1.5px solid #34d399; color: #065f46; padding: 1rem 1.25rem; border-radius: 12px; margin-bottom: 1.5rem; display: flex; align-items: center; gap: 0.75rem; box-shadow: 0 4px 12px rgba(5, 150, 105, 0.1);">
                        <i class="fa fa-check-circle" style="font-size: 1.35rem; color: #059669;"></i>
                        <div>
                            <strong style="display: block; font-size: 0.95rem;">Acción completada con éxito</strong>
                            <span style="font-size: 0.88rem;">${mensajeExito}</span>
                        </div>
                    </div>
                </c:if>

                <div style="display: flex; gap: 1.75rem; align-items: flex-start;">
                    <!-- Columna Izquierda: Tabla de Fichas Pendientes -->
                    <div style="flex: 1.5;">
                        <div style="background: #ffffff; border-radius: 16px; border: 1px solid #e2e8f0; padding: 1.75rem; box-shadow: 0 4px 20px rgba(0,0,0,0.03);">
                            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 1.25rem; border-bottom: 2px solid #f1f5f9; padding-bottom: 0.75rem;">
                                <h3 style="color: #004884; font-size: 1.15rem; font-weight: 800; margin: 0; display: flex; align-items: center; gap: 0.5rem;">
                                    <i class="fa fa-inbox" style="color: #008dd2;"></i> Expedientes Pendientes de Revisión
                                </h3>
                                <span style="background: #e0f2fe; color: #004884; font-size: 0.8rem; font-weight: 800; padding: 0.25rem 0.75rem; border-radius: 20px;">
                                    ${listaPendientes != null ? listaPendientes.size() : 0} por validar
                                </span>
                            </div>

                            <div style="overflow-x: auto;">
                                <table style="width: 100%; border-collapse: collapse; text-align: left; font-size: 0.88rem;">
                                    <thead>
                                        <tr style="border-bottom: 1.5px solid #e2e8f0; color: #64748b; font-size: 0.8rem; font-weight: 700; text-transform: uppercase; letter-spacing: 0.5px;">
                                            <th style="padding: 0.75rem 0.5rem;">Personal</th>
                                            <th style="padding: 0.75rem 0.5rem;">Documento</th>
                                            <th style="padding: 0.75rem 0.5rem;">Cargo</th>
                                            <th style="padding: 0.75rem 0.5rem;">Régimen / Marcaje</th>
                                            <th style="padding: 0.75rem 0.5rem;">Estado</th>
                                            <th style="padding: 0.75rem 0.5rem; text-align: center;">Acción</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach items="${listaPendientes}" var="p">
                                            <tr style="border-bottom: 1px solid #f1f5f9; transition: background 0.2s;" onmouseover="this.style.background='#f8fafc'" onmouseout="this.style.background='transparent'">
                                                <td style="padding: 0.85rem 0.5rem;">
                                                    <div style="font-weight: 800; color: #1e293b;">${p.nombres} ${p.apellidos}</div>
                                                    <small style="color: #64748b; font-size: 0.78rem;">${p.carrera}</small>
                                                </td>
                                                <td style="padding: 0.85rem 0.5rem;">
                                                    <span class="val-badge-doc">${p.tipoDocumento}: ${p.dni}</span>
                                                </td>
                                                <td style="padding: 0.85rem 0.5rem; font-weight: 700; color: #004884;">
                                                    ${p.cargo}
                                                </td>
                                                <td style="padding: 0.85rem 0.5rem;">
                                                    <div style="font-size: 0.82rem; font-weight: 600; color: #334155;">${p.regimen}</div>
                                                    <div style="font-size: 0.78rem; margin-top: 2px;">
                                                        <c:choose>
                                                            <c:when test="${p.codigoMarcaje == 'NINGUNO' || empty p.codigoMarcaje}">
                                                                <span style="color: #94a3b8; font-style: italic;">Sin marcaje (Tercero)</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="val-badge-marcaje"><i class="fa fa-fingerprint"></i> ${p.codigoMarcaje}</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </div>
                                                </td>
                                                <td style="padding: 0.85rem 0.5rem;">
                                                    <span class="pill-estado pill-pendiente">
                                                        <i class="fa fa-clock"></i> ${p.estadoRegistro}
                                                    </span>
                                                </td>
                                                <td style="padding: 0.85rem 0.5rem; text-align: center;">
                                                    <button type="button" 
                                                            class="btn-ver-ficha"
                                                            data-id="${p.idPersonal}"
                                                            data-nombre="${p.nombres} ${p.apellidos}"
                                                            data-tipodoc="${p.tipoDocumento}"
                                                            data-dni="${p.dni}"
                                                            data-sexo="${p.sexo}"
                                                            data-fechanac="${p.fechaNacimiento}"
                                                            data-celular="${p.celularPersonal}"
                                                            data-emergencia="${p.celularEmergencia}"
                                                            data-direccion="${p.direccion}"
                                                            data-distrito="${p.distrito}"
                                                            data-regimen="${p.regimen}"
                                                            data-marcaje="${p.codigoMarcaje}"
                                                            data-cargo="${p.cargo}"
                                                            data-fechainicio="${p.fechaInicioLaboral}"
                                                            data-laboroant="${p.laboroAnteriormente}"
                                                            data-servant="${p.servicioAnterior}"
                                                            data-carrera="${p.carrera}"
                                                            data-grado="${p.gradoAcademico}"
                                                            data-cep="${p.colegiaturaCep}"
                                                            data-esthab="${p.estadoHabilitacion}"
                                                            data-vigencia="${p.vigenciaHabilitacion}"
                                                            data-tieneesp="${p.tieneEspecialidad}"
                                                            data-esp1="${p.especialidad1}"
                                                            data-estadoesp1="${p.estadoEspecialidad1}"
                                                            data-cicloesp1="${p.cicloEspecialidad1}"
                                                            data-rne1="${p.rneEspecialidad1}"
                                                            data-tieneesp2="${p.tieneEspecialidad2}"
                                                            data-esp2="${p.especialidad2}"
                                                            data-estadoesp2="${p.estadoEspecialidad2}"
                                                            data-rne2="${p.rneEspecialidad2}"
                                                            data-tienemaestria="${p.tieneMaestria}"
                                                            data-mencionmaestria="${p.mencionMaestria}"
                                                            data-estadomaestria="${p.estadoMaestria}"
                                                            data-tienedoctorado="${p.tieneDoctorado}"
                                                            data-menciondoctorado="${p.mencionDoctorado}"
                                                            data-estadodoctorado="${p.estadoDoctorado}"
                                                            data-archsunedu="${p.archivoSunedu}"
                                                            data-archhab="${p.archivoHabilitacion}"
                                                            data-archdni="${p.archivoDni}"
                                                            data-fotoperfil="${p.fotoPerfil}"
                                                            data-grupo="${p.grupoOcupacional}"
                                                            data-rol="${p.rolSistema}"
                                                            data-idservicio="${p.idServicio}"
                                                            data-estado="${p.estadoRegistro}"
                                                            style="background-color: #004884; color: #ffffff; border: none; border-radius: 8px; padding: 0.45rem 0.85rem; font-weight: 700; font-size: 0.8rem; cursor: pointer; display: inline-flex; align-items: center; gap: 0.35rem; transition: background 0.2s;"
                                                            onclick="mostrarDetalleFicha(this)">
                                                        <i class="fa fa-id-card"></i> Revisar
                                                    </button>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                        <c:if test="${empty listaPendientes}">
                                            <tr>
                                                <td colspan="6" style="padding: 3rem 1.5rem; text-align: center; color: #64748b;">
                                                    <div style="width: 60px; height: 60px; border-radius: 50%; background: #d1fae5; color: #059669; display: flex; align-items: center; justify-content: center; font-size: 2rem; margin: 0 auto 1rem auto;">
                                                        <i class="fa fa-check"></i>
                                                    </div>
                                                    <strong style="color: #0f172a; font-size: 1.05rem; display: block; margin-bottom: 0.25rem;">¡Bandeja al día!</strong>
                                                    No hay expedientes pendientes de validación en este momento.
                                                </td>
                                            </tr>
                                        </c:if>
                                    </tbody>
                                </table>
                            </div>

                            <!-- Bloque de Asignación de Nivel y Servicio al Aprobar -->
                            <div id="boxAsignacionAprobacion" style="display: none; background: #f0f9ff; border: 1.5px solid #bae6fd; border-radius: 12px; padding: 1rem 1.25rem; margin-top: 1.35rem;">
                                <div style="font-size: 0.82rem; font-weight: 800; color: #004884; margin-bottom: 0.65rem;">
                                    <i class="fa fa-user-gear" style="color: #0284c7;"></i> Asignación de Nivel / Rol y Servicio al Aprobar Solicitud
                                </div>
                                <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 0.85rem;">
                                    <div>
                                        <label style="display: block; font-size: 0.76rem; font-weight: 700; color: #334155; margin-bottom: 0.25rem;">Nivel / Rol de Acceso</label>
                                        <select id="cboRolAprobar" style="width: 100%; height: 38px; border-radius: 8px; border: 1.5px solid #7dd3fc; padding: 0 0.65rem; font-size: 0.84rem; font-weight: 800; color: #004884; background: #ffffff;">
                                            <option value="TECNICO">TECNICO</option>
                                            <option value="LICENCIADO">LICENCIADO</option>
                                            <option value="SUPERVISORA I">SUPERVISORA I</option>
                                            <option value="SUPERVISORA II">SUPERVISORA II</option>
                                            <option value="DIRECTORA">DIRECTORA</option>
                                            <option value="ADMINISTRATIVO">ADMINISTRATIVO</option>
                                        </select>
                                    </div>
                                    <div>
                                        <label style="display: block; font-size: 0.76rem; font-weight: 700; color: #334155; margin-bottom: 0.25rem;">Servicio Inicial Asignado</label>
                                        <select id="cboServicioAprobar" style="width: 100%; height: 38px; border-radius: 8px; border: 1.5px solid #cbd5e1; padding: 0 0.65rem; font-size: 0.84rem; font-weight: 700; color: #0f172a; background: #ffffff;">
                                            <c:forEach items="${servicios}" var="srv">
                                                <option value="${srv.idServicio}">${srv.nombre}</option>
                                            </c:forEach>
                                        </select>
                                    </div>
                                </div>
                            </div>

                            <!-- Botonera Inferior Global -->
                            <div style="display: flex; gap: 1rem; align-items: center; margin-top: 1.25rem; border-top: 1px solid #f1f5f9; padding-top: 1.25rem; flex-wrap: wrap;">
                                <button type="button" id="btnActAprobar" class="btn-val-aprobar" style="opacity: 0.45; pointer-events: none;" onclick="ejecutarAccionValidacion('APROBADO')">
                                    <i class="fa fa-check-circle"></i> Aprobar Ficha y Habilitar Acceso
                                </button>
                                <button type="button" id="btnActObservar" class="btn-val-observar" style="opacity: 0.45; pointer-events: none;" onclick="ejecutarAccionValidacion('OBSERVADO')">
                                    <i class="fa fa-eye"></i> Observar
                                </button>
                                <button type="button" id="btnActRechazar" class="btn-val-rechazar" style="opacity: 0.45; pointer-events: none;" onclick="ejecutarAccionValidacion('RECHAZADO')">
                                    <i class="fa fa-times-circle"></i> Rechazar
                                </button>
                                <span id="lblFichaSel" style="font-size: 0.85rem; color: #64748b; margin-left: auto; font-weight: 600;">
                                    (Seleccione una ficha con "Revisar")
                                </span>
                            </div>
                        </div>
                    </div>

                    <!-- Columna Derecha: Expediente Hospitalario y Documentación Probatoria -->
                    <div style="flex: 1.2;">
                        <div style="background: #ffffff; border-radius: 16px; border: 1px solid #e2e8f0; padding: 1.75rem; box-shadow: 0 4px 20px rgba(0,0,0,0.03); position: sticky; top: 1rem;">
                            <div style="display: flex; align-items: center; gap: 0.6rem; margin-bottom: 1.25rem; border-bottom: 2px solid #f1f5f9; padding-bottom: 0.75rem;">
                                <div style="width: 32px; height: 32px; border-radius: 8px; background: #e0f2fe; color: #004884; display: flex; align-items: center; justify-content: center; font-size: 0.95rem;">
                                    <i class="fa fa-clipboard-check"></i>
                                </div>
                                <h4 style="margin: 0; color: #004884; font-size: 1.05rem; font-weight: 800;">
                                    Expediente Hospitalario del Personal
                                </h4>
                            </div>

                            <!-- Placeholder Inicial -->
                            <div id="boxPlaceholder" style="border: 2px dashed #cbd5e1; border-radius: 14px; padding: 3.5rem 1.5rem; text-align: center; background: #f8fafc;">
                                <div style="width: 65px; height: 65px; border-radius: 50%; background: #ffffff; color: #94a3b8; display: flex; align-items: center; justify-content: center; font-size: 2.25rem; margin: 0 auto 1rem auto; box-shadow: 0 4px 10px rgba(0,0,0,0.05);">
                                    <i class="fa fa-user-clock"></i>
                                </div>
                                <h5 style="color: #334155; margin: 0 0 0.4rem 0; font-size: 0.95rem; font-weight: 700;">Ninguna ficha seleccionada</h5>
                                <p style="margin: 0; color: #64748b; font-size: 0.83rem; line-height: 1.4;">
                                    Haga clic en <strong>"Revisar"</strong> en cualquier expediente para cotejar los datos personales, laborales y sus constancias de SUNEDU / CEP.
                                </p>
                            </div>

                            <!-- Detalle del Expediente -->
                            <div id="boxDetalle" style="display: none;">
                                <div style="text-align: center; margin-bottom: 1.25rem; padding-bottom: 1.25rem; border-bottom: 1px solid #e2e8f0;">
                                    <div style="width: 96px; height: 96px; border-radius: 12px; background: #e0f2fe; color: #004884; display: inline-flex; align-items: center; justify-content: center; font-size: 2.4rem; border: 3px solid #008dd2; margin-bottom: 0.5rem; overflow: hidden;">
                                        <img id="detImgFoto" src="" alt="Foto" style="width: 100%; height: 100%; object-fit: cover; display: none;" onerror="this.style.display='none'; document.getElementById('detIcoFoto').style.display='block';">
                                        <i class="fa fa-user-nurse" id="detIcoFoto"></i>
                                    </div>
                                    <h4 id="detNombre" style="color: #004884; font-weight: 800; font-size: 1.15rem; margin: 0 0 0.35rem 0; text-transform: uppercase;">-</h4>
                                    <div style="display: flex; gap: 0.5rem; justify-content: center; align-items: center;">
                                        <span id="detCargoBadge" style="background: #004884; color: #ffffff; font-size: 0.75rem; font-weight: 700; padding: 0.2rem 0.6rem; border-radius: 6px;">-</span>
                                        <span id="detEstadoBadge" class="pill-estado pill-pendiente">PENDIENTE</span>
                                    </div>
                                </div>

                                <div style="display: flex; flex-direction: column; gap: 0.85rem; max-height: 520px; overflow-y: auto; padding-right: 0.25rem;">
                                    <!-- 1. Identificación -->
                                    <div style="background: #f8fafc; border-radius: 10px; border: 1px solid #e2e8f0; padding: 0.85rem 1rem;">
                                        <div style="font-weight: 800; color: #004884; font-size: 0.825rem; margin-bottom: 0.4rem;"><i class="fa fa-id-card"></i> 1. Identificación y Personales</div>
                                        <div class="info-pill-item"><span class="info-label">Documento:</span><span class="info-value" id="detDocCompleto">-</span></div>
                                        <div class="info-pill-item"><span class="info-label">Sexo:</span><span class="info-value" id="detSexo">-</span></div>
                                        <div class="info-pill-item"><span class="info-label">Fecha Nacimiento:</span><span class="info-value" id="detFechaNac">-</span></div>
                                    </div>

                                    <!-- 2. Contacto y Domicilio -->
                                    <div style="background: #f8fafc; border-radius: 10px; border: 1px solid #e2e8f0; padding: 0.85rem 1rem;">
                                        <div style="font-weight: 800; color: #004884; font-size: 0.825rem; margin-bottom: 0.4rem;"><i class="fa fa-phone"></i> 2. Contacto y Domicilio</div>
                                        <div class="info-pill-item"><span class="info-label">Celular Personal:</span><span class="info-value" id="detCelular" style="color: #0284c7;">-</span></div>
                                        <div class="info-pill-item"><span class="info-label">Emergencia:</span><span class="info-value" id="detEmergencia" style="color: #dc2626;">-</span></div>
                                        <div class="info-pill-item"><span class="info-label">Distrito:</span><span class="info-value" id="detDistrito">-</span></div>
                                        <div class="info-pill-item"><span class="info-label">Dirección:</span><span class="info-value" id="detDireccion" style="font-size: 0.78rem;">-</span></div>
                                    </div>

                                    <!-- 3. Situación Laboral e Historial INEN -->
                                    <div style="background: #f8fafc; border-radius: 10px; border: 1px solid #e2e8f0; padding: 0.85rem 1rem;">
                                        <div style="font-weight: 800; color: #004884; font-size: 0.825rem; margin-bottom: 0.4rem;"><i class="fa fa-hospital-user"></i> 3. Información Laboral INEN</div>
                                        <div class="info-pill-item"><span class="info-label">Régimen:</span><span class="info-value" id="detRegimen">-</span></div>
                                        <div class="info-pill-item"><span class="info-label">Cód. Marcaje:</span><span class="info-value" id="detMarcaje" style="color: #0369a1; font-family: monospace;">-</span></div>
                                        <div class="info-pill-item"><span class="info-label">Inicio Laboral:</span><span class="info-value" id="detFechaInicio">-</span></div>
                                        <div class="info-pill-item"><span class="info-label">¿Laboró antes en INEN?:</span><span class="info-value" id="detLaboroAnt">-</span></div>
                                        <div class="info-pill-item" id="rowServAnt" style="display: none;"><span class="info-label">Servicio Anterior:</span><span class="info-value" id="detServAnt" style="color: #004884;">-</span></div>
                                    </div>

                                    <!-- 4. Formación Académica -->
                                    <div style="background: #f8fafc; border-radius: 10px; border: 1px solid #e2e8f0; padding: 0.85rem 1rem;">
                                        <div style="font-weight: 800; color: #004884; font-size: 0.825rem; margin-bottom: 0.4rem;"><i class="fa fa-graduation-cap"></i> 4. Formación Académica (SUNEDU)</div>
                                        <div class="info-pill-item"><span class="info-label">Grado / Nivel:</span><span class="info-value" id="detGrado">-</span></div>
                                        <div class="info-pill-item"><span class="info-label">Carrera / Profesión:</span><span class="info-value" id="detCarrera">-</span></div>
                                        <div id="subDetEspVal" style="display: none;">
                                            <div class="info-pill-item"><span class="info-label">Especialidad 1:</span><span class="info-value" id="detEsp1">-</span></div>
                                            <div class="info-pill-item"><span class="info-label">Situación 1:</span><span class="info-value" id="detEstadoEsp1">-</span></div>
                                            <div class="info-pill-item"><span class="info-label">RNE N° 1:</span><span class="info-value" id="detRne1" style="font-family: monospace;">-</span></div>
                                        </div>
                                        <div id="subDetEsp2Val" style="display: none; border-top: 1px dashed #cbd5e1; margin-top: 0.35rem; padding-top: 0.35rem;">
                                            <div class="info-pill-item"><span class="info-label">Especialidad 2:</span><span class="info-value" id="detEsp2">-</span></div>
                                            <div class="info-pill-item"><span class="info-label">Situación 2:</span><span class="info-value" id="detEstadoEsp2">-</span></div>
                                            <div class="info-pill-item"><span class="info-label">RNE N° 2:</span><span class="info-value" id="detRne2" style="font-family: monospace;">-</span></div>
                                        </div>
                                        <div id="subDetMaestriaVal" style="display: none;">
                                            <div class="info-pill-item"><span class="info-label">Maestría:</span><span class="info-value" id="detMaestria">-</span></div>
                                            <div class="info-pill-item"><span class="info-label">Estado Maestría:</span><span class="info-value" id="detEstadoMaestria">-</span></div>
                                        </div>
                                        <div id="subDetDoctoradoVal" style="display: none;">
                                            <div class="info-pill-item"><span class="info-label">Doctorado:</span><span class="info-value" id="detDoctorado">-</span></div>
                                            <div class="info-pill-item"><span class="info-label">Estado Doctorado:</span><span class="info-value" id="detEstadoDoctorado">-</span></div>
                                        </div>
                                    </div>

                                    <!-- 5. Colegiatura y Habilitación CEP -->
                                    <div style="background: #f8fafc; border-radius: 10px; border: 1px solid #e2e8f0; padding: 0.85rem 1rem;" id="boxCepVal">
                                        <div style="font-weight: 800; color: #004884; font-size: 0.825rem; margin-bottom: 0.4rem;"><i class="fa fa-certificate"></i> 5. Colegiatura y Habilitación CEP</div>
                                        <div class="info-pill-item"><span class="info-label">Colegiatura CEP:</span><span class="info-value" id="detCep" style="color: #004884; font-family: monospace;">-</span></div>
                                        <div class="info-pill-item"><span class="info-label">Condición:</span><span class="info-value" id="detEstHab" style="font-weight: 800;">-</span></div>
                                        <div class="info-pill-item"><span class="info-label">Vigencia hasta:</span><span class="info-value" id="detVigencia">-</span></div>
                                    </div>

                                    <!-- 6. Documentos Probatorios Adjuntos (SUNEDU, CEP, DNI) -->
                                    <div style="background: #f0fdf4; border-radius: 10px; border: 1.5px solid #86efac; padding: 0.85rem 1rem;">
                                        <div style="font-weight: 800; color: #166534; font-size: 0.825rem; margin-bottom: 0.4rem;">
                                             <i class="fa fa-folder-open"></i> 6. Documentos Probatorios Adjuntos
                                        </div>
                                        
                                        <!-- Constancia SUNEDU -->
                                        <div class="doc-item-row">
                                            <div>
                                                <i class="fa fa-graduation-cap" style="color: #0284c7;"></i>
                                                <strong style="margin-left: 4px;">Constancia SUNEDU:</strong>
                                                <div id="lblDocSunedu" style="font-size: 0.75rem; color: #64748b; font-family: monospace;">constancia_sunedu.pdf</div>
                                            </div>
                                            <button type="button" onclick="abrirModalDocSunedu()" style="background: #0284c7; color: #ffffff; border: none; padding: 0.35rem 0.65rem; border-radius: 6px; font-weight: 700; font-size: 0.75rem; cursor: pointer; display: inline-flex; align-items: center; gap: 0.25rem;">
                                                <i class="fa fa-search"></i> Cotejar
                                            </button>
                                        </div>

                                        <!-- Habilitación CEP -->
                                        <div class="doc-item-row" id="rowDocCepVal">
                                            <div>
                                                <i class="fa fa-certificate" style="color: #059669;"></i>
                                                <strong style="margin-left: 4px;">Habilidad CEP (PDF):</strong>
                                                <div id="lblDocCep" style="font-size: 0.75rem; color: #64748b; font-family: monospace;">constancia_cep.pdf</div>
                                            </div>
                                            <span style="background: #dcfce7; color: #166534; font-size: 0.75rem; font-weight: 700; padding: 0.2rem 0.5rem; border-radius: 4px;">
                                                <i class="fa fa-check"></i> Adjunta
                                            </span>
                                        </div>

                                        <!-- Documento DNI -->
                                        <div class="doc-item-row">
                                            <div>
                                                <i class="fa fa-id-card" style="color: #004884;"></i>
                                                <strong style="margin-left: 4px;">Documento DNI / CE:</strong>
                                                <div id="lblDocDni" style="font-size: 0.75rem; color: #64748b; font-family: monospace;">documento_identidad.pdf</div>
                                            </div>
                                            <span style="background: #e0f2fe; color: #004884; font-size: 0.75rem; font-weight: 700; padding: 0.2rem 0.5rem; border-radius: 4px;">
                                                <i class="fa fa-check"></i> Adjunta
                                            </span>
                                        </div>

                                        <!-- Foto Oficial -->
                                        <div class="doc-item-row">
                                            <div>
                                                <i class="fa fa-camera" style="color: #059669;"></i>
                                                <strong style="margin-left: 4px;">Foto de Perfil:</strong>
                                                <div id="lblDocFoto" style="font-size: 0.75rem; color: #64748b; font-family: monospace;">foto_perfil.png</div>
                                            </div>
                                            <span style="background: #f1f5f9; color: #334155; font-size: 0.75rem; font-weight: 700; padding: 0.2rem 0.5rem; border-radius: 4px;">
                                                <i class="fa fa-image"></i> Registrada
                                            </span>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <!-- MODAL DE VISUALIZACIÓN Y COTEJO SUNEDU -->
    <div class="doc-modal-overlay" id="modalDocSunedu" style="display: none;">
        <div class="doc-modal-card">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 1rem; border-bottom: 1.5px solid #e2e8f0; padding-bottom: 0.75rem;">
                <div>
                    <h4 style="margin: 0; color: #004884; font-size: 1.2rem; font-weight: 800; display: flex; align-items: center; gap: 0.5rem;">
                        <i class="fa fa-graduation-cap" style="color: #0284c7;"></i> Cotejo de Constancia SUNEDU en Línea
                    </h4>
                    <small style="color: #64748b;">Registro Nacional de Grados Académicos y Títulos Profesionales</small>
                </div>
                <button type="button" onclick="cerrarModalDocSunedu()" style="background: transparent; border: none; font-size: 1.35rem; color: #94a3b8; cursor: pointer;">
                    <i class="fa fa-times"></i>
                </button>
            </div>
            <div id="valVisorSuneduCont" style="border: 1px solid #cbd5e1; border-radius: 8px; overflow: hidden; background: #f8fafc; text-align: center; margin-bottom: 1rem;">
                <img src="img/ejemplo_sunedu.png" alt="Constancia SUNEDU" style="max-width: 100%; height: auto; display: block; margin: 0 auto;">
            </div>
            <div style="display: flex; justify-content: space-between; align-items: center;">
                <span style="font-size: 0.85rem; color: #059669; font-weight: 700;">
                    <i class="fa fa-check-circle"></i> Documento verificado con registro en línea
                </span>
                <button type="button" onclick="cerrarModalDocSunedu()" style="background: #004884; color: #ffffff; border: none; padding: 0.6rem 1.25rem; border-radius: 8px; font-weight: 700; cursor: pointer;">
                    Cerrar Vista Previa
                </button>
            </div>
        </div>
    </div>

    <!-- MODAL DE CREDENCIALES PROVISIONALES GENERADAS -->
    <c:if test="${not empty aprobadoReciente}">
        <div class="credenciales-modal-overlay" id="modalCredenciales">
            <div class="credenciales-card">
                <div style="width: 72px; height: 72px; border-radius: 50%; background: #d1fae5; color: #059669; display: flex; align-items: center; justify-content: center; font-size: 2.5rem; margin: 0 auto 1.25rem auto;">
                    <i class="fa fa-key"></i>
                </div>
                <h3 style="color: #004884; font-size: 1.45rem; font-weight: 800; margin: 0 0 0.5rem 0;">
                    ¡Credenciales Provisionales Generadas!
                </h3>
                <p style="color: #64748b; font-size: 0.9rem; margin: 0 0 1.5rem 0; line-height: 1.4;">
                    El personal ha sido <strong>APROBADO</strong>. Entregue las siguientes credenciales para su primer ingreso al sistema SIGPE-INEN:
                </p>

                <div class="cred-box">
                    <div class="cred-row">
                        <span style="color: #64748b; font-weight: 600;">Personal:</span>
                        <strong style="color: #0f172a; text-transform: uppercase;">${aprobadoReciente.nombres} ${aprobadoReciente.apellidos}</strong>
                    </div>
                    <div class="cred-row">
                        <span style="color: #64748b; font-weight: 600;">Cargo:</span>
                        <strong style="color: #004884;">${aprobadoReciente.cargo}</strong>
                    </div>
                    <div class="cred-row">
                        <span style="color: #64748b; font-weight: 600;">Usuario Provisional:</span>
                        <span class="cred-val" id="credUsuario">${usuarioProv}</span>
                    </div>
                    <div class="cred-row">
                        <span style="color: #64748b; font-weight: 600;">Contraseña Provisional:</span>
                        <span class="cred-val" id="credClave">${claveProv}</span>
                    </div>
                </div>

                <div style="background: #e0f2fe; border-radius: 8px; padding: 0.75rem 1rem; color: #0369a1; font-size: 0.8rem; margin-bottom: 1.5rem; text-align: left;">
                    <i class="fa fa-info-circle"></i> <strong>Instrucción:</strong> Al iniciar sesión por primera vez con estas credenciales, el sistema le solicitará cambiar la contraseña provisional por su clave personal definitiva.
                </div>

                <div style="display: flex; gap: 0.75rem; justify-content: center;">
                    <button type="button" onclick="copiarCredenciales()" style="background: #004884; color: #ffffff; border: none; padding: 0.75rem 1.25rem; border-radius: 10px; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center; gap: 0.5rem; font-size: 0.9rem;">
                        <i class="fa fa-copy"></i> Copiar Credenciales
                    </button>
                    <button type="button" onclick="window.print()" style="background: #008dd2; color: #ffffff; border: none; padding: 0.75rem 1.25rem; border-radius: 10px; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center; gap: 0.5rem; font-size: 0.9rem;">
                        <i class="fa fa-print"></i> Imprimir Constancia
                    </button>
                    <button type="button" onclick="cerrarModalCredenciales()" style="background: #f1f5f9; color: #475569; border: 1px solid #cbd5e1; padding: 0.75rem 1.25rem; border-radius: 10px; font-weight: 700; cursor: pointer; font-size: 0.9rem;">
                        Cerrar
                    </button>
                </div>
            </div>
        </div>
    </c:if>

    <!-- Script de Selección Dinámica y Cotejo -->
    <script>
        let fichaSeleccionadaId = null;
        let rutaSuneduActualVal = '';

        function mostrarDetalleFicha(btn) {
            fichaSeleccionadaId = btn.getAttribute('data-id');
            const d = btn.dataset;

            document.getElementById('boxPlaceholder').style.display = 'none';
            document.getElementById('boxDetalle').style.display = 'block';

            // Foto de perfil en el encabezado del detalle
            const imgFoto = document.getElementById('detImgFoto');
            const icoFoto = document.getElementById('detIcoFoto');
            if (d.fotoperfil && d.fotoperfil !== 'default_nurse.png' && d.fotoperfil !== 'foto_perfil.png') {
                imgFoto.src = d.fotoperfil;
                imgFoto.style.display = 'block';
                icoFoto.style.display = 'none';
            } else {
                imgFoto.style.display = 'none';
                icoFoto.style.display = 'block';
            }
            rutaSuneduActualVal = d.archsunedu || 'constancia_sunedu.pdf';

            // Datos Personales
            document.getElementById('detNombre').innerText = d.nombre;
            document.getElementById('detCargoBadge').innerText = d.cargo;
            document.getElementById('detDocCompleto').innerText = d.tipodoc + ': ' + d.dni;
            document.getElementById('detSexo').innerText = d.sexo;
            document.getElementById('detFechaNac').innerText = d.fechanac || 'No especificada';

            // Contacto
            document.getElementById('detCelular').innerText = d.celular || 'No registrado';
            document.getElementById('detEmergencia').innerText = d.emergencia || 'No registrado';
            document.getElementById('detDistrito').innerText = d.distrito || 'LIMA';
            document.getElementById('detDireccion').innerText = d.direccion || 'No especificada';

            // Laboral
            document.getElementById('detRegimen').innerText = d.regimen;
            document.getElementById('detMarcaje').innerText = (d.marcaje && d.marcaje !== 'NINGUNO') ? d.marcaje : 'Sin Marcaje (Tercero)';
            document.getElementById('detFechaInicio').innerText = d.fechainicio || 'No especificada';

            // Pre-historial INEN
            document.getElementById('detLaboroAnt').innerText = d.laboroant === 'SI' ? 'SÍ (Personal con experiencia previa)' : 'NO (Nuevo ingreso)';
            if (d.laboroant === 'SI' && d.servant && d.servant !== 'NINGUNO') {
                document.getElementById('rowServAnt').style.display = 'flex';
                document.getElementById('detServAnt').innerText = d.servant;
            } else {
                document.getElementById('rowServAnt').style.display = 'none';
            }

            // Formación
            document.getElementById('detGrado').innerText = d.grado;
            document.getElementById('detCarrera').innerText = d.carrera;
            
            // Colegiatura y Habilitación
            document.getElementById('detCep').innerText = (d.cep && d.cep !== '0000') ? 'CEP ' + d.cep : 'No Aplica';
            document.getElementById('detEstHab').innerText = d.esthab || 'HABIL';
            document.getElementById('detEstHab').style.color = (d.esthab === 'HABIL') ? '#059669' : '#d97706';
            document.getElementById('detVigencia').innerText = d.vigencia || 'No requerida / No adjunta';

            if (d.cep === '0000' || !d.carrera.includes('ENFERMERÍA')) {
                document.getElementById('boxCepVal').style.display = 'none';
            } else {
                document.getElementById('boxCepVal').style.display = 'block';
            }

            // Segunda Especialidad
            if (d.tieneesp === 'SI') {
                document.getElementById('subDetEspVal').style.display = 'block';
                document.getElementById('detEsp1').innerText = d.esp1 || '-';
                document.getElementById('detEstadoEsp1').innerText = (d.estadoesp1 || 'TITULADO') + (d.cicloesp1 ? ' (' + d.cicloesp1 + ')' : '');
                document.getElementById('detRne1').innerText = d.rne1 || 'En trámite / Estudiante';

                if (d.tieneesp2 === 'SI' && d.esp2) {
                    document.getElementById('subDetEsp2Val').style.display = 'block';
                    document.getElementById('detEsp2').innerText = d.esp2;
                    document.getElementById('detEstadoEsp2').innerText = d.estadoesp2 || 'TITULADO';
                    document.getElementById('detRne2').innerText = d.rne2 || 'En trámite';
                } else {
                    document.getElementById('subDetEsp2Val').style.display = 'none';
                }
            } else {
                document.getElementById('subDetEspVal').style.display = 'none';
                document.getElementById('subDetEsp2Val').style.display = 'none';
            }

            // Maestría
            if (d.tienemaestria === 'SI') {
                document.getElementById('subDetMaestriaVal').style.display = 'block';
                document.getElementById('detMaestria').innerText = d.mencionmaestria || '-';
                document.getElementById('detEstadoMaestria').innerText = d.estadomaestria || 'GRADUADO';
            } else {
                document.getElementById('subDetMaestriaVal').style.display = 'none';
            }

            // Doctorado
            if (d.tienedoctorado === 'SI') {
                document.getElementById('subDetDoctoradoVal').style.display = 'block';
                document.getElementById('detDoctorado').innerText = d.menciondoctorado || '-';
                document.getElementById('detEstadoDoctorado').innerText = d.estadodoctorado || 'DOCTOR';
            } else {
                document.getElementById('subDetDoctoradoVal').style.display = 'none';
            }

            // Documentos
            document.getElementById('lblDocSunedu').innerText = d.archsunedu || 'constancia_sunedu.pdf';
            document.getElementById('lblDocCep').innerText = d.archhab || 'constancia_cep.pdf';
            document.getElementById('lblDocDni').innerText = d.archdni || 'documento_identidad.pdf';
            document.getElementById('lblDocFoto').innerText = d.fotoperfil || 'foto_perfil.png';

            if (d.cep === '0000' || !d.carrera.includes('ENFERMERÍA')) {
                document.getElementById('rowDocCepVal').style.display = 'none';
            } else {
                document.getElementById('rowDocCepVal').style.display = 'flex';
            }

            // Habilitar botonera y bloque de asignación de nivel y servicio
            const boxAsig = document.getElementById('boxAsignacionAprobacion');
            if (boxAsig) boxAsig.style.display = 'block';
            const cboRol = document.getElementById('cboRolAprobar');
            if (cboRol) {
                cboRol.value = d.rol || d.grupo || 'LICENCIADO';
            }
            const cboSrv = document.getElementById('cboServicioAprobar');
            if (cboSrv && d.idservicio) {
                cboSrv.value = d.idservicio;
            }

            document.getElementById('lblFichaSel').innerText = 'Ficha seleccionada #' + fichaSeleccionadaId + ' • ' + d.nombre;
            ['btnActAprobar', 'btnActObservar', 'btnActRechazar'].forEach(id => {
                const b = document.getElementById(id);
                b.style.opacity = '1';
                b.style.pointerEvents = 'auto';
            });
        }

        function abrirModalDocSunedu() {
            const cont = document.getElementById('valVisorSuneduCont');
            if (rutaSuneduActualVal && rutaSuneduActualVal.startsWith('uploads/')) {
                cont.innerHTML = '<iframe src="' + rutaSuneduActualVal + '" style="width:100%; height:460px; border:none;"></iframe>';
            } else {
                cont.innerHTML = '<img src="img/ejemplo_sunedu.png" alt="Constancia SUNEDU" style="max-width: 100%; height: auto; display: block; margin: 0 auto;">';
            }
            document.getElementById('modalDocSunedu').style.display = 'flex';
        }
        function cerrarModalDocSunedu() {
            document.getElementById('modalDocSunedu').style.display = 'none';
        }

        function ejecutarAccionValidacion(nuevoEstado) {
            if (!fichaSeleccionadaId) {
                alert('Por favor seleccione una ficha de personal de la lista primero.');
                return;
            }

            const rolSel = document.getElementById('cboRolAprobar') ? document.getElementById('cboRolAprobar').value : 'LICENCIADO';
            const srvSel = document.getElementById('cboServicioAprobar') ? document.getElementById('cboServicioAprobar').value : '1';

            let confirmMsg = '';
            if (nuevoEstado === 'APROBADO') {
                confirmMsg = '¿Está seguro de APROBAR este expediente tras validar los documentos probatorios?\n\nNivel asignado: ' + rolSel + '\nAl aprobar, el personal ingresará al Directorio y se generarán sus credenciales de acceso.';
            } else if (nuevoEstado === 'OBSERVADO') {
                confirmMsg = '¿Desea marcar esta ficha como OBSERVADA?\n\nEl expediente requerirá subsanación por parte del colaborador.';
            } else if (nuevoEstado === 'RECHAZADO') {
                confirmMsg = '¿Está seguro de RECHAZAR definitivamente esta ficha?';
            }

            if (confirm(confirmMsg)) {
                window.location.href = 'Controlador?accion=cambiarestado&id=' + fichaSeleccionadaId + '&estado=' + nuevoEstado + '&rol=' + encodeURIComponent(rolSel) + '&idServicio=' + encodeURIComponent(srvSel);
            }
        }

        function copiarCredenciales() {
            const u = document.getElementById('credUsuario').innerText;
            const c = document.getElementById('credClave').innerText;
            const texto = 'CREDENCIALES DE ACCESO SIGPE-INEN\nUsuario Provisional: ' + u + '\nContraseña Provisional: ' + c + '\nEnlace: http://localhost:8082/SIGPE-INEN/login.jsp';
            
            navigator.clipboard.writeText(texto).then(() => {
                alert('¡Credenciales copiadas al portapapeles con éxito!\n\nPuede entregárselas al colaborador.');
            }).catch(err => {
                prompt('Copie manualmente las credenciales:', texto);
            });
        }

        function cerrarModalCredenciales() {
            const modal = document.getElementById('modalCredenciales');
            if (modal) modal.style.display = 'none';
        }
    </script>
</body>
</html>
