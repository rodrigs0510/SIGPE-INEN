<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Asignación de Personal | SIGPE-INEN</title>
    <link href="css/sigpe.css?v=6" rel="stylesheet" type="text/css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <style>
        html, body {
            width: 100%;
            height: 100%;
            margin: 0;
            padding: 0;
            overflow: hidden !important;
            font-family: 'Poppins', 'Segoe UI', -apple-system, BlinkMacSystemFont, Roboto, sans-serif;
            background-color: #f8fafc;
            color: #0f172a;
        }
        .dashboard-layout {
            display: flex;
            height: 100vh;
            width: 100% !important;
            max-width: 100% !important;
            box-sizing: border-box;
            overflow: hidden !important;
        }
        .main-view-container {
            flex: 1;
            height: 100vh;
            min-width: 0 !important;
            max-width: 100%;
            display: flex;
            flex-direction: column;
            overflow-y: auto !important;
            overflow-x: hidden !important;
            box-sizing: border-box;
            background-color: #f8fafc;
        }
        .main-view-content {
            width: 100%;
            max-width: 1380px;
            margin: 0 auto;
            padding: 1.5rem 2rem 3rem 2rem;
            box-sizing: border-box;
        }
        .dir-header-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.25rem;
            flex-wrap: wrap;
            gap: 1rem;
        }
        .dir-title-group {
            display: flex;
            align-items: center;
            gap: 0.85rem;
        }
        .dir-title-icon {
            width: 44px;
            height: 44px;
            border-radius: 12px;
            background: #eff6ff;
            border: 1px solid #bfdbfe;
            color: #0b4f8a;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.2rem;
            flex-shrink: 0;
        }
        .dir-title-group h2 {
            margin: 0;
            color: #0f172a;
            font-size: 1.3rem;
            font-weight: 800;
            letter-spacing: -0.01em;
        }
        .dir-title-group small {
            color: #64748b;
            font-size: 0.8rem;
            font-weight: 500;
        }

        .dir-toolbar-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            padding: 0.9rem 1.15rem;
            margin-bottom: 1.15rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 1rem;
            flex-wrap: wrap;
            box-shadow: 0 2px 8px rgba(15, 23, 42, 0.02);
        }
        .dir-group-pills {
            display: flex;
            align-items: center;
            gap: 0.45rem;
            flex-wrap: wrap;
        }
        .dir-group-pill {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            color: #475569;
            padding: 0.45rem 0.85rem;
            border-radius: 9px;
            font-size: 0.78rem;
            font-weight: 600;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.45rem;
            font-family: inherit;
            transition: all 0.15s;
        }
        .dir-group-pill.active {
            background: #eff6ff;
            border-color: #93c5fd;
            color: #0b4f8a;
            font-weight: 700;
        }
        .dir-group-pill .pill-count {
            background: #e2e8f0;
            color: #334155;
            padding: 0.08rem 0.45rem;
            border-radius: 20px;
            font-size: 0.72rem;
            font-weight: 700;
        }
        .dir-group-pill.active .pill-count {
            background: #0b4f8a;
            color: #ffffff;
        }

        .dir-search-form {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            flex: 1;
            max-width: 560px;
            min-width: 260px;
        }
        .dir-filter-select {
            height: 38px;
            border-radius: 9px;
            border: 1px solid #cbd5e1;
            padding: 0 0.75rem;
            font-size: 0.8rem;
            font-weight: 600;
            font-family: inherit;
            color: #0f172a;
            background: #f8fafc;
            outline: none;
            max-width: 215px;
            cursor: pointer;
        }
        .dir-search-box {
            flex: 1;
            position: relative;
        }
        .dir-search-box i {
            position: absolute;
            left: 12px;
            top: 50%;
            transform: translateY(-50%);
            color: #94a3b8;
            font-size: 0.82rem;
        }
        .dir-search-box input {
            width: 100%;
            height: 38px;
            border-radius: 9px;
            border: 1px solid #cbd5e1;
            padding-left: 2.2rem;
            padding-right: 0.85rem;
            font-size: 0.82rem;
            font-family: inherit;
            color: #0f172a;
            background: #f8fafc;
            outline: none;
            box-sizing: border-box;
        }
        .dir-search-box input:focus {
            background: #ffffff;
            border-color: #0284c7;
            box-shadow: 0 0 0 3px rgba(2, 132, 199, 0.1);
        }

        .dir-table-card {
            background: #ffffff;
            border-radius: 14px;
            border: 1px solid #e2e8f0;
            box-shadow: 0 2px 10px rgba(15, 23, 42, 0.02);
            overflow: hidden;
        }
        .dir-table {
            width: 100%;
            border-collapse: collapse;
            text-align: left;
        }
        .dir-table thead tr {
            background: #f8fafc;
            border-bottom: 1px solid #e2e8f0;
        }
        .dir-table th {
            padding: 0.8rem 1rem;
            color: #64748b;
            font-size: 0.72rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.05em;
        }
        .dir-table tbody tr {
            border-bottom: 1px solid #f1f5f9;
        }
        .dir-table tbody tr:last-child {
            border-bottom: none;
        }
        .dir-table td {
            padding: 0.78rem 1rem;
            vertical-align: middle;
            font-size: 0.83rem;
            color: #1e293b;
        }

        .col-dni-mono {
            font-family: 'Segoe UI', monospace;
            font-size: 0.8rem;
            font-weight: 600;
            color: #475569;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            padding: 0.2rem 0.55rem;
            border-radius: 6px;
            display: inline-block;
        }
        .col-avatar-wrap {
            display: flex;
            align-items: center;
            gap: 0.7rem;
        }
        .col-avatar {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            background: #eff6ff;
            border: 1.5px solid #bfdbfe;
            color: #0b4f8a;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.84rem;
            overflow: hidden;
            flex-shrink: 0;
        }
        .srv-badge-actual {
            display: inline-flex;
            align-items: center;
            gap: 0.35rem;
            padding: 0.24rem 0.65rem;
            border-radius: 8px;
            font-size: 0.75rem;
            font-weight: 700;
            background: #eff6ff;
            color: #0b4f8a;
            border: 1px solid #bfdbfe;
        }
        .sel-servicio-asig {
            width: 100%;
            height: 36px;
            border-radius: 8px;
            border: 1px solid #cbd5e1;
            background: #ffffff;
            padding: 0 0.65rem;
            font-size: 0.78rem;
            font-weight: 600;
            font-family: inherit;
            color: #0f172a;
            outline: none;
        }
        .sel-servicio-asig:focus {
            border-color: #0284c7;
        }
        .btn-asig-ok {
            background: #0b4f8a;
            color: #ffffff;
            border: none;
            border-radius: 8px;
            height: 36px;
            padding: 0 0.9rem;
            font-size: 0.77rem;
            font-weight: 700;
            font-family: inherit;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 0.35rem;
            white-space: nowrap;
            transition: all 0.15s;
        }
        .btn-asig-ok:hover {
            background: #083b68;
        }
        .btn-hist-srv {
            background: #f8fafc;
            color: #334155;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            height: 36px;
            padding: 0 0.75rem;
            font-size: 0.76rem;
            font-weight: 700;
            font-family: inherit;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 0.35rem;
            white-space: nowrap;
        }
        .btn-hist-srv:hover {
            background: #e2e8f0;
            color: #0f172a;
        }

        /* Modal Historial de Servicios */
        .modal-overlay-asig {
            position: fixed;
            inset: 0;
            background: rgba(15, 23, 42, 0.55);
            backdrop-filter: blur(4px);
            z-index: 9999;
            display: none;
            align-items: center;
            justify-content: center;
            padding: 1rem;
        }
        .modal-card-asig {
            background: #ffffff;
            border-radius: 16px;
            width: 100%;
            max-width: 560px;
            max-height: 88vh;
            overflow-y: auto;
            border: 1px solid #e2e8f0;
            box-shadow: 0 20px 45px rgba(15, 23, 42, 0.22);
            padding: 1.35rem 1.5rem;
        }
        .hist-timeline {
            display: flex;
            flex-direction: column;
            gap: 0.65rem;
        }
        .hist-item {
            border: 1px solid #e2e8f0;
            border-left: 4px solid #94a3b8;
            border-radius: 10px;
            padding: 0.75rem 0.95rem;
            background: #f8fafc;
        }
        .hist-item.activo {
            border-color: #bae6fd;
            border-left-color: #0284c7;
            background: #f0f9ff;
        }
        .dc-toast {
            position: fixed;
            bottom: 22px;
            right: 22px;
            background: #0f172a;
            color: #ffffff;
            padding: 0.75rem 1.15rem;
            border-radius: 10px;
            font-size: 0.81rem;
            font-weight: 600;
            box-shadow: 0 10px 25px rgba(15, 23, 42, 0.25);
            display: none;
            align-items: center;
            gap: 0.55rem;
            z-index: 10500;
        }

        @media (max-width: 768px) {
            .main-view-content {
                padding: 1rem 0.9rem 2.5rem 0.9rem;
            }
            .dir-toolbar-card {
                padding: 0.8rem 0.9rem;
                gap: 0.7rem;
            }
            .dir-group-pills {
                width: 100%;
                overflow-x: auto;
                flex-wrap: nowrap;
            }
            .dir-group-pill {
                white-space: nowrap;
                flex-shrink: 0;
            }
            .dir-search-form {
                width: 100%;
                max-width: 100%;
                min-width: 0;
                flex-wrap: wrap;
            }
            .dir-filter-select, .dir-search-box {
                width: 100%;
                max-width: 100%;
                min-width: 100%;
            }
            .dir-table thead { display: none; }
            .dir-table, .dir-table tbody { display: block; width: 100%; }
            .dir-table tbody tr.fila-asig {
                display: flex;
                flex-direction: column;
                gap: 0.6rem;
                padding: 0.95rem 1rem;
                border-bottom: 1px solid #e2e8f0;
            }
            .dir-table tbody tr.fila-asig td {
                padding: 0;
                width: 100%;
            }
            .mob-lbl {
                display: block !important;
                font-size: 0.68rem;
                font-weight: 700;
                color: #64748b;
                text-transform: uppercase;
                margin-bottom: 0.22rem;
            }
            .asig-actions-row {
                display: grid !important;
                grid-template-columns: 1fr 1fr;
                gap: 0.5rem;
                width: 100%;
            }
        }
    </style>
</head>
<body>
    <div class="dashboard-layout">
        <jsp:include page="menu_lateral.jsp">
            <jsp:param name="activo" value="asignacion"/>
        </jsp:include>

        <div class="main-view-container">
            <header class="top-inst-bar">
                <div class="top-inst-left">
                    <img src="${pageContext.request.contextPath}/img/logo_inen_header.png" alt="Logo INEN" class="top-inst-logo">
                    <div class="top-inst-titles">
                        <div class="t1">INSTITUTO NACIONAL DE ENFERMEDADES NEOPLÁSICAS</div>
                        <div class="t2">DEPARTAMENTO DE ENFERMERÍA</div>
                        <div class="t3">Av. Angamos Este 2520, Surquillo 15038 · Sistema SIGPE-INEN</div>
                    </div>
                </div>
            </header>

            <main class="main-view-content">
                <div class="dir-header-row">
                    <div class="dir-title-group">
                        <div class="dir-title-icon">
                            <i class="fa fa-hospital-user"></i>
                        </div>
                        <div>
                            <h2>Asignación de Personal</h2>
                            <small>Asigne a cada colaborador un único servicio activo y consulte su historial de rotaciones</small>
                        </div>
                    </div>
                    <span style="background: #eff6ff; color: #0b4f8a; border: 1px solid #bfdbfe; border-radius: 20px; padding: 0.3rem 0.85rem; font-size: 0.76rem; font-weight: 700;">
                        <i class="fa fa-shield-halved"></i> Regla: 1 servicio activo por colaborador
                    </span>
                </div>

                <!-- Barra de filtros igual al Directorio -->
                <div class="dir-toolbar-card">
                    <div class="dir-group-pills">
                        <button type="button" class="dir-group-pill active" onclick="filtrarGrupoAsig('TODOS', this)">
                            <span>Todos</span>
                            <span class="pill-count">${(totalGrupoLicenciado != null ? totalGrupoLicenciado : 0) + (totalGrupoTecnico != null ? totalGrupoTecnico : 0) + (totalGrupoAdministrativo != null ? totalGrupoAdministrativo : 0)}</span>
                        </button>
                        <button type="button" class="dir-group-pill" onclick="filtrarGrupoAsig('LICENCIADO', this)">
                            <i class="fa fa-user-nurse" style="color:#0284c7;"></i>
                            <span>Licenciados</span>
                            <span class="pill-count">${totalGrupoLicenciado != null ? totalGrupoLicenciado : 0}</span>
                        </button>
                        <button type="button" class="dir-group-pill" onclick="filtrarGrupoAsig('TECNICO', this)">
                            <i class="fa fa-user-md" style="color:#0369a1;"></i>
                            <span>Técnicos</span>
                            <span class="pill-count">${totalGrupoTecnico != null ? totalGrupoTecnico : 0}</span>
                        </button>
                        <button type="button" class="dir-group-pill" onclick="filtrarGrupoAsig('ADMINISTRATIVO', this)">
                            <i class="fa fa-user-tie" style="color:#15803d;"></i>
                            <span>Administrativos</span>
                            <span class="pill-count">${totalGrupoAdministrativo != null ? totalGrupoAdministrativo : 0}</span>
                        </button>
                    </div>

                    <div class="dir-search-form">
                        <select id="filtroServicioAsig" class="dir-filter-select" onchange="filtrarTablaAsig()">
                            <option value="TODOS">Todos los servicios</option>
                            <c:forEach items="${servicios}" var="srv">
                                <option value="${srv.nombre}">${srv.nombre}</option>
                            </c:forEach>
                        </select>
                        <div class="dir-search-box">
                            <i class="fa fa-search"></i>
                            <input type="text" id="inputBuscarAsig" placeholder="Buscar por nombre, DNI o cargo..." oninput="filtrarTablaAsig()">
                        </div>
                    </div>
                </div>

                <!-- Tabla simple y puntual para asignar servicio + ver historial -->
                <div class="dir-table-card">
                    <div style="width: 100%; overflow-x: auto;">
                        <table class="dir-table" id="tablaAsignacion">
                            <thead>
                                <tr>
                                    <th style="width: 10%;">DNI</th>
                                    <th style="width: 28%;">Colaborador</th>
                                    <th style="width: 20%;">Servicio Actual</th>
                                    <th style="width: 24%;">Asignar / Rotar Servicio</th>
                                    <th style="width: 18%; text-align: right;">Acciones</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${listaPersonal}" var="per">
                                    <tr class="fila-asig"
                                        id="filaAsig_${per.idPersonal}"
                                        data-grupo="${per.grupoOcupacional}"
                                        data-servicio="${per.nombreServicio}">
                                        <td>
                                            <span class="col-dni-mono">${per.dni}</span>
                                        </td>
                                        <td>
                                            <div class="col-avatar-wrap">
                                                <div class="col-avatar">
                                                    <c:choose>
                                                        <c:when test="${not empty per.fotoPerfil && per.fotoPerfil != 'default_nurse.png' && per.fotoPerfil != 'foto_perfil.png'}">
                                                            <img src="${per.fotoPerfil}" alt="Foto" style="width:100%; height:100%; object-fit:cover;" onerror="this.style.display='none'; this.nextElementSibling.style.display='block';">
                                                            <i class="fa fa-user" style="display:none;"></i>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <i class="fa fa-user"></i>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </div>
                                                <div>
                                                    <div style="font-weight: 700; color: #0f172a; font-size: 0.83rem; text-transform: uppercase;">
                                                        ${per.apellidos}, ${per.nombres}
                                                    </div>
                                                    <div style="font-size: 0.71rem; color: #64748b; font-weight: 600;">
                                                        ${per.cargo} · ${per.regimen}
                                                    </div>
                                                </div>
                                            </div>
                                        </td>
                                        <td>
                                            <span class="mob-lbl" style="display:none;">Servicio Activo Actual</span>
                                            <span class="srv-badge-actual" id="badgeSrvActual_${per.idPersonal}">
                                                <i class="fa fa-hospital"></i>
                                                <span>${per.nombreServicio}</span>
                                            </span>
                                        </td>
                                        <td>
                                            <span class="mob-lbl" style="display:none;">Seleccionar Nuevo Servicio</span>
                                            <select class="sel-servicio-asig" id="selSrv_${per.idPersonal}">
                                                <c:forEach items="${servicios}" var="srv">
                                                    <option value="${srv.idServicio}" ${per.idServicio == srv.idServicio ? 'selected' : ''}>${srv.nombre}</option>
                                                </c:forEach>
                                            </select>
                                        </td>
                                        <td style="text-align: right;">
                                            <div class="asig-actions-row" style="display: inline-flex; gap: 0.4rem; align-items: center; justify-content: flex-end;">
                                                <button type="button"
                                                        class="btn-asig-ok"
                                                        id="btnAsig_${per.idPersonal}"
                                                        onclick="guardarAsignacionServicio(${per.idPersonal})">
                                                    <i class="fa fa-check"></i> Asignar
                                                </button>
                                                <button type="button"
                                                        class="btn-hist-srv"
                                                        onclick="abrirHistorialServicio(${per.idPersonal}, '${per.apellidos}, ${per.nombres}')">
                                                    <i class="fa fa-clock-rotate-left"></i> Historial
                                                </button>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty listaPersonal}">
                                    <tr>
                                        <td colspan="5" style="padding: 2.5rem 1rem; text-align: center; color: #64748b;">
                                            No hay colaboradores aprobados para asignar.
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

    <!-- MODAL HISTORIAL DE SERVICIOS DEL COLABORADOR -->
    <div class="modal-overlay-asig" id="modalHistorialSrv" onclick="if(event.target===this) cerrarHistorialSrv()">
        <div class="modal-card-asig">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 1rem; padding-bottom: 0.7rem; border-bottom: 1px solid #e2e8f0;">
                <div>
                    <h4 style="margin: 0; font-size: 1rem; font-weight: 800; color: #0f172a; display: flex; align-items: center; gap: 0.45rem;">
                        <i class="fa fa-clock-rotate-left" style="color: #0284c7;"></i> Historial de Servicios Asignados
                    </h4>
                    <small id="subtituloHistSrv" style="color: #64748b; font-size: 0.77rem;">-</small>
                </div>
                <button type="button" onclick="cerrarHistorialSrv()" style="background: transparent; border: none; font-size: 1.15rem; color: #94a3b8; cursor: pointer;">
                    <i class="fa fa-times"></i>
                </button>
            </div>
            <div id="contenedorTimelineHist" class="hist-timeline">
                <div style="text-align:center; padding: 1.5rem; color:#64748b;">Cargando historial...</div>
            </div>
            <div style="display: flex; justify-content: flex-end; margin-top: 1rem; padding-top: 0.8rem; border-top: 1px solid #e2e8f0;">
                <button type="button" onclick="cerrarHistorialSrv()" class="btn-asig-ok">Cerrar</button>
            </div>
        </div>
    </div>

    <div id="asigToast" class="dc-toast">
        <i class="fa fa-circle-check" style="color: #34d399; font-size: 1rem;"></i>
        <span id="asigToastTxt">Servicio asignado</span>
    </div>

    <script>
        let grupoActivoAsig = 'TODOS';

        function mostrarToastAsig(msg) {
            const t = document.getElementById('asigToast');
            document.getElementById('asigToastTxt').innerText = msg;
            t.style.display = 'flex';
            clearTimeout(window._asigToastT);
            window._asigToastT = setTimeout(function() { t.style.display = 'none'; }, 2800);
        }

        function filtrarGrupoAsig(grupo, btn) {
            grupoActivoAsig = grupo;
            document.querySelectorAll('.dir-group-pill').forEach(function(b) { b.classList.remove('active'); });
            if (btn) btn.classList.add('active');
            filtrarTablaAsig();
        }

        function filtrarTablaAsig() {
            const q = (document.getElementById('inputBuscarAsig').value || '').toLowerCase().trim();
            const srv = document.getElementById('filtroServicioAsig').value;
            document.querySelectorAll('#tablaAsignacion tbody tr.fila-asig').forEach(function(tr) {
                const grp = (tr.getAttribute('data-grupo') || '').toUpperCase();
                const sFila = (tr.getAttribute('data-servicio') || '').trim();
                const txt = (tr.innerText || '').toLowerCase();
                const okG = (grupoActivoAsig === 'TODOS' || grp === grupoActivoAsig);
                const okS = (srv === 'TODOS' || sFila === srv);
                const okQ = (!q || txt.indexOf(q) !== -1);
                tr.style.display = (okG && okS && okQ) ? '' : 'none';
            });
        }

        function guardarAsignacionServicio(idPersonal) {
            const sel = document.getElementById('selSrv_' + idPersonal);
            const idServicio = sel.value;
            const nombreSrv = sel.options[sel.selectedIndex].text;
            const btn = document.getElementById('btnAsig_' + idPersonal);

            btn.disabled = true;
            btn.innerHTML = '<i class="fa fa-spinner fa-spin"></i>';

            $.ajax({
                url: 'Controlador',
                type: 'POST',
                data: {
                    accion: 'guardarasignacionservicio',
                    ajax: '1',
                    idPersonal: idPersonal,
                    idServicio: idServicio,
                    motivo: 'ASIGNACION / ROTACION DE SERVICIO'
                },
                dataType: 'json',
                success: function(res) {
                    btn.disabled = false;
                    if (res && res.success) {
                        const badge = document.getElementById('badgeSrvActual_' + idPersonal);
                        if (badge) badge.querySelector('span').innerText = nombreSrv;
                        const tr = document.getElementById('filaAsig_' + idPersonal);
                        if (tr) tr.setAttribute('data-servicio', nombreSrv);
                        btn.style.background = '#15803d';
                        btn.innerHTML = '<i class="fa fa-check-double"></i> Guardado';
                        mostrarToastAsig(res.msg || 'Servicio asignado y registrado en historial.');
                        setTimeout(function() {
                            btn.style.background = '';
                            btn.innerHTML = '<i class="fa fa-check"></i> Asignar';
                        }, 1800);
                    } else {
                        btn.innerHTML = '<i class="fa fa-check"></i> Asignar';
                        alert((res && res.msg) ? res.msg : 'No se pudo asignar el servicio.');
                    }
                },
                error: function() {
                    btn.disabled = false;
                    btn.innerHTML = '<i class="fa fa-check"></i> Asignar';
                    alert('Error de conexión al guardar la asignación.');
                }
            });
        }

        function abrirHistorialServicio(idPersonal, nombreCompleto) {
            document.getElementById('subtituloHistSrv').innerText = nombreCompleto;
            const cont = document.getElementById('contenedorTimelineHist');
            cont.innerHTML = '<div style="text-align:center; padding: 1.5rem; color:#64748b;"><i class="fa fa-spinner fa-spin"></i> Consultando historial...</div>';
            document.getElementById('modalHistorialSrv').style.display = 'flex';

            $.ajax({
                url: 'Controlador',
                type: 'GET',
                data: { accion: 'historialasignacion', idPersonal: idPersonal },
                dataType: 'json',
                success: function(res) {
                    if (res && res.success && res.items && res.items.length > 0) {
                        let html = '';
                        res.items.forEach(function(it) {
                            html += '<div class="hist-item ' + (it.activo ? 'activo' : '') + '">'
                                 + '<div style="display:flex; justify-content:space-between; align-items:center; gap:0.5rem; flex-wrap:wrap;">'
                                 + '<strong style="color:#0b4f8a; font-size:0.86rem;"><i class="fa fa-hospital"></i> ' + it.servicio + '</strong>'
                                 + (it.activo
                                    ? '<span style="background:#dcfce7; color:#166534; font-size:0.68rem; font-weight:800; padding:0.12rem 0.55rem; border-radius:20px;">SERVICIO ACTIVO</span>'
                                    : '<span style="background:#e2e8f0; color:#475569; font-size:0.68rem; font-weight:700; padding:0.12rem 0.55rem; border-radius:20px;">HISTÓRICO</span>')
                                 + '</div>'
                                 + '<div style="font-size:0.76rem; color:#334155; font-weight:600; margin-top:0.3rem;"><i class="fa fa-calendar"></i> ' + it.periodo + '</div>'
                                 + '<div style="font-size:0.72rem; color:#64748b; margin-top:0.2rem;">' + it.motivo + ' · Por: <b>' + it.actor + '</b></div>'
                                 + '</div>';
                        });
                        cont.innerHTML = html;
                    } else {
                        cont.innerHTML = '<div style="text-align:center; padding: 1.5rem; color:#64748b;">Sin movimientos registrados en el historial.</div>';
                    }
                },
                error: function() {
                    cont.innerHTML = '<div style="text-align:center; padding: 1.5rem; color:#dc2626;">Error al consultar el historial.</div>';
                }
            });
        }

        function cerrarHistorialSrv() {
            document.getElementById('modalHistorialSrv').style.display = 'none';
        }
    </script>
</body>
</html>
