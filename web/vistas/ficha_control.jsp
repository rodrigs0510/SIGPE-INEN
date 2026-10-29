<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mi Ficha de Control | SIGPE-INEN</title>
    <link href="css/sigpe.css?v=9" rel="stylesheet" type="text/css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        body {
            background-color: #f1f5f9;
            font-family: 'Segoe UI', -apple-system, BlinkMacSystemFont, Roboto, sans-serif;
            color: #0f172a;
            margin: 0;
        }
        .dashboard-layout {
            display: flex;
            min-height: 100vh;
            width: 100%;
        }
        .main-view-container {
            flex: 1;
            display: flex;
            flex-direction: column;
            background-color: #f8fafc;
            min-width: 0;
        }
        .topbar-inen {
            background: #ffffff;
            border-bottom: 1px solid #e2e8f0;
            padding: 0.85rem 1.5rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 1rem;
            flex-wrap: wrap;
            position: sticky;
            top: 0;
            z-index: 40;
        }
        .main-view-content {
            padding: 1.5rem 1.75rem 2.5rem;
            flex: 1;
        }
        @media (max-width: 768px) {
            .main-view-content {
                padding: 1rem;
            }
        }

        /* Tarjeta Superior de Ficha de Control */
        .control-header-card {
            background: linear-gradient(135deg, #00284d 0%, #00458b 60%, #0284c7 100%);
            border-radius: 16px;
            padding: 1.5rem 1.75rem;
            color: #ffffff;
            box-shadow: 0 8px 22px rgba(0, 43, 86, 0.2);
            margin-bottom: 1.35rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 1.25rem;
            flex-wrap: wrap;
        }
        .control-user-meta {
            display: flex;
            align-items: center;
            gap: 1.1rem;
            flex-wrap: wrap;
        }
        .control-avatar {
            width: 68px;
            height: 68px;
            border-radius: 14px;
            background: rgba(255,255,255,0.16);
            border: 2.5px solid #38bdf8;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.9rem;
            overflow: hidden;
            flex-shrink: 0;
        }
        .control-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        .control-badges {
            display: flex;
            gap: 0.5rem;
            flex-wrap: wrap;
            margin-top: 0.45rem;
        }
        .ctrl-pill {
            background: rgba(255,255,255,0.15);
            border: 1px solid rgba(255,255,255,0.28);
            color: #ffffff;
            padding: 0.25rem 0.7rem;
            border-radius: 8px;
            font-size: 0.76rem;
            font-weight: 700;
            display: inline-flex;
            align-items: center;
            gap: 0.35rem;
        }
        .ctrl-service-box {
            background: rgba(255,255,255,0.12);
            border: 1.5px solid rgba(255,255,255,0.28);
            border-radius: 12px;
            padding: 0.85rem 1.15rem;
            min-width: 240px;
        }
        .ctrl-service-label {
            font-size: 0.7rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            color: #bae6fd;
            font-weight: 700;
            margin-bottom: 0.2rem;
        }
        .ctrl-service-name {
            font-size: 1.02rem;
            font-weight: 800;
            color: #ffffff;
        }
        .ctrl-service-sup {
            font-size: 0.76rem;
            color: #e0f2fe;
            margin-top: 0.25rem;
            font-weight: 600;
        }

        /* Barra de Filtros de Periodo */
        .control-filter-bar {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            padding: 1rem 1.25rem;
            margin-bottom: 1.35rem;
            display: flex;
            align-items: flex-end;
            justify-content: space-between;
            gap: 1rem;
            flex-wrap: wrap;
            box-shadow: 0 3px 10px rgba(15, 23, 42, 0.03);
        }
        .filter-group-inline {
            display: flex;
            gap: 0.75rem;
            align-items: flex-end;
            flex-wrap: wrap;
            flex: 1;
        }
        .filter-field {
            display: flex;
            flex-direction: column;
            gap: 0.3rem;
            min-width: 150px;
        }
        .filter-field label {
            font-size: 0.75rem;
            font-weight: 800;
            color: #004884;
            text-transform: uppercase;
        }
        .filter-field select {
            height: 40px;
            border-radius: 8px;
            border: 1.5px solid #cbd5e1;
            padding: 0 0.75rem;
            font-size: 0.86rem;
            font-weight: 600;
            color: #0f172a;
            background: #ffffff;
            outline: none;
        }

        /* KPIs de Ficha de Control */
        .ctrl-kpi-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 1rem;
            margin-bottom: 1.35rem;
        }
        @media (max-width: 1100px) {
            .ctrl-kpi-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }
        @media (max-width: 580px) {
            .ctrl-kpi-grid {
                grid-template-columns: 1fr;
            }
        }
        .ctrl-kpi-card {
            background: #ffffff;
            border: 1.5px solid #e2e8f0;
            border-radius: 14px;
            padding: 1.1rem 1.25rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 0.85rem;
            box-shadow: 0 3px 10px rgba(15, 23, 42, 0.02);
        }
        .ctrl-kpi-title {
            font-size: 0.74rem;
            font-weight: 800;
            color: #64748b;
            text-transform: uppercase;
            margin-bottom: 0.25rem;
        }
        .ctrl-kpi-value {
            font-size: 1.45rem;
            font-weight: 900;
            color: #004884;
            line-height: 1.15;
        }
        .ctrl-kpi-sub {
            font-size: 0.76rem;
            color: #475569;
            font-weight: 600;
            margin-top: 0.2rem;
        }
        .ctrl-kpi-ico {
            width: 46px;
            height: 46px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.25rem;
            flex-shrink: 0;
        }

        /* Tabla de Horarios Programados */
        .ctrl-panel {
            background: #ffffff;
            border: 1.5px solid #e2e8f0;
            border-radius: 16px;
            padding: 1.35rem 1.5rem;
            margin-bottom: 1.5rem;
            box-shadow: 0 4px 16px rgba(15, 23, 42, 0.03);
        }
        .ctrl-panel-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 0.75rem;
            flex-wrap: wrap;
            border-bottom: 1.5px solid #f1f5f9;
            padding-bottom: 0.85rem;
            margin-bottom: 1rem;
        }
        .ctrl-panel-title {
            margin: 0;
            font-size: 1.05rem;
            font-weight: 800;
            color: #004884;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        .time-pill-in {
            background: #dcfce7;
            color: #166534;
            border: 1px solid #86efac;
            padding: 0.25rem 0.65rem;
            border-radius: 7px;
            font-family: monospace;
            font-weight: 800;
            font-size: 0.86rem;
            display: inline-flex;
            align-items: center;
            gap: 0.35rem;
        }
        .time-pill-out {
            background: #e0f2fe;
            color: #0369a1;
            border: 1px solid #7dd3fc;
            padding: 0.25rem 0.65rem;
            border-radius: 7px;
            font-family: monospace;
            font-weight: 800;
            font-size: 0.86rem;
            display: inline-flex;
            align-items: center;
            gap: 0.35rem;
        }
        .badge-guardia {
            padding: 0.22rem 0.6rem;
            border-radius: 6px;
            font-size: 0.73rem;
            font-weight: 800;
            display: inline-block;
        }
        .guardia-diurna { background: #e0f2fe; color: #004884; }
        .guardia-nocturna { background: #e0e7ff; color: #312e81; }
        .guardia-admin { background: #f1f5f9; color: #334155; }
        .guardia-ausentismo { background: #fef3c7; color: #b45309; }

        /* Grilla Mensual Compacta (Responsiva para móvil y PC) */
        .month-strip-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(88px, 1fr));
            gap: 0.55rem;
        }
        .day-mini-card {
            border: 1.5px solid #e2e8f0;
            border-radius: 10px;
            padding: 0.5rem 0.45rem;
            text-align: center;
            background: #f8fafc;
        }
        .day-mini-card.has-shift {
            background: #ffffff;
            border-color: #93c5fd;
            box-shadow: 0 2px 6px rgba(2, 132, 199, 0.08);
        }
        .day-mini-num {
            font-size: 0.75rem;
            font-weight: 800;
            color: #475569;
            margin-bottom: 0.25rem;
        }
        .day-mini-code {
            font-size: 0.88rem;
            font-weight: 900;
            padding: 0.15rem 0.45rem;
            border-radius: 6px;
            display: inline-block;
            color: #ffffff;
            margin-bottom: 0.2rem;
        }
        .day-mini-hours {
            font-size: 0.68rem;
            font-weight: 700;
            color: #0f172a;
            display: block;
        }
    </style>
</head>
<body>
    <div class="dashboard-layout">
        <jsp:include page="menu_lateral.jsp">
            <jsp:param name="activo" value="fichacontrol"/>
        </jsp:include>

        <div class="main-view-container">
            <header class="topbar-inen">
                <div style="font-size: 0.88rem; color: #475569; font-weight: 700; display: flex; align-items: center; gap: 0.5rem;">
                    <i class="fa fa-calendar-check" style="color: #0284c7;"></i>
                    <span>Departamento de Enfermería • Ficha de Control de Turnos y Asistencia</span>
                </div>
                <div class="user-pill-dropdown">
                    <div style="width: 32px; height: 32px; border-radius: 50%; background: #004884; color: #ffffff; display: flex; align-items: center; justify-content: center;">
                        <i class="fa fa-user"></i>
                    </div>
                    <span><c:out value="${sessionScope.nombreCompleto}"/> (<c:out value="${sessionScope.rol}"/>)</span>
                </div>
            </header>

            <main class="main-view-content">
                <!-- 1. Cabecera del Colaborador y Servicio Actual -->
                <div class="control-header-card">
                    <div class="control-user-meta">
                        <div class="control-avatar">
                            <c:choose>
                                <c:when test="${not empty personalControl.fotoPerfil && personalControl.fotoPerfil != 'default_nurse.png' && personalControl.fotoPerfil != 'foto_perfil.png'}">
                                    <img src="${personalControl.fotoPerfil}" alt="Foto" onerror="this.style.display='none'; this.nextElementSibling.style.display='block';">
                                    <i class="fa fa-user-nurse" style="display: none;"></i>
                                </c:when>
                                <c:otherwise>
                                    <i class="fa fa-user-nurse"></i>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <div>
                            <div style="font-size: 0.74rem; text-transform: uppercase; letter-spacing: 0.5px; color: #bae6fd; font-weight: 800;">
                                Ficha Individual de Control de Asistencia y Turnos
                            </div>
                            <h2 style="margin: 0.15rem 0 0; font-size: 1.45rem; font-weight: 800; text-transform: uppercase;">
                                ${personalControl.apellidos}, ${personalControl.nombres}
                            </h2>
                            <div class="control-badges">
                                <span class="ctrl-pill"><i class="fa fa-id-card"></i> ${personalControl.tipoDocumento}: ${personalControl.dni}</span>
                                <span class="ctrl-pill"><i class="fa fa-user-tag"></i> Cargo: ${personalControl.cargo}</span>
                                <span class="ctrl-pill"><i class="fa fa-layer-group"></i> Nivel: ${personalControl.rolSistema}</span>
                                <span class="ctrl-pill"><i class="fa fa-briefcase"></i> ${personalControl.regimen}</span>
                                <c:if test="${not empty personalControl.codigoMarcaje && personalControl.codigoMarcaje != '0000'}">
                                    <span class="ctrl-pill"><i class="fa fa-fingerprint"></i> Marcaje: ${personalControl.codigoMarcaje}</span>
                                </c:if>
                            </div>
                        </div>
                    </div>

                    <div class="ctrl-service-box">
                        <div class="ctrl-service-label"><i class="fa fa-hospital"></i> Servicio Asignado</div>
                        <div class="ctrl-service-name">${personalControl.nombreServicio}</div>
                        <div class="ctrl-service-sup"><i class="fa fa-user-shield"></i> Supervisora I: ${supervisoraServicio}</div>
                    </div>
                </div>

                <!-- 2. Selector de Periodo (y Selector de Personal para Supervisores / Administrativos) -->
                <div class="control-filter-bar">
                    <form action="Controlador" method="GET" class="filter-group-inline">
                        <input type="hidden" name="accion" value="fichacontrol">

                        <c:if test="${puedeSupervisarFichas}">
                            <div class="filter-field" style="flex: 1; min-width: 240px;">
                                <label>Colaborador</label>
                                <select name="idPersonal" onchange="this.form.submit()">
                                    <c:forEach items="${listaPersonalSelector}" var="itemPer">
                                        <option value="${itemPer.idPersonal}" ${itemPer.idPersonal == personalControl.idPersonal ? 'selected' : ''}>
                                            ${itemPer.apellidos}, ${itemPer.nombres} — ${itemPer.cargo} (${itemPer.nombreServicio})
                                        </option>
                                    </c:forEach>
                                </select>
                            </div>
                        </c:if>

                        <div class="filter-field">
                            <label>Mes Programado</label>
                            <select name="mes" onchange="this.form.submit()">
                                <option value="1" ${mesActual == 1 ? 'selected' : ''}>ENERO</option>
                                <option value="2" ${mesActual == 2 ? 'selected' : ''}>FEBRERO</option>
                                <option value="3" ${mesActual == 3 ? 'selected' : ''}>MARZO</option>
                                <option value="4" ${mesActual == 4 ? 'selected' : ''}>ABRIL</option>
                                <option value="5" ${mesActual == 5 ? 'selected' : ''}>MAYO</option>
                                <option value="6" ${mesActual == 6 ? 'selected' : ''}>JUNIO</option>
                                <option value="7" ${mesActual == 7 ? 'selected' : ''}>JULIO</option>
                                <option value="8" ${mesActual == 8 ? 'selected' : ''}>AGOSTO</option>
                                <option value="9" ${mesActual == 9 ? 'selected' : ''}>SETIEMBRE</option>
                                <option value="10" ${mesActual == 10 ? 'selected' : ''}>OCTUBRE</option>
                                <option value="11" ${mesActual == 11 ? 'selected' : ''}>NOVIEMBRE</option>
                                <option value="12" ${mesActual == 12 ? 'selected' : ''}>DICIEMBRE</option>
                            </select>
                        </div>

                        <div class="filter-field" style="min-width: 110px;">
                            <label>Año</label>
                            <select name="anio" onchange="this.form.submit()">
                                <option value="2025" ${anioActual == 2025 ? 'selected' : ''}>2025</option>
                                <option value="2026" ${anioActual == 2026 ? 'selected' : ''}>2026</option>
                                <option value="2027" ${anioActual == 2027 ? 'selected' : ''}>2027</option>
                            </select>
                        </div>

                        <button type="submit" style="height: 40px; background: #004884; color: #ffffff; border: none; border-radius: 8px; padding: 0 1.15rem; font-weight: 700; font-size: 0.85rem; cursor: pointer; display: inline-flex; align-items: center; gap: 0.4rem;">
                            <i class="fa fa-sync-alt"></i> Consultar
                        </button>
                    </form>

                    <div style="display: flex; gap: 0.6rem; flex-wrap: wrap;">
                        <button type="button" onclick="window.print()" style="height: 40px; background: #0284c7; color: #ffffff; border: none; border-radius: 8px; padding: 0 1rem; font-weight: 700; font-size: 0.84rem; cursor: pointer; display: inline-flex; align-items: center; gap: 0.4rem;">
                            <i class="fa fa-print"></i> Imprimir Ficha de Control
                        </button>
                        <a href="Controlador?accion=mificha" style="height: 40px; background: #f1f5f9; color: #004884; border: 1px solid #cbd5e1; border-radius: 8px; padding: 0 1rem; font-weight: 700; font-size: 0.84rem; text-decoration: none; display: inline-flex; align-items: center; gap: 0.4rem;">
                            <i class="fa fa-user-circle"></i> Mi Cuenta
                        </a>
                    </div>
                </div>

                <!-- 3. Indicadores de Control del Mes -->
                <div class="ctrl-kpi-grid">
                    <div class="ctrl-kpi-card">
                        <div>
                            <div class="ctrl-kpi-title">Servicio Actual</div>
                            <div class="ctrl-kpi-value" style="font-size: 1.05rem;">${personalControl.nombreServicio}</div>
                            <div class="ctrl-kpi-sub">Periodo: ${nombreMesActual} ${anioActual}</div>
                        </div>
                        <div class="ctrl-kpi-ico" style="background: #e0f2fe; color: #004884;">
                            <i class="fa fa-hospital-user"></i>
                        </div>
                    </div>

                    <div class="ctrl-kpi-card">
                        <div>
                            <div class="ctrl-kpi-title">Horas Programadas</div>
                            <div class="ctrl-kpi-value">${totalHorasMes} h <span style="font-size: 0.9rem; color: #64748b; font-weight: 700;">/ 150 h</span></div>
                            <div class="ctrl-kpi-sub">${totalTurnosMes} fechas programadas</div>
                        </div>
                        <div class="ctrl-kpi-ico" style="background: #dcfce7; color: #166534;">
                            <i class="fa fa-clock"></i>
                        </div>
                    </div>

                    <div class="ctrl-kpi-card">
                        <div>
                            <div class="ctrl-kpi-title">Guardias Diurnas</div>
                            <div class="ctrl-kpi-value">${totalDiurnosMes}</div>
                            <div class="ctrl-kpi-sub">Ingreso desde 07:00 / 08:00</div>
                        </div>
                        <div class="ctrl-kpi-ico" style="background: #fef3c7; color: #d97706;">
                            <i class="fa fa-sun"></i>
                        </div>
                    </div>

                    <div class="ctrl-kpi-card">
                        <div>
                            <div class="ctrl-kpi-title">Guardias Nocturnas</div>
                            <div class="ctrl-kpi-value">${totalNocturnosMes}</div>
                            <div class="ctrl-kpi-sub">Ingreso 19:00 a Salida 07:00</div>
                        </div>
                        <div class="ctrl-kpi-ico" style="background: #e0e7ff; color: #312e81;">
                            <i class="fa fa-moon"></i>
                        </div>
                    </div>
                </div>

                <!-- 4. Tabla Detallada de Fecha Programada, Servicio, Hora de Ingreso y Hora de Salida -->
                <div class="ctrl-panel">
                    <div class="ctrl-panel-header">
                        <h3 class="ctrl-panel-title">
                            <i class="fa fa-list-check" style="color: #0284c7;"></i>
                            Detalle de Fechas Programadas, Hora de Ingreso y Salida — ${nombreMesActual} ${anioActual}
                        </h3>
                        <span style="background: #e0f2fe; color: #004884; font-weight: 800; font-size: 0.78rem; padding: 0.3rem 0.75rem; border-radius: 8px;">
                            ${totalTurnosMes} Turnos Registrados
                        </span>
                    </div>

                    <div style="overflow-x: auto;">
                        <table style="width: 100%; border-collapse: collapse; text-align: left; font-size: 0.88rem;">
                            <thead>
                                <tr style="border-bottom: 2px solid #e2e8f0; color: #475569; font-size: 0.78rem; font-weight: 800; text-transform: uppercase;">
                                    <th style="padding: 0.75rem 0.6rem;">Fecha Programada</th>
                                    <th style="padding: 0.75rem 0.6rem;">Día</th>
                                    <th style="padding: 0.75rem 0.6rem;">Servicio</th>
                                    <th style="padding: 0.75rem 0.6rem;">Turno Asignado</th>
                                    <th style="padding: 0.75rem 0.6rem;">Hora de Ingreso</th>
                                    <th style="padding: 0.75rem 0.6rem;">Hora de Salida</th>
                                    <th style="padding: 0.75rem 0.6rem;">Horas</th>
                                    <th style="padding: 0.75rem 0.6rem;">Modalidad</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${turnosProgramados}" var="t">
                                    <tr style="border-bottom: 1px solid #f1f5f9;">
                                        <td style="padding: 0.85rem 0.6rem; font-weight: 800; color: #004884; font-family: monospace; font-size: 0.92rem;">
                                            <i class="fa fa-calendar-day" style="color: #0284c7; margin-right: 4px;"></i> ${t.fechaFormateada}
                                        </td>
                                        <td style="padding: 0.85rem 0.6rem; font-weight: 700; color: #334155;">
                                            ${t.nombreDia}
                                        </td>
                                        <td style="padding: 0.85rem 0.6rem; font-weight: 700; color: #0f172a;">
                                            <span style="background: #f1f5f9; border: 1px solid #cbd5e1; padding: 0.22rem 0.6rem; border-radius: 6px; font-size: 0.8rem;">
                                                ${t.nombreServicio}
                                            </span>
                                        </td>
                                        <td style="padding: 0.85rem 0.6rem;">
                                            <span style="background: ${t.colorBadge}; color: #ffffff; font-weight: 800; font-size: 0.78rem; padding: 0.2rem 0.55rem; border-radius: 6px; margin-right: 6px;">
                                                ${t.codigoTurno}
                                            </span>
                                            <strong style="color: #1e293b;">${t.descripcionTurno}</strong>
                                        </td>
                                        <td style="padding: 0.85rem 0.6rem;">
                                            <c:choose>
                                                <c:when test="${t.horaIngreso != 'NO APLICA'}">
                                                    <span class="time-pill-in"><i class="fa fa-sign-in-alt"></i> ${t.horaIngreso}</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span style="color: #94a3b8; font-weight: 700; font-size: 0.8rem;">NO APLICA</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td style="padding: 0.85rem 0.6rem;">
                                            <c:choose>
                                                <c:when test="${t.horaSalida != 'NO APLICA'}">
                                                    <span class="time-pill-out"><i class="fa fa-sign-out-alt"></i> ${t.horaSalida}</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span style="color: #94a3b8; font-weight: 700; font-size: 0.8rem;">NO APLICA</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td style="padding: 0.85rem 0.6rem; font-weight: 800; color: #0f172a;">
                                            ${t.horas} h
                                        </td>
                                        <td style="padding: 0.85rem 0.6rem;">
                                            <c:choose>
                                                <c:when test="${t.tipoGuardia == 'DIURNA'}">
                                                    <span class="badge-guardia guardia-diurna">DIURNA</span>
                                                </c:when>
                                                <c:when test="${t.tipoGuardia == 'NOCTURNA'}">
                                                    <span class="badge-guardia guardia-nocturna">NOCTURNA</span>
                                                </c:when>
                                                <c:when test="${t.tipoGuardia == 'ADMINISTRATIVO'}">
                                                    <span class="badge-guardia guardia-admin">ADMINISTRATIVO</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge-guardia guardia-ausentismo">${t.tipoGuardia}</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty turnosProgramados}">
                                    <tr>
                                        <td colspan="8" style="padding: 2.75rem 1.25rem; text-align: center; color: #64748b;">
                                            <div style="width: 54px; height: 54px; border-radius: 50%; background: #f1f5f9; color: #94a3b8; display: flex; align-items: center; justify-content: center; font-size: 1.6rem; margin: 0 auto 0.75rem;">
                                                <i class="fa fa-calendar-xmark"></i>
                                            </div>
                                            <strong style="color: #0f172a; display: block; margin-bottom: 0.25rem;">Sin turnos programados en ${nombreMesActual} ${anioActual}</strong>
                                            Seleccione otro mes o consulte con la Supervisora I de su servicio (${personalControl.nombreServicio}).
                                        </td>
                                    </tr>
                                </c:if>
                            </tbody>
                        </table>
                    </div>
                </div>

                <!-- 5. Vista Mensual Compacta por Día (1 al ${diasEnMes}) -->
                <div class="ctrl-panel">
                    <div class="ctrl-panel-header">
                        <h3 class="ctrl-panel-title">
                            <i class="fa fa-calendar-alt" style="color: #004884;"></i>
                            Resumen Mensual por Día — ${nombreMesActual} ${anioActual}
                        </h3>
                    </div>
                    <div class="month-strip-grid">
                        <c:forEach begin="1" end="${diasEnMes}" var="dia">
                            <c:set var="turnoDia" value="${mapaTurnosPorDia[dia]}"/>
                            <div class="day-mini-card ${not empty turnoDia ? 'has-shift' : ''}">
                                <div class="day-mini-num">Día ${dia}</div>
                                <c:choose>
                                    <c:when test="${not empty turnoDia}">
                                        <span class="day-mini-code" style="background: ${turnoDia.colorBadge};">${turnoDia.codigoTurno}</span>
                                        <span class="day-mini-hours">
                                            <c:choose>
                                                <c:when test="${turnoDia.horaIngreso != 'NO APLICA'}">
                                                    ${turnoDia.horaIngreso} - ${turnoDia.horaSalida}
                                                </c:when>
                                                <c:otherwise>
                                                    ${turnoDia.descripcionTurno}
                                                </c:otherwise>
                                            </c:choose>
                                        </span>
                                    </c:when>
                                    <c:otherwise>
                                        <span style="font-size: 0.74rem; color: #94a3b8; font-weight: 700; display: block; padding: 0.35rem 0;">LIBRE</span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </main>
        </div>
    </div>
</body>
</html>
