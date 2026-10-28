<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<c:set var="editable" value="${puedeEditar and not rolGuardado}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Rol de Turnos · <c:out value="${nombreServicioActual}"/> | SIGPE-INEN</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        * { box-sizing: border-box; }
        html, body { height: 100%; margin: 0; }
        body {
            font-family: 'Poppins', 'Segoe UI', sans-serif;
            font-size: 13px; color: #0f172a; background: #f4f7fb; overflow: hidden;
        }
        .sg-shell { display: flex; height: 100vh; width: 100vw; overflow: hidden; }
        .sg-main { flex: 1; min-width: 0; display: flex; flex-direction: column; height: 100vh; overflow: hidden; }

        /* ---------- Cabecera institucional ---------- */
        .rt-head {
            display: grid; grid-template-columns: 200px 1fr 340px; align-items: center; gap: 1rem;
            padding: .55rem 1.2rem; background: #fff; border-bottom: 1px solid #e3e9f2; flex: none;
        }
        .rt-logo { height: 60px; width: auto; display: block; }
        .rt-center { text-align: center; line-height: 1.22; }
        .rt-inst { font-weight: 700; font-size: 1.06rem; color: #0b4f8a; letter-spacing: .02em; }
        .rt-dep { font-weight: 600; font-size: .72rem; color: #0284c7; letter-spacing: .14em; margin-top: 1px; }
        .rt-addr { font-size: .66rem; color: #7a8aa0; margin-top: 1px; }
        .rt-service { margin-top: .32rem; }
        .rt-svc-lbl { display: block; font-size: .6rem; font-weight: 600; letter-spacing: .16em; color: #8b9bb2; text-transform: uppercase; }
        .rt-svc-name { display: block; font-size: 1rem; font-weight: 700; color: #08294d; letter-spacing: .02em; }
        .rt-period { font-size: .68rem; font-weight: 500; color: #5b6b82; letter-spacing: .05em; }
        .rt-actions { display: flex; flex-wrap: wrap; justify-content: flex-end; gap: .42rem; }

        .btn-rt {
            border: 0; border-radius: 8px; padding: .44rem .8rem; font: 600 .73rem 'Poppins', 'Segoe UI', sans-serif;
            cursor: pointer; display: inline-flex; align-items: center; gap: .38rem; text-decoration: none; white-space: nowrap;
            transition: background .15s, filter .15s; height: 32px;
        }
        .btn-rt:hover { filter: brightness(.94); }
        .btn-gris { background: #e8edf5; color: #1e293b; }
        .btn-azul { background: #0b4f8a; color: #fff; }
        .btn-verde { background: #16a34a; color: #fff; }
        .btn-ambar { background: #f59e0b; color: #3b2400; }
        .chip-guardado { background: #dcfce7; color: #166534; border-radius: 8px; padding: 0 .75rem; height: 32px; font-weight: 600; font-size: .73rem; display: inline-flex; gap: .38rem; align-items: center; }

        /* ---------- Barra de filtros y herramientas (formato fijo sin desplazamientos) ---------- */
        .rt-toolbar {
            display: flex; align-items: center; justify-content: space-between; gap: .75rem;
            padding: .45rem 1.2rem; background: #f8fafc; border-bottom: 1px solid #dce4f0; flex: none;
            overflow-x: auto;
        }
        .rt-filters {
            display: flex; align-items: center; gap: .45rem; margin: 0; flex-wrap: nowrap;
        }
        .flt-group {
            display: inline-flex; align-items: center; background: #fff; border: 1px solid #d5dde8;
            border-radius: 8px; padding: 0 .5rem; height: 32px; gap: .38rem;
        }
        .flt-group label {
            font-size: .64rem; font-weight: 700; color: #64748b; letter-spacing: .05em; white-space: nowrap;
        }
        .rt-select {
            background: transparent; border: 0; padding: .2rem .1rem;
            font: 600 .73rem 'Poppins', 'Segoe UI', sans-serif; color: #0f172a; outline: none; cursor: pointer;
        }
        .rt-select-svc { max-width: 220px; text-overflow: ellipsis; }

        .rt-tools {
            display: flex; align-items: center; gap: .5rem; flex-wrap: nowrap; flex-shrink: 0;
        }

        /* Pincel compacto de ancho estable */
        .brush {
            display: inline-flex; align-items: center; gap: .25rem;
            background: #fff; border: 1px solid #d5dde8; border-radius: 8px;
            padding: 0 .45rem; height: 32px;
        }
        .brush-lbl {
            font-size: .66rem; font-weight: 700; color: #0b4f8a; margin-right: .15rem;
            display: inline-flex; align-items: center; gap: .28rem; white-space: nowrap;
        }
        .brush-pill {
            border: 1px solid #e2e8f0; background: #f8fafc; border-radius: 5px;
            min-width: 28px; height: 22px; padding: 0 .35rem; cursor: pointer;
            font: 700 .7rem 'Segoe UI', monospace; color: #1e293b;
            display: inline-flex; align-items: center; justify-content: center;
            transition: background .12s, color .12s, border-color .12s;
        }
        .brush-pill:hover { border-color: #0284c7; background: #eff8ff; }
        .brush-pill.active { background: #0b4f8a; color: #fff; border-color: #0b4f8a; box-shadow: 0 1px 4px rgba(11,79,138,.35); }
        .brush-pill.eraser.active { background: #dc2626; color: #fff; border-color: #dc2626; }

        .rt-banner { padding: .38rem 1.2rem; font-size: .74rem; font-weight: 500; display: flex; align-items: center; gap: .55rem; flex: none; }
        .rt-banner.lock { background: #ecfdf5; color: #065f46; border-bottom: 1px solid #a7f3d0; }
        .rt-banner.ro { background: #eff6ff; color: #1e40af; border-bottom: 1px solid #bfdbfe; }

        /* ---------- Matriz ---------- */
        .mx-wrap { flex: 1; min-height: 0; overflow: auto; background: #fff; }
        .mx {
            border-collapse: separate; border-spacing: 0; table-layout: fixed; width: 100%;
            font-family: 'Segoe UI', 'Poppins', sans-serif; font-size: .72rem; text-align: center;
        }
        .mx th, .mx td {
            border-right: 1px solid #d5dde8; border-bottom: 1px solid #d5dde8;
            padding: 0 2px; height: 24px; overflow: hidden; vertical-align: middle;
        }
        .mx thead th, .mx thead td { position: sticky; height: 22px; line-height: 1.05; }
        .mx thead .hr1 > * { top: 0; }
        .mx thead .hr2 > * { top: 22px; }
        .mx thead .hr3 > * { top: 44px; }
        .mx thead .hr4 > * { top: 66px; }
        .mx thead th { background: #0b2f57; color: #fff; font-weight: 600; z-index: 5; font-size: .66rem; }
        .mx thead th.fix { z-index: 8; }
        .th-name { text-align: left; padding-left: .55rem !important; font-size: .7rem !important; letter-spacing: .03em; }

        /* Columnas fijas a la izquierda (ancho exacto para evitar desalineación) */
        .sticky-n {
            position: sticky !important; left: 0 !important; z-index: 3;
            width: 28px; min-width: 28px; max-width: 28px;
        }
        .sticky-name {
            position: sticky !important; left: 28px !important; z-index: 3;
            width: 195px; min-width: 195px; max-width: 195px;
        }
        .col-cond { width: 38px; min-width: 38px; max-width: 38px; }
        .col-ing  { width: 66px; min-width: 66px; max-width: 66px; }
        .col-hrs  { width: 44px; min-width: 44px; max-width: 44px; }
        .col-tdia { width: 32px; min-width: 32px; max-width: 32px; }
        .col-tnoc { width: 36px; min-width: 36px; max-width: 36px; }

        .mx thead th.sticky-n, .mx thead th.sticky-name { z-index: 9; }

        .mx thead th.d-sab { background: #fde047; color: #5b3a00; }
        .mx thead th.d-dom { background: #fdba74; color: #5b2300; }
        .mx thead th.d-fer { background: #991b1b; color: #fff; }

        .row-dia td { background: #fff7d6; font-weight: 700; z-index: 5; color: #6b4a00; }
        .row-noche td { background: #e2efff; font-weight: 700; z-index: 5; color: #1d4a85; }
        .mx thead .row-dia td.lbl { background: #fde68a; color: #6b4a00; text-align: right; padding-right: .45rem; font-size: .62rem; letter-spacing: .06em; }
        .mx thead .row-noche td.lbl { background: #bfdbfe; color: #1d4a85; text-align: right; padding-right: .45rem; font-size: .62rem; letter-spacing: .06em; }
        .mx thead td.wk-sab { background: #fff3a8; }
        .mx thead td.wk-dom { background: #ffdcb3; }
        .mx thead td.wk-fer { background: #fecaca; }

        .mx tbody tr { background: #fff; }
        .mx tbody tr:hover { background: #f1f6fc; }
        .mx tbody td.sticky-n, .mx tbody td.sticky-name { background: inherit; }
        .c-num { font-weight: 600; color: #64748b; }
        /* Importante: NO poner position:relative en .c-name para no pisar position:sticky */
        .c-name { text-align: left; padding: 2px 4px 2px .5rem !important; font-weight: 600; font-size: .69rem; line-height: 1.15; white-space: normal; }
        .c-name-box { position: relative; padding-right: 20px; }
        .c-name .tag-sup { display: block; font-size: .58rem; font-weight: 700; color: #15803d; letter-spacing: .08em; }
        .btn-del-row {
            display: none; position: absolute; right: 0; top: 50%; transform: translateY(-50%);
            border: 0; background: #fee2e2; color: #b91c1c; border-radius: 5px; width: 19px; height: 19px; cursor: pointer; font-size: .6rem; padding: 0;
        }
        .mx tbody tr:hover .btn-del-row { display: inline-flex; align-items: center; justify-content: center; }
        .btn-del-row:hover { background: #fca5a5; }
        .tr-sup { background: #f0fdf4 !important; }
        .tr-sup .c-name { color: #166534; }
        .tr-falt .c-name { font-style: italic; color: #6d28d9; }

        /* Condición centrada y alineada */
        .c-cond { text-align: center; padding: 0 !important; }
        .cond-pill {
            display: inline-flex; align-items: center; justify-content: center;
            width: 20px; height: 17px; border-radius: 4px; font-weight: 700; font-size: .66rem;
        }
        .cond-n { background: #e0f2fe; color: #0369a1; }
        .cond-c { background: #ccfbf1; color: #0f766e; }
        .cond-t { background: #ffedd5; color: #c2410c; }
        .cond-f { background: #ede9fe; color: #6d28d9; }

        /* Fecha de ingreso laboral */
        .c-ing { font-family: 'Segoe UI', monospace; color: #334155; font-size: .64rem; font-weight: 600; letter-spacing: -.01em; }

        /* Conteo de horas programadas (sin meta fija) */
        .c-prog { font-weight: 700; font-size: .72rem; color: #0b4f8a; background: #f8fafc; }
        .c-prog.hrs-cero { color: #94a3b8; font-weight: 500; }

        .c-dia { font-weight: 700; color: #0b6bb5; background: #f0f7ff; }
        .c-noche { font-weight: 700; color: #312e81; background: #eef2ff; }

        .sep td { background: #dfeaf7; color: #0b4f8a; font-weight: 700; font-size: .66rem; letter-spacing: .14em; text-align: left; height: 22px; border-bottom: 1px solid #b9cde6; }
        .sep td.sep-label { position: sticky; left: 0; z-index: 3; padding-left: .6rem; }
        .empty-row td { padding: 2rem; color: #64748b; font-weight: 500; background: #fff !important; }

        /* Celdas de turno */
        .cell { font-weight: 600; user-select: none; color: #0f172a; font-size: .72rem; }
        .cell.wk-sab { background: #fff9c4; }
        .cell.wk-dom { background: #ffe9cf; }
        .cell.wk-fer { background: #fee2e2; }
        .cell.t-noche { color: #3730a3; font-weight: 700; background-image: linear-gradient(#e0e7ff, #e0e7ff); }
        .cell.t-aus { font-weight: 700; }
        .cell.aus-vc { background: #86efac !important; color: #14532d; }
        .cell.aus-dm { background: #fca5a5 !important; color: #7f1d1d; }
        .cell.aus-lc { background: #fde68a !important; color: #713f12; }
        .cell.aus-lm { background: #f9a8d4 !important; color: #831843; }
        .cell.aus-lp { background: #c4b5fd !important; color: #3b0764; }
        .cell.aus-lsg { background: #cbd5e1 !important; color: #1e293b; }
        .mx.editable .cell { cursor: pointer; }
        .mx.editable .cell:hover { outline: 2px solid #0b4f8a; outline-offset: -2px; background-color: #e0f0ff; }
        .cell.activa { outline: 2px solid #0284c7; outline-offset: -2px; }
        .pincel-on .cell { cursor: crosshair !important; }

        /* ---------- Selector de código simplificado (solo código y rango de horas) ---------- */
        .picker {
            display: none; position: fixed; z-index: 9000; width: 235px; max-height: 320px; flex-direction: column;
            background: #fff; border: 1px solid #c9d6e8; border-radius: 10px; box-shadow: 0 12px 32px rgba(8,41,77,.24); overflow: hidden;
        }
        .cp-head { display: flex; align-items: center; gap: .45rem; padding: .45rem .65rem; border-bottom: 1px solid #e3e9f2; background: #f8fafc; }
        .cp-head i { color: #7a8aa0; font-size: .78rem; }
        .cp-head input { flex: 1; border: 0; background: transparent; outline: none; font: 500 .76rem 'Poppins', 'Segoe UI', sans-serif; color: #0f172a; }
        .cp-list { overflow-y: auto; flex: 1; padding: .15rem 0; overscroll-behavior: contain; }
        .cp-group { position: sticky; top: 0; background: #eef3fa; color: #0b4f8a; font-size: .58rem; font-weight: 700; letter-spacing: .12em; text-transform: uppercase; padding: .24rem .7rem; }
        .cp-item { display: flex; align-items: center; justify-content: space-between; gap: .5rem; padding: .3rem .7rem; cursor: pointer; font-size: .75rem; }
        .cp-item:hover, .cp-item.hl { background: #e6f1fc; }
        .cp-item.sel { background: #dbeafe; }
        .cp-code { min-width: 38px; text-align: center; font: 700 .74rem 'Segoe UI', monospace; border-radius: 5px; padding: .1rem .28rem; background: #e0f0ff; color: #0b4f8a; }
        .cp-code.n { background: #e0e7ff; color: #3730a3; }
        .cp-code.a { background: #dcfce7; color: #166534; }
        .cp-time { flex: 1; text-align: right; color: #1e293b; font-weight: 500; font-family: 'Segoe UI', sans-serif; }
        .cp-empty { padding: .9rem; text-align: center; color: #7a8aa0; font-size: .74rem; }

        /* ---------- Modal agregar personal ---------- */
        .modal-bg { display: none; position: fixed; inset: 0; background: rgba(8,41,77,.55); backdrop-filter: blur(3px); z-index: 9500; align-items: center; justify-content: center; padding: 1rem; }
        .modal-card { background: #fff; width: 100%; max-width: 640px; max-height: 88vh; display: flex; flex-direction: column; border-radius: 16px; box-shadow: 0 24px 60px rgba(0,0,0,.3); overflow: hidden; }
        .modal-top { display: flex; align-items: center; justify-content: space-between; padding: 1rem 1.25rem .5rem; }
        .modal-top h3 { margin: 0; font-size: 1rem; color: #08294d; font-weight: 700; }
        .modal-top h3 small { display: block; font-size: .7rem; font-weight: 500; color: #7a8aa0; }
        .modal-x { border: 0; background: transparent; font-size: 1.3rem; color: #94a3b8; cursor: pointer; }
        .modal-x:hover { color: #ef4444; }
        .tabs { display: flex; gap: .4rem; padding: 0 1.25rem; border-bottom: 1px solid #e3e9f2; }
        .tab { border: 0; background: transparent; padding: .55rem .9rem; font: 600 .76rem 'Poppins', 'Segoe UI', sans-serif; color: #7a8aa0; cursor: pointer; border-bottom: 3px solid transparent; }
        .tab.on { color: #0b4f8a; border-bottom-color: #0284c7; }
        .pane { display: none; padding: 1rem 1.25rem 1.25rem; overflow-y: auto; }
        .pane.on { display: block; }
        .pm-alert { display: none; background: #fef2f2; border: 1px solid #fecaca; color: #991b1b; border-radius: 10px; padding: .6rem .8rem; font-size: .76rem; margin-bottom: .7rem; gap: .6rem; align-items: flex-start; font-weight: 500; }
        .pm-alert.show { display: flex; animation: shake .35s; }
        @keyframes shake { 25% { transform: translateX(-5px); } 50% { transform: translateX(5px); } 75% { transform: translateX(-3px); } }
        .pm-search { width: 100%; border: 1.5px solid #d5dde8; border-radius: 9px; padding: .55rem .8rem; font: 500 .82rem 'Poppins', 'Segoe UI', sans-serif; outline: none; margin-bottom: .6rem; }
        .pm-search:focus { border-color: #0284c7; }
        .pm-list { max-height: 330px; overflow-y: auto; border: 1px solid #e3e9f2; border-radius: 10px; }
        .pm-item { display: flex; align-items: center; gap: .7rem; padding: .55rem .8rem; border-bottom: 1px solid #eef2f8; }
        .pm-item:last-child { border-bottom: 0; }
        .pm-av { width: 34px; height: 34px; flex: 0 0 34px; border-radius: 50%; background: #e0f0ff; color: #0b4f8a; font-weight: 700; font-size: .72rem; display: flex; align-items: center; justify-content: center; }
        .pm-info { flex: 1; min-width: 0; }
        .pm-nm { font-weight: 600; font-size: .78rem; color: #0f172a; }
        .pm-sub { font-size: .66rem; color: #7a8aa0; }
        .pm-badge { font-size: .62rem; font-weight: 600; border-radius: 20px; padding: .12rem .55rem; margin-right: .3rem; }
        .pm-badge.warn { background: #fee2e2; color: #b91c1c; }
        .pm-badge.here { background: #fef3c7; color: #92400e; }
        .pm-badge.no { background: #e2e8f0; color: #475569; }
        .pm-add { border: 0; border-radius: 7px; padding: .38rem .8rem; font: 600 .7rem 'Poppins', 'Segoe UI', sans-serif; cursor: pointer; background: #16a34a; color: #fff; }
        .pm-add.blocked { background: #e2e8f0; color: #64748b; }
        .pm-empty { padding: 1.2rem; text-align: center; color: #7a8aa0; font-size: .78rem; }
        .falt-opts { display: grid; grid-template-columns: 1fr 1fr; gap: .7rem; margin: .4rem 0 1rem; }
        .falt-opt { border: 2px solid #d5dde8; border-radius: 12px; padding: .9rem; cursor: pointer; text-align: center; font-weight: 600; font-size: .8rem; color: #334155; background: #fff; }
        .falt-opt i { display: block; font-size: 1.4rem; color: #0284c7; margin-bottom: .35rem; }
        .falt-opt.on { border-color: #0284c7; background: #eff8ff; color: #08294d; }
        .falt-help { font-size: .72rem; color: #64748b; margin-bottom: .8rem; line-height: 1.5; }

        /* ---------- Aviso emergente ---------- */
        .toast { position: fixed; right: 22px; bottom: 22px; z-index: 99999; background: #0f172a; color: #fff; padding: .6rem 1.1rem; border-radius: 10px; font-size: .78rem; font-weight: 500; display: none; align-items: center; gap: .55rem; box-shadow: 0 8px 24px rgba(0,0,0,.3); max-width: 420px; }
        .toast.err { background: #b91c1c; }

        @media print {
            @page { size: A3 landscape; margin: 8mm; }
            body { overflow: visible; background: #fff; }
            .sg-shell { display: block; height: auto; }
            .sg-main { height: auto; overflow: visible; }
            .no-print { display: none !important; }
            .rt-head { grid-template-columns: 160px 1fr 0; border: 0; }
            .mx-wrap { overflow: visible; }
            .mx { min-width: 0 !important; font-size: 7pt; }
            .mx th, .mx td { position: static !important; }
        }
    </style>
</head>
<body>
<div class="sg-shell">

    <jsp:include page="menu_lateral.jsp">
        <jsp:param name="activo" value="turnos"/>
    </jsp:include>

    <div class="sg-main">

        <!-- ============ CABECERA INSTITUCIONAL ============ -->
        <header class="rt-head">
            <div><img class="rt-logo" src="img/logo_inen_header.png" alt="INEN"></div>

            <div class="rt-center">
                <div class="rt-inst">INSTITUTO NACIONAL DE ENFERMEDADES NEOPLÁSICAS</div>
                <div class="rt-dep">DEPARTAMENTO DE ENFERMERÍA</div>
                <div class="rt-addr">Av. Angamos Este 2520, Surquillo 15038 · Sistema SIGPE-INEN</div>
                <div class="rt-service">
                    <span class="rt-svc-lbl">Rol de turnos del servicio</span>
                    <span class="rt-svc-name" id="svcName"><c:out value="${nombreServicioActual}"/></span>
                    <span class="rt-period"><c:out value="${tituloGrupo}"/> · ${nombreMesActual} ${anioActual}</span>
                </div>
            </div>

            <div class="rt-actions no-print">
                <a href="Controlador?accion=servicios&mes=${mesActual}&anio=${anioActual}" class="btn-rt btn-gris" title="Ver panel de todos los servicios"><i class="fa fa-th-large"></i> Todos los servicios</a>
                <button type="button" class="btn-rt btn-gris" onclick="window.print();"><i class="fa fa-print"></i> Imprimir</button>
                <c:choose>
                    <c:when test="${rolGuardado}">
                        <span class="chip-guardado"><i class="fa fa-lock"></i> Rol guardado</span>
                        <c:if test="${puedeEditar}">
                            <button type="button" class="btn-rt btn-ambar" id="btnReabrir"><i class="fa fa-lock-open"></i> Reabrir edición</button>
                        </c:if>
                    </c:when>
                    <c:when test="${puedeEditar}">
                        <button type="button" class="btn-rt btn-verde" id="btnGuardar"><i class="fa fa-save"></i> Guardar rol</button>
                    </c:when>
                </c:choose>
            </div>
        </header>

        <!-- ============ FILTROS Y HERRAMIENTAS ============ -->
        <div class="rt-toolbar no-print">
            <form action="Controlador" method="GET" class="rt-filters" id="formFiltros">
                <input type="hidden" name="accion" value="turnos">

                <div class="flt-group" title="Cambiar de servicio hospitalario">
                    <label for="fServicio"><i class="fa fa-hospital-user"></i> SERVICIO</label>
                    <select name="idServicio" id="fServicio" class="rt-select rt-select-svc" onchange="this.form.submit()">
                        <c:forEach var="srv" items="${listaServicios}">
                            <option value="${srv.idServicio}" ${srv.idServicio == idServicioActual ? 'selected' : ''}>
                                <c:out value="${srv.nombre}"/>
                            </option>
                        </c:forEach>
                    </select>
                </div>

                <div class="flt-group">
                    <label for="fMes">MES</label>
                    <select name="mes" id="fMes" class="rt-select" onchange="this.form.submit()">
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

                <div class="flt-group">
                    <label for="fAnio">AÑO</label>
                    <select name="anio" id="fAnio" class="rt-select" onchange="this.form.submit()">
                        <option value="2025" ${anioActual == 2025 ? 'selected' : ''}>2025</option>
                        <option value="2026" ${anioActual == 2026 ? 'selected' : ''}>2026</option>
                        <option value="2027" ${anioActual == 2027 ? 'selected' : ''}>2027</option>
                    </select>
                </div>

                <div class="flt-group">
                    <label for="fCargo">ROL</label>
                    <select name="cargo" id="fCargo" class="rt-select" onchange="this.form.submit()">
                        <option value="TODOS" ${cargoActual == 'TODOS' ? 'selected' : ''}>TODOS LOS GRUPOS</option>
                        <option value="ENFERMERA/O" ${cargoActual == 'ENFERMERA/O' ? 'selected' : ''}>LICENCIADAS/OS</option>
                        <option value="TECNICA/O EN ENFERMERIA" ${cargoActual == 'TECNICA/O EN ENFERMERIA' ? 'selected' : ''}>TÉCNICAS/OS</option>
                    </select>
                </div>

                <div class="flt-group">
                    <label for="fReg">COND.</label>
                    <select name="filtroRegimen" id="fReg" class="rt-select" onchange="this.form.submit()">
                        <option value="TODOS" ${filtroRegimenActual == 'TODOS' ? 'selected' : ''}>TODOS</option>
                        <option value="NOMBRADO" ${filtroRegimenActual == 'NOMBRADO' ? 'selected' : ''}>NOMBRADOS (N)</option>
                        <option value="CAS" ${filtroRegimenActual == 'CAS' ? 'selected' : ''}>CAS (C)</option>
                        <option value="TERCERO" ${filtroRegimenActual == 'TERCERO' ? 'selected' : ''}>TERCEROS (T)</option>
                        <option value="FALTANTE" ${filtroRegimenActual == 'FALTANTE' ? 'selected' : ''}>FALTANTES (F)</option>
                    </select>
                </div>
            </form>

            <div class="rt-tools">
                <c:if test="${editable}">
                    <div class="brush" title="Seleccione un código para asignarlo con un solo clic en varias celdas (vuelva a hacer clic o pulse Esc para desactivar)">
                        <span class="brush-lbl"><i class="fa fa-paint-brush"></i> Pincel</span>
                        <button type="button" class="brush-pill" data-code="26">26</button>
                        <button type="button" class="brush-pill" data-code="29">29</button>
                        <button type="button" class="brush-pill" data-code="34">34</button>
                        <button type="button" class="brush-pill" data-code="36">36</button>
                        <button type="button" class="brush-pill" data-code="14">14</button>
                        <button type="button" class="brush-pill" data-code="183">183</button>
                        <button type="button" class="brush-pill" data-code="184">184</button>
                        <button type="button" class="brush-pill" data-code="VC">VC</button>
                        <button type="button" class="brush-pill eraser" data-code="BORRAR" title="Borrador rápido"><i class="fa fa-eraser"></i></button>
                    </div>
                    <button type="button" class="btn-rt btn-azul" id="btnAgregarPersonal"><i class="fa fa-user-plus"></i> Personal</button>
                </c:if>
            </div>
        </div>

        <c:if test="${rolGuardado}">
            <div class="rt-banner lock no-print">
                <i class="fa fa-lock"></i>
                <span>Rol guardado el <strong>${rolEstado.fechaGuardado}</strong>
                    <c:if test="${not empty rolEstado.guardadoPor}">por <strong><c:out value="${rolEstado.guardadoPor}"/></strong></c:if>.
                    Los turnos están bloqueados<c:if test="${puedeEditar}"> hasta reabrir la edición</c:if>.</span>
            </div>
        </c:if>
        <c:if test="${not puedeEditar and not rolGuardado}">
            <div class="rt-banner ro no-print"><i class="fa fa-eye"></i> Vista de solo lectura: solo el personal administrativo puede modificar el rol.</div>
        </c:if>

        <!-- ============ MATRIZ ============ -->
        <div class="mx-wrap" id="mxWrap">
            <table class="mx ${editable ? 'editable' : ''}" id="tablaRol" style="min-width:${439 + diasEnMes * 26}px">
                <colgroup>
                    <col class="sticky-n">
                    <col class="sticky-name">
                    <col class="col-cond">
                    <col class="col-ing">
                    <col class="col-hrs">
                    <col class="col-tdia">
                    <col class="col-tnoc">
                    <c:forEach var="d" begin="1" end="${diasEnMes}"><col style="width:26px"></c:forEach>
                </colgroup>
                <thead>
                    <tr class="hr1">
                        <th rowspan="4" class="fix sticky-n">N°</th>
                        <th rowspan="4" class="fix sticky-name th-name"><c:out value="${tituloGrupo}"/></th>
                        <th rowspan="4" class="fix col-cond" title="Condición laboral: N = Nombrado, C = CAS, T = Tercero, F = Faltante">COND.</th>
                        <th rowspan="4" class="fix col-ing" title="Fecha de ingreso laboral al INEN">FECH.<br>INGRESO</th>
                        <th rowspan="2" class="fix col-hrs" title="Total de horas programadas en el mes">HORAS</th>
                        <th colspan="2">TURNOS</th>
                        <c:forEach var="d" begin="1" end="${diasEnMes}">
                            <th class="${feriados[d] ? 'd-fer' : (letrasDias[d] == 'S' ? 'd-sab' : (letrasDias[d] == 'D' ? 'd-dom' : ''))}" ${feriados[d] ? 'title="Feriado"' : ''}>${letrasDias[d]}</th>
                        </c:forEach>
                    </tr>
                    <tr class="hr2">
                        <th class="col-tdia" title="Total de turnos diurnos">DÍA</th>
                        <th class="col-tnoc" title="Total de turnos nocturnos">NOCHE</th>
                        <c:forEach var="d" begin="1" end="${diasEnMes}">
                            <th class="${feriados[d] ? 'd-fer' : (letrasDias[d] == 'S' ? 'd-sab' : (letrasDias[d] == 'D' ? 'd-dom' : ''))}">${d}</th>
                        </c:forEach>
                    </tr>
                    <tr class="hr3 row-dia">
                        <td colspan="3" class="lbl">TURNOS DE DÍA ➜</td>
                        <c:forEach var="d" begin="1" end="${diasEnMes}">
                            <td class="${clasesDia[d]}" id="rd-${d}">${totalesDiurnos[d] > 0 ? totalesDiurnos[d] : ''}</td>
                        </c:forEach>
                    </tr>
                    <tr class="hr4 row-noche">
                        <td colspan="3" class="lbl">TURNOS DE NOCHE ➜</td>
                        <c:forEach var="d" begin="1" end="${diasEnMes}">
                            <td class="${clasesDia[d]}" id="rn-${d}">${totalesNocturnos[d] > 0 ? totalesNocturnos[d] : ''}</td>
                        </c:forEach>
                    </tr>
                </thead>

                <tbody>
                <c:if test="${empty filasRol}">
                    <tr class="empty-row"><td colspan="${7 + diasEnMes}">
                        <i class="fa fa-user-friends fa-2x" style="display:block;margin-bottom:.4rem;color:#94a3b8;"></i>
                        Este servicio todavía no tiene personal con los filtros elegidos.
                        <c:if test="${editable}"><br>Use <strong>Personal</strong> para asignar colaboradores o crear faltantes.</c:if>
                    </td></tr>
                </c:if>

                <c:set var="grupoPrevio" value="-1" />
                <c:forEach var="fila" items="${filasRol}">

                    <%-- Separadores de grupo cuando se muestran todos --%>
                    <c:if test="${cargoActual == 'TODOS'}">
                        <c:if test="${fila.grupo != 2 and grupoPrevio == -1}">
                            <tr class="sep"><td class="sep-label" colspan="2">ENFERMERAS/OS</td><td colspan="${5 + diasEnMes}"></td></tr>
                        </c:if>
                        <c:if test="${fila.grupo == 2 and grupoPrevio != 2}">
                            <tr class="sep"><td class="sep-label" colspan="2">TÉCNICAS/OS EN ENFERMERÍA</td><td colspan="${5 + diasEnMes}"></td></tr>
                        </c:if>
                    </c:if>
                    <c:set var="grupoPrevio" value="${fila.grupo}" />

                    <tr class="tr-fila ${fila.esSupervisora ? 'tr-sup' : ''} ${fila.faltante ? 'tr-falt' : ''}"
                        id="fila-${fila.idPersonal}" data-faltante="${fila.faltante}">
                        <td class="c-num sticky-n">${fila.numeroFila}</td>
                        <td class="c-name sticky-name">
                            <div class="c-name-box">
                                <c:out value="${fila.apellidosNombres}"/>
                                <c:if test="${fila.esSupervisora}"><span class="tag-sup">SUPERVISORA I</span></c:if>
                                <c:if test="${editable}">
                                    <button type="button" class="btn-del-row no-print" data-id="${fila.idPersonal}"
                                            data-nombre="<c:out value='${fila.apellidosNombres}'/>" title="Quitar del servicio"><i class="fa fa-user-minus"></i></button>
                                </c:if>
                            </div>
                        </td>
                        <td class="c-cond col-cond"><span class="cond-pill cond-${fila.tipoLetra.toLowerCase()}">${fila.tipoLetra}</span></td>
                        <td class="c-ing col-ing">${fila.fechaIngresoCorta}</td>
                        <td class="c-prog col-hrs ${fila.totalHoras < 0.005 ? 'hrs-cero' : ''}" id="p-${fila.idPersonal}">${fila.totalHorasTexto}</td>
                        <td class="c-dia col-tdia" id="d-${fila.idPersonal}">${fila.totalDiurnos}</td>
                        <td class="c-noche col-tnoc" id="n-${fila.idPersonal}">${fila.totalNocturnos}</td>

                        <c:forEach var="d" begin="1" end="${diasEnMes}">
                            <c:set var="cod" value="${fila.codigosPorDia[d]}" />
                            <c:set var="tp" value="${fila.tiposGuardiaPorDia[d]}" />
                            <c:set var="clsTipo" value="" />
                            <c:if test="${tp == 'NOCTURNA'}"><c:set var="clsTipo" value="t-noche" /></c:if>
                            <c:if test="${tp == 'AUSENTISMO'}"><c:set var="clsTipo" value="t-aus aus-${cod.toLowerCase()}" /></c:if>
                            <td class="cell ${clasesDia[d]} ${clsTipo}" data-pid="${fila.idPersonal}" data-dia="${d}"
                                data-fecha="${anioActual}-${mesActual < 10 ? '0' : ''}${mesActual}-${d < 10 ? '0' : ''}${d}"
                                data-wk="${clasesDia[d]}" data-codigo="${cod}">${cod}</td>
                        </c:forEach>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</div>

<!-- ============ SELECTOR DE CÓDIGO (solo código y rango de horas) ============ -->
<div class="picker no-print" id="picker">
    <div class="cp-head"><i class="fa fa-search"></i><input type="text" id="cpSearch" placeholder="Código u hora (ej. 26, 07:00)..." autocomplete="off"></div>
    <div class="cp-list" id="cpList"></div>
</div>

<!-- ============ MODAL AGREGAR PERSONAL / FALTANTES ============ -->
<div class="modal-bg no-print" id="modalPersonal">
    <div class="modal-card">
        <div class="modal-top">
            <h3>Agregar al rol<small><c:out value="${nombreServicioActual}"/></small></h3>
            <button type="button" class="modal-x" id="pmClose">&times;</button>
        </div>
        <div class="tabs">
            <button type="button" class="tab on" data-pane="paneBuscar"><i class="fa fa-search"></i> Buscar personal</button>
            <button type="button" class="tab" data-pane="paneFaltante"><i class="fa fa-user-clock"></i> Agregar faltante</button>
        </div>

        <div class="pane on" id="paneBuscar">
            <div class="pm-alert" id="pmAlert"><i class="fa fa-exclamation-triangle" style="margin-top:2px;"></i><span id="pmAlertMsg"></span></div>
            <input type="text" class="pm-search" id="pmQ" placeholder="Buscar por DNI, apellidos o nombres…" autocomplete="off">
            <div class="pm-list" id="pmList"></div>
        </div>

        <div class="pane" id="paneFaltante">
            <p class="falt-help">Un <strong>faltante</strong> es una plaza por cubrir (por ejemplo «TECNICA/O EN ENFERMERIA 03»). Aparece en el rol para programarle turnos y se puede quitar cuando se asigne a una persona real.</p>
            <div class="falt-opts">
                <div class="falt-opt on" data-tipo="TECNICO"><i class="fa fa-user-nurse"></i>Técnica/o en enfermería</div>
                <div class="falt-opt" data-tipo="LICENCIADO"><i class="fa fa-user-md"></i>Enfermera/o (licenciada/o)</div>
            </div>
            <button type="button" class="btn-rt btn-verde" id="btnCrearFaltante"><i class="fa fa-plus"></i> Agregar faltante</button>
        </div>
    </div>
</div>

<div class="toast no-print" id="toast"><i class="fa fa-info-circle"></i><span id="toastMsg"></span></div>

<script>
(function () {
    'use strict';

    var EDITABLE = ${editable};
    var ID_SERVICIO = ${idServicioActual};
    var ANIO = ${anioActual};
    var MES = ${mesActual};
    var DIAS = ${diasEnMes};

    // Catálogo de códigos (orden: día, noche, ausencias)
    var LISTA = [
    <c:forEach var="t" items="${catalogoTurnos}" varStatus="vs">
        {c: "${t.codigo}", i: "${t.horaInicio}", f: "${t.horaFin}", h: ${t.totalHoras}, t: "${t.tipoGuardia}", d: "${t.descripcion}"}<c:if test="${not vs.last}">,</c:if>
    </c:forEach>
    ];
    var CAT = {};
    LISTA.forEach(function (x) { CAT[x.c] = x; });

    function $(id) { return document.getElementById(id); }
    function esc(s) { return String(s == null ? '' : s).replace(/[&<>"']/g, function (m) { return {'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'}[m]; }); }
    function fmtH(h) { return String(Math.round(h * 100) / 100); }
    function tipoTxt(t) { return t === 'NOCTURNA' ? 'Noche' : (t === 'AUSENTISMO' ? 'Ausencia' : 'Día'); }

    function toast(msg, error) {
        var t = $('toast');
        $('toastMsg').textContent = msg;
        t.className = 'toast' + (error ? ' err' : '');
        t.style.display = 'flex';
        clearTimeout(toast.timer);
        toast.timer = setTimeout(function () { t.style.display = 'none'; }, error ? 4500 : 2200);
    }

    function api(params, metodo) {
        metodo = metodo || 'POST';
        var qs = new URLSearchParams(params).toString();
        var opts = {method: metodo, headers: {'X-Requested-With': 'XMLHttpRequest'}, credentials: 'same-origin'};
        var url = 'Controlador';
        if (metodo === 'POST') {
            opts.headers['Content-Type'] = 'application/x-www-form-urlencoded; charset=UTF-8';
            opts.body = qs;
        } else {
            url += '?' + qs;
        }
        return fetch(url, opts).then(function (r) { return r.json(); });
    }

    // ---------------------------------------------------------------- contadores en vivo (sin meta fija)
    function recalcular() {
        var dia = [], noche = [], i;
        for (i = 0; i <= DIAS; i++) { dia.push(0); noche.push(0); }

        Array.prototype.forEach.call(document.querySelectorAll('tr.tr-fila'), function (tr) {
            var horas = 0, nd = 0, nn = 0;
            Array.prototype.forEach.call(tr.querySelectorAll('td.cell'), function (td) {
                var cod = td.getAttribute('data-codigo');
                var info = cod ? CAT[cod] : null;
                if (!info) { return; }
                var d = parseInt(td.getAttribute('data-dia'), 10);
                horas += info.h;
                if (info.t === 'DIURNA') { nd++; dia[d]++; }
                else if (info.t === 'NOCTURNA') { nn++; noche[d]++; }
            });

            var id = tr.id.replace('fila-', '');
            var prog = $('p-' + id);
            $('d-' + id).textContent = nd;
            $('n-' + id).textContent = nn;
            prog.textContent = fmtH(horas);
            prog.className = 'c-prog col-hrs' + (horas < 0.005 ? ' hrs-cero' : '');
        });

        for (i = 1; i <= DIAS; i++) {
            $('rd-' + i).textContent = dia[i] > 0 ? dia[i] : '';
            $('rn-' + i).textContent = noche[i] > 0 ? noche[i] : '';
        }
    }

    function tituloCodigo(info) {
        if (info.t === 'AUSENTISMO') { return info.c + ' · ' + info.d; }
        return info.c + ' · ' + info.i + ' – ' + info.f + ' (' + fmtH(info.h) + ' h)';
    }

    function pintarCelda(td, codigo) {
        var info = codigo ? CAT[codigo] : null;
        td.textContent = codigo || '';
        td.setAttribute('data-codigo', codigo || '');
        var cls = 'cell ' + (td.getAttribute('data-wk') || '');
        if (info) {
            if (info.t === 'NOCTURNA') { cls += ' t-noche'; }
            if (info.t === 'AUSENTISMO') { cls += ' t-aus aus-' + codigo.toLowerCase(); }
        }
        td.className = cls;
        td.title = info ? tituloCodigo(info) : '';
    }

    Array.prototype.forEach.call(document.querySelectorAll('td.cell'), function (td) {
        var cod = td.getAttribute('data-codigo');
        if (cod && CAT[cod]) { td.title = tituloCodigo(CAT[cod]); }
    });

    // ---------------------------------------------------------------- guardado de un turno
    function aplicarCodigo(td, codigo) {
        if (!EDITABLE) { return; }
        var previo = td.getAttribute('data-codigo') || '';
        if (previo === codigo) { return; }
        pintarCelda(td, codigo);
        recalcular();
        api({accion: 'asignarturno', idPersonal: td.getAttribute('data-pid'), idServicio: ID_SERVICIO,
             fecha: td.getAttribute('data-fecha'), codigoTurno: codigo})
            .then(function (r) {
                if (!r.success) {
                    pintarCelda(td, previo);
                    recalcular();
                    toast(r.msg || 'No se pudo guardar el turno.', true);
                }
            })
            .catch(function () {
                pintarCelda(td, previo);
                recalcular();
                toast('No hay conexión con el servidor o la sesión expiró. Se deshizo el cambio.', true);
            });
    }

    // ---------------------------------------------------------------- pincel
    var pincel = null;
    function setPincel(code) {
        pincel = (pincel === code) ? null : code;
        Array.prototype.forEach.call(document.querySelectorAll('.brush-pill'), function (p) {
            p.classList.toggle('active', p.getAttribute('data-code') === pincel);
        });
        $('tablaRol').classList.toggle('pincel-on', !!pincel);
    }

    // ---------------------------------------------------------------- selector con lista (solo código y rango de horas)
    var picker = $('picker'), cpList = $('cpList'), cpSearch = $('cpSearch');
    var cpCell = null, celdaHover = null, cpIndex = -1;

    function renderPicker(q) {
        q = (q || '').trim().toLowerCase();
        cpList.innerHTML = '';
        var ultimo = '', visibles = 0, actual = cpCell ? cpCell.getAttribute('data-codigo') : '';
        LISTA.forEach(function (it) {
            var ok = !q || it.c.toLowerCase().indexOf(q) === 0 || (it.i + ' ' + it.f).indexOf(q) >= 0
                     || tipoTxt(it.t).toLowerCase().indexOf(q) === 0 || (it.t === 'AUSENTISMO' && it.d.toLowerCase().indexOf(q) >= 0);
            if (!ok) { return; }
            if (it.t !== ultimo) {
                ultimo = it.t;
                var g = document.createElement('div');
                g.className = 'cp-group';
                g.textContent = it.t === 'DIURNA' ? 'Turnos de día' : (it.t === 'NOCTURNA' ? 'Turnos de noche' : 'Ausencias y licencias');
                cpList.appendChild(g);
            }
            var row = document.createElement('div');
            row.className = 'cp-item' + (it.c === actual ? ' sel' : '');
            row.setAttribute('data-code', it.c);
            var chip = 'cp-code' + (it.t === 'NOCTURNA' ? ' n' : (it.t === 'AUSENTISMO' ? ' a' : ''));
            row.innerHTML = '<span class="' + chip + '">' + esc(it.c) + '</span>'
                + '<span class="cp-time">' + (it.t === 'AUSENTISMO' ? esc(it.d) : esc(it.i) + ' – ' + esc(it.f)) + '</span>';
            cpList.appendChild(row);
            visibles++;
        });
        if (!visibles) {
            cpList.innerHTML = '<div class="cp-empty">Sin resultados para «' + esc(q) + '»</div>';
        }
        cpIndex = -1;
        var sel = cpList.querySelector('.cp-item.sel');
        if (sel && !q) { cpList.scrollTop = Math.max(0, sel.offsetTop - 80); }
    }

    function marcarIndice(nuevo) {
        var items = cpList.querySelectorAll('.cp-item');
        if (!items.length) { return; }
        cpIndex = Math.max(0, Math.min(items.length - 1, nuevo));
        Array.prototype.forEach.call(items, function (el, i) { el.classList.toggle('hl', i === cpIndex); });
        var el = items[cpIndex];
        if (el.offsetTop < cpList.scrollTop + 24) { cpList.scrollTop = el.offsetTop - 24; }
        else if (el.offsetTop + el.offsetHeight > cpList.scrollTop + cpList.clientHeight) { cpList.scrollTop = el.offsetTop + el.offsetHeight - cpList.clientHeight; }
    }

    function abrirPicker(td) {
        cerrarPicker();
        cpCell = td;
        td.classList.add('activa');
        cpSearch.value = '';
        renderPicker('');
        picker.style.display = 'flex';
        var r = td.getBoundingClientRect(), pw = picker.offsetWidth, ph = picker.offsetHeight;
        var left = Math.max(8, Math.min(r.left - 20, window.innerWidth - pw - 8));
        var top = r.bottom + 4;
        if (top + ph > window.innerHeight - 8) { top = Math.max(8, r.top - ph - 4); }
        picker.style.left = left + 'px';
        picker.style.top = top + 'px';
        cpSearch.focus({preventScroll: true});
    }

    function cerrarPicker() {
        picker.style.display = 'none';
        if (cpCell) { cpCell.classList.remove('activa'); }
        cpCell = null;
    }

    function elegirCodigo(code) {
        var td = cpCell;
        cerrarPicker();
        if (td) { aplicarCodigo(td, code === 'BORRAR' ? '' : code); }
    }

    cpSearch.addEventListener('input', function () { renderPicker(cpSearch.value); });
    cpSearch.addEventListener('keydown', function (e) {
        if (e.key === 'ArrowDown') { e.preventDefault(); marcarIndice(cpIndex + 1); }
        else if (e.key === 'ArrowUp') { e.preventDefault(); marcarIndice(cpIndex - 1); }
        else if (e.key === 'Delete' || (e.key === 'Backspace' && cpSearch.value === '')) {
            e.preventDefault();
            elegirCodigo('BORRAR');
        }
        else if (e.key === 'Enter') {
            e.preventDefault();
            var items = cpList.querySelectorAll('.cp-item');
            var q = cpSearch.value.trim().toUpperCase(), elegido = null;
            if (cpIndex >= 0) { elegido = items[cpIndex]; }
            else {
                Array.prototype.forEach.call(items, function (el) { if (!elegido && el.getAttribute('data-code') === q) { elegido = el; } });
                if (!elegido && items.length) { elegido = items[0]; }
            }
            if (elegido) { elegirCodigo(elegido.getAttribute('data-code')); }
        }
        else if (e.key === 'Escape') { cerrarPicker(); }
    });
    cpList.addEventListener('click', function (e) {
        var row = e.target.closest('.cp-item');
        if (!row) { return; }
        elegirCodigo(row.getAttribute('data-code'));
    });

    // ---------------------------------------------------------------- eventos de la tabla
    var tabla = $('tablaRol');
    if (EDITABLE) {
        tabla.addEventListener('mouseover', function (e) {
            var td = e.target.closest('td.cell');
            if (td) { celdaHover = td; }
        });
        tabla.addEventListener('mouseleave', function () {
            celdaHover = null;
        });
        tabla.addEventListener('click', function (e) {
            var td = e.target.closest('td.cell');
            if (!td) { return; }
            if (pincel) { aplicarCodigo(td, pincel === 'BORRAR' ? '' : pincel); return; }
            if (cpCell === td) { cerrarPicker(); return; }
            abrirPicker(td);
        });
        tabla.addEventListener('dblclick', function (e) {
            var td = e.target.closest('td.cell');
            if (!td || pincel) { return; }
            cerrarPicker();
            aplicarCodigo(td, '');
        });
        tabla.addEventListener('click', function (e) {
            var b = e.target.closest('.btn-del-row');
            if (!b) { return; }
            var tr = b.closest('tr');
            var esFaltante = tr.getAttribute('data-faltante') === 'true';
            var nombre = b.getAttribute('data-nombre');
            var texto = esFaltante
                ? '¿Eliminar el faltante «' + nombre + '»? Se borrarán también sus turnos.'
                : '¿Quitar a ' + nombre + ' de este servicio?\nSe eliminarán sus turnos programados de ' + '${nombreMesActual}'.toLowerCase() + ' y volverá a quedar disponible para otros servicios.';
            if (!confirm(texto)) { return; }
            api({accion: 'quitarpersonal', idPersonal: b.getAttribute('data-id'), idServicio: ID_SERVICIO, anio: ANIO, mes: MES})
                .then(function (r) {
                    if (r.success) { toast(r.msg); setTimeout(function () { location.reload(); }, 450); }
                    else { toast(r.msg, true); }
                })
                .catch(function () { toast('No hay conexión con el servidor o la sesión expiró.', true); });
        });

        Array.prototype.forEach.call(document.querySelectorAll('.brush-pill'), function (p) {
            p.addEventListener('click', function () { setPincel(p.getAttribute('data-code')); });
        });

        document.addEventListener('click', function (e) {
            if (!e.target.closest('#picker') && !e.target.closest('td.cell')) { cerrarPicker(); }
        });
        $('mxWrap').addEventListener('scroll', cerrarPicker);
        window.addEventListener('resize', cerrarPicker);
        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape') { cerrarPicker(); if (pincel) { setPincel(pincel); } cerrarModal(); return; }
            var tag = (e.target && e.target.tagName) ? e.target.tagName.toUpperCase() : '';
            if (tag === 'INPUT' || tag === 'SELECT' || tag === 'TEXTAREA') { return; }
            if (e.key === 'Delete' || e.key === 'Backspace') {
                var targetTd = cpCell || celdaHover;
                if (targetTd) {
                    e.preventDefault();
                    cerrarPicker();
                    aplicarCodigo(targetTd, '');
                }
            }
        });
    }

    // ---------------------------------------------------------------- guardar / reabrir
    var bG = $('btnGuardar'), bR = $('btnReabrir');
    if (bG) {
        bG.addEventListener('click', function () {
            if (!confirm('¿Guardar el rol de turnos de «' + $('svcName').textContent + '» (${nombreMesActual} ${anioActual})?\n\n' +
                         'Una vez guardado ya no se podrán mover los turnos ni agregar o quitar personal hasta reabrir la edición.')) { return; }
            api({accion: 'guardarrol', idServicio: ID_SERVICIO, anio: ANIO, mes: MES})
                .then(function (r) {
                    if (r.success) { toast(r.msg); setTimeout(function () { location.reload(); }, 500); }
                    else { toast(r.msg, true); }
                })
                .catch(function () { toast('No hay conexión con el servidor o la sesión expiró.', true); });
        });
    }
    if (bR) {
        bR.addEventListener('click', function () {
            if (!confirm('¿Reabrir la edición de este rol? Los turnos volverán a poder modificarse.')) { return; }
            api({accion: 'reabrirrol', idServicio: ID_SERVICIO, anio: ANIO, mes: MES})
                .then(function (r) {
                    if (r.success) { toast(r.msg); setTimeout(function () { location.reload(); }, 500); }
                    else { toast(r.msg, true); }
                })
                .catch(function () { toast('No hay conexión con el servidor o la sesión expiró.', true); });
        });
    }

    // ---------------------------------------------------------------- agregar personal / faltantes
    var modal = $('modalPersonal');
    function cerrarModal() { if (modal) { modal.style.display = 'none'; } }

    if (EDITABLE) {
        var pmQ = $('pmQ'), pmList = $('pmList'), pmAlert = $('pmAlert'), timer = null, resultados = {};

        function mostrarAlerta(msg) {
            $('pmAlertMsg').textContent = msg;
            pmAlert.classList.remove('show');
            void pmAlert.offsetWidth;
            pmAlert.classList.add('show');
        }

        function iniciales(n) {
            var p = String(n).trim().split(/\s+/);
            return ((p[0] || '').charAt(0) + (p[1] || '').charAt(0)).toUpperCase();
        }

        function buscar() {
            api({accion: 'buscarpersonal', idServicio: ID_SERVICIO, q: pmQ.value}, 'GET')
                .then(function (r) {
                    if (!r.success) { pmList.innerHTML = '<div class="pm-empty">' + esc(r.msg) + '</div>'; return; }
                    resultados = {};
                    if (!r.items.length) { pmList.innerHTML = '<div class="pm-empty">No se encontró personal con ese dato.</div>'; return; }
                    pmList.innerHTML = r.items.map(function (p) {
                        resultados[p.id] = p;
                        var badge = '';
                        if (p.estado === 'EN_OTRO_SERVICIO') { badge = '<span class="pm-badge warn">En: ' + esc(p.servicio) + '</span>'; }
                        else if (p.estado === 'EN_ESTE_SERVICIO') { badge = '<span class="pm-badge here">Ya está en este servicio</span>'; }
                        else if (p.estado === 'NO_ELEGIBLE') { badge = '<span class="pm-badge no">No elegible</span>'; }
                        return '<div class="pm-item"><div class="pm-av">' + esc(iniciales(p.nombre)) + '</div>'
                            + '<div class="pm-info"><div class="pm-nm">' + esc(p.nombre) + '</div>'
                            + '<div class="pm-sub">DNI ' + esc(p.dni) + ' · ' + esc(p.regimen) + ' · ' + esc(p.cargo) + '</div></div>'
                            + badge
                            + '<button type="button" class="pm-add' + (p.estado === 'DISPONIBLE' ? '' : ' blocked') + '" data-id="' + p.id + '">Agregar</button></div>';
                    }).join('');
                })
                .catch(function () { pmList.innerHTML = '<div class="pm-empty">No hay conexión con el servidor o la sesión expiró.</div>'; });
        }

        pmList.addEventListener('click', function (e) {
            var b = e.target.closest('.pm-add');
            if (!b) { return; }
            var p = resultados[b.getAttribute('data-id')];
            if (!p) { return; }
            if (p.estado !== 'DISPONIBLE') { mostrarAlerta(p.mensaje); return; }
            api({accion: 'agregarpersonal', idPersonal: p.id, idServicio: ID_SERVICIO, anio: ANIO, mes: MES})
                .then(function (r) {
                    if (r.success) { toast(r.msg); setTimeout(function () { location.reload(); }, 450); }
                    else { mostrarAlerta(r.msg); buscar(); }
                })
                .catch(function () { mostrarAlerta('No hay conexión con el servidor o la sesión expiró.'); });
        });

        pmQ.addEventListener('input', function () { clearTimeout(timer); timer = setTimeout(buscar, 250); });

        $('btnAgregarPersonal').addEventListener('click', function () {
            modal.style.display = 'flex';
            pmAlert.classList.remove('show');
            pmQ.value = '';
            buscar();
            pmQ.focus();
        });
        $('pmClose').addEventListener('click', cerrarModal);
        modal.addEventListener('click', function (e) { if (e.target === modal) { cerrarModal(); } });

        Array.prototype.forEach.call(document.querySelectorAll('.tab'), function (t) {
            t.addEventListener('click', function () {
                Array.prototype.forEach.call(document.querySelectorAll('.tab'), function (x) { x.classList.toggle('on', x === t); });
                Array.prototype.forEach.call(document.querySelectorAll('.pane'), function (p) { p.classList.toggle('on', p.id === t.getAttribute('data-pane')); });
            });
        });

        var tipoFaltante = 'TECNICO';
        Array.prototype.forEach.call(document.querySelectorAll('.falt-opt'), function (o) {
            o.addEventListener('click', function () {
                tipoFaltante = o.getAttribute('data-tipo');
                Array.prototype.forEach.call(document.querySelectorAll('.falt-opt'), function (x) { x.classList.toggle('on', x === o); });
            });
        });
        $('btnCrearFaltante').addEventListener('click', function () {
            api({accion: 'agregarfaltante', idServicio: ID_SERVICIO, tipo: tipoFaltante, anio: ANIO, mes: MES})
                .then(function (r) {
                    if (r.success) { toast(r.msg); setTimeout(function () { location.reload(); }, 450); }
                    else { toast(r.msg, true); }
                })
                .catch(function () { toast('No hay conexión con el servidor o la sesión expiró.', true); });
        });
    }
})();
</script>
</body>
</html>
