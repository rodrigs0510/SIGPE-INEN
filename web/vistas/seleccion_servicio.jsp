<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Selección de Servicio · Rol de Turnos | SIGPE-INEN</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        * { box-sizing: border-box; }
        html, body { height: 100%; margin: 0; padding: 0; }
        body {
            background-color: #f1f5f9;
            font-family: 'Poppins', 'Segoe UI', -apple-system, BlinkMacSystemFont, Roboto, sans-serif;
            color: #0f172a;
            overflow: hidden;
        }

        /* Layout principal con barra lateral fija a la izquierda */
        .sg-shell {
            display: flex;
            height: 100vh;
            width: 100vw;
            overflow: hidden;
        }

        .sg-main {
            flex: 1;
            min-width: 0;
            height: 100vh;
            overflow-y: auto;
            display: flex;
            flex-direction: column;
        }

        /* Encabezado institucional superior */
        .top-inst-bar {
            background: #ffffff;
            border-bottom: 1px solid #e2e8f0;
            padding: 0.75rem 2rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 1.5rem;
            flex-shrink: 0;
        }

        .top-inst-left {
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .top-inst-logo {
            height: 54px;
            width: auto;
            display: block;
        }

        .top-inst-titles {
            line-height: 1.25;
        }

        .top-inst-titles .t1 {
            font-size: 0.95rem;
            font-weight: 700;
            color: #0b4f8a;
            letter-spacing: 0.02em;
        }

        .top-inst-titles .t2 {
            font-size: 0.72rem;
            font-weight: 600;
            color: #0284c7;
            letter-spacing: 0.1em;
        }

        .top-inst-titles .t3 {
            font-size: 0.68rem;
            color: #64748b;
        }

        .services-container {
            max-width: 1320px;
            width: 100%;
            margin: 0 auto;
            padding: 1.5rem 2rem 3rem 2rem;
        }

        /* Banner de Bienvenida y Selección */
        .banner-selection {
            background: linear-gradient(135deg, #003366 0%, #004884 55%, #0284c7 100%);
            border-radius: 16px;
            padding: 1.65rem 2rem;
            color: #ffffff;
            box-shadow: 0 10px 26px rgba(0, 51, 102, 0.2);
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 1.5rem;
            margin-bottom: 1.35rem;
            position: relative;
            overflow: hidden;
        }

        .banner-title {
            font-size: 1.35rem;
            font-weight: 700;
            margin: 0 0 0.35rem 0;
            display: flex;
            align-items: center;
            gap: 0.65rem;
        }

        .banner-subtitle {
            font-size: 0.85rem;
            color: #bae6fd;
            margin: 0;
            max-width: 720px;
            line-height: 1.45;
        }

        .banner-role-badge {
            background: rgba(255, 255, 255, 0.14);
            backdrop-filter: blur(8px);
            border: 1px solid rgba(255, 255, 255, 0.28);
            border-radius: 12px;
            padding: 0.7rem 1.15rem;
            text-align: right;
            font-size: 0.8rem;
            flex-shrink: 0;
        }

        /* Barra de Búsqueda Rápida y Periodo */
        .search-services-bar {
            background: #ffffff;
            border-radius: 12px;
            padding: 0.85rem 1.25rem;
            box-shadow: 0 2px 10px rgba(0,0,0,0.03);
            margin-bottom: 1.35rem;
            display: flex;
            flex-wrap: wrap;
            gap: 1rem;
            align-items: center;
            border: 1px solid #e2e8f0;
        }

        .search-input-box {
            flex: 1;
            min-width: 260px;
            display: flex;
            align-items: center;
            gap: 0.65rem;
            background: #f8fafc;
            border: 1.5px solid #cbd5e1;
            border-radius: 9px;
            padding: 0.5rem 0.9rem;
        }

        .search-input-box input {
            border: none;
            background: transparent;
            width: 100%;
            outline: none;
            font-size: 0.86rem;
            font-weight: 500;
            color: #0f172a;
            font-family: inherit;
        }

        .period-filter {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            margin: 0;
        }

        .period-filter label {
            font-size: 0.72rem;
            font-weight: 700;
            color: #64748b;
            letter-spacing: 0.05em;
        }

        .period-filter select {
            background: #f8fafc;
            border: 1.5px solid #cbd5e1;
            border-radius: 8px;
            padding: 0.42rem 0.65rem;
            font: 600 0.8rem 'Poppins', 'Segoe UI', sans-serif;
            color: #0f172a;
            outline: none;
            cursor: pointer;
        }

        /* Cuadrícula de Servicios */
        .services-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(340px, 1fr));
            gap: 1.25rem;
        }

        .card-servicio {
            background: #ffffff;
            border-radius: 14px;
            border: 1.5px solid #e2e8f0;
            padding: 1.35rem;
            box-shadow: 0 3px 12px rgba(0,0,0,0.03);
            transition: all 0.2s ease;
            display: flex;
            flex-direction: column;
            position: relative;
            overflow: hidden;
        }

        .card-servicio:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 24px rgba(0, 72, 132, 0.11);
            border-color: #0284c7;
        }

        .card-servicio.featured {
            border: 2px solid #0284c7;
            background: linear-gradient(180deg, #ffffff 0%, #f0f9ff 100%);
        }

        .card-serv-header {
            display: flex;
            align-items: center;
            gap: 0.9rem;
            margin-bottom: 0.9rem;
        }

        .card-serv-icon {
            width: 46px;
            height: 46px;
            flex: 0 0 46px;
            border-radius: 11px;
            background: #e0f2fe;
            color: #004884;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.25rem;
        }

        .card-serv-title {
            font-size: 0.96rem;
            font-weight: 700;
            color: #003366;
            margin: 0;
            line-height: 1.3;
        }

        .card-serv-area {
            font-size: 0.7rem;
            font-weight: 700;
            color: #0284c7;
            text-transform: uppercase;
            letter-spacing: 0.04em;
            margin-bottom: 2px;
        }

        .card-serv-body {
            margin-bottom: 1.1rem;
            flex: 1;
            border-top: 1px solid #f1f5f9;
            padding-top: 0.75rem;
        }

        .card-serv-stat {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 0.5rem;
            font-size: 0.8rem;
            padding: 0.3rem 0;
        }

        .card-serv-stat-lbl {
            color: #64748b;
            font-weight: 500;
            white-space: nowrap;
        }

        .card-serv-stat-val {
            color: #0f172a;
            font-weight: 700;
            text-align: right;
        }

        .btn-enter-rol {
            background: #004884;
            color: #ffffff;
            text-decoration: none;
            padding: 0.68rem 1.1rem;
            border-radius: 9px;
            font-weight: 600;
            font-size: 0.84rem;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.5rem;
            transition: background 0.18s;
        }

        .btn-enter-rol:hover {
            background: #002d5a;
            color: #ffffff;
        }

        .btn-enter-rol.featured-btn {
            background: linear-gradient(135deg, #0284c7, #004884);
        }
    </style>
</head>
<body>
<div class="sg-shell">

    <jsp:include page="menu_lateral.jsp">
        <jsp:param name="activo" value="turnos"/>
    </jsp:include>

    <div class="sg-main">

        <header class="top-inst-bar">
            <div class="top-inst-left">
                <img src="img/logo_inen_header.png" alt="INEN" class="top-inst-logo">
                <div class="top-inst-titles">
                    <div class="t1">INSTITUTO NACIONAL DE ENFERMEDADES NEOPLÁSICAS</div>
                    <div class="t2">DEPARTAMENTO DE ENFERMERÍA</div>
                    <div class="t3">Av. Angamos Este 2520, Surquillo 15038 · Sistema SIGPE-INEN</div>
                </div>
            </div>
            <div style="font-size: 0.8rem; color: #475569; font-weight: 600;">
                <i class="fa fa-calendar-check" style="color: #0284c7;"></i> Periodo activo: <strong>${nombreMes != null ? nombreMes : 'DICIEMBRE'} ${anio != null ? anio : 2026}</strong>
            </div>
        </header>

        <div class="services-container">

            <!-- BANNER DE BIENVENIDA -->
            <div class="banner-selection">
                <div>
                    <h1 class="banner-title">
                        <i class="fa fa-calendar-alt"></i> Roles de Turnos por Servicio Hospitalario
                    </h1>
                    <p class="banner-subtitle">
                        Seleccione el servicio hospitalario para visualizar o programar el rol mensual de turnos. Desde cada servicio también podrá cambiar rápidamente a cualquier otro servicio del departamento.
                    </p>
                </div>
                <div class="banner-role-badge">
                    <span style="display: block; color: #93c5fd; font-size: 0.68rem; text-transform: uppercase; font-weight: 700; letter-spacing: 0.06em;">Acceso Autorizado</span>
                    <strong style="font-size: 0.95rem;"><c:out value="${sessionScope.nombreCompleto != null ? sessionScope.nombreCompleto : 'Administrador INEN'}"/></strong>
                    <span style="display: block; font-size: 0.74rem; color: #bae6fd;">Rol: <c:out value="${sessionScope.rol}"/></span>
                </div>
            </div>

            <!-- BARRA DE FILTRO Y PERIODO -->
            <div class="search-services-bar">
                <div class="search-input-box">
                    <i class="fa fa-search" style="color: #64748b;"></i>
                    <input type="text" id="inputBuscarServicio" placeholder="Buscar servicio por nombre (ej. 4to Piso, Emergencia, Cirugía, UCI)..." onkeyup="filtrarTarjetasServicios();">
                </div>

                <form action="Controlador" method="GET" class="period-filter">
                    <input type="hidden" name="accion" value="servicios">
                    <label for="selMes">MES</label>
                    <select name="mes" id="selMes" onchange="this.form.submit()">
                        <option value="1" ${mes == 1 ? 'selected' : ''}>ENERO</option>
                        <option value="2" ${mes == 2 ? 'selected' : ''}>FEBRERO</option>
                        <option value="3" ${mes == 3 ? 'selected' : ''}>MARZO</option>
                        <option value="4" ${mes == 4 ? 'selected' : ''}>ABRIL</option>
                        <option value="5" ${mes == 5 ? 'selected' : ''}>MAYO</option>
                        <option value="6" ${mes == 6 ? 'selected' : ''}>JUNIO</option>
                        <option value="7" ${mes == 7 ? 'selected' : ''}>JULIO</option>
                        <option value="8" ${mes == 8 ? 'selected' : ''}>AGOSTO</option>
                        <option value="9" ${mes == 9 ? 'selected' : ''}>SETIEMBRE</option>
                        <option value="10" ${mes == 10 ? 'selected' : ''}>OCTUBRE</option>
                        <option value="11" ${mes == 11 ? 'selected' : ''}>NOVIEMBRE</option>
                        <option value="12" ${mes == null || mes == 12 ? 'selected' : ''}>DICIEMBRE</option>
                    </select>
                    <label for="selAnio">AÑO</label>
                    <select name="anio" id="selAnio" onchange="this.form.submit()">
                        <option value="2025" ${anio == 2025 ? 'selected' : ''}>2025</option>
                        <option value="2026" ${anio == null || anio == 2026 ? 'selected' : ''}>2026</option>
                        <option value="2027" ${anio == 2027 ? 'selected' : ''}>2027</option>
                    </select>
                </form>

                <div style="font-size: 0.82rem; color: #64748b; font-weight: 600; white-space: nowrap;">
                    <i class="fa fa-hospital-user"></i> Servicios: <strong>${listaServiciosResumen.size()}</strong>
                </div>
            </div>

            <!-- CUADRÍCULA DE SERVICIOS HOSPITALARIOS -->
            <div class="services-grid" id="contenedorServicios">
                <c:forEach var="item" items="${listaServiciosResumen}">
                    <c:set var="isPiloto" value="${item.idServicio == 26}" />
                    <div class="card-servicio ${isPiloto ? 'featured' : ''}" data-nombre="${item.nombre.toLowerCase()}">
                        <div class="card-serv-header">
                            <div class="card-serv-icon" style="${isPiloto ? 'background: #0284c7; color: #ffffff;' : ''}">
                                <i class="fa ${isPiloto ? 'fa-user-nurse' : 'fa-stethoscope'}"></i>
                            </div>
                            <div>
                                <div class="card-serv-area"><c:out value="${item.area}"/></div>
                                <h3 class="card-serv-title"><c:out value="${item.nombre}"/></h3>
                            </div>
                        </div>

                        <div class="card-serv-body">
                            <div class="card-serv-stat">
                                <span class="card-serv-stat-lbl"><i class="fa fa-users"></i> Personal asignado:</span>
                                <span class="card-serv-stat-val" style="${isPiloto ? 'color: #0284c7;' : ''}">
                                    ${item.totalPersonal} colaboradores
                                    <c:if test="${item.totalFaltantes > 0}">
                                        <span style="color:#7c3aed; font-size:0.73rem;">(+${item.totalFaltantes} faltantes)</span>
                                    </c:if>
                                </span>
                            </div>
                            <div class="card-serv-stat">
                                <span class="card-serv-stat-lbl"><i class="fa fa-user-tie"></i> Supervisora I:</span>
                                <span class="card-serv-stat-val" style="font-size: 0.76rem; color: #004884;">
                                    <c:out value="${item.supervisora}"/>
                                </span>
                            </div>
                            <div class="card-serv-stat">
                                <span class="card-serv-stat-lbl"><i class="fa fa-clock"></i> Estado (${nombreMes != null ? nombreMes : 'DIC'} ${anio != null ? anio : 2026}):</span>
                                <span class="card-serv-stat-val" style="color: ${item.estadoRol == 'BLOQUEADO' ? '#16a34a' : (item.totalPersonal > 0 ? '#0284c7' : '#94a3b8')};">
                                    <i class="fa ${item.estadoRol == 'BLOQUEADO' ? 'fa-lock' : 'fa-circle'}" style="font-size: 0.6rem;"></i>
                                    ${item.estadoRol == 'BLOQUEADO' ? 'Rol guardado' : (item.totalPersonal > 0 ? 'En edición' : 'Sin personal')}
                                </span>
                            </div>
                        </div>

                        <a href="Controlador?accion=turnos&idServicio=${item.idServicio}&mes=${mes != null ? mes : 12}&anio=${anio != null ? anio : 2026}" 
                           class="btn-enter-rol ${isPiloto ? 'featured-btn' : ''}">
                            <i class="fa fa-calendar-alt"></i> Abrir Rol de Turnos
                        </a>
                    </div>
                </c:forEach>
            </div>

        </div>
    </div>
</div>

<script>
    function filtrarTarjetasServicios() {
        var query = document.getElementById('inputBuscarServicio').value.toLowerCase().trim();
        var cards = document.querySelectorAll('.card-servicio');
        cards.forEach(function(card) {
            var nombre = card.getAttribute('data-nombre') || '';
            card.style.display = nombre.indexOf(query) >= 0 ? 'flex' : 'none';
        });
    }
</script>
</body>
</html>
