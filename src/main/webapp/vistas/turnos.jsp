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
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet">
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

        /* ---------- Cabecera institucional centrada en programación (3 columnas) ---------- */
        .rt-head {
            display: grid;
            grid-template-columns: minmax(150px, 1fr) auto minmax(150px, 1fr);
            align-items: center;
            gap: .75rem;
            padding: .55rem 1.35rem;
            background: #ffffff;
            border-bottom: 1px solid #dbe4f0;
            flex: none;
        }
        .rt-head-left {
            display: flex;
            align-items: center;
            justify-self: start;
        }
        .rt-logo {
            height: 44px;
            width: auto;
            max-width: 145px;
            display: block;
            object-fit: contain;
        }
        .rt-center {
            justify-self: center;
            text-align: center;
            line-height: 1.25;
            min-width: 0;
        }
        .rt-inst {
            font-size: .88rem;
            font-weight: 700;
            color: #0f172a;
            letter-spacing: .01em;
        }
        .rt-addr {
            font-size: .68rem;
            font-weight: 500;
            color: #475569;
        }
        .rt-dep {
            font-size: .74rem;
            font-weight: 700;
            color: #0284c7;
            letter-spacing: .04em;
            text-transform: uppercase;
        }
        .rt-service-line {
            margin-top: .22rem;
            font-size: .95rem;
            font-weight: 700;
            color: #08294d;
            letter-spacing: .015em;
            text-transform: uppercase;
        }
        .rt-print-period { display: none; }
        .print-meta-box { display: none; }

        /* Botones superiores en la columna derecha */
        .rt-actions {
            justify-self: end;
            display: flex;
            align-items: center;
            flex-direction: row;
            flex-wrap: nowrap;
            gap: .45rem;
            white-space: nowrap;
        }

        .btn-rt {
            border: 0; border-radius: 8px; padding: 0 .85rem; font: 600 .73rem 'Poppins', 'Segoe UI', sans-serif;
            cursor: pointer; display: inline-flex; align-items: center; gap: .4rem; text-decoration: none; white-space: nowrap;
            transition: all .15s ease; height: 33px; box-sizing: border-box;
        }
        .btn-rt:hover { filter: brightness(.93); transform: translateY(-1px); }
        .btn-gris { background: #f1f5f9; color: #0f172a; border: 1px solid #cbd5e1; }
        .btn-azul { background: #0b4f8a; color: #fff; }
        .btn-verde { background: #16a34a; color: #fff; }
        .btn-ambar { background: #d97706; color: #fff; }
        .chip-guardado {
            background: #dcfce7; color: #166534; border: 1px solid #bbf7d0; border-radius: 8px;
            padding: 0 .75rem; height: 33px; font-weight: 600; font-size: .72rem;
            display: inline-flex; gap: .38rem; align-items: center; box-sizing: border-box;
        }

        /* ---------- Barra de filtros, búsqueda por nombre y herramientas ---------- */
        .rt-toolbar {
            display: flex; align-items: center; justify-content: space-between; gap: .5rem;
            padding: .4rem 1.15rem; background: #f8fafc; border-bottom: 1px solid #dce4f0; flex: none;
            overflow-x: auto;
        }
        .rt-filters {
            display: flex; align-items: center; gap: .38rem; margin: 0; flex-wrap: nowrap;
        }
        .flt-group {
            display: inline-flex; align-items: center; background: #fff; border: 1px solid #d5dde8;
            border-radius: 8px; padding: 0 .42rem; height: 31px; gap: .28rem; flex-shrink: 0;
        }
        .flt-group:focus-within {
            border-color: #0284c7;
            box-shadow: 0 0 0 2px rgba(2,132,199,.12);
        }
        .flt-group label {
            font-size: .61rem; font-weight: 700; color: #64748b; letter-spacing: .04em; white-space: nowrap;
        }
        .rt-select {
            background: transparent; border: 0; padding: .15rem .05rem;
            font: 600 .7rem 'Poppins', 'Segoe UI', sans-serif; color: #0f172a; outline: none; cursor: pointer;
        }
        .flt-srv .rt-select {
            max-width: 195px;
        }
        .flt-search {
            min-width: 155px;
            padding: 0 .48rem;
        }
        .rt-search-input {
            border: 0;
            outline: none;
            background: transparent;
            font: 500 .71rem 'Poppins', 'Segoe UI', sans-serif;
            color: #0f172a;
            width: 132px;
        }
        .rt-search-input::placeholder { color: #94a3b8; }
        .rt-search-clear {
            border: 0; background: #e2e8f0; color: #475569; border-radius: 50%;
            width: 17px; height: 17px; font-size: .72rem; cursor: pointer;
            display: inline-flex; align-items: center; justify-content: center; padding: 0; line-height: 1;
        }
        .rt-search-clear:hover { background: #cbd5e1; color: #0f172a; }

        .rt-tools {
            display: flex; align-items: center; gap: .45rem; flex-wrap: nowrap; flex-shrink: 0;
        }

        /* ---------- Pincel Elegante y Compacto ---------- */
        .brush-tool-wrap {
            display: inline-flex;
            align-items: center;
            background: #fff;
            border: 1.5px solid #d5dde8;
            border-radius: 8px;
            height: 32px;
            padding: 0 4px;
            gap: 4px;
            box-sizing: border-box;
            transition: all .15s ease;
        }
        .brush-tool-wrap:hover { border-color: #0284c7; }
        .brush-tool-wrap.active {
            border-color: #0284c7;
            background: #0284c7;
            box-shadow: 0 2px 6px rgba(2,132,199,.25);
        }
        .btn-brush-main {
            border: 0; background: transparent; padding: 0 .45rem;
            font: 600 .72rem 'Poppins', sans-serif; color: #0b4f8a;
            cursor: pointer; display: inline-flex; align-items: center; gap: .36rem;
            height: 100%; border-radius: 5px; outline: none;
        }
        .brush-tool-wrap.active .btn-brush-main { color: #ffffff; }
        .pincel-chip {
            background: #ffffff; color: #0284c7; font-size: .7rem; font-weight: 800;
            padding: 1px 7px; border-radius: 4px; font-family: monospace;
        }
        .pincel-chip.del { background: #fee2e2; color: #b91c1c; }
        .btn-brush-off {
            border: 0; background: rgba(255,255,255,.25); color: #ffffff; border-radius: 4px;
            width: 20px; height: 20px; font-size: .7rem; cursor: pointer;
            display: inline-flex; align-items: center; justify-content: center;
            transition: background .12s;
        }
        .btn-brush-off:hover { background: rgba(255,255,255,.4); }

        .rt-banner { padding: .35rem 1.2rem; font-size: .73rem; font-weight: 500; display: flex; align-items: center; gap: .5rem; flex: none; }
        .rt-banner.lock { background: #ecfdf5; color: #065f46; border-bottom: 1px solid #a7f3d0; }
        .rt-banner.ro { background: #eff6ff; color: #1e40af; border-bottom: 1px solid #bfdbfe; }

        /* ---------- Matriz de turnos ---------- */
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

        /* Columnas exclusivas de impresión ocultas en pantalla */
        .print-only-row,
        .print-col-grp,
        .print-col-d,
        .print-col-n {
            display: none;
        }

        .sticky-n {
            position: sticky !important; left: 0 !important; z-index: 3;
            width: 28px; min-width: 28px; max-width: 28px;
        }
        .sticky-name {
            position: sticky !important; left: 28px !important; z-index: 3;
            width: 285px; min-width: 285px; max-width: 285px;
        }
        .col-cond { width: 38px; min-width: 38px; max-width: 38px; }
        .col-ing  { width: 66px; min-width: 66px; max-width: 66px; }
        .col-hrs  { width: 46px; min-width: 46px; max-width: 46px; }
        .col-tdia { width: 34px; min-width: 34px; max-width: 34px; }
        .col-tnoc { width: 44px; min-width: 44px; max-width: 44px; }
        .col-dia-n { width: 26px; min-width: 26px; max-width: 26px; }

        .mx thead th.sticky-n, .mx thead th.sticky-name { z-index: 9; }

        .mx thead th.d-sab { background: #fde047; color: #5b3a00; }
        .mx thead th.d-dom { background: #fdba74; color: #5b2300; }
        .mx thead th.d-fer { background: #991b1b; color: #fff; }

        .row-dia td { background: #fff7d6; font-weight: 700; z-index: 5; color: #6b4a00; }
        .row-noche td { background: #e2efff; font-weight: 700; z-index: 5; color: #1d4a85; }
        .mx thead .row-dia td.lbl { background: #fde68a; color: #6b4a00; text-align: right; padding-right: .35rem; font-size: .59rem; letter-spacing: .04em; white-space: nowrap; }
        .mx thead .row-noche td.lbl { background: #bfdbfe; color: #1d4a85; text-align: right; padding-right: .35rem; font-size: .59rem; letter-spacing: .04em; white-space: nowrap; }
        .mx thead td.wk-sab { background: #fff3a8; }
        .mx thead td.wk-dom { background: #ffdcb3; }
        .mx thead td.wk-fer { background: #fecaca; }

        /* Separadores de servicio (modo global) y de grupo ocupacional */
        .mx tbody tr.sep td {
            background: #f1f5f9;
            color: #0b2f57;
            font-weight: 700;
            font-size: .67rem;
            letter-spacing: .04em;
            height: 22px;
        }
        .mx tbody tr.sep td.sep-label {
            position: sticky;
            left: 0;
            z-index: 3;
            background: #e9eff7;
            text-align: center;
        }
        .mx tbody tr.sep-srv td {
            background: #dbeafe;
            color: #08294d;
            font-weight: 800;
            font-size: .71rem;
            letter-spacing: .03em;
            height: 25px;
            border-top: 1.5px solid #93c5fd;
            border-bottom: 1px solid #93c5fd;
        }
        .mx tbody tr.sep-srv td.sep-srv-label {
            position: sticky;
            left: 0;
            z-index: 3;
            background: #dbeafe;
            text-align: left;
            padding-left: .65rem !important;
        }
        .srv-pill-open {
            display: inline-flex;
            align-items: center;
            gap: .25rem;
            margin-left: .45rem;
            padding: 1px 7px;
            border-radius: 999px;
            background: #ffffff;
            color: #0369a1;
            font-size: .61rem;
            font-weight: 700;
            text-decoration: none;
            border: 1px solid #bae6fd;
        }
        .srv-pill-open:hover { background: #0284c7; color: #fff; border-color: #0284c7; }

        .mx tbody tr { background: #fff; }
        .mx tbody tr.tr-fila:hover td { background: #f8fafc; }
        .mx tbody tr.tr-fila:hover td.sticky-n, .mx tbody tr.tr-fila:hover td.sticky-name { background: #f1f5f9; }
        .mx tbody tr.empty-row td { padding: 2rem 1rem; color: #64748b; font-size: .82rem; height: auto; }

        .c-num { font-weight: 600; color: #64748b; background: #f8fafc; }
        .c-name {
            background: #fff; text-align: left; padding: 0 .45rem !important;
            font-weight: 600; color: #0f172a;
        }
        .c-name-box {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: .35rem;
            width: 100%;
        }
        .c-name-text {
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
            flex: 1;
            min-width: 0;
            font-size: .72rem;
            font-weight: 600;
            color: #0f172a;
        }
        .tag-sup {
            background: #0284c7;
            color: #ffffff;
            font-size: .54rem;
            font-weight: 700;
            padding: 1.5px 5px;
            border-radius: 3px;
            letter-spacing: .02em;
            white-space: nowrap;
            flex-shrink: 0;
            display: inline-block;
            line-height: 1.2;
        }

        .btn-del-row { border: 0; background: transparent; color: #cbd5e1; cursor: pointer; padding: 0 2px; font-size: .75rem; flex-shrink: 0; }
        .btn-del-row:hover { color: #ef4444; }

        .c-cond { font-weight: 700; font-size: .68rem; text-align: center; }
        .c-cond.cond-n { background: #eff6ff; color: #0369a1; }
        .c-cond.cond-c { background: #fefce8; color: #92400e; }
        .c-cond.cond-t { background: #fff7ed; color: #9a3412; }
        .c-cond.cond-f { background: #faf5ff; color: #6b21a8; }

        .c-ing { font-size: .64rem; color: #64748b; }
        .c-prog { font-weight: 700; color: #0284c7; }
        .c-prog.hrs-cero { color: #cbd5e1; font-weight: 500; }
        .c-dia { font-weight: 600; color: #b45309; }
        .c-noche { font-weight: 600; color: #1e40af; }

        .cell { cursor: default; user-select: none; font-weight: 600; }
        .editable .cell { cursor: pointer; }
        .pincel-on .cell { cursor: crosshair !important; }
        .cell:hover { background: #eff8ff !important; }
        .cell.activa { outline: 2px solid #0284c7; outline-offset: -2px; z-index: 2; position: relative; background: #e0f2fe !important; }

        .cell.t-noche { color: #0f172a; }
        .cell.t-aus { background: #fee2e2; color: #991b1b; }
        .cell.aus-vc { background: #dcfce7; color: #166534; }
        .cell.aus-dm { background: #fee2e2; color: #991b1b; }
        .cell.aus-lc { background: #fef9c3; color: #854d0e; }

        .wk-sab { background: #fef9c3; }
        .wk-dom { background: #ffedd5; }
        .wk-fer { background: #fee2e2; }

        /* ---------- Selector de código compacto ---------- */
        .picker {
            display: none; position: fixed; z-index: 9000; width: 215px;
            background: #ffffff; border: 1px solid #cbd5e1; border-radius: 8px;
            box-shadow: 0 10px 25px rgba(15,23,42,.18); overflow: hidden;
            flex-direction: column;
        }
        .cp-head {
            display: flex; align-items: center; gap: .35rem; padding: .35rem .55rem;
            border-bottom: 1px solid #e2e8f0; background: #f8fafc;
        }
        .cp-head i { color: #0284c7; font-size: .72rem; }
        .cp-head input {
            flex: 1; border: 0; background: transparent; outline: none;
            font: 500 .72rem 'Poppins', sans-serif; color: #0f172a; padding: 0;
        }
        .cp-close-btn {
            border: 0; background: transparent; font-size: 1rem; color: #94a3b8;
            cursor: pointer; padding: 0; line-height: 1;
        }
        .cp-close-btn:hover { color: #ef4444; }
        .cp-body { padding: .2rem 0; max-height: 235px; overflow-y: auto; }
        .cp-group-header {
            font-size: .58rem; font-weight: 700; color: #0369a1; letter-spacing: .05em;
            text-transform: uppercase; padding: .3rem .55rem .2rem; background: #f8fafc;
            border-top: 1px solid #f1f5f9; border-bottom: 1px solid #f1f5f9;
        }
        .cp-group-header:first-child { border-top: 0; }
        .cp-item {
            display: flex; align-items: center; justify-content: space-between; gap: .45rem;
            padding: .22rem .55rem; cursor: pointer; font-size: .72rem; transition: background .08s ease;
        }
        .cp-item:hover, .cp-item.focused { background: #e0f2fe; }
        .cp-item-code {
            font: 700 .7rem 'Segoe UI', monospace; background: #e0f2fe; color: #0369a1;
            padding: 1px 5px; border-radius: 4px; min-width: 28px; text-align: center; flex-shrink: 0;
        }
        .cp-item-code.noche { background: #e0e7ff; color: #4338ca; }
        .cp-item-code.aus { background: #dcfce7; color: #15803d; }
        .cp-item-code.clear { background: #fee2e2; color: #b91c1c; }
        .cp-item-name {
            flex: 1; font-weight: 500; color: #334155; text-align: right;
            white-space: nowrap; overflow: hidden; text-overflow: ellipsis; font-size: .7rem;
        }
        .cp-item-name.clear { color: #b91c1c; font-weight: 600; text-align: left; }
        .cp-empty { padding: .8rem; text-align: center; color: #94a3b8; font-size: .72rem; }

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

        /* ---------- Responsivo móvil ---------- */
        @media (max-width: 900px) {
            .rt-head {
                grid-template-columns: 1fr;
                text-align: center;
                padding: .5rem .75rem;
                gap: .35rem;
            }
            .rt-head-left { justify-self: center; }
            .rt-logo { height: 34px; }
            .rt-actions { justify-self: center; flex-wrap: wrap; justify-content: center; }
            .rt-toolbar { padding: .45rem .75rem; flex-wrap: wrap; }
            .sticky-name { width: 205px; min-width: 205px; max-width: 205px; }
        }

        /* ==================== FORMATO OFICIAL DE IMPRESIÓN INEN (COLORES SUAVES Y LIMPIOS) ==================== */
        @media print {
            @page { size: A4 landscape; margin: 6mm 7mm; }
            * {
                -webkit-print-color-adjust: exact !important;
                print-color-adjust: exact !important;
            }
            html, body { height: auto !important; overflow: visible !important; background: #fff !important; font-size: 7.5pt !important; }
            .sg-shell { display: block !important; height: auto !important; width: 100% !important; overflow: visible !important; }
            .sg-main { display: block !important; height: auto !important; overflow: visible !important; }
            .no-print, .screen-only-row, .col-ing, .col-hrs, .col-tdia, .col-tnoc, .srv-pill-open, .tag-sup {
                display: none !important;
            }

            /* Cabecera oficial INEN (Logo Izquierda | Título Institucional Centro | Fecha/Hora Derecha) */
            .rt-head {
                display: grid !important;
                grid-template-columns: 140px 1fr 140px !important;
                align-items: start !important;
                border-bottom: 0 !important;
                padding: 1mm 0 2.5mm 0 !important;
                margin-bottom: 1.5mm !important;
                background: #fff !important;
                width: 100% !important;
            }
            .rt-head-left { justify-self: start !important; align-self: center !important; display: flex !important; }
            .rt-logo { height: 40px !important; width: auto !important; max-width: 130px !important; }
            .rt-center { justify-self: center !important; text-align: center !important; line-height: 1.22 !important; }
            .rt-inst { font-size: 9.8pt !important; font-weight: 700 !important; color: #0f172a !important; }
            .rt-addr { font-size: 6.8pt !important; font-weight: 500 !important; color: #475569 !important; }
            .rt-dep { font-size: 7.4pt !important; font-weight: 700 !important; color: #0284c7 !important; }
            .rt-service-line {
                margin-top: 1.8mm !important;
                font-size: 9.5pt !important;
                font-weight: 800 !important;
                color: #0f172a !important;
            }
            .rt-print-period {
                display: block !important;
                margin-top: 0.7mm !important;
                font-size: 7.2pt !important;
                font-weight: 600 !important;
                color: #475569 !important;
                letter-spacing: .04em !important;
                text-transform: uppercase !important;
            }

            /* Fecha y hora exacta en la esquina superior derecha */
            .print-meta-box {
                display: block !important;
                justify-self: end !important;
                text-align: right !important;
                font-size: 7pt !important;
                font-weight: 600 !important;
                color: #334155 !important;
                white-space: nowrap !important;
                padding-top: 1mm !important;
            }

            /* Tabla oficial de impresión (bordes limpios y paleta amigable) */
            .mx-wrap { overflow: visible !important; border: 0 !important; background: #fff !important; }
            .mx {
                min-width: 0 !important;
                width: 100% !important;
                table-layout: fixed !important;
                border-collapse: collapse !important;
                border: 0.8pt solid #94a3b8 !important;
                font-family: 'Segoe UI', Arial, sans-serif !important;
                font-size: 6.5pt !important;
            }
            .mx colgroup { display: none !important; }
            .mx th, .mx td {
                position: static !important;
                border: 0.45pt solid #cbd5e1 !important;
                padding: 0.5px 1px !important;
                height: 15.5px !important;
                line-height: 1.05 !important;
            }

            .print-only-row { display: table-row !important; }
            .print-col-grp {
                display: table-cell !important;
                width: 17px !important;
                font-size: 5.8pt !important;
                font-weight: 700 !important;
                background: #f8fafc !important;
                color: #334155 !important;
                border-right: 0.7pt solid #94a3b8 !important;
            }
            .sticky-n { width: 22px !important; min-width: 22px !important; max-width: 22px !important; background: #fff !important; color: #334155 !important; font-weight: 600 !important; }
            .sticky-name { width: 195px !important; min-width: 195px !important; max-width: 195px !important; background: #fff !important; color: #0f172a !important; }
            .col-cond { width: 26px !important; min-width: 26px !important; max-width: 26px !important; }
            .c-name { padding: 0 3.5px !important; }
            .c-name-text { font-size: 6.4pt !important; font-weight: 600 !important; color: #0f172a !important; }
            .c-cond { font-weight: 700 !important; font-size: 6.4pt !important; }
            .c-cond.cond-n { background: #f0f9ff !important; color: #0369a1 !important; }
            .c-cond.cond-c { background: #fefce8 !important; color: #854d0e !important; }
            .c-cond.cond-t { background: #fff7ed !important; color: #9a3412 !important; }
            .c-cond.cond-f { background: #faf5ff !important; color: #6b21a8 !important; }

            /* Cabecera de impresión (pr1..pr4) en tonos institucionales suaves */
            .mx thead tr.pr-head-top th { background: #1e3a5f !important; color: #ffffff !important; font-weight: 600 !important; font-size: 6.5pt !important; border-color: #334155 !important; }
            .mx thead tr.pr-head-top th.pr-grp { width: 17px !important; background: #f1f5f9 !important; color: #1e293b !important; font-size: 5.7pt !important; font-weight: 700 !important; border-color: #94a3b8 !important; }
            .mx thead tr.pr-head-top th.pr-n { width: 22px !important; background: #f1f5f9 !important; color: #1e293b !important; font-size: 6.4pt !important; font-weight: 700 !important; border-color: #94a3b8 !important; }
            .mx thead tr.pr-head-top th.pr-blank-name { width: 195px !important; border-right: 0 !important; }
            .mx thead tr.pr-head-top th.pr-blank-tipo { width: 26px !important; border-left: 0 !important; }
            .mx thead tr.pr-head-top th.pr-name { width: 195px !important; font-size: 6.7pt !important; letter-spacing: .03em !important; }
            .mx thead tr.pr-head-top th.pr-tipo { width: 26px !important; font-size: 6.4pt !important; }
            .mx thead tr.pr-head-top th.pr-end-d { background: #fef3c7 !important; color: #78350f !important; font-weight: 700 !important; width: 21px !important; border-color: #94a3b8 !important; }
            .mx thead tr.pr-head-top th.pr-end-n { background: #dbeafe !important; color: #1e3a8a !important; font-weight: 700 !important; width: 21px !important; border-color: #94a3b8 !important; }

            .mx thead tr.pr-head-top th.d-sab { background: #fef08a !important; color: #713f12 !important; border-color: #cbd5e1 !important; }
            .mx thead tr.pr-head-top th.d-dom { background: #fed7aa !important; color: #7c2d12 !important; border-color: #cbd5e1 !important; }
            .mx thead tr.pr-head-top th.d-fer { background: #dc2626 !important; color: #ffffff !important; border-color: #b91c1c !important; }

            .mx thead tr.pr-row-dia td { background: #ffffff !important; color: #334155 !important; font-weight: 700 !important; font-size: 6.4pt !important; }
            .mx thead tr.pr-row-dia td.pr-lbl-dia { background: #fef3c7 !important; color: #78350f !important; text-align: left !important; padding-left: 4px !important; font-weight: 700 !important; white-space: nowrap !important; }
            .mx thead tr.pr-row-dia td.pr-arr-dia { background: #fef3c7 !important; color: #78350f !important; font-weight: 700 !important; font-size: 6pt !important; white-space: nowrap !important; }

            .mx thead tr.pr-row-noc td { background: #ffffff !important; color: #1e3a8a !important; font-weight: 700 !important; font-size: 6.4pt !important; border-bottom: 0.8pt solid #94a3b8 !important; }
            .mx thead tr.pr-row-noc td.pr-lbl-noc { background: #dbeafe !important; color: #1e3a8a !important; text-align: left !important; padding-left: 4px !important; font-weight: 700 !important; white-space: nowrap !important; }
            .mx thead tr.pr-row-noc td.pr-arr-noc { background: #dbeafe !important; color: #1e3a8a !important; font-weight: 700 !important; font-size: 6pt !important; white-space: nowrap !important; }

            .mx thead td.wk-sab, .mx tbody td.wk-sab { background: #fefce8 !important; }
            .mx thead td.wk-dom, .mx tbody td.wk-dom { background: #fff7ed !important; }
            .mx thead td.wk-fer, .mx tbody td.wk-fer { background: #fef2f2 !important; }
            .mx tbody td.cell { color: #1e293b !important; font-weight: 600 !important; }
            .mx tbody td.cell.t-noche { color: #1e293b !important; font-weight: 600 !important; }
            .mx tbody td.cell.aus-vc { background: #ecfdf5 !important; color: #166534 !important; }
            .mx tbody td.cell.aus-dm { background: #fef2f2 !important; color: #991b1b !important; }
            .mx tbody td.cell.aus-lc { background: #fefce8 !important; color: #854d0e !important; }

            /* Columnas finales D y N en tonos suaves y legibles */
            .print-col-d {
                display: table-cell !important;
                width: 21px !important;
                background: #fffbeb !important;
                color: #92400e !important;
                font-weight: 700 !important;
                font-size: 6.5pt !important;
                text-align: center !important;
                border-left: 0.7pt solid #94a3b8 !important;
            }
            .print-col-n {
                display: table-cell !important;
                width: 21px !important;
                background: #eff6ff !important;
                color: #1e3a8a !important;
                font-weight: 700 !important;
                font-size: 6.5pt !important;
                text-align: center !important;
            }

            .mx tbody tr.sep-srv td { background: #eff6ff !important; color: #1e3a5f !important; font-weight: 700 !important; font-size: 6.4pt !important; text-align: left !important; padding-left: 4px !important; white-space: nowrap !important; border-top: 0.7pt solid #94a3b8 !important; }
            .mx tbody tr.sep td { background: #f8fafc !important; color: #334155 !important; font-weight: 700 !important; font-size: 6pt !important; text-align: left !important; padding-left: 4px !important; white-space: nowrap !important; }
            .mx tbody tr.sep td.sep-dn-pad { background: #f8fafc !important; color: #334155 !important; border-color: #cbd5e1 !important; }
            .mx tbody tr.sep-srv td.sep-dn-pad { background: #eff6ff !important; color: #1e3a5f !important; border-color: #cbd5e1 !important; }
        }
    </style>
</head>
<body>
<div class="sg-shell">

    <jsp:include page="menu_lateral.jsp">
        <jsp:param name="activo" value="turnos"/>
    </jsp:include>

    <div class="sg-main">

        <!-- Barra Superior Móvil (oculta automáticamente en escritorio por menu_lateral.jsp) -->
        <header class="top-inst-bar no-print">
            <div class="top-inst-left">
                <img src="${pageContext.request.contextPath}/img/logo_inen_header.png" alt="Logo INEN" class="top-inst-logo">
                <div class="top-inst-titles">
                    <div class="t1">INSTITUTO NACIONAL DE ENFERMEDADES NEOPLÁSICAS</div>
                    <div class="t2">DEPARTAMENTO DE ENFERMERÍA</div>
                    <div class="t3">Av. Angamos Este 2520, Surquillo 15038 · Sistema SIGPE-INEN</div>
                </div>
            </div>
        </header>

        <!-- ============ CABECERA INSTITUCIONAL CENTRADA (PANTALLA + IMPRESIÓN) ============ -->
        <header class="rt-head">
            <div class="rt-head-left">
                <img class="rt-logo" src="${pageContext.request.contextPath}/img/logo_inen_header.png" alt="Logo INEN">
            </div>

            <div class="rt-center">
                <div class="rt-inst">Instituto Nacional de Enfermedades Neoplásicas</div>
                <div class="rt-addr">Av. Angamos Este 2520, Surquillo 15038</div>
                <div class="rt-dep">DEPARTAMENTO DE ENFERMERÍA</div>
                <div class="rt-service-line">
                    <c:choose>
                        <c:when test="${esModoGlobal}">
                            ROL DE TURNOS - <span id="svcName"><c:out value="${nombreServicioActual}"/></span>
                        </c:when>
                        <c:otherwise>
                            ROL DE TURNOS DEL SERVICIO - <span id="svcName"><c:out value="${nombreServicioActual}"/></span>
                        </c:otherwise>
                    </c:choose>
                </div>
                <div class="rt-print-period">
                    <c:out value="${nombreMesActual}"/> ${anioActual} · <c:out value="${tituloGrupo}"/><c:if test="${filtroRegimenActual != 'TODOS'}"> · <c:out value="${filtroRegimenActual}"/></c:if>
                </div>
            </div>

            <!-- Fecha y hora exacta SOLO al imprimir (esquina superior derecha) -->
            <div class="print-meta-box">
                <span id="lblPrintDateTime"><c:out value="${fechaHoraImpresion}"/></span>
            </div>

            <!-- Acciones superiores gestionadas exclusivamente segun el rol -->
            <div class="rt-actions no-print">
                <button type="button" class="btn-rt btn-gris" id="btnImprimirRol" title="Imprimir formato oficial INEN">
                    <i class="fa fa-print"></i> Imprimir
                </button>
                <c:if test="${not esModoGlobal}">
                    <c:choose>
                        <c:when test="${rolGuardado}">
                            <span class="chip-guardado"><i class="fa fa-lock"></i> Rol guardado</span>
                            <c:if test="${puedeEditar}">
                                <button type="button" class="btn-rt btn-ambar" id="btnReabrir">
                                    <i class="fa fa-lock-open"></i> Reabrir
                                </button>
                            </c:if>
                        </c:when>
                        <c:when test="${puedeEditar}">
                            <button type="button" class="btn-rt btn-verde" id="btnGuardar">
                                <i class="fa fa-save"></i> Guardar rol
                            </button>
                        </c:when>
                    </c:choose>
                </c:if>
            </div>
        </header>

        <!-- ============ BARRA DE FILTROS, BÚSQUEDA POR NOMBRE Y HERRAMIENTAS ============ -->
        <div class="rt-toolbar no-print">
            <form action="Controlador" method="GET" class="rt-filters" id="formFiltros">
                <input type="hidden" name="accion" value="turnos">

                <c:choose>
                    <c:when test="${puedeFiltrarServicios}">
                        <div class="flt-group flt-srv" title="Filtrar por servicio hospitalario o ver todos los servicios (incluye ENF - RETEN)">
                            <label for="fSrv">SERVICIO</label>
                            <select name="idServicio" id="fSrv" class="rt-select" onchange="this.form.submit()">
                                <option value="0" ${idServicioActual == 0 ? 'selected' : ''}>
                                    <c:out value="${esAlcanceGlobal ? 'TODOS LOS SERVICIOS' : 'MIS SERVICIOS ASIGNADOS'}"/>
                                </option>
                                <c:forEach var="s" items="${listaServicios}">
                                    <option value="${s.idServicio}" ${idServicioActual == s.idServicio ? 'selected' : ''}>
                                        <c:out value="${s.nombre}"/>
                                    </option>
                                </c:forEach>
                            </select>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <input type="hidden" name="idServicio" value="${idServicioActual}">
                    </c:otherwise>
                </c:choose>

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
                        <option value="2028" ${anioActual == 2028 ? 'selected' : ''}>2028</option>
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

                <!-- Búsqueda en tiempo real por apellidos, nombres o DNI -->
                <div class="flt-group flt-search" title="Buscar colaborador por apellidos, nombres o DNI">
                    <i class="fa fa-search" style="color:#64748b;font-size:.72rem;"></i>
                    <input type="text" id="inputBuscarNombre" class="rt-search-input"
                           placeholder="Buscar por nombre..." autocomplete="off">
                    <button type="button" id="btnLimpiarBusqueda" class="rt-search-clear" title="Limpiar búsqueda" style="display:none;">&times;</button>
                </div>
            </form>

            <!-- Herramientas de edición -->
            <div class="rt-tools">
                <c:if test="${editable}">
                    <div class="brush-tool-wrap" id="brushContainer" title="Pincel: selecciona cualquier código del catálogo y aplícalo con un clic">
                        <button type="button" class="btn-brush-main" id="btnPincelMenu" title="Elegir código para el pincel">
                            <i class="fa fa-paint-brush"></i>
                            <span id="pincelLabel">Pincel</span>
                            <span id="pincelActiveChip" class="pincel-chip" style="display:none;"></span>
                            <i class="fa fa-caret-down" id="pincelArrow"></i>
                        </button>
                        <button type="button" class="btn-brush-off" id="btnDesactivarPincel" style="display:none;" title="Desactivar pincel (Esc)">
                            <i class="fa fa-times"></i>
                        </button>
                    </div>

                    <c:if test="${not esModoGlobal}">
                        <button type="button" class="btn-rt btn-azul" id="btnAgregarPersonal">
                            <i class="fa fa-user-plus"></i> Personal
                        </button>
                    </c:if>
                </c:if>
            </div>
        </div>

        <c:if test="${rolGuardado and not esModoGlobal}">
            <div class="rt-banner lock no-print">
                <i class="fa fa-lock"></i>
                <span>Rol guardado el <strong>${rolEstado.fechaGuardado}</strong>
                    <c:if test="${not empty rolEstado.guardadoPor}">por <strong><c:out value="${rolEstado.guardadoPor}"/></strong></c:if>.
                    Los turnos están bloqueados<c:if test="${puedeEditar}"> hasta reabrir la edición</c:if>.</span>
            </div>
        </c:if>
        <c:if test="${not puedeEditar and not rolGuardado}">
            <div class="rt-banner ro no-print">
                <i class="fa fa-eye"></i> Vista de solo lectura: consulte los turnos programados de su servicio asignado.
            </div>
        </c:if>

        <!-- ============ MATRIZ DE PROGRAMACIÓN DE TURNOS ============ -->
        <div class="mx-wrap" id="mxWrap">
            <table class="mx ${editable ? 'editable' : ''}" id="tablaRol" style="min-width:${541 + diasEnMes * 26}px">
                <colgroup>
                    <col class="sticky-n">
                    <col class="sticky-name">
                    <col class="col-cond">
                    <col class="col-ing">
                    <col class="col-hrs">
                    <col class="col-tdia">
                    <col class="col-tnoc">
                    <c:forEach var="d" begin="1" end="${diasEnMes}"><col class="col-dia-n"></c:forEach>
                </colgroup>
                <thead>
                    <!-- CABECERA EN PANTALLA (Diseño limpio de programación) -->
                    <tr class="hr1 screen-only-row">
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
                    <tr class="hr2 screen-only-row">
                        <th class="col-tdia" title="Total de turnos diurnos">DÍA</th>
                        <th class="col-tnoc" title="Total de turnos nocturnos">NOCHE</th>
                        <c:forEach var="d" begin="1" end="${diasEnMes}">
                            <th class="${feriados[d] ? 'd-fer' : (letrasDias[d] == 'S' ? 'd-sab' : (letrasDias[d] == 'D' ? 'd-dom' : ''))}">${d}</th>
                        </c:forEach>
                    </tr>
                    <tr class="hr3 row-dia screen-only-row">
                        <td colspan="3" class="lbl">TURNOS DE DÍA ➜</td>
                        <c:forEach var="d" begin="1" end="${diasEnMes}">
                            <td class="${clasesDia[d]}" id="rd-${d}">${totalesDiurnos[d] > 0 ? totalesDiurnos[d] : ''}</td>
                        </c:forEach>
                    </tr>
                    <tr class="hr4 row-noche screen-only-row">
                        <td colspan="3" class="lbl">TURNOS DE NOCHE ➜</td>
                        <c:forEach var="d" begin="1" end="${diasEnMes}">
                            <td class="${clasesDia[d]}" id="rn-${d}">${totalesNocturnos[d] > 0 ? totalesNocturnos[d] : ''}</td>
                        </c:forEach>
                    </tr>

                    <!-- CABECERA OFICIAL DE IMPRESIÓN INEN (visible SOLO en @media print) -->
                    <tr class="print-only-row pr-head-top">
                        <th rowspan="4" class="pr-grp">G<br>R<br>U<br>P<br>O</th>
                        <th rowspan="4" class="pr-n">N°</th>
                        <th class="pr-blank-name"></th>
                        <th class="pr-blank-tipo"></th>
                        <c:forEach var="d" begin="1" end="${diasEnMes}">
                            <th class="${feriados[d] ? 'd-fer' : (letrasDias[d] == 'S' ? 'd-sab' : (letrasDias[d] == 'D' ? 'd-dom' : ''))}">${letrasDias[d]}</th>
                        </c:forEach>
                        <th rowspan="4" class="pr-end-d" title="Diurnos">D</th>
                        <th rowspan="4" class="pr-end-n" title="Nocturnos">N</th>
                    </tr>
                    <tr class="print-only-row pr-head-top">
                        <th class="pr-name">APELLIDOS Y NOMBRES</th>
                        <th class="pr-tipo">Tipo</th>
                        <c:forEach var="d" begin="1" end="${diasEnMes}">
                            <th class="${feriados[d] ? 'd-fer' : (letrasDias[d] == 'S' ? 'd-sab' : (letrasDias[d] == 'D' ? 'd-dom' : ''))}">${d}</th>
                        </c:forEach>
                    </tr>
                    <tr class="print-only-row pr-row-dia">
                        <td class="pr-lbl-dia">TURNOS DIURNOS</td>
                        <td class="pr-arr-dia">----&gt;</td>
                        <c:forEach var="d" begin="1" end="${diasEnMes}">
                            <td class="${clasesDia[d]}" id="prd-${d}">${totalesDiurnos[d] > 0 ? totalesDiurnos[d] : ''}</td>
                        </c:forEach>
                    </tr>
                    <tr class="print-only-row pr-row-noc">
                        <td class="pr-lbl-noc">TURNOS NOCTURNOS</td>
                        <td class="pr-arr-noc">----&gt;</td>
                        <c:forEach var="d" begin="1" end="${diasEnMes}">
                            <td class="${clasesDia[d]}" id="prn-${d}">${totalesNocturnos[d] > 0 ? totalesNocturnos[d] : ''}</td>
                        </c:forEach>
                    </tr>
                </thead>

                <tbody id="tbodyRol">
                <c:if test="${empty filasRol}">
                    <tr class="empty-row"><td colspan="${7 + diasEnMes}">
                        <i class="fa fa-user-friends fa-2x" style="display:block;margin-bottom:.4rem;color:#94a3b8;"></i>
                        No se encontró personal programado con los filtros seleccionados.
                        <c:if test="${editable and not esModoGlobal}"><br>Use <strong>Personal</strong> para asignar colaboradores o crear faltantes.</c:if>
                    </td></tr>
                </c:if>

                <c:set var="servicioPrevio" value="-1" />
                <c:set var="grupoPrevio" value="-1" />
                <c:forEach var="fila" items="${filasRol}">

                    <%-- Encabezado de servicio cuando se visualiza vista multiservice --%>
                    <c:if test="${esModoGlobal and fila.idServicio != servicioPrevio}">
                        <c:set var="servicioPrevio" value="${fila.idServicio}" />
                        <c:set var="grupoPrevio" value="-1" />
                        <tr class="sep-srv" data-srv-id="${fila.idServicio}">
                            <td class="print-col-grp"></td>
                            <td class="sep-srv-label" colspan="2">
                                <c:out value="${fila.nombreServicio}"/>
                                <a class="srv-pill-open no-print"
                                   href="Controlador?accion=turnos&idServicio=${fila.idServicio}&mes=${mesActual}&anio=${anioActual}&cargo=${cargoActual}&filtroRegimen=${filtroRegimenActual}"
                                   title="Abrir solo este servicio para guardar/agregar personal">
                                    Abrir servicio
                                </a>
                            </td>
                            <td class="col-ing"></td>
                            <td class="col-hrs"></td>
                            <td class="col-tdia"></td>
                            <td class="col-tnoc"></td>
                            <td colspan="${1 + diasEnMes}"></td>
                            <td class="print-col-d sep-dn-pad"></td>
                            <td class="print-col-n sep-dn-pad"></td>
                        </tr>
                    </c:if>

                    <%-- Separadores de grupo cuando se muestran todos --%>
                    <c:if test="${cargoActual == 'TODOS'}">
                        <c:if test="${fila.grupo != 2 and grupoPrevio == -1}">
                            <tr class="sep" data-srv-id="${fila.idServicio}" data-grp="1">
                                <td class="print-col-grp"></td>
                                <td class="sep-label" colspan="2">ENFERMERAS/OS</td>
                                <td class="col-ing"></td>
                                <td class="col-hrs"></td>
                                <td class="col-tdia"></td>
                                <td class="col-tnoc"></td>
                                <td colspan="${1 + diasEnMes}"></td>
                                <td class="print-col-d sep-dn-pad"></td>
                                <td class="print-col-n sep-dn-pad"></td>
                            </tr>
                        </c:if>
                        <c:if test="${fila.grupo == 2 and grupoPrevio != 2}">
                            <tr class="sep" data-srv-id="${fila.idServicio}" data-grp="2">
                                <td class="print-col-grp"></td>
                                <td class="sep-label" colspan="2">TÉCNICAS/OS EN ENFERMERÍA</td>
                                <td class="col-ing"></td>
                                <td class="col-hrs"></td>
                                <td class="col-tdia"></td>
                                <td class="col-tnoc"></td>
                                <td colspan="${1 + diasEnMes}"></td>
                                <td class="print-col-d sep-dn-pad"></td>
                                <td class="print-col-n sep-dn-pad"></td>
                            </tr>
                        </c:if>
                    </c:if>
                    <c:set var="grupoPrevio" value="${fila.grupo}" />

                    <tr class="tr-fila ${fila.esSupervisora ? 'tr-sup' : ''} ${fila.faltante ? 'tr-falt' : ''}"
                        id="fila-${fila.idPersonal}"
                        data-sup="${fila.esSupervisora}"
                        data-faltante="${fila.faltante}"
                        data-srv-id="${fila.idServicio}"
                        data-grp="${fila.grupo == 2 ? '2' : '1'}"
                        data-busq="<c:out value='${fila.apellidosNombres} ${fila.dni} ${fila.nombreServicio}'/>">
                        <td class="print-col-grp">${fila.grupo == 2 ? 'T' : 'L'}</td>
                        <td class="c-num sticky-n">${fila.numeroFila}</td>
                        <td class="c-name sticky-name">
                            <div class="c-name-box">
                                <span class="c-name-text" title="<c:out value='${fila.apellidosNombres}'/>">
                                    <c:out value="${fila.apellidosNombres}"/>
                                </span>
                                <c:if test="${fila.esSupervisora}"><span class="tag-sup">SUPERVISORA I</span></c:if>
                                <c:if test="${editable}">
                                    <button type="button" class="btn-del-row no-print"
                                            data-id="${fila.idPersonal}"
                                            data-sid="${fila.idServicio}"
                                            data-nombre="<c:out value='${fila.apellidosNombres}'/>"
                                            title="Quitar del servicio"><i class="fa fa-user-minus"></i></button>
                                </c:if>
                            </div>
                        </td>
                        <td class="c-cond col-cond cond-${fila.tipoLetra.toLowerCase()}">${fila.tipoLetra}</td>
                        <td class="c-ing col-ing">${fila.fechaIngresoCorta}</td>
                        <td class="c-prog col-hrs ${fila.totalHoras < 0.005 ? 'hrs-cero' : ''}" id="p-${fila.idPersonal}">${fila.totalHorasTexto}</td>
                        <td class="c-dia col-tdia" id="d-${fila.idPersonal}">${fila.esSupervisora ? '' : fila.totalDiurnos}</td>
                        <td class="c-noche col-tnoc" id="n-${fila.idPersonal}">${fila.esSupervisora ? '' : fila.totalNocturnos}</td>

                        <c:forEach var="d" begin="1" end="${diasEnMes}">
                            <c:set var="cod" value="${fila.codigosPorDia[d]}" />
                            <c:set var="tp" value="${fila.tiposGuardiaPorDia[d]}" />
                            <c:set var="clsTipo" value="" />
                            <c:if test="${tp == 'NOCTURNA'}"><c:set var="clsTipo" value="t-noche" /></c:if>
                            <c:if test="${tp == 'AUSENTISMO'}"><c:set var="clsTipo" value="t-aus aus-${cod.toLowerCase()}" /></c:if>
                            <td class="cell ${clasesDia[d]} ${clsTipo}"
                                data-pid="${fila.idPersonal}"
                                data-sid="${fila.idServicio}"
                                data-dia="${d}"
                                data-fecha="${anioActual}-${mesActual < 10 ? '0' : ''}${mesActual}-${d < 10 ? '0' : ''}${d}"
                                data-wk="${clasesDia[d]}"
                                data-codigo="${cod}">${cod}</td>
                        </c:forEach>

                        <td class="print-col-d" id="pd-${fila.idPersonal}">${fila.esSupervisora ? '' : fila.totalDiurnos}</td>
                        <td class="print-col-n" id="pn-${fila.idPersonal}">${fila.esSupervisora ? '' : fila.totalNocturnos}</td>
                    </tr>
                </c:forEach>
                <tr class="empty-row" id="filaSinResultados" style="display:none;">
                    <td colspan="${7 + diasEnMes}">
                        <i class="fa fa-search fa-lg" style="display:block;margin-bottom:.35rem;color:#94a3b8;"></i>
                        No se encontró ningún colaborador con ese nombre en la programación actual.
                    </td>
                </tr>
                </tbody>
            </table>
        </div>
    </div>
</div>

<!-- ============ SELECTOR DE CÓDIGO COMPACTO (87 CÓDIGOS OFICIALES 2026) ============ -->
<div class="picker no-print" id="picker">
    <div class="cp-head">
        <i class="fa fa-search"></i>
        <input type="text" id="cpSearch" placeholder="Código u hora (ej. 26, 29, 07:00)..." autocomplete="off">
        <button type="button" class="cp-close-btn" id="cpClose" title="Cerrar (Esc)">&times;</button>
    </div>
    <div class="cp-body" id="cpBody"></div>
</div>

<!-- ============ MODAL AGREGAR PERSONAL / FALTANTES ============ -->
<c:if test="${editable and not esModoGlobal}">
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
</c:if>

<div class="toast no-print" id="toast"><i class="fa fa-info-circle"></i><span id="toastMsg"></span></div>

<script>
(function () {
    'use strict';

    var EDITABLE = ${editable};
    var ID_SERVICIO = ${idServicioActual};
    var ANIO = ${anioActual};
    var MES = ${mesActual};
    var DIAS = ${diasEnMes};

    // Catálogo completo de códigos de turno (sincronizado con Rol de turnos 2026)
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
    function normTxt(s) {
        return String(s || '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '');
    }

    // Fecha y hora en vivo para el formato de impresión oficial INEN (ej. 1/12/2026 15:58:46)
    function actualizarFechaHoraImpresion() {
        var ahora = new Date();
        var pad = function (n) { return (n < 10 ? '0' : '') + n; };
        var str = ahora.getDate() + '/' + (ahora.getMonth() + 1) + '/' + ahora.getFullYear()
                + ' ' + pad(ahora.getHours()) + ':' + pad(ahora.getMinutes()) + ':' + pad(ahora.getSeconds());
        var el = $('lblPrintDateTime');
        if (el) { el.textContent = str; }
    }

    var btnImp = $('btnImprimirRol');
    if (btnImp) {
        btnImp.addEventListener('click', function () {
            actualizarFechaHoraImpresion();
            window.print();
        });
    }
    window.addEventListener('beforeprint', actualizarFechaHoraImpresion);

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

    // ---------------------------------------------------------------- contadores en vivo (pantalla + impresión)
    function recalcular() {
        var dia = [], noche = [], i;
        for (i = 0; i <= DIAS; i++) { dia.push(0); noche.push(0); }

        Array.prototype.forEach.call(document.querySelectorAll('tr.tr-fila'), function (tr) {
            var visible = tr.style.display !== 'none';
            var esSup = tr.getAttribute('data-sup') === 'true';
            var horas = 0, nd = 0, nn = 0;
            Array.prototype.forEach.call(tr.querySelectorAll('td.cell'), function (td) {
                var cod = td.getAttribute('data-codigo');
                var info = cod ? CAT[cod] : null;
                if (!info) { return; }
                var d = parseInt(td.getAttribute('data-dia'), 10);
                horas += info.h;
                // La Supervisora I cumple labores administrativas; sus turnos no suman a guardias diurnas/nocturnas
                if (!esSup) {
                    if (info.t === 'DIURNA') {
                        nd++;
                        if (visible) { dia[d]++; }
                    } else if (info.t === 'NOCTURNA') {
                        nn++;
                        if (visible) { noche[d]++; }
                    }
                }
            });

            var id = tr.id.replace('fila-', '');
            var prog = $('p-' + id);
            var tdD = $('d-' + id), tdN = $('n-' + id);
            var pdD = $('pd-' + id), pnN = $('pn-' + id);
            if (tdD) tdD.textContent = esSup ? '' : nd;
            if (tdN) tdN.textContent = esSup ? '' : nn;
            if (pdD) pdD.textContent = esSup ? '' : nd;
            if (pnN) pnN.textContent = esSup ? '' : nn;
            if (prog) {
                prog.textContent = fmtH(horas);
                prog.className = 'c-prog col-hrs' + (horas < 0.005 ? ' hrs-cero' : '');
            }
        });

        for (i = 1; i <= DIAS; i++) {
            var txtD = dia[i] > 0 ? dia[i] : '';
            var txtN = noche[i] > 0 ? noche[i] : '';
            if ($('rd-' + i)) $('rd-' + i).textContent = txtD;
            if ($('rn-' + i)) $('rn-' + i).textContent = txtN;
            if ($('prd-' + i)) $('prd-' + i).textContent = txtD;
            if ($('prn-' + i)) $('prn-' + i).textContent = txtN;
        }
    }

    // ---------------------------------------------------------------- búsqueda en tiempo real por nombre
    var inpBuscar = $('inputBuscarNombre');
    var btnLimpiarBusq = $('btnLimpiarBusqueda');
    var filaSinRes = $('filaSinResultados');

    function aplicarBusquedaNombre() {
        if (!inpBuscar) { return; }
        var q = normTxt(inpBuscar.value.trim());
        if (btnLimpiarBusq) {
            btnLimpiarBusq.style.display = q.length ? 'inline-flex' : 'none';
        }
        var filas = document.querySelectorAll('tr.tr-fila');
        var visiblesPorSrv = {};
        var visiblesPorSrvGrp = {};
        var totalVisibles = 0;

        Array.prototype.forEach.call(filas, function (tr) {
            var texto = normTxt(tr.getAttribute('data-busq'));
            var match = !q || texto.indexOf(q) >= 0;
            tr.style.display = match ? '' : 'none';
            if (match) {
                totalVisibles++;
                var sid = tr.getAttribute('data-srv-id') || '0';
                var grp = tr.getAttribute('data-grp') || '1';
                visiblesPorSrv[sid] = true;
                visiblesPorSrvGrp[sid + '_' + grp] = true;
            }
        });

        Array.prototype.forEach.call(document.querySelectorAll('tr.sep-srv'), function (tr) {
            var sid = tr.getAttribute('data-srv-id') || '0';
            tr.style.display = (!q || visiblesPorSrv[sid]) ? '' : 'none';
        });

        Array.prototype.forEach.call(document.querySelectorAll('tr.sep'), function (tr) {
            var sid = tr.getAttribute('data-srv-id') || '0';
            var grp = tr.getAttribute('data-grp') || '1';
            tr.style.display = (!q || visiblesPorSrvGrp[sid + '_' + grp]) ? '' : 'none';
        });

        if (filaSinRes && filas.length > 0) {
            filaSinRes.style.display = (totalVisibles === 0) ? '' : 'none';
        }
        recalcular();
    }

    if (inpBuscar) {
        inpBuscar.addEventListener('input', aplicarBusquedaNombre);
        inpBuscar.addEventListener('keydown', function (e) {
            if (e.key === 'Enter') { e.preventDefault(); }
            if (e.key === 'Escape') { inpBuscar.value = ''; aplicarBusquedaNombre(); }
        });
    }
    if (btnLimpiarBusq) {
        btnLimpiarBusq.addEventListener('click', function () {
            inpBuscar.value = '';
            aplicarBusquedaNombre();
            inpBuscar.focus();
        });
    }

    function tituloCodigo(info) {
        if (info.t === 'AUSENTISMO') { return info.c + ' · ' + info.d; }
        return info.c + ' · ' + info.i + ' – ' + info.f + ' (' + info.h + 'h)';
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

    // ---------------------------------------------------------------- guardado de un turno (soporta vista global y servicio único)
    function aplicarCodigo(td, codigo) {
        if (!EDITABLE) { return; }
        var previo = td.getAttribute('data-codigo') || '';
        if (previo === codigo) { return; }
        var sidCelda = td.getAttribute('data-sid') || ID_SERVICIO;
        pintarCelda(td, codigo);
        recalcular();
        api({accion: 'asignarturno', idPersonal: td.getAttribute('data-pid'), idServicio: sidCelda,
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

    // ---------------------------------------------------------------- Pincel ágil
    var pincel = null;
    var modoPincelPicker = false;

    function setPincel(code) {
        if (!code || pincel === code) {
            pincel = null;
        } else {
            pincel = code;
        }

        var btnOff = $('btnDesactivarPincel');
        var chip = $('pincelActiveChip');
        var lbl = $('pincelLabel');
        var wrap = $('brushContainer');
        var arrow = $('pincelArrow');

        if (pincel) {
            $('tablaRol').classList.add('pincel-on');
            if (wrap) wrap.classList.add('active');
            if (btnOff) btnOff.style.display = 'inline-flex';
            if (chip) {
                chip.style.display = 'inline-block';
                chip.textContent = pincel === 'BORRAR' ? 'Borrar' : pincel;
                chip.className = 'pincel-chip' + (pincel === 'BORRAR' ? ' del' : '');
            }
            if (lbl) lbl.textContent = 'Pintando:';
            if (arrow) arrow.style.display = 'none';
            toast('Pincel activo con «' + (pincel === 'BORRAR' ? 'Borrador' : pincel) + '». Haz clic en las celdas para pintar.');
        } else {
            $('tablaRol').classList.remove('pincel-on');
            if (wrap) wrap.classList.remove('active');
            if (btnOff) btnOff.style.display = 'none';
            if (chip) chip.style.display = 'none';
            if (lbl) lbl.textContent = 'Pincel';
            if (arrow) arrow.style.display = 'inline-block';
        }
    }

    var btnDesactivar = $('btnDesactivarPincel');
    if (btnDesactivar) {
        btnDesactivar.addEventListener('click', function (e) {
            e.stopPropagation();
            setPincel(null);
        });
    }

    // ---------------------------------------------------------------- selector de código compacto
    var picker = $('picker'), cpBody = $('cpBody'), cpSearch = $('cpSearch'), cpClose = $('cpClose');
    var cpCell = null, celdaHover = null;

    function renderLista(filtro) {
        var q = (filtro || '').trim().toLowerCase();
        cpBody.innerHTML = '';

        var items = LISTA.filter(function (it) {
            if (!q) return true;
            return it.c.toLowerCase().indexOf(q) >= 0 ||
                   (it.d && it.d.toLowerCase().indexOf(q) >= 0) ||
                   (it.i && (it.i + ' ' + it.f).indexOf(q) >= 0) ||
                   tipoTxt(it.t).toLowerCase().indexOf(q) >= 0;
        });

        if (!items.length) {
            cpBody.innerHTML = '<div class="cp-empty">Sin resultados para «' + esc(q) + '»</div>';
            return;
        }

        if (!q) {
            var diurnos = items.filter(function (x) { return x.t === 'DIURNA'; });
            var nocturnos = items.filter(function (x) { return x.t === 'NOCTURNA'; });
            var ausentismo = items.filter(function (x) { return x.t === 'AUSENTISMO'; });

            if (diurnos.length) {
                var h1 = document.createElement('div');
                h1.className = 'cp-group-header';
                h1.textContent = 'TURNOS DE DÍA (' + diurnos.length + ')';
                cpBody.appendChild(h1);
                diurnos.forEach(function (it) { cpBody.appendChild(crearFila(it)); });
            }
            if (nocturnos.length) {
                var h2 = document.createElement('div');
                h2.className = 'cp-group-header';
                h2.textContent = 'TURNOS DE NOCHE (' + nocturnos.length + ')';
                cpBody.appendChild(h2);
                nocturnos.forEach(function (it) { cpBody.appendChild(crearFila(it)); });
            }
            if (ausentismo.length) {
                var h3 = document.createElement('div');
                h3.className = 'cp-group-header';
                h3.textContent = 'AUSENCIAS Y LICENCIAS';
                cpBody.appendChild(h3);
                ausentismo.forEach(function (it) { cpBody.appendChild(crearFila(it)); });
            }
            var h4 = document.createElement('div');
            h4.className = 'cp-group-header';
            h4.textContent = 'BORRAR';
            cpBody.appendChild(h4);
            cpBody.appendChild(crearFilaBorrar());
        } else {
            items.forEach(function (it) { cpBody.appendChild(crearFila(it)); });
            if ('borrar'.indexOf(q) >= 0 || 'limpiar'.indexOf(q) >= 0 || 'quitar'.indexOf(q) >= 0) {
                cpBody.appendChild(crearFilaBorrar());
            }
        }
    }

    function crearFila(it) {
        var row = document.createElement('div');
        row.className = 'cp-item';
        row.setAttribute('data-code', it.c);
        var clsTipo = it.t === 'NOCTURNA' ? ' noche' : (it.t === 'AUSENTISMO' ? ' aus' : '');
        var textoHora = it.t === 'AUSENTISMO' ? esc(it.d) : (esc(it.i) + ' – ' + esc(it.f));
        row.innerHTML = '<span class="cp-item-code' + clsTipo + '">' + esc(it.c) + '</span>'
                      + '<span class="cp-item-name">' + textoHora + '</span>';
        return row;
    }

    function crearFilaBorrar() {
        var row = document.createElement('div');
        row.className = 'cp-item';
        row.setAttribute('data-code', 'BORRAR');
        row.innerHTML = '<span class="cp-item-code clear"><i class="fa fa-eraser"></i></span>'
                      + '<span class="cp-item-name clear">Limpiar celda</span>';
        return row;
    }

    function abrirPicker(td, esModoPincel) {
        cerrarPicker();
        modoPincelPicker = !!esModoPincel;
        cpCell = td;
        if (td) td.classList.add('activa');
        cpSearch.value = '';
        renderLista('');
        picker.style.display = 'flex';

        var ref = td || $('btnPincelMenu');
        var r = ref.getBoundingClientRect();
        var pw = picker.offsetWidth || 215;
        var ph = picker.offsetHeight || 235;
        var left = Math.max(8, Math.min(r.left - 6, window.innerWidth - pw - 8));
        var top = r.bottom + 3;
        if (top + ph > window.innerHeight - 8) { top = Math.max(8, r.top - ph - 3); }
        picker.style.left = left + 'px';
        picker.style.top = top + 'px';
        cpSearch.focus({preventScroll: true});
    }

    function cerrarPicker() {
        picker.style.display = 'none';
        if (cpCell) { cpCell.classList.remove('activa'); }
        cpCell = null;
        modoPincelPicker = false;
    }

    function elegirCodigo(code) {
        var td = cpCell;
        var esPincel = modoPincelPicker;
        cerrarPicker();
        if (esPincel) {
            setPincel(code);
            return;
        }
        if (td) {
            aplicarCodigo(td, code === 'BORRAR' ? '' : code);
        }
    }

    if (cpClose) { cpClose.addEventListener('click', cerrarPicker); }
    cpBody.addEventListener('click', function (e) {
        var row = e.target.closest('.cp-item');
        if (!row) return;
        elegirCodigo(row.getAttribute('data-code'));
    });
    cpSearch.addEventListener('input', function () { renderLista(cpSearch.value); });
    cpSearch.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') {
            cerrarPicker();
        } else if (e.key === 'Enter') {
            e.preventDefault();
            var items = cpBody.querySelectorAll('.cp-item');
            if (items.length) { elegirCodigo(items[0].getAttribute('data-code')); }
        }
    });

    // ---------------------------------------------------------------- eventos de la tabla
    var tabla = $('tablaRol');
    if (EDITABLE) {
        tabla.addEventListener('mouseover', function (e) {
            var td = e.target.closest('td.cell');
            if (td) { celdaHover = td; }
        });
        tabla.addEventListener('mouseleave', function () { celdaHover = null; });

        tabla.addEventListener('click', function (e) {
            var td = e.target.closest('td.cell');
            if (!td) { return; }
            if (pincel) {
                aplicarCodigo(td, pincel === 'BORRAR' ? '' : pincel);
                return;
            }
            if (cpCell === td) { cerrarPicker(); return; }
            abrirPicker(td, false);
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
            var sidRow = b.getAttribute('data-sid') || ID_SERVICIO;
            var texto = esFaltante
                ? '¿Eliminar el faltante «' + nombre + '»? Se borrarán también sus turnos.'
                : '¿Quitar a ' + nombre + ' de este servicio?\nSe eliminarán sus turnos programados de ' + '${nombreMesActual}'.toLowerCase() + ' y volverá a quedar disponible para otros servicios.';
            if (!confirm(texto)) { return; }
            api({accion: 'quitarpersonal', idPersonal: b.getAttribute('data-id'), idServicio: sidRow, anio: ANIO, mes: MES})
                .then(function (r) {
                    if (r.success) { toast(r.msg); setTimeout(function () { location.reload(); }, 450); }
                    else { toast(r.msg, true); }
                })
                .catch(function () { toast('No hay conexión con el servidor o la sesión expiró.', true); });
        });

        var btnPincelMenu = $('btnPincelMenu');
        if (btnPincelMenu) {
            btnPincelMenu.addEventListener('click', function (e) {
                e.stopPropagation();
                if (pincel) { setPincel(null); }
                else { abrirPicker(null, true); }
            });
        }

        document.addEventListener('click', function (e) {
            if (!e.target.closest('#picker') && !e.target.closest('td.cell') && !e.target.closest('#btnPincelMenu')) {
                cerrarPicker();
            }
        });

        $('mxWrap').addEventListener('scroll', cerrarPicker);
        window.addEventListener('resize', cerrarPicker);
        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape') {
                cerrarPicker();
                if (pincel) { setPincel(null); }
                cerrarModal();
                return;
            }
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

    // ---------------------------------------------------------------- guardar / reabrir (solo servicio específico)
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

    // ---------------------------------------------------------------- modal personal / faltantes
    var modal = $('modalPersonal');
    function cerrarModal() { if (modal) { modal.style.display = 'none'; } }

    if (EDITABLE && modal && $('btnAgregarPersonal')) {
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
