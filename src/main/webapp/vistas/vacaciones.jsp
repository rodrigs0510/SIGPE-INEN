<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%
    String[] mesesCortos = {"", "ENE", "FEB", "MAR", "ABR", "MAY", "JUN", "JUL", "AGO", "SET", "OCT", "NOV", "DIC"};
    request.setAttribute("mesesCortos", mesesCortos);
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Programación de Vacaciones ${anioActual} · <c:out value="${nombreServicioActual}"/> | SIGPE-INEN</title>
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

        /* ---------- Cabecera institucional centrada ---------- */
        .vc-head {
            display: grid;
            grid-template-columns: minmax(150px, 1fr) auto minmax(150px, 1fr);
            align-items: center;
            gap: .75rem;
            padding: .55rem 1.35rem;
            background: #ffffff;
            border-bottom: 1px solid #dbe4f0;
            flex: none;
        }
        .vc-head-left { display: flex; align-items: center; justify-self: start; }
        .vc-logo { height: 44px; width: auto; max-width: 145px; display: block; object-fit: contain; }
        .vc-center { justify-self: center; text-align: center; line-height: 1.25; min-width: 0; }
        .vc-inst { font-size: .88rem; font-weight: 700; color: #0f172a; }
        .vc-addr { font-size: .68rem; font-weight: 500; color: #475569; }
        .vc-dep { font-size: .74rem; font-weight: 700; color: #0284c7; letter-spacing: .04em; text-transform: uppercase; }
        .vc-title {
            margin-top: .22rem; font-size: .95rem; font-weight: 700; color: #08294d;
            letter-spacing: .015em; text-transform: uppercase;
        }
        .vc-print-sub { display: none; }
        .print-meta-box { display: none; }

        .vc-actions {
            justify-self: end; display: flex; align-items: center; gap: .45rem; white-space: nowrap;
        }
        .btn-vc {
            border: 0; border-radius: 8px; padding: 0 .85rem; font: 600 .73rem 'Poppins', 'Segoe UI', sans-serif;
            cursor: pointer; display: inline-flex; align-items: center; gap: .4rem; text-decoration: none;
            white-space: nowrap; transition: all .15s ease; height: 33px;
        }
        .btn-vc:hover { filter: brightness(.94); transform: translateY(-1px); }
        .btn-gris { background: #f1f5f9; color: #0f172a; border: 1px solid #cbd5e1; }
        .btn-azul { background: #0b4f8a; color: #fff; }
        .btn-ambar { background: #fef3c7; color: #92400e; border: 1px solid #fcd34d; }
        .btn-verde { background: #16a34a; color: #fff; }

        /* ---------- Barra de filtros limpia en 1 fila ---------- */
        .vc-toolbar {
            display: flex; align-items: center; justify-content: space-between; gap: .55rem;
            padding: .42rem 1.2rem; background: #f8fafc; border-bottom: 1px solid #dce4f0; flex: none;
            overflow-x: auto;
        }
        .vc-filters { display: flex; align-items: center; gap: .42rem; margin: 0; flex-wrap: nowrap; }
        .flt-group {
            display: inline-flex; align-items: center; background: #fff; border: 1px solid #d5dde8;
            border-radius: 8px; padding: 0 .45rem; height: 31px; gap: .3rem; flex-shrink: 0;
        }
        .flt-group:focus-within { border-color: #0284c7; box-shadow: 0 0 0 2px rgba(2,132,199,.12); }
        .flt-group label { font-size: .61rem; font-weight: 700; color: #64748b; letter-spacing: .04em; white-space: nowrap; }
        .vc-select {
            background: transparent; border: 0; padding: .15rem .05rem;
            font: 600 .71rem 'Poppins', 'Segoe UI', sans-serif; color: #0f172a; outline: none; cursor: pointer;
        }
        .flt-srv .vc-select { max-width: 205px; }

        /* Selector rápido de años 2026 / 2027 / 2028 */
        .year-pills {
            display: inline-flex; align-items: center; background: #fff; border: 1px solid #d5dde8;
            border-radius: 8px; padding: 2px; height: 31px; gap: 2px; flex-shrink: 0;
        }
        .year-pill {
            border: 0; background: transparent; color: #475569; padding: 0 .58rem; height: 25px;
            border-radius: 6px; font: 600 .71rem 'Poppins', sans-serif; cursor: pointer;
            text-decoration: none; display: inline-flex; align-items: center; transition: all .12s ease;
        }
        .year-pill:hover { background: #f1f5f9; color: #0f172a; }
        .year-pill.on { background: #0b4f8a; color: #ffffff; }

        .flt-search { min-width: 160px; padding: 0 .5rem; }
        .vc-search-input {
            border: 0; outline: none; background: transparent; width: 135px;
            font: 500 .71rem 'Poppins', 'Segoe UI', sans-serif; color: #0f172a;
        }
        .vc-search-input::placeholder { color: #94a3b8; }
        .vc-search-clear {
            border: 0; background: #e2e8f0; color: #475569; border-radius: 50%;
            width: 17px; height: 17px; font-size: .72rem; cursor: pointer;
            display: inline-flex; align-items: center; justify-content: center; padding: 0;
        }

        .vc-quota-chip {
            display: inline-flex; align-items: center; gap: .45rem; font-size: .71rem; font-weight: 600;
            color: #334155; background: #fff; border: 1px solid #d5dde8; border-radius: 8px;
            padding: 0 .68rem; height: 31px; white-space: nowrap; flex-shrink: 0;
        }
        .vc-quota-chip strong { color: #0b4f8a; }

        /* ---------- Cuadro de Alerta Global en Página (Cupo Lleno) ---------- */
        .quota-alert-bar {
            display: none;
            align-items: flex-start;
            justify-content: space-between;
            gap: .8rem;
            padding: .65rem 1.25rem;
            background: #fef2f2;
            border-bottom: 1.5px solid #fecaca;
            color: #991b1b;
            font-size: .76rem;
            flex: none;
        }
        .quota-alert-bar.show { display: flex; }
        .qa-left { display: flex; align-items: flex-start; gap: .6rem; }
        .qa-title { font-weight: 700; color: #991b1b; margin-bottom: 2px; }
        .qa-list { margin: 2px 0 0 0; padding-left: 1.1rem; color: #7f1d1d; font-size: .73rem; }
        .qa-close {
            border: 0; background: transparent; color: #b91c1c; font-size: 1.15rem; cursor: pointer; line-height: 1;
        }

        /* ---------- Matriz Anual de Vacaciones ---------- */
        .mx-wrap { flex: 1; min-height: 0; overflow: auto; background: #fff; }
        .mx {
            border-collapse: separate; border-spacing: 0; table-layout: fixed; width: 100%;
            font-family: 'Segoe UI', 'Poppins', sans-serif; font-size: .73rem; text-align: center;
        }
        .mx th, .mx td {
            border-right: 1px solid #d5dde8; border-bottom: 1px solid #d5dde8;
            padding: 2px 4px; height: 32px; vertical-align: middle; overflow: hidden;
        }
        .mx thead th, .mx thead td { position: sticky; height: 26px; line-height: 1.1; }
        .mx thead .hr1 > * { top: 0; }
        .mx thead .hr2 > * { top: 26px; }
        .mx thead th { background: #0b2f57; color: #fff; font-weight: 600; z-index: 5; font-size: .68rem; }
        .mx thead th.fix { z-index: 8; }
        .th-name { text-align: left; padding-left: .6rem !important; letter-spacing: .03em; }

        .sticky-n { position: sticky !important; left: 0 !important; z-index: 3; width: 30px; min-width: 30px; }
        .sticky-name { position: sticky !important; left: 30px !important; z-index: 3; width: 270px; min-width: 270px; }
        .col-cond { width: 40px; min-width: 40px; }
        .col-ing  { width: 78px; min-width: 78px; }
        .col-saldo { width: 78px; min-width: 78px; }
        .col-mes { width: 76px; min-width: 72px; }
        .print-col-firma { display: none; }

        .mx thead th.sticky-n, .mx thead th.sticky-name { z-index: 9; }

        /* Fila superior de conteo mensual */
        .mx thead tr.row-count td {
            background: #f8fafc; font-weight: 700; font-size: .7rem; color: #334155; z-index: 5;
            border-bottom: 1.5px solid #cbd5e1;
        }
        .mx thead tr.row-count td.rc-lbl {
            background: #eef2f7; color: #0b2f57; text-align: right; padding-right: .55rem;
            font-size: .64rem; letter-spacing: .04em;
        }
        .mx thead tr.row-count td.rc-ok { background: #f0fdf4; color: #166534; cursor: pointer; }
        .mx thead tr.row-count td.rc-full { background: #fef2f2; color: #b91c1c; cursor: pointer; }
        .mx thead tr.row-count td.rc-zero { color: #94a3b8; font-weight: 500; }

        /* Separadores */
        .mx tbody tr.sep td {
            background: #f1f5f9; color: #0b2f57; font-weight: 700; font-size: .68rem;
            letter-spacing: .04em; height: 24px;
        }
        .mx tbody tr.sep td.sep-label { position: sticky; left: 0; z-index: 3; background: #e9eff7; text-align: center; }
        .mx tbody tr.sep-srv td {
            background: #dbeafe; color: #08294d; font-weight: 800; font-size: .72rem;
            height: 27px; border-top: 1.5px solid #93c5fd; border-bottom: 1px solid #93c5fd;
        }
        .mx tbody tr.sep-srv td.sep-srv-label {
            position: sticky; left: 0; z-index: 3; background: #dbeafe; text-align: left; padding-left: .65rem !important;
        }
        .srv-meta-inline { font-weight: 600; font-size: .65rem; color: #1e40af; margin-left: .5rem; }
        .srv-pill-open {
            display: inline-flex; align-items: center; margin-left: .45rem; padding: 1px 7px;
            border-radius: 999px; background: #fff; color: #0369a1; font-size: .61rem; font-weight: 700;
            text-decoration: none; border: 1px solid #bae6fd;
        }
        .srv-pill-open:hover { background: #0284c7; color: #fff; border-color: #0284c7; }

        .mx tbody tr.tr-fila { background: #fff; }
        .mx tbody tr.tr-fila:hover td { background: #f8fafc; }
        .mx tbody tr.tr-fila:hover td.sticky-n, .mx tbody tr.tr-fila:hover td.sticky-name { background: #f1f5f9; }
        .mx tbody tr.empty-row td { padding: 2rem 1rem; color: #64748b; font-size: .82rem; height: auto; }

        .c-num { font-weight: 600; color: #64748b; background: #f8fafc; }
        .c-name { background: #fff; text-align: left; padding: 0 .45rem !important; }
        .c-name-box { display: flex; align-items: center; justify-content: space-between; gap: .35rem; width: 100%; }
        .c-name-text {
            white-space: nowrap; overflow: hidden; text-overflow: ellipsis; flex: 1; min-width: 0;
            font-size: .72rem; font-weight: 600; color: #0f172a;
        }
        .tag-sup {
            background: #0284c7; color: #fff; font-size: .54rem; font-weight: 700;
            padding: 1.5px 5px; border-radius: 3px; white-space: nowrap; flex-shrink: 0; line-height: 1.2;
        }

        /* Columna COND. sin efecto de cuadro dentro de cuadro */
        .c-cond { font-weight: 700; font-size: .68rem; text-align: center; }
        .c-cond.cond-n { background: #eff6ff !important; color: #0369a1; }
        .c-cond.cond-c { background: #fefce8 !important; color: #92400e; }
        .c-cond.cond-t { background: #fff7ed !important; color: #9a3412; }

        .c-ing { font-size: .67rem; color: #475569; white-space: nowrap; }
        .c-saldo { font-size: .69rem; font-weight: 700; white-space: nowrap; }
        .c-saldo.s-ok { color: #15803d; background: #f0fdf4; }
        .c-saldo.s-parcial { color: #0369a1; background: #f0f9ff; }
        .c-saldo.s-cero { color: #64748b; background: #f8fafc; }
        .c-saldo.s-espera { color: #b45309; background: #fffbeb; font-size: .62rem; font-weight: 600; }

        /* Celdas mensuales */
        .vcell {
            position: relative; padding: 2px 3px !important; transition: background .12s ease;
        }
        .editable .vcell { cursor: pointer; }
        .editable .vcell:hover { background: #eff8ff !important; }
        .vcell.mes-bloqueado { background: #fafafa; }
        .vcell.mes-lleno-celda { background: #fffafa; }

        .vchip {
            display: flex; align-items: center; justify-content: center; gap: 3px;
            border-radius: 5px; padding: 2px 4px; margin: 1px 0;
            font-size: .64rem; font-weight: 700; line-height: 1.15; white-space: nowrap;
            background: #dcfce7; color: #166534;
        }
        .vchip.v-adelanto { background: #fef3c7; color: #92400e; }
        .vchip.v-pendiente { background: #f3e8ff; color: #6b21a8; }
        .vchip-tag {
            font-size: .53rem; font-weight: 800; padding: 0 3px; border-radius: 3px;
            background: rgba(0,0,0,.08);
        }
        .vchip-del {
            border: 0; background: transparent; color: inherit; opacity: .55; cursor: pointer;
            padding: 0 1px; font-size: .72rem; line-height: 1; display: inline-flex; align-items: center;
        }
        .vchip-del:hover { opacity: 1; color: #b91c1c; }

        /* ---------- Modales simples ---------- */
        .modal-bg {
            display: none; position: fixed; inset: 0; background: rgba(8,41,77,.52);
            backdrop-filter: blur(2px); z-index: 9500; align-items: center; justify-content: center; padding: 1rem;
        }
        .modal-card {
            background: #fff; width: 100%; max-width: 470px; max-height: 90vh;
            display: flex; flex-direction: column; border-radius: 14px;
            box-shadow: 0 22px 55px rgba(0,0,0,.28); overflow: hidden;
        }
        .modal-top {
            display: flex; align-items: center; justify-content: space-between;
            padding: .9rem 1.15rem; border-bottom: 1px solid #e2e8f0; background: #f8fafc;
        }
        .modal-top h3 { margin: 0; font-size: .94rem; color: #08294d; font-weight: 700; }
        .modal-top h3 small { display: block; font-size: .69rem; font-weight: 500; color: #64748b; margin-top: 1px; }
        .modal-x { border: 0; background: transparent; font-size: 1.35rem; color: #94a3b8; cursor: pointer; line-height: 1; }
        .modal-x:hover { color: #ef4444; }
        .modal-body { padding: 1rem 1.15rem; overflow-y: auto; display: flex; flex-direction: column; gap: .75rem; }
        .modal-foot {
            display: flex; align-items: center; justify-content: flex-end; gap: .5rem;
            padding: .75rem 1.15rem; border-top: 1px solid #e2e8f0; background: #f8fafc;
        }

        .m-info-box {
            background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 9px;
            padding: .6rem .75rem; font-size: .74rem; color: #334155; display: flex; flex-direction: column; gap: 3px;
        }
        .m-info-box strong { color: #0f172a; }
        .m-alert {
            display: none; background: #fef2f2; border: 1px solid #fecaca; color: #991b1b;
            border-radius: 9px; padding: .65rem .8rem; font-size: .74rem; line-height: 1.4;
        }
        .m-alert.show { display: block; }
        .m-alert ul { margin: .3rem 0 0 0; padding-left: 1.1rem; font-size: .72rem; }
        .m-field { display: flex; flex-direction: column; gap: .25rem; }
        .m-field label { font-size: .72rem; font-weight: 600; color: #334155; }
        .m-input {
            width: 100%; border: 1px solid #cbd5e1; border-radius: 8px; padding: .48rem .65rem;
            font: 500 .78rem 'Poppins', 'Segoe UI', sans-serif; color: #0f172a; outline: none; background: #fff;
        }
        .m-input:focus { border-color: #0284c7; box-shadow: 0 0 0 2px rgba(2,132,199,.12); }
        .m-row-2 { display: grid; grid-template-columns: 1fr 1fr; gap: .65rem; }
        .quick-days { display: flex; gap: .35rem; margin-top: .2rem; }
        .qday-btn {
            border: 1px solid #cbd5e1; background: #f8fafc; color: #334155; border-radius: 6px;
            padding: 2px 8px; font: 600 .68rem 'Poppins', sans-serif; cursor: pointer;
        }
        .qday-btn:hover { background: #e0f2fe; border-color: #0284c7; color: #0369a1; }
        .m-note { font-size: .69rem; color: #64748b; line-height: 1.35; }

        .toast {
            position: fixed; right: 22px; bottom: 22px; z-index: 99999; background: #0f172a; color: #fff;
            padding: .6rem 1.1rem; border-radius: 10px; font-size: .77rem; font-weight: 500;
            display: none; align-items: center; gap: .55rem; box-shadow: 0 8px 24px rgba(0,0,0,.3); max-width: 440px;
        }
        .toast.err { background: #b91c1c; }

        .print-sign-footer { display: none; }

        /* ---------- Responsivo móvil ---------- */
        @media (max-width: 900px) {
            .vc-head { grid-template-columns: 1fr; text-align: center; padding: .5rem .75rem; gap: .35rem; }
            .vc-head-left, .vc-actions { justify-self: center; }
            .vc-logo { height: 34px; }
            .vc-toolbar { padding: .45rem .75rem; flex-wrap: wrap; }
            .sticky-name { width: 195px; min-width: 195px; }
        }

        /* ==================== IMPRESIÓN OFICIAL DE VACACIONES CON COLUMNA DE FIRMA ==================== */
        @media print {
            @page { size: A4 landscape; margin: 7mm 7mm; }
            * {
                -webkit-print-color-adjust: exact !important;
                print-color-adjust: exact !important;
            }
            html, body { height: auto !important; overflow: visible !important; background: #fff !important; font-size: 7.5pt !important; }
            .sg-shell, .sg-main { display: block !important; height: auto !important; width: 100% !important; overflow: visible !important; }
            .no-print, .tag-sup, .srv-pill-open, .vchip-del { display: none !important; }

            .vc-head {
                display: grid !important;
                grid-template-columns: 135px 1fr 135px !important;
                align-items: start !important;
                border-bottom: 0 !important;
                padding: 0 0 2.5mm 0 !important;
                margin-bottom: 1.5mm !important;
                background: #fff !important;
            }
            .vc-head-left { justify-self: start !important; align-self: center !important; }
            .vc-logo { height: 38px !important; width: auto !important; }
            .vc-center { justify-self: center !important; text-align: center !important; line-height: 1.2 !important; }
            .vc-inst { font-size: 9.8pt !important; font-weight: 700 !important; color: #0f172a !important; }
            .vc-addr { font-size: 6.8pt !important; color: #475569 !important; }
            .vc-dep { font-size: 7.4pt !important; font-weight: 700 !important; color: #0284c7 !important; }
            .vc-title { margin-top: 1.6mm !important; font-size: 9.4pt !important; font-weight: 800 !important; color: #0f172a !important; }
            .vc-print-sub {
                display: block !important; margin-top: 0.7mm !important;
                font-size: 7pt !important; font-weight: 600 !important; color: #475569 !important;
            }
            .print-meta-box {
                display: block !important; justify-self: end !important; text-align: right !important;
                font-size: 7pt !important; font-weight: 600 !important; color: #334155 !important; padding-top: 1mm !important;
            }

            .mx-wrap { overflow: visible !important; background: #fff !important; }
            .mx {
                min-width: 0 !important; width: 100% !important;
                table-layout: fixed !important; border-collapse: collapse !important;
                border: 0.8pt solid #94a3b8 !important; font-family: 'Segoe UI', Arial, sans-serif !important;
                font-size: 6.5pt !important; page-break-inside: auto !important;
            }
            .mx colgroup { display: none !important; }
            .mx thead { display: table-header-group !important; }
            .mx tbody tr { break-inside: avoid !important; page-break-inside: avoid !important; }
            .mx th, .mx td {
                position: static !important;
                border: 0.45pt solid #cbd5e1 !important;
                padding: 1.5px 2px !important;
            }
            .mx thead th { background: #1e3a5f !important; color: #fff !important; height: 20px !important; font-size: 6.4pt !important; border-color: #334155 !important; }
            .mx thead tr.row-count td { height: 17px !important; font-size: 6.2pt !important; }
            .mx thead tr.row-count td.rc-lbl { background: #f1f5f9 !important; color: #1e293b !important; }

            /* Anchos equilibrados en A4 horizontal dejando espacio generoso para FIRMA */
            .sticky-n { width: 20px !important; min-width: 20px !important; background: #fff !important; color: #334155 !important; }
            .sticky-name { width: 164px !important; min-width: 164px !important; background: #fff !important; }
            .col-cond { width: 29px !important; min-width: 29px !important; }
            .col-ing { width: 48px !important; min-width: 48px !important; font-size: 6pt !important; }
            .col-saldo { width: 42px !important; min-width: 42px !important; font-size: 6pt !important; }
            .col-mes { width: auto !important; min-width: 0 !important; }

            /* Columna amplia de FIRMA con altura cómoda para firmar a mano */
            .print-col-firma {
                display: table-cell !important;
                width: 118px !important;
                min-width: 118px !important;
                background: #ffffff !important;
                border-left: 0.7pt solid #94a3b8 !important;
            }
            .mx thead th.print-col-firma {
                background: #1e3a5f !important;
                color: #ffffff !important;
                text-align: center !important;
            }
            .mx thead tr.row-count td.print-col-firma { background: #f8fafc !important; }

            .mx tbody tr.tr-fila td { height: 29px !important; }
            .mx tbody tr.sep-srv td { height: 19px !important; background: #eff6ff !important; color: #1e3a5f !important; text-align: left !important; padding-left: 4px !important; }
            .mx tbody tr.sep td { height: 17px !important; background: #f8fafc !important; color: #334155 !important; text-align: left !important; padding-left: 4px !important; }
            .mx tbody tr.sep td.print-col-firma { background: #f8fafc !important; }
            .mx tbody tr.sep-srv td.print-col-firma { background: #eff6ff !important; }

            .c-name-text { font-size: 6.3pt !important; color: #0f172a !important; }
            .vchip {
                font-size: 5.9pt !important; padding: 1px 2px !important;
                background: #ecfdf5 !important; color: #166534 !important; border-radius: 3px !important;
            }
            .vchip.v-adelanto { background: #fefce8 !important; color: #854d0e !important; }
            .vchip.v-pendiente { background: #faf5ff !important; color: #6b21a8 !important; }

            /* Pie de firmas institucionales */
            .print-sign-footer {
                display: grid !important;
                grid-template-columns: 1fr 1fr !important;
                gap: 35mm !important;
                margin-top: 14mm !important;
                padding: 0 25mm !important;
                break-inside: avoid !important;
                page-break-inside: avoid !important;
            }
            .psf-box {
                text-align: center !important;
                border-top: 0.7pt solid #475569 !important;
                padding-top: 2mm !important;
                font-size: 7.2pt !important;
                color: #1e293b !important;
                font-weight: 600 !important;
            }
            .psf-box small { display: block !important; font-weight: 400 !important; color: #64748b !important; font-size: 6.4pt !important; }
        }
    </style>
</head>
<body>
<div class="sg-shell">

    <jsp:include page="menu_lateral.jsp">
        <jsp:param name="activo" value="vacaciones"/>
    </jsp:include>

    <div class="sg-main">

        <!-- Barra móvil (oculta en escritorio por menu_lateral.jsp) -->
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

        <!-- ============ CABECERA INSTITUCIONAL CENTRADA ============ -->
        <header class="vc-head">
            <div class="vc-head-left">
                <img class="vc-logo" src="${pageContext.request.contextPath}/img/logo_inen_header.png" alt="Logo INEN">
            </div>

            <div class="vc-center">
                <div class="vc-inst">Instituto Nacional de Enfermedades Neoplásicas</div>
                <div class="vc-addr">Av. Angamos Este 2520, Surquillo 15038</div>
                <div class="vc-dep">DEPARTAMENTO DE ENFERMERÍA</div>
                <div class="vc-title">
                    PROGRAMACIÓN DE VACACIONES ${anioActual} - <c:out value="${nombreServicioActual}"/>
                </div>
                <div class="vc-print-sub">
                    <c:out value="${tituloGrupo}"/>
                    <c:if test="${not esModoGlobal}"> · Dotación: ${dotacionActual} · Cupo máximo mensual: ${cupoMensualActual}</c:if>
                </div>
            </div>

            <div class="print-meta-box">
                <span id="lblPrintDateTime"><c:out value="${fechaHoraImpresion}"/></span>
            </div>

            <div class="vc-actions no-print">
                <c:if test="${puedeEditar}">
                    <button type="button" class="btn-vc btn-ambar" id="btnAbrirExcepcional"
                            title="Registrar adelanto de vacaciones o vacaciones pendientes por emergencia o motivo excepcional">
                        <i class="fa fa-exclamation-circle"></i> Caso Excepcional
                    </button>
                </c:if>
                <button type="button" class="btn-vc btn-gris" id="btnImprimirVac" title="Imprimir formato con columna de firmas">
                    <i class="fa fa-print"></i> Imprimir
                </button>
            </div>
        </header>

        <!-- ============ BARRA DE FILTROS ============ -->
        <div class="vc-toolbar no-print">
            <form action="Controlador" method="GET" class="vc-filters" id="formFiltrosVac">
                <input type="hidden" name="accion" value="vacaciones">
                <input type="hidden" name="anio" value="${anioActual}">

                <c:choose>
                    <c:when test="${puedeFiltrarServicios}">
                        <div class="flt-group flt-srv">
                            <label for="fSrv">SERVICIO</label>
                            <select name="idServicio" id="fSrv" class="vc-select" onchange="this.form.submit()">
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

                <!-- Selección directa de año vacacional: 2026 | 2027 | 2028 -->
                <div class="year-pills" title="Seleccionar año de programación de vacaciones">
                    <a class="year-pill ${anioActual == 2026 ? 'on' : ''}"
                       href="Controlador?accion=vacaciones&idServicio=${idServicioActual}&anio=2026&cargo=${cargoActual}">2026</a>
                    <a class="year-pill ${anioActual == 2027 ? 'on' : ''}"
                       href="Controlador?accion=vacaciones&idServicio=${idServicioActual}&anio=2027&cargo=${cargoActual}">2027</a>
                    <a class="year-pill ${anioActual == 2028 ? 'on' : ''}"
                       href="Controlador?accion=vacaciones&idServicio=${idServicioActual}&anio=2028&cargo=${cargoActual}">2028</a>
                </div>

                <div class="flt-group">
                    <label for="fCargo">ROL</label>
                    <select name="cargo" id="fCargo" class="vc-select" onchange="this.form.submit()">
                        <option value="TODOS" ${cargoActual == 'TODOS' ? 'selected' : ''}>TODOS LOS GRUPOS</option>
                        <option value="ENFERMERA/O" ${cargoActual == 'ENFERMERA/O' ? 'selected' : ''}>LICENCIADAS/OS</option>
                        <option value="TECNICA/O EN ENFERMERIA" ${cargoActual == 'TECNICA/O EN ENFERMERIA' ? 'selected' : ''}>TÉCNICAS/OS</option>
                    </select>
                </div>

                <div class="flt-group flt-search">
                    <i class="fa fa-search" style="color:#64748b;font-size:.72rem;"></i>
                    <input type="text" id="inputBuscarVac" class="vc-search-input" placeholder="Buscar por nombre..." autocomplete="off">
                    <button type="button" id="btnLimpiarBusqVac" class="vc-search-clear" style="display:none;">&times;</button>
                </div>
            </form>

            <div class="vc-quota-chip" title="Regla INEN: Total de personal del servicio dividido entre 12 (mínimo 1 por mes, sin discriminar enfermeras ni técnicas)">
                <c:choose>
                    <c:when test="${not esModoGlobal}">
                        <span>Personal: <strong>${dotacionActual}</strong></span>
                        <span>·</span>
                        <span>Cupo máx./mes: <strong>${cupoMensualActual}</strong></span>
                    </c:when>
                    <c:otherwise>
                        <span>Total personal: <strong>${dotacionActual}</strong></span>
                        <span>·</span>
                        <span>Cupo por servicio: <strong>Dotación ÷ 12</strong></span>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <!-- Cuadro de alerta cuando un mes alcanzó el cupo máximo -->
        <div class="quota-alert-bar no-print" id="quotaAlertBar">
            <div class="qa-left">
                <i class="fa fa-exclamation-triangle" style="margin-top:2px;font-size:1rem;"></i>
                <div>
                    <div class="qa-title" id="qaTitle">Cupo mensual alcanzado</div>
                    <div id="qaDesc"></div>
                    <ul class="qa-list" id="qaList"></ul>
                </div>
            </div>
            <button type="button" class="qa-close" id="qaClose" title="Cerrar aviso">&times;</button>
        </div>

        <!-- ============ TABLA ANUAL DE VACACIONES ============ -->
        <div class="mx-wrap">
            <table class="mx ${puedeEditar ? 'editable' : ''}" id="tablaVacaciones" style="min-width:1280px;">
                <colgroup>
                    <col class="sticky-n">
                    <col class="sticky-name">
                    <col class="col-cond">
                    <col class="col-ing">
                    <col class="col-saldo">
                    <c:forEach var="m" begin="1" end="12"><col class="col-mes"></c:forEach>
                </colgroup>
                <thead>
                    <tr class="hr1">
                        <th rowspan="2" class="fix sticky-n">N°</th>
                        <th rowspan="2" class="fix sticky-name th-name"><c:out value="${tituloGrupo}"/></th>
                        <th rowspan="2" class="fix col-cond">COND.</th>
                        <th rowspan="2" class="fix col-ing">FECH.<br>INGRESO</th>
                        <th rowspan="2" class="fix col-saldo" title="Días disponibles de los 30 días del periodo ${anioActual}">SALDO<br>${anioActual}</th>
                        <c:forEach var="m" begin="1" end="12">
                            <th class="col-mes">${mesesCortos[m]}</th>
                        </c:forEach>
                        <th rowspan="2" class="print-col-firma">FIRMA</th>
                    </tr>
                    <tr class="hr2 row-count">
                        <c:forEach var="m" begin="1" end="12">
                            <c:set var="cnt" value="${conteoMes[m]}" />
                            <c:choose>
                                <c:when test="${not esModoGlobal}">
                                    <c:set var="clsCnt" value="${cnt >= cupoMensualActual ? 'rc-full' : (cnt > 0 ? 'rc-ok' : 'rc-zero')}" />
                                    <td class="${clsCnt} rc-cell" data-mes="${m}" data-sid="${idServicioActual}"
                                        title="Clic para ver quiénes salen de vacaciones en ${mesesCortos[m]} ${anioActual}">
                                        ${cnt}/${cupoMensualActual}
                                    </td>
                                </c:when>
                                <c:otherwise>
                                    <td class="${cnt > 0 ? 'rc-ok' : 'rc-zero'} rc-cell" data-mes="${m}" data-sid="0"
                                        title="Total de colaboradores programados en ${mesesCortos[m]} ${anioActual}">
                                        ${cnt > 0 ? cnt : '0'}
                                    </td>
                                </c:otherwise>
                            </c:choose>
                        </c:forEach>
                    </tr>
                </thead>

                <tbody>
                <c:if test="${empty filasVacaciones}">
                    <tr class="empty-row">
                        <td colspan="17">No se encontró personal activo con los filtros seleccionados.</td>
                    </tr>
                </c:if>

                <c:set var="servicioPrevio" value="-1" />
                <c:set var="grupoPrevio" value="-1" />
                <c:forEach var="fila" items="${filasVacaciones}">

                    <c:if test="${esModoGlobal and fila.idServicio != servicioPrevio}">
                        <c:set var="servicioPrevio" value="${fila.idServicio}" />
                        <c:set var="grupoPrevio" value="-1" />
                        <tr class="sep-srv" data-srv-id="${fila.idServicio}">
                            <td class="sep-srv-label" colspan="2">
                                <c:out value="${fila.nombreServicio}"/>
                                <span class="srv-meta-inline">
                                    (${dotacionPorServicio[fila.idServicio]} pers. · Cupo: ${cupoPorServicio[fila.idServicio]}/mes)
                                </span>
                                <a class="srv-pill-open no-print"
                                   href="Controlador?accion=vacaciones&idServicio=${fila.idServicio}&anio=${anioActual}&cargo=${cargoActual}">
                                    Abrir servicio
                                </a>
                            </td>
                            <td colspan="15"></td>
                            <td class="print-col-firma"></td>
                        </tr>
                    </c:if>

                    <c:if test="${cargoActual == 'TODOS'}">
                        <c:if test="${fila.grupo != 2 and grupoPrevio == -1}">
                            <tr class="sep" data-srv-id="${fila.idServicio}" data-grp="1">
                                <td class="sep-label" colspan="2">ENFERMERAS/OS</td>
                                <td colspan="15"></td>
                                <td class="print-col-firma"></td>
                            </tr>
                        </c:if>
                        <c:if test="${fila.grupo == 2 and grupoPrevio != 2}">
                            <tr class="sep" data-srv-id="${fila.idServicio}" data-grp="2">
                                <td class="sep-label" colspan="2">TÉCNICAS/OS EN ENFERMERÍA</td>
                                <td colspan="15"></td>
                                <td class="print-col-firma"></td>
                            </tr>
                        </c:if>
                    </c:if>
                    <c:set var="grupoPrevio" value="${fila.grupo}" />

                    <tr class="tr-fila"
                        data-pid="${fila.idPersonal}"
                        data-sid="${fila.idServicio}"
                        data-srv-nombre="<c:out value='${fila.nombreServicio}'/>"
                        data-nombre="<c:out value='${fila.apellidosNombres}'/>"
                        data-ingreso="${fila.fechaIngresoCorta}"
                        data-hab="${fila.fechaHabilitacionIso}"
                        data-hab-fmt="${fila.fechaHabilitacionCorta}"
                        data-saldo="${fila.saldoDisponible}"
                        data-usados="${fila.diasProgramadosPeriodo}"
                        data-habilitado="${fila.habilitadoEnAnio}"
                        data-grp="${fila.grupo == 2 ? '2' : '1'}"
                        data-busq="<c:out value='${fila.apellidosNombres} ${fila.dni} ${fila.nombreServicio}'/>">

                        <td class="c-num sticky-n">${fila.numeroFila}</td>
                        <td class="c-name sticky-name">
                            <div class="c-name-box">
                                <span class="c-name-text" title="<c:out value='${fila.apellidosNombres}'/>">
                                    <c:out value="${fila.apellidosNombres}"/>
                                </span>
                                <c:if test="${fila.esSupervisora}"><span class="tag-sup">SUPERVISORA I</span></c:if>
                            </div>
                        </td>
                        <td class="c-cond col-cond cond-${fila.tipoLetra.toLowerCase()}">${fila.tipoLetra}</td>
                        <td class="c-ing col-ing">${fila.fechaIngresoCorta}</td>
                        <c:choose>
                            <c:when test="${not fila.habilitadoEnAnio}">
                                <td class="c-saldo col-saldo s-espera" title="Cumple 1 año de servicio el ${fila.fechaHabilitacionCorta}">
                                    Desde ${fila.fechaHabilitacionCorta}
                                </td>
                            </c:when>
                            <c:when test="${fila.saldoDisponible == 0}">
                                <td class="c-saldo col-saldo s-cero" title="Completó los 30 días del periodo ${anioActual}">
                                    0 d
                                </td>
                            </c:when>
                            <c:when test="${fila.saldoDisponible < 30}">
                                <td class="c-saldo col-saldo s-parcial" title="Usados: ${fila.diasProgramadosPeriodo} d · Restantes: ${fila.saldoDisponible} d">
                                    ${fila.saldoDisponible} d
                                </td>
                            </c:when>
                            <c:otherwise>
                                <td class="c-saldo col-saldo s-ok" title="30 días disponibles en ${anioActual}">
                                    30 d
                                </td>
                            </c:otherwise>
                        </c:choose>

                        <c:forEach var="m" begin="1" end="12">
                            <c:set var="tramosMes" value="${fila.tramosPorMes[m]}" />
                            <td class="vcell col-mes" data-mes="${m}" data-pid="${fila.idPersonal}" data-sid="${fila.idServicio}">
                                <c:forEach var="tramo" items="${tramosMes}">
                                    <div class="vchip ${tramo.tipoVacacion == 'ADELANTO' ? 'v-adelanto' : (tramo.tipoVacacion == 'PENDIENTE' ? 'v-pendiente' : '')}"
                                         title="${tramo.rangoCompleto} (${tramo.dias} días)${not empty tramo.motivoExcepcional ? ' · Motivo: ' : ''}${tramo.motivoExcepcional}">
                                        <span>${tramo.getTextoEnMes(anioActual, m)}</span>
                                        <c:if test="${not empty tramo.etiquetaTipoCorta}">
                                            <span class="vchip-tag">${tramo.etiquetaTipoCorta}</span>
                                        </c:if>
                                        <c:if test="${puedeEditar}">
                                            <button type="button" class="vchip-del no-print"
                                                    data-vid="${tramo.idVacacion}"
                                                    data-rango="${tramo.rangoCompleto}"
                                                    data-nombre="<c:out value='${fila.apellidosNombres}'/>"
                                                    title="Quitar vacaciones (también quita VC del Rol de Turnos)">&times;</button>
                                        </c:if>
                                    </div>
                                </c:forEach>
                            </td>
                        </c:forEach>

                        <td class="print-col-firma"></td>
                    </tr>
                </c:forEach>
                <tr class="empty-row" id="filaSinBusqVac" style="display:none;">
                    <td colspan="17">No se encontró ningún colaborador con ese nombre.</td>
                </tr>
                </tbody>
            </table>

            <!-- Pie de firmas institucionales (solo al imprimir) -->
            <div class="print-sign-footer">
                <div class="psf-box">
                    SUPERVISORA DEL SERVICIO
                    <small><c:out value="${nombreServicioActual}"/></small>
                </div>
                <div class="psf-box">
                    JEFATURA DEL DEPARTAMENTO DE ENFERMERÍA
                    <small>Instituto Nacional de Enfermedades Neoplásicas</small>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- ============ MODAL 1: PROGRAMACIÓN ORDINARIA DE VACACIONES ============ -->
<c:if test="${puedeEditar}">
<div class="modal-bg no-print" id="modalVacacion">
    <div class="modal-card">
        <div class="modal-top">
            <h3>Programar Vacaciones ${anioActual}<small id="mvSubtitulo">Seleccione fecha y días a gozar</small></h3>
            <button type="button" class="modal-x" id="mvClose">&times;</button>
        </div>
        <div class="modal-body">
            <div class="m-info-box" id="mvInfoBox"></div>
            <div class="m-alert" id="mvAlert"></div>

            <div class="m-row-2">
                <div class="m-field">
                    <label for="mvFechaInicio">Fecha de inicio</label>
                    <input type="date" id="mvFechaInicio" class="m-input" min="${anioActual}-01-01" max="${anioActual}-12-31">
                </div>
                <div class="m-field">
                    <label for="mvDias">Cantidad de días</label>
                    <input type="number" id="mvDias" class="m-input" min="1" max="30" value="15">
                    <div class="quick-days">
                        <button type="button" class="qday-btn" data-d="15">15 días</button>
                        <button type="button" class="qday-btn" data-d="30">30 días</button>
                    </div>
                </div>
            </div>

            <div class="m-field">
                <label>Fecha de término calculada</label>
                <input type="text" id="mvFechaFinPreview" class="m-input" readonly style="background:#f8fafc;color:#334155;">
            </div>

            <div class="m-note">
                Al guardar, los días programados aparecerán automáticamente como <strong>VC</strong> encima del <strong>Rol de Turnos</strong> del servicio.
            </div>
        </div>
        <div class="modal-foot">
            <button type="button" class="btn-vc btn-gris" id="mvCancel">Cancelar</button>
            <button type="button" class="btn-vc btn-verde" id="mvGuardar"><i class="fa fa-check"></i> Guardar vacaciones</button>
        </div>
    </div>
</div>

<!-- ============ MODAL 2: CASOS EXCEPCIONALES (ADELANTO / PENDIENTES) ============ -->
<div class="modal-bg no-print" id="modalExcepcional">
    <div class="modal-card">
        <div class="modal-top">
            <h3>Caso Excepcional de Vacaciones<small>Adelanto o vacaciones pendientes por emergencia / sustento</small></h3>
            <button type="button" class="modal-x" id="meClose">&times;</button>
        </div>
        <div class="modal-body">
            <div class="m-alert" id="meAlert"></div>

            <div class="m-field">
                <label for="mePersonal">Colaborador</label>
                <select id="mePersonal" class="m-input">
                    <c:forEach var="f" items="${filasVacaciones}">
                        <option value="${f.idPersonal}">
                            <c:out value="${f.apellidosNombres}"/> (${f.nombreServicio} · Saldo ${anioActual}: ${f.saldoDisponible}d)
                        </option>
                    </c:forEach>
                </select>
            </div>

            <div class="m-row-2">
                <div class="m-field">
                    <label for="meTipo">Tipo de trámite</label>
                    <select id="meTipo" class="m-input">
                        <option value="ADELANTO">Adelanto de vacaciones</option>
                        <option value="PENDIENTE">Vacaciones pendientes</option>
                    </select>
                </div>
                <div class="m-field">
                    <label for="mePeriodo">Periodo de referencia</label>
                    <select id="mePeriodo" class="m-input">
                        <option value="2025">2025</option>
                        <option value="2026" ${anioActual == 2026 ? 'selected' : ''}>2026</option>
                        <option value="2027" ${anioActual == 2027 ? 'selected' : ''}>2027</option>
                        <option value="2028" ${anioActual == 2028 ? 'selected' : ''}>2028</option>
                    </select>
                </div>
            </div>

            <div class="m-row-2">
                <div class="m-field">
                    <label for="meFechaInicio">Fecha de inicio</label>
                    <input type="date" id="meFechaInicio" class="m-input" value="${anioActual}-02-01">
                </div>
                <div class="m-field">
                    <label for="meDias">Días a gozar</label>
                    <input type="number" id="meDias" class="m-input" min="1" max="30" value="15">
                </div>
            </div>

            <div class="m-field">
                <label>Fecha de término calculada</label>
                <input type="text" id="meFechaFinPreview" class="m-input" readonly style="background:#f8fafc;color:#334155;">
            </div>

            <div class="m-field">
                <label for="meMotivo">Motivo / Documento de sustento (obligatorio)</label>
                <textarea id="meMotivo" class="m-input" rows="2" placeholder="Ej. Emergencia familiar - Solicitud autorizada por Jefatura"></textarea>
            </div>

            <div class="m-note">
                Uso exclusivo para trámites excepcionales autorizados. Se registrará automáticamente como <strong>VC</strong> sobre el Rol de Turnos.
            </div>
        </div>
        <div class="modal-foot">
            <button type="button" class="btn-vc btn-gris" id="meCancel">Cancelar</button>
            <button type="button" class="btn-vc btn-azul" id="meGuardar"><i class="fa fa-check"></i> Registrar caso excepcional</button>
        </div>
    </div>
</div>
</c:if>

<div class="toast no-print" id="toast"><i class="fa fa-info-circle"></i><span id="toastMsg"></span></div>

<script>
(function () {
    'use strict';

    var EDITABLE = ${puedeEditar};
    var ANIO = ${anioActual};
    var MESES = ['', 'ENERO', 'FEBRERO', 'MARZO', 'ABRIL', 'MAYO', 'JUNIO', 'JULIO', 'AGOSTO', 'SETIEMBRE', 'OCTUBRE', 'NOVIEMBRE', 'DICIEMBRE'];
    var OCUPANTES = ${jsonOcupantes};
    var CUPOS = ${jsonCupos};

    function $(id) { return document.getElementById(id); }
    function esc(s) { return String(s == null ? '' : s).replace(/[&<>"']/g, function (m) { return {'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'}[m]; }); }
    function pad(n) { return (n < 10 ? '0' : '') + n; }
    function normTxt(s) { return String(s || '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, ''); }

    function actualizarHoraImpresion() {
        var d = new Date();
        var s = d.getDate() + '/' + (d.getMonth() + 1) + '/' + d.getFullYear() + ' ' + pad(d.getHours()) + ':' + pad(d.getMinutes()) + ':' + pad(d.getSeconds());
        if ($('lblPrintDateTime')) $('lblPrintDateTime').textContent = s;
    }
    if ($('btnImprimirVac')) {
        $('btnImprimirVac').addEventListener('click', function () {
            actualizarHoraImpresion();
            window.print();
        });
    }
    window.addEventListener('beforeprint', actualizarHoraImpresion);

    function toast(msg, err) {
        var t = $('toast');
        $('toastMsg').textContent = msg;
        t.className = 'toast' + (err ? ' err' : '');
        t.style.display = 'flex';
        clearTimeout(toast.tm);
        toast.tm = setTimeout(function () { t.style.display = 'none'; }, err ? 4800 : 2500);
    }

    function postApi(params) {
        var opts = {
            method: 'POST',
            headers: {
                'X-Requested-With': 'XMLHttpRequest',
                'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8'
            },
            credentials: 'same-origin',
            body: new URLSearchParams(params).toString()
        };
        return fetch('Controlador', opts).then(function (r) { return r.json(); });
    }

    function calcularFin(isoIni, dias) {
        if (!isoIni || !dias || dias < 1) return '';
        var p = isoIni.split('-');
        if (p.length !== 3) return '';
        var dt = new Date(parseInt(p[0], 10), parseInt(p[1], 10) - 1, parseInt(p[2], 10));
        dt.setDate(dt.getDate() + (parseInt(dias, 10) - 1));
        return pad(dt.getDate()) + '/' + pad(dt.getMonth() + 1) + '/' + dt.getFullYear();
    }

    // ---------------------------------------------------------------- alerta superior de cupo / ocupantes
    function mostrarAlertaCupoBarra(titulo, descripcion, lista) {
        var bar = $('quotaAlertBar');
        if (!bar) return;
        $('qaTitle').textContent = titulo;
        $('qaDesc').textContent = descripcion;
        var ul = $('qaList');
        ul.innerHTML = '';
        (lista || []).forEach(function (oc) {
            var li = document.createElement('li');
            li.innerHTML = '<strong>' + esc(oc.nombre) + '</strong> (' + esc(oc.rango) + ' · ' + esc(oc.dias) + ' días'
                         + (oc.tipo && oc.tipo !== 'PROGRAMADA' ? ' · ' + esc(oc.tipo) : '') + ')';
            ul.appendChild(li);
        });
        bar.classList.add('show');
    }

    if ($('qaClose')) {
        $('qaClose').addEventListener('click', function () {
            $('quotaAlertBar').classList.remove('show');
        });
    }

    function obtenerOcupantesMes(sid, mes) {
        var srvMap = OCUPANTES[String(sid)] || {};
        return srvMap[String(mes)] || [];
    }

    function contarUnicos(lista) {
        var set = {};
        (lista || []).forEach(function (x) { set[String(x.id)] = true; });
        return Object.keys(set).length;
    }

    // Clic en la fila superior de conteo mensual para consultar quienes tienen vacaciones ese mes
    Array.prototype.forEach.call(document.querySelectorAll('td.rc-cell'), function (td) {
        td.addEventListener('click', function () {
            var m = parseInt(td.getAttribute('data-mes'), 10);
            var sid = parseInt(td.getAttribute('data-sid'), 10);
            var lista = [];
            if (sid > 0) {
                lista = obtenerOcupantesMes(sid, m);
            } else {
                Object.keys(OCUPANTES).forEach(function (k) {
                    var arr = (OCUPANTES[k] || {})[String(m)] || [];
                    lista = lista.concat(arr);
                });
            }
            if (!lista.length) {
                toast('No hay personal programado de vacaciones en ' + MESES[m] + ' ' + ANIO + '.');
                return;
            }
            var cupo = sid > 0 ? (CUPOS[String(sid)] || 1) : 0;
            var unicos = contarUnicos(lista);
            var tit = (sid > 0 && unicos >= cupo)
                ? 'Cupo mensual alcanzado en ' + MESES[m] + ' ' + ANIO + ' (' + unicos + '/' + cupo + ')'
                : 'Personal programado en ' + MESES[m] + ' ' + ANIO + ' (' + unicos + ')';
            var desc = (sid > 0 && unicos >= cupo)
                ? 'No se puede programar más personal ordinario en este mes. Personal ya programado:'
                : 'Colaboradores con vacaciones registradas en este mes:';
            mostrarAlertaCupoBarra(tit, desc, lista);
        });
    });

    // ---------------------------------------------------------------- búsqueda en tiempo real
    var inpBusq = $('inputBuscarVac'), btnLimpiar = $('btnLimpiarBusqVac'), filaSin = $('filaSinBusqVac');
    function filtrarTabla() {
        if (!inpBusq) return;
        var q = normTxt(inpBusq.value.trim());
        if (btnLimpiar) btnLimpiar.style.display = q ? 'inline-flex' : 'none';
        var filas = document.querySelectorAll('tr.tr-fila');
        var visSrv = {}, visGrp = {}, tot = 0;
        Array.prototype.forEach.call(filas, function (tr) {
            var ok = !q || normTxt(tr.getAttribute('data-busq')).indexOf(q) >= 0;
            tr.style.display = ok ? '' : 'none';
            if (ok) {
                tot++;
                var sid = tr.getAttribute('data-sid');
                var grp = tr.getAttribute('data-grp');
                visSrv[sid] = true;
                visGrp[sid + '_' + grp] = true;
            }
        });
        Array.prototype.forEach.call(document.querySelectorAll('tr.sep-srv'), function (tr) {
            tr.style.display = (!q || visSrv[tr.getAttribute('data-srv-id')]) ? '' : 'none';
        });
        Array.prototype.forEach.call(document.querySelectorAll('tr.sep'), function (tr) {
            tr.style.display = (!q || visGrp[tr.getAttribute('data-srv-id') + '_' + tr.getAttribute('data-grp')]) ? '' : 'none';
        });
        if (filaSin && filas.length > 0) filaSin.style.display = (tot === 0) ? '' : 'none';
    }
    if (inpBusq) {
        inpBusq.addEventListener('input', filtrarTabla);
        inpBusq.addEventListener('keydown', function (e) {
            if (e.key === 'Enter') e.preventDefault();
            if (e.key === 'Escape') { inpBusq.value = ''; filtrarTabla(); }
        });
    }
    if (btnLimpiar) {
        btnLimpiar.addEventListener('click', function () { inpBusq.value = ''; filtrarTabla(); inpBusq.focus(); });
    }

    // ---------------------------------------------------------------- programación y eliminación (solo jefatura/admin)
    if (EDITABLE) {
        var modalVac = $('modalVacacion'), modalExc = $('modalExcepcional');
        var filaActual = null;

        function cerrarModales() {
            if (modalVac) modalVac.style.display = 'none';
            if (modalExc) modalExc.style.display = 'none';
        }

        function mostrarAlertaModal(el, htmlMsg) {
            if (!el) return;
            if (!htmlMsg) { el.classList.remove('show'); el.innerHTML = ''; return; }
            el.innerHTML = htmlMsg;
            el.classList.add('show');
        }

        function actualizarPreviewVac() {
            var ini = $('mvFechaInicio').value;
            var dias = parseInt($('mvDias').value, 10) || 0;
            $('mvFechaFinPreview').value = calcularFin(ini, dias);
            if (!filaActual || !ini) return;

            var sid = filaActual.getAttribute('data-sid');
            var pid = filaActual.getAttribute('data-pid');
            var habIso = filaActual.getAttribute('data-hab') || '';
            var habFmt = filaActual.getAttribute('data-hab-fmt') || '';
            var saldo = parseInt(filaActual.getAttribute('data-saldo'), 10) || 0;

            if (habIso && ini < habIso) {
                mostrarAlertaModal($('mvAlert'),
                    '<strong>Aún no cumple 1 año de servicio.</strong> Habilitado para vacaciones ordinarias a partir del <strong>' + esc(habFmt) + '</strong>. Si corresponde a un trámite de adelanto, utilice el botón <em>Caso Excepcional</em>.');
                return;
            }
            if (dias > saldo) {
                mostrarAlertaModal($('mvAlert'),
                    '<strong>Saldo insuficiente:</strong> le quedan <strong>' + saldo + ' días</strong> disponibles en ' + ANIO + '.');
                return;
            }
            // Validar cupo del mes de inicio
            var mesSel = parseInt(ini.split('-')[1], 10);
            var ocup = obtenerOcupantesMes(sid, mesSel);
            var cupo = CUPOS[String(sid)] || 1;
            var yaEsta = ocup.some(function (o) { return String(o.id) === String(pid); });
            var unicos = contarUnicos(ocup);
            if (!yaEsta && unicos >= cupo) {
                var items = ocup.map(function (o) {
                    return '<li><strong>' + esc(o.nombre) + '</strong> (' + esc(o.rango) + ')</li>';
                }).join('');
                mostrarAlertaModal($('mvAlert'),
                    '<strong>Cupo mensual lleno en ' + MESES[mesSel] + ' ' + ANIO + ' (' + unicos + '/' + cupo + ').</strong> Personal ya programado:<ul>' + items + '</ul>');
                return;
            }
            mostrarAlertaModal($('mvAlert'), '');
        }

        function abrirModalProgramar(tr, mes) {
            filaActual = tr;
            var pid = tr.getAttribute('data-pid');
            var sid = tr.getAttribute('data-sid');
            var nombre = tr.getAttribute('data-nombre');
            var ingreso = tr.getAttribute('data-ingreso');
            var habIso = tr.getAttribute('data-hab') || '';
            var habFmt = tr.getAttribute('data-hab-fmt') || '';
            var saldo = parseInt(tr.getAttribute('data-saldo'), 10) || 0;
            var usados = parseInt(tr.getAttribute('data-usados'), 10) || 0;

            // Verificar inmediatamente si el cupo del mes ya está lleno para mostrar la alerta clara
            var ocup = obtenerOcupantesMes(sid, mes);
            var cupo = CUPOS[String(sid)] || 1;
            var yaEsta = ocup.some(function (o) { return String(o.id) === String(pid); });
            var unicos = contarUnicos(ocup);
            if (!yaEsta && unicos >= cupo) {
                mostrarAlertaCupoBarra(
                    'Cupo mensual alcanzado en ' + MESES[mes] + ' ' + ANIO + ' (' + unicos + '/' + cupo + ')',
                    'No se puede programar a ' + nombre + ' porque el servicio ya completó su cupo este mes. Personal programado:',
                    ocup
                );
                return;
            }

            $('mvSubtitulo').textContent = nombre;
            $('mvInfoBox').innerHTML =
                '<div><strong>Fecha de ingreso:</strong> ' + esc(ingreso)
                + (habFmt && habFmt !== '--' ? ' · <strong>Habilitado desde:</strong> ' + esc(habFmt) : '') + '</div>'
                + '<div><strong>Saldo ' + ANIO + ':</strong> ' + saldo + ' días disponibles (usados: ' + usados + ' de 30) · <strong>Cupo ' + MESES[mes] + ':</strong> ' + unicos + '/' + cupo + '</div>';

            var fechaDefault = ANIO + '-' + pad(mes) + '-01';
            if (habIso && habIso.indexOf(ANIO + '-' + pad(mes) + '-') === 0 && habIso > fechaDefault) {
                fechaDefault = habIso;
            }
            $('mvFechaInicio').value = fechaDefault;
            $('mvDias').value = saldo > 0 ? Math.min(15, saldo) : 15;
            actualizarPreviewVac();
            modalVac.style.display = 'flex';
        }

        // Eventos en celdas de la matriz
        $('tablaVacaciones').addEventListener('click', function (e) {
            var btnDel = e.target.closest('.vchip-del');
            if (btnDel) {
                e.stopPropagation();
                var vid = btnDel.getAttribute('data-vid');
                var nom = btnDel.getAttribute('data-nombre');
                var rng = btnDel.getAttribute('data-rango');
                if (!confirm('¿Eliminar las vacaciones de ' + nom + ' (' + rng + ')?\nSe retirará también el código VC del Rol de Turnos.')) {
                    return;
                }
                postApi({accion: 'eliminarvacacion', idVacacion: vid})
                    .then(function (r) {
                        if (r.success) { toast(r.msg); setTimeout(function () { location.reload(); }, 450); }
                        else { toast(r.msg, true); }
                    })
                    .catch(function () { toast('Error de conexión con el servidor.', true); });
                return;
            }

            var td = e.target.closest('td.vcell');
            if (!td) return;
            var tr = td.closest('tr.tr-fila');
            if (!tr) return;
            abrirModalProgramar(tr, parseInt(td.getAttribute('data-mes'), 10));
        });

        $('mvFechaInicio').addEventListener('change', actualizarPreviewVac);
        $('mvDias').addEventListener('input', actualizarPreviewVac);
        Array.prototype.forEach.call(document.querySelectorAll('.qday-btn'), function (b) {
            b.addEventListener('click', function () {
                $('mvDias').value = b.getAttribute('data-d');
                actualizarPreviewVac();
            });
        });

        $('mvGuardar').addEventListener('click', function () {
            if (!filaActual) return;
            var pid = filaActual.getAttribute('data-pid');
            var ini = $('mvFechaInicio').value;
            var dias = $('mvDias').value;
            if (!ini || !dias) { mostrarAlertaModal($('mvAlert'), 'Complete la fecha de inicio y los días.'); return; }

            postApi({
                accion: 'programarvacacion',
                idPersonal: pid,
                periodoAnio: ANIO,
                fechaInicio: ini,
                dias: dias,
                tipoVacacion: 'PROGRAMADA',
                esExcepcional: '0'
            }).then(function (r) {
                if (r.success) {
                    cerrarModales();
                    toast(r.msg);
                    setTimeout(function () { location.reload(); }, 550);
                } else if (r.cupoLleno) {
                    var items = (r.ocupantes || []).map(function (o) {
                        return '<li><strong>' + esc(o.nombre) + '</strong> (' + esc(o.rango) + ')</li>';
                    }).join('');
                    mostrarAlertaModal($('mvAlert'), '<strong>' + esc(r.msg) + '</strong><ul>' + items + '</ul>');
                    mostrarAlertaCupoBarra('Cupo mensual alcanzado en ' + r.mesBloqueado + ' (' + r.cupoActual + ')', r.msg, r.ocupantes);
                } else {
                    mostrarAlertaModal($('mvAlert'), esc(r.msg));
                }
            }).catch(function () {
                mostrarAlertaModal($('mvAlert'), 'No se pudo conectar con el servidor.');
            });
        });

        // Modal Caso Excepcional (Adelanto / Vacaciones Pendientes)
        function actualizarPreviewExc() {
            $('meFechaFinPreview').value = calcularFin($('meFechaInicio').value, parseInt($('meDias').value, 10) || 0);
        }
        if ($('btnAbrirExcepcional')) {
            $('btnAbrirExcepcional').addEventListener('click', function () {
                mostrarAlertaModal($('meAlert'), '');
                $('meMotivo').value = '';
                actualizarPreviewExc();
                modalExc.style.display = 'flex';
            });
        }
        $('meFechaInicio').addEventListener('change', actualizarPreviewExc);
        $('meDias').addEventListener('input', actualizarPreviewExc);

        $('meGuardar').addEventListener('click', function () {
            var pid = $('mePersonal').value;
            var tipo = $('meTipo').value;
            var periodo = $('mePeriodo').value;
            var ini = $('meFechaInicio').value;
            var dias = $('meDias').value;
            var motivo = $('meMotivo').value.trim();
            if (!ini || !dias || motivo.length < 4) {
                mostrarAlertaModal($('meAlert'), 'Complete fecha, días y el motivo o documento de sustento.');
                return;
            }
            postApi({
                accion: 'programarvacacion',
                idPersonal: pid,
                periodoAnio: periodo,
                fechaInicio: ini,
                dias: dias,
                tipoVacacion: tipo,
                esExcepcional: '1',
                motivo: motivo
            }).then(function (r) {
                if (r.success) {
                    cerrarModales();
                    toast(r.msg);
                    setTimeout(function () { location.reload(); }, 550);
                } else {
                    mostrarAlertaModal($('meAlert'), esc(r.msg));
                }
            }).catch(function () {
                mostrarAlertaModal($('meAlert'), 'No se pudo conectar con el servidor.');
            });
        });

        $('mvClose').addEventListener('click', cerrarModales);
        $('mvCancel').addEventListener('click', cerrarModales);
        $('meClose').addEventListener('click', cerrarModales);
        $('meCancel').addEventListener('click', cerrarModales);
        modalVac.addEventListener('click', function (e) { if (e.target === modalVac) cerrarModales(); });
        modalExc.addEventListener('click', function (e) { if (e.target === modalExc) cerrarModales(); });
        document.addEventListener('keydown', function (e) { if (e.key === 'Escape') cerrarModales(); });
    }
})();
</script>
</body>
</html>
