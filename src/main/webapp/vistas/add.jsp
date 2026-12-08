<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>SIGPE-INEN | Registro de Personal</title>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/sigpe.css">
        <style>
            /* Paleta Oficial del Logo Institucional INEN */
            :root {
                --inen-blue-deep: #004990;      /* Cuadrado principal del logo INEN */
                --inen-blue-mid: #0067b1;       /* Letras INEN y onda inferior */
                --inen-cyan: #3bb4da;           /* Onda central celeste */
                --inen-ice: #c4e9f5;            /* Círculo superior y onda clara */
                --inen-bg-page: #f0f7fb;        /* Fondo general suave */
                --inen-text-dark: #0f172a;
                --inen-text-muted: #64748b;
                --inen-border: #cbd5e1;
                --inen-border-light: #e2e8f0;
            }

            html, body.registro-screen {
                margin: 0 !important;
                padding: 0 !important;
                min-height: 100vh !important;
                height: auto !important;
                overflow-x: hidden !important;
                overflow-y: auto !important;
                display: block !important;
                background: var(--inen-bg-page) !important;
                font-family: 'Inter', sans-serif;
                color: var(--inen-text-dark);
            }

            /* 1. ENCABEZADO SUPERIOR DE PÁGINA COMPLETA */
            .inen-top-header {
                width: 100%;
                background: linear-gradient(90deg, var(--inen-blue-deep) 0%, var(--inen-blue-mid) 70%, #0ea5e9 100%);
                color: #ffffff;
                padding: 0.8rem 1.5rem;
                position: sticky;
                top: 0;
                z-index: 1020;
                box-shadow: 0 4px 16px rgba(0, 73, 144, 0.16);
                border-bottom: 3px solid var(--inen-cyan);
            }
            .inen-top-header-inner {
                max-width: 960px;
                margin: 0 auto;
                display: flex;
                align-items: center;
                justify-content: space-between;
                gap: 0.75rem;
                flex-wrap: nowrap;
            }
            .reg-brand-left {
                display: flex;
                align-items: center;
                gap: 0.75rem;
                min-width: 0;
                flex: 1 1 auto;
            }
            .reg-logo-badge {
                height: 44px;
                padding: 4px 10px;
                border-radius: 10px;
                background: #ffffff;
                display: flex;
                align-items: center;
                justify-content: center;
                box-shadow: 0 2px 8px rgba(0, 0, 0, 0.15);
                flex-shrink: 0;
            }
            .reg-logo-badge img {
                height: 35px;
                width: auto;
                object-fit: contain;
            }
            .reg-brand-titles {
                min-width: 0;
            }
            .reg-brand-titles h1 {
                font-size: 1.05rem;
                font-weight: 800;
                margin: 0;
                color: #ffffff;
                letter-spacing: -0.2px;
                line-height: 1.2;
            }
            .reg-brand-titles p {
                font-size: 0.76rem;
                margin: 2px 0 0 0;
                color: var(--inen-ice);
                font-weight: 500;
                line-height: 1.2;
            }
            .btn-volver-login {
                background: rgba(255, 255, 255, 0.18);
                color: #ffffff;
                border: 1px solid rgba(255, 255, 255, 0.4);
                border-radius: 999px;
                padding: 0.44rem 0.95rem;
                font-size: 0.8rem;
                font-weight: 700;
                text-decoration: none;
                display: inline-flex;
                align-items: center;
                gap: 0.35rem;
                transition: all 0.2s;
                white-space: nowrap;
                flex-shrink: 0;
            }
            .btn-volver-login:hover {
                background: #ffffff;
                color: var(--inen-blue-deep);
            }

            /* 2. CONTENEDOR CENTRAL LINEAL BIEN PROPORCIONADO */
            .linear-main-wrapper {
                max-width: 960px;
                margin: 1.35rem auto 3rem;
                padding: 0 1rem;
            }

            /* Barra de Seguimiento Paso a Paso (SIN barra de scroll horizontal) */
            .linear-progress-card {
                background: #ffffff;
                border-radius: 14px;
                padding: 0.85rem 1.25rem 0.8rem;
                margin-bottom: 1.1rem;
                box-shadow: 0 4px 14px rgba(0, 73, 144, 0.06);
                border: 1px solid #d8eaf4;
                overflow: hidden;
            }
            .stepper-track-row {
                display: flex;
                align-items: center;
                justify-content: space-between;
                gap: 0.25rem;
                overflow: hidden;
                padding-bottom: 0.6rem;
            }
            .step-indicator {
                display: flex;
                align-items: center;
                justify-content: center;
                gap: 0.4rem;
                padding: 0.34rem 0.65rem;
                border-radius: 999px;
                font-size: 0.78rem;
                font-weight: 700;
                color: var(--inen-text-muted);
                white-space: nowrap;
                transition: all 0.2s;
            }
            .step-indicator .step-num {
                width: 24px;
                height: 24px;
                border-radius: 50%;
                background: #e2e8f0;
                color: #475569;
                display: inline-flex;
                align-items: center;
                justify-content: center;
                font-size: 0.74rem;
                font-weight: 800;
                flex-shrink: 0;
            }
            .step-indicator.active {
                background: #e6f4fb;
                color: var(--inen-blue-deep);
                box-shadow: inset 0 0 0 1.5px var(--inen-cyan);
            }
            .step-indicator.active .step-num {
                background: var(--inen-blue-deep);
                color: #ffffff;
            }
            .step-indicator.done {
                color: var(--inen-blue-mid);
            }
            .step-indicator.done .step-num {
                background: var(--inen-cyan);
                color: #ffffff;
            }
            .step-indicator.skipped {
                opacity: 0.38;
                text-decoration: line-through;
            }
            .linear-bar-bg {
                height: 6px;
                background: #e2eef5;
                border-radius: 999px;
                overflow: hidden;
            }
            .linear-bar-fill {
                height: 100%;
                width: 16.66%;
                background: linear-gradient(90deg, var(--inen-blue-deep), var(--inen-blue-mid), var(--inen-cyan));
                border-radius: 999px;
                transition: width 0.3s ease;
            }

            /* Adaptación del Stepper en Celulares y Tablets (Cero desborde) */
            @media (max-width: 767.98px) {
                .linear-progress-card {
                    padding: 0.7rem 0.85rem;
                }
                .step-indicator {
                    padding: 0.28rem 0.5rem;
                    font-size: 0.74rem;
                }
                .step-indicator:not(.active) span:not(.step-num) {
                    display: none;
                }
            }

            /* 3. TARJETA CENTRAL DEL FORMULARIO */
            .linear-form-card {
                background: #ffffff;
                border-radius: 16px;
                border: 1px solid #d5e6f2;
                box-shadow: 0 8px 28px rgba(0, 73, 144, 0.08);
                overflow: hidden;
            }
            .linear-card-accent {
                height: 7px;
                background: linear-gradient(90deg, var(--inen-blue-deep) 0%, var(--inen-blue-mid) 45%, var(--inen-cyan) 80%, var(--inen-ice) 100%);
            }
            .wizard-body-area {
                padding: 1.65rem 2.1rem;
            }
            @media (max-width: 640px) {
                .wizard-body-area {
                    padding: 1.15rem 1rem;
                }
                .inen-top-header {
                    padding: 0.55rem 0.85rem;
                }
                .reg-logo-badge {
                    height: 36px;
                    padding: 3px 8px;
                    border-radius: 8px;
                }
                .reg-logo-badge img {
                    height: 28px;
                }
                .reg-brand-left {
                    gap: 0.55rem;
                }
                .reg-brand-titles h1 {
                    font-size: 0.84rem;
                }
                .reg-brand-titles .hide-mob-title {
                    display: none;
                }
                .reg-brand-titles p {
                    font-size: 0.66rem;
                    white-space: nowrap;
                    overflow: hidden;
                    text-overflow: ellipsis;
                }
                .btn-volver-login {
                    padding: 0.36rem 0.72rem;
                    font-size: 0.74rem;
                }
                .btn-volver-login .txt-largo-login {
                    display: none;
                }
            }

            .wizard-step-pane {
                display: none;
                animation: fadeLinear 0.2s ease-out;
            }
            .wizard-step-pane.active {
                display: block;
            }
            @keyframes fadeLinear {
                from { opacity: 0; transform: translateY(5px); }
                to { opacity: 1; transform: translateY(0); }
            }

            /* Encabezado Limpio y Centrado de cada Paso (Sin textos largos innecesarios) */
            .step-header-linear {
                display: flex;
                align-items: center;
                justify-content: space-between;
                margin-bottom: 1.25rem;
                padding-bottom: 0.75rem;
                border-bottom: 1.5px solid #e8f1f8;
                gap: 0.75rem;
                flex-wrap: wrap;
            }
            .step-header-linear h2 {
                font-size: 1.15rem;
                font-weight: 800;
                color: var(--inen-blue-deep);
                margin: 0;
                display: flex;
                align-items: center;
                gap: 0.5rem;
            }
            .step-header-linear h2 i {
                color: var(--inen-blue-mid);
            }
            .step-header-linear .step-tag {
                background: #e6f4fb;
                color: var(--inen-blue-deep);
                font-size: 0.73rem;
                font-weight: 800;
                padding: 0.24rem 0.75rem;
                border-radius: 999px;
                border: 1px solid var(--inen-ice);
            }

            /* Sistema de Grillas Simétricas que aprovechan el 100% del ancho */
            .linear-stack {
                display: flex;
                flex-direction: column;
                gap: 1rem;
            }
            .linear-row-2 {
                display: grid;
                grid-template-columns: repeat(2, minmax(0, 1fr));
                gap: 0.95rem 1.15rem;
                align-items: start;
            }
            .linear-row-3 {
                display: grid;
                grid-template-columns: repeat(3, minmax(0, 1fr));
                gap: 0.95rem 1.05rem;
                align-items: start;
            }
            .linear-row-esp {
                display: grid;
                grid-template-columns: 1.4fr 1.05fr 0.85fr;
                gap: 0.9rem 1rem;
                align-items: start;
            }
            .linear-row-idioma {
                display: grid;
                grid-template-columns: 1.25fr 1fr auto;
                gap: 0.85rem;
                align-items: end;
            }
            @media (max-width: 767.98px) {
                .linear-row-2, .linear-row-3, .linear-row-esp, .linear-row-idioma {
                    grid-template-columns: 1fr;
                    gap: 0.85rem;
                }
            }

            .field-col {
                display: flex;
                flex-direction: column;
                justify-content: flex-start;
                min-width: 0;
            }
            .form-label-inst {
                font-size: 0.81rem;
                font-weight: 700;
                color: #1e293b;
                margin-bottom: 0.32rem;
                display: flex;
                align-items: center;
                justify-content: space-between;
                line-height: 1.25;
                min-height: 19px;
                gap: 0.35rem;
            }

            /* Cajas de Entrada Uniformes de 43px */
            .wizard-body-area .input-pill-box {
                margin-bottom: 0 !important;
                position: relative !important;
                display: flex !important;
                align-items: center !important;
                background: #f8fbfe;
                border: 1.5px solid #cbd5e1;
                border-radius: 10px;
                padding: 0 0.8rem !important;
                height: 43px !important;
                min-height: 43px !important;
                max-height: 43px !important;
                box-sizing: border-box !important;
                transition: border-color 0.18s, box-shadow 0.18s, background 0.18s;
            }
            .wizard-body-area .input-pill-box:focus-within {
                background: #ffffff;
                border-color: var(--inen-blue-mid);
                box-shadow: 0 0 0 3px rgba(59, 180, 218, 0.2);
            }
            .wizard-body-area .input-pill-box.disabled-box {
                background: #f1f5f9 !important;
                border-color: #e2e8f0 !important;
            }
            .wizard-body-area .input-pill-box i {
                position: static !important;
                transform: none !important;
                color: var(--inen-blue-mid);
                font-size: 0.95rem !important;
                margin-right: 0.55rem !important;
                flex-shrink: 0;
            }
            .wizard-body-area .input-pill-box.disabled-box i {
                color: #94a3b8;
            }
            .wizard-body-area .input-pill-box input,
            .wizard-body-area .input-pill-box select {
                border: none !important;
                background: transparent !important;
                width: 100% !important;
                height: 100% !important;
                padding: 0 !important;
                margin: 0 !important;
                font-size: 0.86rem !important;
                font-weight: 600 !important;
                color: #0f172a !important;
                outline: none !important;
                box-shadow: none !important;
            }
            .wizard-body-area .input-pill-box.disabled-box input,
            .wizard-body-area .input-pill-box.disabled-box select {
                color: #64748b !important;
                cursor: not-allowed;
            }

            /* Botones Sí / No de 43px */
            .radio-toggle-group {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 0.45rem;
                height: 43px;
            }
            .radio-toggle-btn {
                border: 1.5px solid #cbd5e1;
                background: #f8fbfe;
                border-radius: 10px;
                display: flex;
                align-items: center;
                justify-content: center;
                gap: 0.35rem;
                font-size: 0.83rem;
                font-weight: 700;
                color: #475569;
                cursor: pointer;
                transition: all 0.16s;
                user-select: none;
                margin: 0;
                height: 43px;
                padding: 0 0.65rem;
            }
            .radio-toggle-btn input {
                display: none;
            }
            .radio-toggle-btn:hover {
                border-color: var(--inen-cyan);
                background: #f0f9ff;
            }
            .radio-toggle-btn.selected {
                background: #e6f4fb;
                border-color: var(--inen-blue-mid);
                color: var(--inen-blue-deep);
                box-shadow: inset 0 0 0 1px rgba(0, 103, 177, 0.15);
            }

            /* Switch Compacto para Cabeceras de Tarjetas (Especialidad, Maestría, Doctorado, Idiomas) */
            .header-toggle-pills {
                display: inline-flex;
                background: #e2eef5;
                padding: 3px;
                border-radius: 9px;
                gap: 3px;
            }
            .header-pill-opt {
                padding: 0.26rem 0.85rem;
                border-radius: 7px;
                font-size: 0.78rem;
                font-weight: 700;
                color: #475569;
                cursor: pointer;
                transition: all 0.16s;
                user-select: none;
                display: inline-flex;
                align-items: center;
                gap: 0.3rem;
                margin: 0;
            }
            .header-pill-opt input {
                display: none;
            }
            .header-pill-opt.selected {
                background: var(--inen-blue-deep);
                color: #ffffff;
                box-shadow: 0 2px 5px rgba(0, 73, 144, 0.2);
            }

            /* Paso 1: Layout Simétrico con Fotografía a la Izquierda y Campos a la Derecha */
            .step1-balanced-grid {
                display: grid;
                grid-template-columns: 200px 1fr;
                gap: 1.35rem;
                align-items: stretch;
            }
            @media (max-width: 820px) {
                .step1-balanced-grid {
                    grid-template-columns: 1fr;
                }
            }
            .photo-card-centered {
                background: #f4f9fd;
                border: 1.5px solid #d5e6f2;
                border-radius: 12px;
                padding: 1rem;
                display: flex;
                flex-direction: column;
                align-items: center;
                justify-content: center;
                text-align: center;
                gap: 0.55rem;
            }
            .photo-square-frame {
                width: 132px;
                height: 132px;
                border-radius: 12px;
                background: #ffffff;
                border: 2px dashed var(--inen-blue-mid);
                display: flex;
                flex-direction: column;
                align-items: center;
                justify-content: center;
                overflow: hidden;
                cursor: pointer;
                transition: all 0.2s;
            }
            .photo-square-frame.has-photo {
                border-style: solid;
                border-color: var(--inen-blue-deep);
            }
            .photo-square-frame img {
                width: 100%;
                height: 100%;
                object-fit: cover;
                display: none;
            }
            .photo-square-placeholder {
                display: flex;
                flex-direction: column;
                align-items: center;
                gap: 0.25rem;
                color: var(--inen-blue-mid);
            }
            .photo-square-placeholder i {
                font-size: 2.2rem;
                line-height: 1;
            }
            .photo-square-placeholder span {
                font-size: 0.72rem;
                font-weight: 700;
            }
            .photo-square-actions {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 0.4rem;
                width: 100%;
            }
            .btn-photo-act {
                border-radius: 8px;
                padding: 0.38rem 0.4rem;
                font-size: 0.75rem;
                font-weight: 700;
                display: inline-flex;
                align-items: center;
                justify-content: center;
                gap: 0.3rem;
                cursor: pointer;
                border: 1px solid transparent;
                transition: all 0.18s;
            }
            .btn-photo-act.primary {
                background: var(--inen-blue-deep);
                color: #ffffff;
            }
            .btn-photo-act.primary:hover {
                background: var(--inen-blue-mid);
            }
            .btn-photo-act.outline {
                background: #ffffff;
                color: var(--inen-blue-deep);
                border-color: var(--inen-blue-mid);
            }
            .btn-photo-act.outline:hover {
                background: #e6f4fb;
            }

            /* Tarjetas Modulares en Paso 4 (Especialidad, Maestría/Doctorado, Idiomas) */
            .modular-option-card {
                background: #f8fbfe;
                border: 1.5px solid #d5e6f2;
                border-radius: 12px;
                padding: 0.85rem 1.15rem;
                transition: all 0.2s;
            }
            .modular-option-card.is-active {
                background: #ffffff;
                border-color: var(--inen-blue-mid);
                box-shadow: 0 4px 14px rgba(0, 73, 144, 0.06);
            }
            .modular-card-top {
                display: flex;
                align-items: center;
                justify-content: space-between;
                gap: 0.75rem;
                flex-wrap: wrap;
            }
            .modular-card-title {
                font-size: 0.86rem;
                font-weight: 800;
                color: var(--inen-blue-deep);
                display: flex;
                align-items: center;
                gap: 0.45rem;
            }
            .modular-card-title i {
                color: var(--inen-blue-mid);
                font-size: 1rem;
            }
            .modular-card-body {
                margin-top: 0.85rem;
                padding-top: 0.85rem;
                border-top: 1px solid #e2eef5;
            }

            /* Chips de Idiomas Seleccionados */
            .idiomas-chips-container {
                display: flex;
                flex-wrap: wrap;
                gap: 0.5rem;
                margin-top: 0.75rem;
            }
            .idioma-chip-item {
                background: #e6f4fb;
                border: 1px solid var(--inen-cyan);
                color: var(--inen-blue-deep);
                border-radius: 999px;
                padding: 0.3rem 0.75rem;
                font-size: 0.78rem;
                font-weight: 700;
                display: inline-flex;
                align-items: center;
                gap: 0.45rem;
            }
            .idioma-chip-item button {
                background: none;
                border: none;
                color: #dc2626;
                padding: 0;
                font-size: 0.85rem;
                line-height: 1;
                cursor: pointer;
                display: inline-flex;
            }

            /* Bloque Bien Definido para Subida de Constancias (SUNEDU y CEP) */
            .upload-structured-box {
                background: #f4f9fd;
                border: 1.5px solid #b8d9ed;
                border-radius: 12px;
                overflow: hidden;
            }
            .upload-structured-box.has-file {
                border-color: var(--inen-blue-deep);
                background: #eef8fc;
            }
            .upload-box-header {
                background: #e6f4fb;
                padding: 0.65rem 1.15rem;
                border-bottom: 1px solid #cce5f5;
                display: flex;
                align-items: center;
                justify-content: space-between;
                gap: 0.75rem;
                flex-wrap: wrap;
            }
            .upload-box-header-title {
                font-size: 0.86rem;
                font-weight: 800;
                color: var(--inen-blue-deep);
                display: flex;
                align-items: center;
                gap: 0.45rem;
            }
            .btn-guia-doc {
                background: #ffffff;
                color: var(--inen-blue-deep);
                border: 1px solid var(--inen-blue-mid);
                border-radius: 7px;
                padding: 0.25rem 0.7rem;
                font-size: 0.75rem;
                font-weight: 700;
                text-decoration: none;
                display: inline-flex;
                align-items: center;
                gap: 0.35rem;
                transition: all 0.18s;
            }
            .btn-guia-doc:hover {
                background: var(--inen-blue-deep);
                color: #ffffff;
            }
            .upload-box-content {
                padding: 0.95rem 1.15rem;
                display: grid;
                grid-template-columns: 1fr auto;
                gap: 1rem;
                align-items: center;
            }
            @media (max-width: 680px) {
                .upload-box-content {
                    grid-template-columns: 1fr;
                    text-align: center;
                }
            }
            .upload-steps-grid {
                display: grid;
                grid-template-columns: repeat(3, minmax(0, 1fr));
                gap: 0.6rem;
            }
            @media (max-width: 680px) {
                .upload-steps-grid {
                    grid-template-columns: 1fr;
                    text-align: left;
                }
            }
            .upload-step-pill {
                background: #ffffff;
                border: 1px solid #d5e6f2;
                border-radius: 8px;
                padding: 0.45rem 0.65rem;
                font-size: 0.75rem;
                color: #334155;
                display: flex;
                align-items: center;
                gap: 0.45rem;
                line-height: 1.3;
            }
            .upload-step-pill .num {
                width: 20px;
                height: 20px;
                border-radius: 50%;
                background: var(--inen-blue-deep);
                color: #ffffff;
                font-size: 0.7rem;
                font-weight: 800;
                display: inline-flex;
                align-items: center;
                justify-content: center;
                flex-shrink: 0;
            }
            .btn-upload-pdf-uniform {
                background: var(--inen-blue-deep);
                color: #ffffff;
                border: none;
                border-radius: 9px;
                padding: 0.6rem 1.15rem;
                font-size: 0.82rem;
                font-weight: 700;
                display: inline-flex;
                align-items: center;
                justify-content: center;
                gap: 0.45rem;
                transition: all 0.18s;
                white-space: nowrap;
            }
            .btn-upload-pdf-uniform:hover {
                background: var(--inen-blue-mid);
                color: #ffffff;
            }
            .pdf-mini-preview-wrap {
                display: none;
                align-items: center;
                gap: 0.65rem;
                background: #ffffff;
                border: 1px solid #cbd5e1;
                border-radius: 9px;
                padding: 0.4rem 0.7rem;
            }
            .pdf-mini-thumb-box {
                width: 42px;
                height: 48px;
                border-radius: 6px;
                overflow: hidden;
                border: 1px solid #e2e8f0;
                background: #f1f5f9;
                flex-shrink: 0;
            }
            .pdf-mini-thumb-box iframe {
                width: 168px;
                height: 192px;
                transform: scale(0.25);
                transform-origin: top left;
                border: none;
                pointer-events: none;
            }
            .pdf-mini-meta {
                display: flex;
                flex-direction: column;
                gap: 0.12rem;
                text-align: left;
            }
            .pdf-mini-name {
                font-size: 0.75rem;
                font-weight: 700;
                color: #0f172a;
                max-width: 150px;
                white-space: nowrap;
                overflow: hidden;
                text-overflow: ellipsis;
            }
            .pdf-mini-status {
                font-size: 0.7rem;
                font-weight: 700;
                color: var(--inen-blue-mid);
                display: flex;
                align-items: center;
                gap: 0.25rem;
            }
            .pdf-mini-btns {
                display: flex;
                gap: 0.3rem;
                margin-top: 0.1rem;
            }

            /* Resumen Centrado y Equilibrado en el Paso 6 */
            .ficha-hero-compact {
                background: linear-gradient(135deg, #e6f4fb 0%, #f8fbfe 100%);
                border: 1px solid var(--inen-cyan);
                border-radius: 12px;
                padding: 1rem 1.25rem;
                display: flex;
                align-items: center;
                justify-content: center;
                gap: 1.2rem;
                margin-bottom: 1rem;
                flex-wrap: wrap;
            }
            .ficha-hero-photo-sm {
                width: 70px;
                height: 70px;
                border-radius: 12px;
                background: #ffffff;
                border: 2px solid var(--inen-blue-deep);
                display: flex;
                align-items: center;
                justify-content: center;
                overflow: hidden;
                flex-shrink: 0;
            }
            .ficha-hero-photo-sm img {
                width: 100%;
                height: 100%;
                object-fit: cover;
                display: none;
            }
            .ficha-hero-photo-sm i {
                font-size: 2rem;
                color: #94a3b8;
            }
            .ficha-hero-meta-col {
                flex: 1;
                min-width: 240px;
            }
            .ficha-hero-name-compact {
                font-size: 1.05rem;
                font-weight: 800;
                color: var(--inen-blue-deep);
                margin: 0;
            }
            .ficha-hero-cargo-badge {
                background: var(--inen-blue-deep);
                color: #ffffff;
                font-size: 0.72rem;
                font-weight: 700;
                padding: 0.2rem 0.65rem;
                border-radius: 999px;
            }
            .ficha-hero-chips-unified {
                display: flex;
                flex-wrap: wrap;
                gap: 0.45rem;
            }
            .ficha-micro-chip {
                background: #ffffff;
                border: 1px solid #cbd5e1;
                border-radius: 6px;
                padding: 0.18rem 0.55rem;
                font-size: 0.74rem;
                font-weight: 600;
                color: #334155;
                display: inline-flex;
                align-items: center;
                gap: 0.3rem;
            }
            .ficha-micro-chip i {
                color: var(--inen-blue-mid);
            }
            .ficha-summary-grid-2 {
                display: grid;
                grid-template-columns: repeat(2, minmax(0, 1fr));
                gap: 1rem;
            }
            @media (max-width: 767.98px) {
                .ficha-summary-grid-2 {
                    grid-template-columns: 1fr;
                }
            }
            .ficha-linear-summary-section {
                background: #f8fbfe;
                border: 1px solid #d5e6f2;
                border-radius: 11px;
                overflow: hidden;
            }
            .ficha-dense-header {
                background: #eaf4fb;
                padding: 0.55rem 1rem;
                font-size: 0.78rem;
                font-weight: 800;
                color: var(--inen-blue-deep);
                text-transform: uppercase;
                display: flex;
                align-items: center;
                gap: 0.45rem;
                border-bottom: 1px solid #d5e6f2;
            }
            .ficha-dense-table {
                padding: 0.75rem 1rem;
                display: flex;
                flex-direction: column;
                gap: 0.55rem;
            }
            .ficha-dense-row {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 0.75rem;
                padding-bottom: 0.45rem;
                border-bottom: 1px dashed #e2e8f0;
            }
            .ficha-dense-row:last-child {
                border-bottom: none;
                padding-bottom: 0;
            }
            .ficha-dense-row.full {
                grid-template-columns: 1fr;
            }
            .dense-label {
                font-size: 0.69rem;
                font-weight: 700;
                color: #64748b;
                text-transform: uppercase;
                display: block;
            }
            .dense-val {
                font-size: 0.82rem;
                font-weight: 700;
                color: #0f172a;
            }
            .ficha-doc-pill {
                display: inline-flex;
                align-items: center;
                gap: 0.35rem;
                padding: 0.25rem 0.65rem;
                border-radius: 6px;
                font-size: 0.75rem;
                font-weight: 700;
                text-decoration: none !important;
                background: #e6f4fb;
                color: var(--inen-blue-deep);
                border: 1px solid var(--inen-cyan);
            }

            /* Pie de Botones Anterior / Siguiente */
            .wizard-footer-bar {
                background: #f8fbfe;
                border-top: 1px solid #e2eef5;
                padding: 0.95rem 2.1rem;
                display: flex;
                align-items: center;
                justify-content: space-between;
                gap: 0.75rem;
            }
            @media (max-width: 640px) {
                .wizard-footer-bar {
                    padding: 0.8rem 1rem;
                }
            }
            .btn-wiz-nav {
                border-radius: 10px;
                padding: 0.58rem 1.3rem;
                font-size: 0.86rem;
                font-weight: 700;
                display: inline-flex;
                align-items: center;
                gap: 0.45rem;
                border: none;
                cursor: pointer;
                transition: all 0.2s;
            }
            .btn-wiz-prev {
                background: #e2e8f0;
                color: #334155;
            }
            .btn-wiz-prev:hover {
                background: #cbd5e1;
                color: #0f172a;
            }
            .btn-wiz-next {
                background: var(--inen-blue-deep);
                color: #ffffff;
                box-shadow: 0 4px 12px rgba(0, 73, 144, 0.22);
            }
            .btn-wiz-next:hover {
                background: var(--inen-blue-mid);
            }
            .btn-wiz-submit {
                background: var(--inen-blue-mid);
                color: #ffffff;
                box-shadow: 0 4px 14px rgba(0, 103, 177, 0.28);
            }
            .btn-wiz-submit:hover {
                background: var(--inen-blue-deep);
            }
        </style>
    </head>
    <body class="registro-screen">

        <!-- 1. ENCABEZADO INSTITUCIONAL SUPERIOR -->
        <header class="inen-top-header">
            <div class="inen-top-header-inner">
                <div class="reg-brand-left">
                    <div class="reg-logo-badge">
                        <img src="${pageContext.request.contextPath}/img/logo-inen.png" alt="Logo INEN" onerror="this.src='${pageContext.request.contextPath}/img/logo_inen_oficial.png'">
                    </div>
                    <div class="reg-brand-titles">
                        <h1>Registro de Personal<span class="hide-mob-title"> — Departamento de Enfermería</span></h1>
                        <p>Dpto. de Enfermería · SIGPE-INEN</p>
                    </div>
                </div>
                <a href="Controlador?accion=login" class="btn-volver-login">
                    <i class="bi bi-arrow-left"></i> <span>Volver<span class="txt-largo-login"> al Login</span></span>
                </a>
            </div>
        </header>

        <!-- 2. CONTENEDOR CENTRAL LINEAL -->
        <main class="linear-main-wrapper">

            <!-- BARRA DE SEGUIMIENTO PASO A PASO (Sin barra de scroll) -->
            <div class="linear-progress-card">
                <div class="stepper-track-row" id="wizardStepper">
                    <div class="step-indicator active" id="ind-step-1">
                        <span class="step-num">1</span> <span>Identificación</span>
                    </div>
                    <div class="step-indicator" id="ind-step-2">
                        <span class="step-num">2</span> <span>Contacto</span>
                    </div>
                    <div class="step-indicator" id="ind-step-3">
                        <span class="step-num">3</span> <span>Laboral</span>
                    </div>
                    <div class="step-indicator" id="ind-step-4">
                        <span class="step-num">4</span> <span>Formación</span>
                    </div>
                    <div class="step-indicator" id="ind-step-5">
                        <span class="step-num">5</span> <span>Colegiatura</span>
                    </div>
                    <div class="step-indicator" id="ind-step-6">
                        <span class="step-num">6</span> <span>Confirmación</span>
                    </div>
                </div>
                <div class="linear-bar-bg">
                    <div class="linear-bar-fill" id="linearProgressFill"></div>
                </div>
            </div>

            <% String errorMsg = (String) request.getAttribute("errorRegistro");
               if (errorMsg != null && !errorMsg.isEmpty()) { %>
            <div class="alert alert-danger mb-3 py-2 px-3 small fw-semibold border-0 rounded-3 d-flex align-items-center gap-2 shadow-sm">
                <i class="bi bi-exclamation-octagon-fill fs-6"></i>
                <span><%= errorMsg %></span>
            </div>
            <% } %>

            <!-- TARJETA CENTRAL DEL FORMULARIO -->
            <div class="linear-form-card">
                <div class="linear-card-accent"></div>

                <form action="Controlador" method="POST" enctype="multipart/form-data" id="formRegistro" onsubmit="return validarEnvioFinal()">
                    <input type="hidden" name="accion" value="guardarregistro">
                    <input type="hidden" name="txtFotoBase64" id="txtFotoBase64" value="">
                    <input type="hidden" name="txtFotoPerfil" id="txtFotoPerfil" value="default_nurse.png">
                    <input type="hidden" name="txtArchivoSunedu" id="txtArchivoSunedu" value="constancia_sunedu.pdf">
                    <input type="hidden" name="txtArchivoHabilitacion" id="txtArchivoHabilitacion" value="constancia_cep.pdf">
                    <input type="hidden" name="txtArchivoDni" id="txtArchivoDni" value="documento_identidad.pdf">
                    <input type="hidden" name="txtGradoAcademico" id="txtGradoAcademico" value="LICENCIADO">
                    <input type="hidden" name="txtCarrera" id="txtCarrera" value="ENFERMERÍA">
                    <input type="hidden" name="txtIdiomas" id="txtIdiomas" value="NINGUNO">

                    <div class="wizard-body-area">

                        <!-- =================================================================== -->
                        <!-- PASO 1: IDENTIFICACIÓN PERSONAL                                     -->
                        <!-- =================================================================== -->
                        <div class="wizard-step-pane active" id="step-1">
                            <div class="step-header-linear">
                                <h2><i class="bi bi-person-vcard-fill"></i> 1. Identificación Personal</h2>
                                <span class="step-tag">Paso 1 de 6</span>
                            </div>

                            <div id="bannerInfoDni" style="display:none; background:#e6f4fb; border:1px solid var(--inen-cyan); color:var(--inen-blue-deep); border-radius:10px; padding:0.55rem 0.9rem; font-size:0.8rem; font-weight:600; margin-bottom:1rem;"></div>

                            <div class="step1-balanced-grid">
                                <!-- Columna Izquierda Centrada: Fotografía -->
                                <div class="photo-card-centered">
                                    <div style="font-size:0.75rem; font-weight:800; color:var(--inen-blue-deep); text-transform:uppercase;">Foto de Perfil *</div>
                                    <div class="photo-square-frame" id="photoPreviewCircle" onclick="document.getElementById('fileFotoInput').click()" title="Subir fotografía">
                                        <div class="photo-square-placeholder" id="photoPlaceholder">
                                            <i class="bi bi-person-bounding-box"></i>
                                            <span>Seleccionar</span>
                                        </div>
                                        <img id="imgFotoPreview" src="" alt="Vista previa">
                                    </div>
                                    <div style="font-size:0.72rem; color:var(--inen-text-muted); font-weight:600;" id="lblEstadoFoto">Tamaño carnet</div>
                                    <input type="file" name="fileFoto" id="fileFotoInput" accept="image/*" class="d-none" onchange="procesarFotoSubida(this)">
                                    <div class="photo-square-actions">
                                        <button type="button" class="btn-photo-act primary" onclick="document.getElementById('fileFotoInput').click()">
                                            <i class="bi bi-upload"></i> Subir
                                        </button>
                                        <button type="button" class="btn-photo-act outline" onclick="abrirModalCamara()">
                                            <i class="bi bi-camera-fill"></i> Cámara
                                        </button>
                                    </div>
                                </div>

                                <!-- Columna Derecha: Grilla Simétrica de Datos Personales -->
                                <div class="linear-stack">
                                    <div class="linear-row-3">
                                        <div class="field-col">
                                            <label class="form-label-inst">Tipo de Documento *</label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-card-heading"></i>
                                                <select name="txtTipoDoc" id="txtTipoDoc" onchange="ajustarValidacionDocumento()">
                                                    <option value="DNI" selected>DNI</option>
                                                    <option value="CE">CARNÉ DE EXTRANJERÍA</option>
                                                    <option value="PTP">PTP / CPP</option>
                                                    <option value="PASAPORTE">PASAPORTE</option>
                                                </select>
                                            </div>
                                        </div>

                                        <div class="field-col">
                                            <label class="form-label-inst">
                                                <span>N° de Documento *</span>
                                                <span id="msgAlertaDni" style="display:none; font-size:0.7rem; font-weight:700;"></span>
                                            </label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-123"></i>
                                                <input type="text" name="txtDni" id="txtDni" placeholder="8 dígitos" required maxlength="8" oninput="validarInputDocumento(this)">
                                            </div>
                                        </div>

                                        <div class="field-col">
                                            <label class="form-label-inst">Fecha de Nacimiento *</label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-calendar-event"></i>
                                                <input type="date" name="txtFechaNac" id="txtFechaNac" required>
                                            </div>
                                        </div>
                                    </div>

                                    <div class="linear-row-2">
                                        <div class="field-col">
                                            <label class="form-label-inst">Apellidos Completos *</label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-person-badge"></i>
                                                <input type="text" name="txtApellidos" id="txtApellidos" placeholder="Apellido paterno y materno" required style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                            </div>
                                        </div>

                                        <div class="field-col">
                                            <label class="form-label-inst">Nombres Completos *</label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-person"></i>
                                                <input type="text" name="txtNombres" id="txtNombres" placeholder="Nombres completos" required style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                            </div>
                                        </div>
                                    </div>

                                    <div class="linear-row-3">
                                        <div class="field-col">
                                            <label class="form-label-inst">Género *</label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-gender-ambiguous"></i>
                                                <select name="txtSexo" id="txtSexo" required>
                                                    <option value="FEMENINO" selected>FEMENINO</option>
                                                    <option value="MASCULINO">MASCULINO</option>
                                                </select>
                                            </div>
                                        </div>

                                        <div class="field-col">
                                            <label class="form-label-inst">Estado Civil *</label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-people"></i>
                                                <select name="cboEstadoCivil" id="cboEstadoCivil" required>
                                                    <option value="SOLTERO(A)" selected>SOLTERO(A)</option>
                                                    <option value="CASADO(A)">CASADO(A)</option>
                                                    <option value="CONVIVIENTE">CONVIVIENTE</option>
                                                    <option value="DIVORCIADO(A)">DIVORCIADO(A)</option>
                                                    <option value="VIUDO(A)">VIUDO(A)</option>
                                                </select>
                                            </div>
                                        </div>

                                        <div class="field-col">
                                            <label class="form-label-inst">N° de Hijos *</label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-person-heart"></i>
                                                <input type="number" name="txtNumeroHijos" id="txtNumeroHijos" value="0" min="0" max="15" required>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- =================================================================== -->
                        <!-- PASO 2: CONTACTO Y DIRECCIÓN                                        -->
                        <!-- =================================================================== -->
                        <div class="wizard-step-pane" id="step-2">
                            <div class="step-header-linear">
                                <h2><i class="bi bi-geo-alt-fill"></i> 2. Contacto y Dirección</h2>
                                <span class="step-tag">Paso 2 de 6</span>
                            </div>

                            <div class="linear-stack">
                                <div class="linear-row-3">
                                    <div class="field-col">
                                        <label class="form-label-inst">N° de Celular Personal *</label>
                                        <div class="input-pill-box">
                                            <i class="bi bi-phone"></i>
                                            <input type="text" name="txtCelPersonal" id="txtCelPersonal" placeholder="9 dígitos" required maxlength="9" oninput="this.value = this.value.replace(/[^0-9]/g, '')">
                                        </div>
                                    </div>

                                    <div class="field-col">
                                        <label class="form-label-inst">N° de Celular de Emergencia *</label>
                                        <div class="input-pill-box">
                                            <i class="bi bi-telephone-plus"></i>
                                            <input type="text" name="txtCelEmergencia" id="txtCelEmergencia" placeholder="9 dígitos" required maxlength="9" oninput="this.value = this.value.replace(/[^0-9]/g, '')">
                                        </div>
                                    </div>

                                    <div class="field-col">
                                        <label class="form-label-inst">Correo Electrónico *</label>
                                        <div class="input-pill-box">
                                            <i class="bi bi-envelope"></i>
                                            <input type="email" name="txtCorreo" id="txtCorreo" placeholder="usuario@correo.com" required>
                                        </div>
                                    </div>
                                </div>

                                <div class="linear-row-2">
                                    <div class="field-col">
                                        <label class="form-label-inst">¿Cuenta con Celular Institucional?</label>
                                        <div class="radio-toggle-group">
                                            <label class="radio-toggle-btn selected" id="lblCelInstNo" onclick="cambiarTieneCelInst('NO')">
                                                <input type="radio" name="txtTieneCelInst" value="NO" checked>
                                                <i class="bi bi-x-circle"></i> No
                                            </label>
                                            <label class="radio-toggle-btn" id="lblCelInstSi" onclick="cambiarTieneCelInst('SI')">
                                                <input type="radio" name="txtTieneCelInst" value="SI">
                                                <i class="bi bi-check-circle-fill"></i> Sí
                                            </label>
                                        </div>
                                    </div>

                                    <div class="field-col">
                                        <label class="form-label-inst">N° de Celular Institucional</label>
                                        <div class="input-pill-box disabled-box" id="boxInputCelInst">
                                            <i class="bi bi-telephone-inbound"></i>
                                            <input type="text" name="txtCelInstitucional" id="txtCelInstitucional" value="NO TIENE" placeholder="NO TIENE" disabled maxlength="9" oninput="this.value = this.value.replace(/[^0-9]/g, '')">
                                        </div>
                                    </div>
                                </div>

                                <div class="linear-row-2">
                                    <div class="field-col">
                                        <label class="form-label-inst">Distrito de Residencia *</label>
                                        <div class="input-pill-box">
                                            <i class="bi bi-pin-map"></i>
                                            <select name="cboDistrito" id="cboDistrito" required onchange="evaluarDistritoSeleccionado()">
                                                <option value="ANCÓN">ANCÓN</option>
                                                <option value="ATE">ATE</option>
                                                <option value="BARRANCO">BARRANCO</option>
                                                <option value="BELLAVISTA">BELLAVISTA</option>
                                                <option value="BREÑA">BREÑA</option>
                                                <option value="CALLAO">CALLAO</option>
                                                <option value="CARABAYLLO">CARABAYLLO</option>
                                                <option value="CARMEN DE LA LEGUA">CARMEN DE LA LEGUA</option>
                                                <option value="CERCADO DE LIMA">CERCADO DE LIMA</option>
                                                <option value="CHACLACAYO">CHACLACAYO</option>
                                                <option value="CHORRILLOS">CHORRILLOS</option>
                                                <option value="CIENEGUILLA">CIENEGUILLA</option>
                                                <option value="COMAS">COMAS</option>
                                                <option value="EL AGUSTINO">EL AGUSTINO</option>
                                                <option value="INDEPENDENCIA">INDEPENDENCIA</option>
                                                <option value="JESÚS MARÍA">JESÚS MARÍA</option>
                                                <option value="LA MOLINA">LA MOLINA</option>
                                                <option value="LA PERLA">LA PERLA</option>
                                                <option value="LA PUNTA">LA PUNTA</option>
                                                <option value="LA VICTORIA">LA VICTORIA</option>
                                                <option value="LINCE">LINCE</option>
                                                <option value="LOS OLIVOS">LOS OLIVOS</option>
                                                <option value="LURIGANCHO-CHOSICA">LURIGANCHO-CHOSICA</option>
                                                <option value="LURÍN">LURÍN</option>
                                                <option value="MAGDALENA DEL MAR">MAGDALENA DEL MAR</option>
                                                <option value="MI PERÚ">MI PERÚ</option>
                                                <option value="MIRAFLORES">MIRAFLORES</option>
                                                <option value="PACHACÁMAC">PACHACÁMAC</option>
                                                <option value="PUCUSANA">PUCUSANA</option>
                                                <option value="PUEBLO LIBRE">PUEBLO LIBRE</option>
                                                <option value="PUENTE PIEDRA">PUENTE PIEDRA</option>
                                                <option value="PUNTA HERMOSA">PUNTA HERMOSA</option>
                                                <option value="PUNTA NEGRA">PUNTA NEGRA</option>
                                                <option value="RÍMAC">RÍMAC</option>
                                                <option value="SAN BARTOLO">SAN BARTOLO</option>
                                                <option value="SAN BORJA">SAN BORJA</option>
                                                <option value="SAN ISIDRO">SAN ISIDRO</option>
                                                <option value="SAN JUAN DE LURIGANCHO">SAN JUAN DE LURIGANCHO</option>
                                                <option value="SAN JUAN DE MIRAFLORES">SAN JUAN DE MIRAFLORES</option>
                                                <option value="SAN LUIS">SAN LUIS</option>
                                                <option value="SAN MARTÍN DE PORRES">SAN MARTÍN DE PORRES</option>
                                                <option value="SAN MIGUEL">SAN MIGUEL</option>
                                                <option value="SANTA ANITA">SANTA ANITA</option>
                                                <option value="SANTA MARÍA DEL MAR">SANTA MARÍA DEL MAR</option>
                                                <option value="SANTA ROSA">SANTA ROSA</option>
                                                <option value="SANTIAGO DE SURCO">SANTIAGO DE SURCO</option>
                                                <option value="SURQUILLO" selected>SURQUILLO</option>
                                                <option value="VENTANILLA">VENTANILLA</option>
                                                <option value="VILLA EL SALVADOR">VILLA EL SALVADOR</option>
                                                <option value="VILLA MARÍA DEL TRIUNFO">VILLA MARÍA DEL TRIUNFO</option>
                                                <option value="OTRO DISTRITO">OTRO DISTRITO</option>
                                            </select>
                                        </div>
                                    </div>

                                    <div class="field-col">
                                        <label class="form-label-inst">Dirección Actual Completa *</label>
                                        <div class="input-pill-box">
                                            <i class="bi bi-house-door"></i>
                                            <input type="text" name="txtDireccion" id="txtDireccion" placeholder="Av. / Jr. / Calle / N° / Interior" required style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                        </div>
                                    </div>
                                </div>

                                <div class="field-col" id="wrapOtroDistrito" style="display:none;">
                                    <label class="form-label-inst">Especifique Distrito y Provincia *</label>
                                    <div class="input-pill-box">
                                        <i class="bi bi-geo"></i>
                                        <input type="text" name="txtOtroDistrito" id="txtOtroDistrito" placeholder="Ingrese distrito y provincia" style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- =================================================================== -->
                        <!-- PASO 3: DATOS LABORALES                                             -->
                        <!-- =================================================================== -->
                        <div class="wizard-step-pane" id="step-3">
                            <div class="step-header-linear">
                                <h2><i class="bi bi-hospital-fill"></i> 3. Datos Laborales</h2>
                                <span class="step-tag">Paso 3 de 6</span>
                            </div>

                            <div class="linear-stack">
                                <!-- 1. Plaza o Cargo y Régimen -->
                                <div class="linear-row-2">
                                    <div class="field-col">
                                        <label class="form-label-inst">Plaza o Cargo *</label>
                                        <div class="input-pill-box">
                                            <i class="bi bi-award"></i>
                                            <select name="cboCargo" id="cboCargo" onchange="evaluarPlazaSeleccionada()">
                                                <optgroup label="1. LICENCIADO EN ENFERMERÍA">
                                                    <option value="ENFERMERA/O" selected>ENFERMERA/O</option>
                                                    <option value="ENFERMERA/O ESPECIALISTA">ENFERMERA/O ESPECIALISTA</option>
                                                </optgroup>
                                                <optgroup label="2. TÉCNICO EN ENFERMERÍA">
                                                    <option value="TECNICA/O EN ENFERMERIA">TÉCNICA/O EN ENFERMERÍA</option>
                                                    <option value="AUXILIAR ENFERMERA/O">AUXILIAR ENFERMERA/O</option>
                                                </optgroup>
                                                <optgroup label="3. PERSONAL ADMINISTRATIVO">
                                                    <option value="ASISTENTE ADMINISTRATIVA/O">ASISTENTE ADMINISTRATIVA/O</option>
                                                    <option value="AUXILIAR ADMINISTRATIVA/O">AUXILIAR ADMINISTRATIVA/O</option>
                                                    <option value="DIGITADOR/A">DIGITADOR/A</option>
                                                    <option value="SECRETARIA/O">SECRETARIA/O</option>
                                                    <option value="TECNICA/O EN ADMINISTRACION">TÉCNICA/O EN ADMINISTRACIÓN</option>
                                                </optgroup>
                                            </select>
                                        </div>
                                    </div>

                                    <div class="field-col">
                                        <label class="form-label-inst">Régimen Laboral *</label>
                                        <div class="input-pill-box">
                                            <i class="bi bi-file-earmark-medical"></i>
                                            <select name="cboRegimen" id="cboRegimen" onchange="evaluarRegimenLaboral()">
                                                <option value="CAS REGULAR" selected>CAS REGULAR</option>
                                                <option value="CAS INDETERMINADO">CAS INDETERMINADO</option>
                                                <option value="NOMBRADO (A)">NOMBRADO (A)</option>
                                                <option value="TERCERO" id="optRegimenTercero">TERCERO</option>
                                                <option value="DESTACADO (A)">DESTACADO (A)</option>
                                                <option value="CAS COVID 19">CAS COVID 19</option>
                                            </select>
                                        </div>
                                    </div>
                                </div>

                                <!-- 2. Código de Marcaje (4 dígitos) y Fecha de Ingreso -->
                                <div class="linear-row-2">
                                    <div class="field-col">
                                        <label class="form-label-inst">
                                            <span>Código de Marcaje (4 dígitos) <span id="astMarcaje">*</span></span>
                                        </label>
                                        <div class="input-pill-box" id="boxCodigoMarcaje">
                                            <i class="bi bi-fingerprint"></i>
                                            <input type="text" name="txtCodigoMarcaje" id="txtCodigoMarcaje" placeholder="4 dígitos (Ej: 1234)" maxlength="4" inputmode="numeric" oninput="this.value = this.value.replace(/[^0-9]/g, '').slice(0, 4)" onblur="normalizarMarcaje4Digitos(this)">
                                        </div>
                                    </div>

                                    <div class="field-col">
                                        <label class="form-label-inst">Fecha de Ingreso al INEN *</label>
                                        <div class="input-pill-box">
                                            <i class="bi bi-calendar-check"></i>
                                            <input type="date" name="txtFechaInicio" id="txtFechaInicio" required>
                                        </div>
                                    </div>
                                </div>

                                <!-- 2.B Convocatoria de Ingreso y Remuneración (solo visible en Personal Administrativo) -->
                                <div class="linear-row-2" id="rowConvocatoriaYSueldo">
                                    <div class="field-col" id="colNumeroConvocatoria">
                                        <label class="form-label-inst" id="lblNumeroConvocatoria">N° de Convocatoria CAS / Resolución</label>
                                        <div class="input-pill-box" id="boxNumeroConvocatoria">
                                            <i class="bi bi-journal-bookmark-fill"></i>
                                            <input type="text" name="txtNumeroConvocatoria" id="txtNumeroConvocatoria" placeholder="Ej: CAS N° 015-2025-INEN" maxlength="80" style="text-transform: uppercase;">
                                        </div>
                                    </div>

                                    <div class="field-col" id="colRemuneracionAdmin" style="display: none;">
                                        <label class="form-label-inst">Monto de Remuneración Mensual (S/) *</label>
                                        <div class="input-pill-box">
                                            <i class="bi bi-cash-coin"></i>
                                            <input type="number" step="0.01" min="0" name="txtRemuneracionAdmin" id="txtRemuneracionAdmin" placeholder="Ej: 2800.00" inputmode="decimal">
                                        </div>
                                    </div>
                                </div>

                                <!-- 3. Servicio Anterior -->
                                <div class="linear-row-2">
                                    <div class="field-col">
                                        <label class="form-label-inst">¿Laboró antes en otro servicio del INEN?</label>
                                        <div class="radio-toggle-group">
                                            <label class="radio-toggle-btn selected" id="lblLabNo" onclick="cambiarHistorialLaboral('NO')">
                                                <input type="radio" name="txtLaboroAnt" value="NO" checked>
                                                <i class="bi bi-x-circle"></i> No
                                            </label>
                                            <label class="radio-toggle-btn" id="lblLabSi" onclick="cambiarHistorialLaboral('SI')">
                                                <input type="radio" name="txtLaboroAnt" value="SI">
                                                <i class="bi bi-check-circle-fill"></i> Sí
                                            </label>
                                        </div>
                                    </div>

                                    <div class="field-col">
                                        <label class="form-label-inst">Servicio Anterior</label>
                                        <div class="input-pill-box disabled-box" id="boxServicioAnterior">
                                            <i class="bi bi-building"></i>
                                            <select name="txtServicioAnt" id="txtServicioAnt" disabled>
                                                <option value="PERSONAL NUEVO">PERSONAL NUEVO</option>
                                                <option value="ENF - PEDIATRIA">ENF - PEDIATRIA</option>
                                                <option value="ENF - 6TO OESTE">ENF - 6TO OESTE</option>
                                                <option value="ENF - 5TO OESTE">ENF - 5TO OESTE</option>
                                                <option value="ENF - 3RO OESTE">ENF - 3RO OESTE</option>
                                                <option value="ENF - 3RO ESTE">ENF - 3RO ESTE</option>
                                                <option value="ENF - 6TO ESTE">ENF - 6TO ESTE</option>
                                                <option value="ENF - 5TO ESTE">ENF - 5TO ESTE</option>
                                                <option value="ENF - 4TO ESTE">ENF - 4TO ESTE</option>
                                                <option value="ENF - EMERGENCIA">ENF - EMERGENCIA</option>
                                                <option value="ENF - UCI">ENF - UCI</option>
                                                <option value="ENF - UTI">ENF - UTI</option>
                                                <option value="ENF - 4TO PISO UCI QUIRURGICA">ENF - 4TO PISO UCI QUIRURGICA</option>
                                                <option value="ENF - UCI PEDIATRICA">ENF - UCI PEDIATRICA</option>
                                                <option value="ENF - CSR">ENF - CSR</option>
                                                <option value="ENF - 4TO PISO CIRUGIA AMBULATORIA">ENF - 4TO PISO CIRUGIA AMBULATORIA</option>
                                                <option value="ENF - 3ER PISO ENDOSCOPIA">ENF - 3ER PISO ENDOSCOPIA</option>
                                                <option value="ENF - PACU RECUPERACIÓN">ENF - PACU RECUPERACIÓN</option>
                                                <option value="ENF - SALA DE OPERACIONES">ENF - SALA DE OPERACIONES</option>
                                                <option value="ENF - CARDIOLOGÍA">ENF - CARDIOLOGÍA</option>
                                                <option value="ENF - CONSULTORIOS EXTERNOS">ENF - CONSULTORIOS EXTERNOS</option>
                                                <option value="ENF - USNMO">ENF - USNMO</option>
                                                <option value="ENF - 5TO PISO HIDRATACION">ENF - 5TO PISO HIDRATACION</option>
                                                <option value="ENF - SOT MEDICINA NUCLEAR">ENF - SOT MEDICINA NUCLEAR</option>
                                                <option value="ENF - 2DO PISO PREVENCION">ENF - 2DO PISO PREVENCION</option>
                                                <option value="ENF - PROC. ESP. ADULTO">ENF - PROC. ESP. ADULTO</option>
                                                <option value="ENF - PROC. ESP. PEDIATRICO">ENF - PROC. ESP. PEDIATRICO</option>
                                                <option value="ENF - 8VO PISO QT AMB PEDIATRICO">ENF - 8VO PISO QT AMB PEDIATRICO</option>
                                                <option value="ENF - 7MO PISO QT AMB ADULTO">ENF - 7MO PISO QT AMB ADULTO</option>
                                                <option value="ENF - 6TO PISO QT AMB ADULTO">ENF - 6TO PISO QT AMB ADULTO</option>
                                                <option value="ENF - RADIODIAGNOSTICO">ENF - RADIODIAGNOSTICO</option>
                                                <option value="ENF - RADIOTERAPIA">ENF - RADIOTERAPIA</option>
                                                <option value="ENF - 1ER PISO MED PALIATIVO Y TTO DE DOLOR">ENF - 1ER PISO MED PALIATIVO Y TTO DE DOLOR</option>
                                                <option value="ENF - 5TO PISO TRANSFUSION SANGUINEA">ENF - 5TO PISO TRANSFUSION SANGUINEA</option>
                                                <option value="ENF - INMUNIZACIÓN VACUNATORIO">ENF - INMUNIZACIÓN VACUNATORIO</option>
                                                <option value="ENFERMERIA">ENFERMERIA</option>
                                                <option value="ENF - RETEN">ENF - RETEN</option>
                                            </select>
                                        </div>
                                    </div>
                                </div>

                                <!-- 4. Tallas de Uniforme -->
                                <div class="linear-row-2">
                                    <div class="field-col">
                                        <label class="form-label-inst">Talla de Chaqueta *</label>
                                        <div class="input-pill-box">
                                            <i class="bi bi-person-bounding-box"></i>
                                            <select name="cboTallaChaqueta" id="cboTallaChaqueta" required>
                                                <option value="XS">TALLA XS (EXTRA SMALL)</option>
                                                <option value="S">TALLA S (SMALL)</option>
                                                <option value="M" selected>TALLA M (MEDIUM)</option>
                                                <option value="L">TALLA L (LARGE)</option>
                                                <option value="XL">TALLA XL (EXTRA LARGE)</option>
                                                <option value="XXL">TALLA XXL</option>
                                            </select>
                                        </div>
                                    </div>

                                    <div class="field-col">
                                        <label class="form-label-inst">Talla de Pantalón *</label>
                                        <div class="input-pill-box">
                                            <i class="bi bi-arrows-vertical"></i>
                                            <select name="cboTallaPantalon" id="cboTallaPantalon" required>
                                                <option value="26">TALLA 26</option>
                                                <option value="28">TALLA 28</option>
                                                <option value="30" selected>TALLA 30</option>
                                                <option value="32">TALLA 32</option>
                                                <option value="34">TALLA 34</option>
                                                <option value="36">TALLA 36</option>
                                                <option value="38">TALLA 38</option>
                                                <option value="40">TALLA 40</option>
                                                <option value="42">TALLA 42</option>
                                            </select>
                                        </div>
                                    </div>
                                </div>

                                <!-- 5. Casillero (Locker) -->
                                <div class="linear-row-2">
                                    <div class="field-col">
                                        <label class="form-label-inst">¿Cuenta con Casillero (Locker) en INEN?</label>
                                        <div class="radio-toggle-group">
                                            <label class="radio-toggle-btn selected" id="lblLockerNo" onclick="cambiarTieneLocker('NO')">
                                                <input type="radio" name="txtTieneLocker" value="NO" checked>
                                                <i class="bi bi-x-circle"></i> No
                                            </label>
                                            <label class="radio-toggle-btn" id="lblLockerSi" onclick="cambiarTieneLocker('SI')">
                                                <input type="radio" name="txtTieneLocker" value="SI">
                                                <i class="bi bi-check-circle-fill"></i> Sí
                                            </label>
                                        </div>
                                    </div>

                                    <div class="field-col">
                                        <label class="form-label-inst">N° de Casillero (Locker)</label>
                                        <div class="input-pill-box disabled-box" id="boxNumeroLocker">
                                            <i class="bi bi-safe2"></i>
                                            <input type="text" name="txtNumeroLocker" id="txtNumeroLocker" value="NO TIENE" placeholder="NO TIENE" disabled style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                        </div>
                                    </div>
                                </div>

                                <div class="linear-row-2" id="rowExtraLocker" style="display:none;">
                                    <div class="field-col">
                                        <label class="form-label-inst">Condición del Locker *</label>
                                        <div class="input-pill-box">
                                            <i class="bi bi-key"></i>
                                            <select name="cboCondicionLocker" id="cboCondicionLocker">
                                                <option value="USO INDIVIDUAL" selected>USO INDIVIDUAL</option>
                                                <option value="USO COMPARTIDO">USO COMPARTIDO</option>
                                            </select>
                                        </div>
                                    </div>

                                    <div class="field-col">
                                        <label class="form-label-inst">Ubicación del Locker *</label>
                                        <div class="input-pill-box">
                                            <i class="bi bi-geo-alt"></i>
                                            <select name="cboUbicacionLocker" id="cboUbicacionLocker">
                                                <option value="VESTIDOR PISO 1" selected>VESTIDOR PISO 1</option>
                                                <option value="VESTIDOR PISO 2">VESTIDOR PISO 2</option>
                                                <option value="VESTIDOR PISO 3">VESTIDOR PISO 3</option>
                                                <option value="SOTANO">SÓTANO</option>
                                                <option value="ENFERMERIA - SERVICIO">ENFERMERÍA - SERVICIO</option>
                                            </select>
                                        </div>
                                    </div>
                                </div>

                                <!-- 6. Condición de Salud / Riesgo -->
                                <div class="linear-row-2">
                                    <div class="field-col">
                                        <label class="form-label-inst">¿Presenta Condición de Riesgo / Salud?</label>
                                        <div class="radio-toggle-group">
                                            <label class="radio-toggle-btn selected" id="lblRiesgoNo" onclick="cambiarPersonalRiesgo('NO')">
                                                <input type="radio" name="txtEsPersonalRiesgo" value="NO" checked>
                                                <i class="bi bi-x-circle"></i> No
                                            </label>
                                            <label class="radio-toggle-btn" id="lblRiesgoSi" onclick="cambiarPersonalRiesgo('SI')">
                                                <input type="radio" name="txtEsPersonalRiesgo" value="SI">
                                                <i class="bi bi-check-circle-fill"></i> Sí
                                            </label>
                                        </div>
                                    </div>

                                    <div class="field-col">
                                        <label class="form-label-inst">Diagnóstico / Comorbilidad</label>
                                        <div class="input-pill-box disabled-box" id="boxDiagComorbilidad">
                                            <i class="bi bi-shield-plus"></i>
                                            <select name="cboDiagnosticoComorbilidad" id="cboDiagnosticoComorbilidad" disabled onchange="evaluarOtraComorbilidad()">
                                                <option value="NINGUNO" id="optSinComorbilidad" selected>SIN FACTOR DE RIESGO</option>
                                                <option value="HIPERTENSIÓN ARTERIAL">HIPERTENSIÓN ARTERIAL</option>
                                                <option value="DIABETES MELLITUS">DIABETES MELLITUS</option>
                                                <option value="ASMA / ENFERMEDAD PULMONAR">ASMA / ENFERMEDAD PULMONAR</option>
                                                <option value="OBESIDAD">OBESIDAD (IMC >= 30)</option>
                                                <option value="GESTANTE">GESTANTE</option>
                                                <option value="MAYOR DE 65 AÑOS">MAYOR DE 65 AÑOS</option>
                                                <option value="INMUNODEPRIMIDO / ANTECEDENTE ONCOLÓGICO">INMUNODEPRIMIDO / ANTECEDENTE ONCOLÓGICO</option>
                                                <option value="INSUFICIENCIA RENAL">INSUFICIENCIA RENAL</option>
                                                <option value="OTRO">OTRO DIAGNÓSTICO</option>
                                            </select>
                                        </div>
                                    </div>
                                </div>

                                <div class="field-col" id="colOtraComorbilidad" style="display:none;">
                                    <label class="form-label-inst">Especifique Diagnóstico *</label>
                                    <div class="input-pill-box">
                                        <i class="bi bi-pencil-square"></i>
                                        <input type="text" name="txtOtraComorbilidad" id="txtOtraComorbilidad" placeholder="Detalle comorbilidad" style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- =================================================================== -->
                        <!-- PASO 4: FORMACIÓN ACADÉMICA                                         -->
                        <!-- =================================================================== -->
                        <div class="wizard-step-pane" id="step-4">
                            <div class="step-header-linear">
                                <h2><i class="bi bi-mortarboard-fill"></i> 4. Formación Académica</h2>
                                <span class="step-tag">Paso 4 de 6</span>
                            </div>

                            <input type="file" name="fileSunedu" id="fileSuneduInput" accept="application/pdf,image/png,image/jpeg,image/webp" class="d-none" onchange="seleccionarPdfAdjunto(this, 'SUNEDU')">

                            <div class="linear-stack">

                                <!-- MODO A: LICENCIADO EN ENFERMERÍA -->
                                <div id="bloqueFormacionLicenciado" class="linear-stack">
                                    <!-- 1. Grado y Carrera -->
                                    <div class="linear-row-2">
                                        <div class="field-col">
                                            <label class="form-label-inst">Grado Académico</label>
                                            <div class="input-pill-box disabled-box">
                                                <i class="bi bi-mortarboard-fill"></i>
                                                <input type="text" id="txtGradoVistaLic" value="LICENCIADO EN ENFERMERÍA" readonly>
                                            </div>
                                        </div>
                                        <div class="field-col">
                                            <label class="form-label-inst">Carrera Profesional</label>
                                            <div class="input-pill-box disabled-box">
                                                <i class="bi bi-heart-pulse-fill"></i>
                                                <input type="text" id="txtCarreraVistaLic" value="ENFERMERÍA" readonly>
                                            </div>
                                        </div>
                                    </div>

                                    <!-- 2. Especialidades en Enfermería (Distribución Simétrica) -->
                                    <div class="modular-option-card" id="cardModuloEspecialidad">
                                        <div class="modular-card-top">
                                            <div class="modular-card-title">
                                                <i class="bi bi-award-fill"></i>
                                                <span>¿Cuenta con Segunda Especialidad en Enfermería?</span>
                                                <span class="badge ms-1 px-2 py-0" id="badgeEspObligatoria" style="display:none; font-size:0.68rem; background:#e6f4fb; color:var(--inen-blue-deep); border:1px solid var(--inen-cyan);">Obligatorio Especialista</span>
                                            </div>
                                            <div class="d-flex align-items-center gap-2">
                                                <input type="hidden" name="txtTieneEsp2" id="txtTieneEsp2" value="NO">
                                                <button type="button" id="btnShowEsp2" class="btn btn-sm py-1 px-2 fw-bold" style="display:none; font-size:0.74rem; background:#e6f4fb; color:var(--inen-blue-deep); border:1px solid var(--inen-cyan); border-radius:7px;" onclick="mostrarSegundaEspecialidad(true)">
                                                    <i class="bi bi-plus-lg"></i> Añadir 2da Especialidad
                                                </button>
                                                <div class="header-toggle-pills">
                                                    <label class="header-pill-opt selected" id="lblEspNo" onclick="cambiarTieneEspecialidad('NO')">
                                                        <input type="radio" name="txtTieneEsp" value="NO" checked> No
                                                    </label>
                                                    <label class="header-pill-opt" id="lblEspSi" onclick="cambiarTieneEspecialidad('SI')">
                                                        <input type="radio" name="txtTieneEsp" value="SI"> Sí
                                                    </label>
                                                </div>
                                            </div>
                                        </div>

                                        <div class="modular-card-body" id="bodyCamposEspecialidad" style="display:none;">
                                            <!-- Especialidad 1 en grilla 3 columnas bien proporcionada -->
                                            <div class="linear-row-esp">
                                                <div class="field-col">
                                                    <label class="form-label-inst">Mención de Especialidad 1 *</label>
                                                    <div class="input-pill-box">
                                                        <i class="bi bi-journal-medical"></i>
                                                        <select name="txtEsp1" id="txtEsp1" onchange="evaluarOtraEspecialidad(1)">
                                                            <option value="ENFERMERÍA ONCOLÓGICA" selected>ENFERMERÍA ONCOLÓGICA</option>
                                                            <option value="ENFERMERÍA EN CUIDADOS INTENSIVOS (UCI)">ENFERMERÍA EN CUIDADOS INTENSIVOS (UCI)</option>
                                                            <option value="ENFERMERÍA EN EMERGENCIAS Y DESASTRES">ENFERMERÍA EN EMERGENCIAS Y DESASTRES</option>
                                                            <option value="ENFERMERÍA EN CENTRO QUIRÚRGICO">ENFERMERÍA EN CENTRO QUIRÚRGICO</option>
                                                            <option value="ENFERMERÍA EN PEDIATRÍA">ENFERMERÍA EN PEDIATRÍA</option>
                                                            <option value="ENFERMERÍA EN NEONATOLOGÍA">ENFERMERÍA EN NEONATOLOGÍA</option>
                                                            <option value="ENFERMERÍA EN CUIDADOS INTENSIVOS PEDIÁTRICOS">ENFERMERÍA EN CUIDADOS INTENSIVOS PEDIÁTRICOS</option>
                                                            <option value="ENFERMERÍA EN CARDIOLOGÍA Y CARDIOVASCULAR">ENFERMERÍA EN CARDIOLOGÍA Y CARDIOVASCULAR</option>
                                                            <option value="ENFERMERÍA EN NEFROLOGÍA Y UROLOGÍA">ENFERMERÍA EN NEFROLOGÍA Y UROLOGÍA</option>
                                                            <option value="ENFERMERÍA EN GERIATRÍA Y GERONTOLOGÍA">ENFERMERÍA EN GERIATRÍA Y GERONTOLOGÍA</option>
                                                            <option value="ENFERMERÍA EN SALUD MENTAL Y PSIQUIATRÍA">ENFERMERÍA EN SALUD MENTAL Y PSIQUIATRÍA</option>
                                                            <option value="ENFERMERÍA EN SALUD PÚBLICA Y COMUNITARIA">ENFERMERÍA EN SALUD PÚBLICA Y COMUNITARIA</option>
                                                            <option value="ENFERMERÍA EN ADMINISTRACIÓN Y GESTIÓN">ENFERMERÍA EN ADMINISTRACIÓN Y GESTIÓN</option>
                                                            <option value="ENFERMERÍA EN CENTRAL DE ESTERILIZACIÓN">ENFERMERÍA EN CENTRAL DE ESTERILIZACIÓN</option>
                                                            <option value="ENFERMERÍA EN GASTROENTEROLOGÍA Y ENDOSCOPÍA">ENFERMERÍA EN GASTROENTEROLOGÍA Y ENDOSCOPÍA</option>
                                                            <option value="ENFERMERÍA EN CUIDADOS PALIATIVOS Y MANEJO DEL DOLOR">ENFERMERÍA EN CUIDADOS PALIATIVOS Y MANEJO DEL DOLOR</option>
                                                            <option value="OTRA ESPECIALIDAD">OTRA ESPECIALIDAD</option>
                                                        </select>
                                                    </div>
                                                </div>

                                                <div class="field-col">
                                                    <label class="form-label-inst">Condición *</label>
                                                    <div class="input-pill-box">
                                                        <i class="bi bi-check2-square"></i>
                                                        <select name="cboEstadoEsp1" id="cboEstadoEsp1" onchange="ajustarCondicionEsp1()">
                                                            <option value="REGISTRADO EN EL CEP" selected>REGISTRADO EN EL CEP</option>
                                                            <option value="TITULADA/O (RNE EN TRAMITE)">TITULADA/O</option>
                                                            <option value="EGRESADA/O">EGRESADA/O</option>
                                                            <option value="ESTUDIANTE">ESTUDIANTE</option>
                                                        </select>
                                                    </div>
                                                </div>

                                                <div class="field-col" id="colRneEsp1">
                                                    <label class="form-label-inst">N° de RNE *</label>
                                                    <div class="input-pill-box">
                                                        <i class="bi bi-hash"></i>
                                                        <input type="text" name="txtRneEsp1" id="txtRneEsp1" placeholder="Ingrese RNE" maxlength="10">
                                                    </div>
                                                </div>

                                                <div class="field-col" id="colTramiteEsp1" style="display:none;">
                                                    <label class="form-label-inst">Trámite CEP *</label>
                                                    <div class="input-pill-box">
                                                        <i class="bi bi-hourglass-split"></i>
                                                        <select name="cboTramiteEsp1" id="cboTramiteEsp1">
                                                            <option value="EN TRAMITE DEL N° REGISTRO EN EL CEP">EN TRÁMITE</option>
                                                            <option value="PENDIENTE DE TRAMITE">PENDIENTE DE TRÁMITE</option>
                                                        </select>
                                                    </div>
                                                </div>

                                                <div class="field-col" id="colCicloEsp1" style="display:none;">
                                                    <label class="form-label-inst">Ciclo Actual *</label>
                                                    <div class="input-pill-box">
                                                        <i class="bi bi-clock-history"></i>
                                                        <select name="txtCicloEsp1" id="txtCicloEsp1">
                                                            <option value="I CICLO">I CICLO</option>
                                                            <option value="II CICLO">II CICLO</option>
                                                            <option value="III CICLO">III CICLO</option>
                                                            <option value="IV CICLO">IV CICLO</option>
                                                            <option value="V CICLO">V CICLO</option>
                                                            <option value="VI CICLO">VI CICLO</option>
                                                        </select>
                                                    </div>
                                                </div>
                                            </div>

                                            <div class="field-col mt-2" id="wrapEsp1Otra" style="display:none;">
                                                <label class="form-label-inst">Especifique Nombre de Especialidad 1 *</label>
                                                <div class="input-pill-box">
                                                    <i class="bi bi-pencil-square"></i>
                                                    <input type="text" name="txtEsp1Otra" id="txtEsp1Otra" placeholder="Ingrese especialidad" style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                                </div>
                                            </div>

                                            <!-- Especialidad 2 (Idéntica distribución simétrica de 3 columnas) -->
                                            <div id="boxEspecialidad2" style="display:none; margin-top:0.9rem; padding-top:0.9rem; border-top:1px dashed #cbd5e1;">
                                                <div class="d-flex align-items-center justify-content-between mb-2">
                                                    <span style="font-size:0.78rem; font-weight:800; color:var(--inen-blue-deep);"><i class="bi bi-2-square-fill me-1"></i>Segunda Especialidad Adicional</span>
                                                    <button type="button" class="btn btn-sm btn-outline-danger py-0 px-2 fw-bold" style="font-size:0.72rem; border-radius:6px;" onclick="mostrarSegundaEspecialidad(false)">
                                                        <i class="bi bi-trash3"></i> Quitar
                                                    </button>
                                                </div>
                                                <div class="linear-row-esp">
                                                    <div class="field-col">
                                                        <label class="form-label-inst">Mención de Especialidad 2 *</label>
                                                        <div class="input-pill-box">
                                                            <i class="bi bi-journal-medical"></i>
                                                            <select name="txtEsp2" id="txtEsp2" onchange="evaluarOtraEspecialidad(2)">
                                                                <option value="ENFERMERÍA ONCOLÓGICA" selected>ENFERMERÍA ONCOLÓGICA</option>
                                                                <option value="ENFERMERÍA EN CUIDADOS INTENSIVOS (UCI)">ENFERMERÍA EN CUIDADOS INTENSIVOS (UCI)</option>
                                                                <option value="ENFERMERÍA EN EMERGENCIAS Y DESASTRES">ENFERMERÍA EN EMERGENCIAS Y DESASTRES</option>
                                                                <option value="ENFERMERÍA EN CENTRO QUIRÚRGICO">ENFERMERÍA EN CENTRO QUIRÚRGICO</option>
                                                                <option value="ENFERMERÍA EN PEDIATRÍA">ENFERMERÍA EN PEDIATRÍA</option>
                                                                <option value="ENFERMERÍA EN NEONATOLOGÍA">ENFERMERÍA EN NEONATOLOGÍA</option>
                                                                <option value="ENFERMERÍA EN CUIDADOS INTENSIVOS PEDIÁTRICOS">ENFERMERÍA EN CUIDADOS INTENSIVOS PEDIÁTRICOS</option>
                                                                <option value="ENFERMERÍA EN CARDIOLOGÍA Y CARDIOVASCULAR">ENFERMERÍA EN CARDIOLOGÍA Y CARDIOVASCULAR</option>
                                                                <option value="ENFERMERÍA EN NEFROLOGÍA Y UROLOGÍA">ENFERMERÍA EN NEFROLOGÍA Y UROLOGÍA</option>
                                                                <option value="ENFERMERÍA EN GERIATRÍA Y GERONTOLOGÍA">ENFERMERÍA EN GERIATRÍA Y GERONTOLOGÍA</option>
                                                                <option value="ENFERMERÍA EN SALUD MENTAL Y PSIQUIATRÍA">ENFERMERÍA EN SALUD MENTAL Y PSIQUIATRÍA</option>
                                                                <option value="ENFERMERÍA EN SALUD PÚBLICA Y COMUNITARIA">ENFERMERÍA EN SALUD PÚBLICA Y COMUNITARIA</option>
                                                                <option value="ENFERMERÍA EN ADMINISTRACIÓN Y GESTIÓN">ENFERMERÍA EN ADMINISTRACIÓN Y GESTIÓN</option>
                                                                <option value="ENFERMERÍA EN CENTRAL DE ESTERILIZACIÓN">ENFERMERÍA EN CENTRAL DE ESTERILIZACIÓN</option>
                                                                <option value="ENFERMERÍA EN GASTROENTEROLOGÍA Y ENDOSCOPÍA">ENFERMERÍA EN GASTROENTEROLOGÍA Y ENDOSCOPÍA</option>
                                                                <option value="ENFERMERÍA EN CUIDADOS PALIATIVOS Y MANEJO DEL DOLOR">ENFERMERÍA EN CUIDADOS PALIATIVOS Y MANEJO DEL DOLOR</option>
                                                                <option value="OTRA ESPECIALIDAD">OTRA ESPECIALIDAD</option>
                                                            </select>
                                                        </div>
                                                    </div>
                                                    <div class="field-col">
                                                        <label class="form-label-inst">Condición *</label>
                                                        <div class="input-pill-box">
                                                            <i class="bi bi-check2-square"></i>
                                                            <select name="cboEstadoEsp2" id="cboEstadoEsp2" onchange="ajustarCondicionEsp2()">
                                                                <option value="REGISTRADO EN EL CEP" selected>REGISTRADO EN EL CEP</option>
                                                                <option value="TITULADA/O (RNE EN TRAMITE)">TITULADA/O</option>
                                                                <option value="EGRESADA/O">EGRESADA/O</option>
                                                                <option value="ESTUDIANTE">ESTUDIANTE</option>
                                                            </select>
                                                        </div>
                                                    </div>
                                                    <div class="field-col" id="colRneEsp2">
                                                        <label class="form-label-inst">N° de RNE *</label>
                                                        <div class="input-pill-box">
                                                            <i class="bi bi-hash"></i>
                                                            <input type="text" name="txtRneEsp2" id="txtRneEsp2" placeholder="Ingrese RNE" maxlength="10">
                                                        </div>
                                                    </div>
                                                    <div class="field-col" id="colTramiteEsp2" style="display:none;">
                                                        <label class="form-label-inst">Trámite CEP *</label>
                                                        <div class="input-pill-box">
                                                            <i class="bi bi-hourglass-split"></i>
                                                            <select name="cboTramiteEsp2" id="cboTramiteEsp2">
                                                                <option value="EN TRAMITE DEL N° REGISTRO EN EL CEP">EN TRÁMITE</option>
                                                                <option value="PENDIENTE DE TRAMITE">PENDIENTE DE TRÁMITE</option>
                                                            </select>
                                                        </div>
                                                    </div>
                                                    <div class="field-col" id="colCicloEsp2" style="display:none;">
                                                        <label class="form-label-inst">Ciclo Actual *</label>
                                                        <div class="input-pill-box">
                                                            <i class="bi bi-clock-history"></i>
                                                            <select name="txtCicloEsp2" id="txtCicloEsp2">
                                                                <option value="I CICLO">I CICLO</option>
                                                                <option value="II CICLO">II CICLO</option>
                                                                <option value="III CICLO">III CICLO</option>
                                                                <option value="IV CICLO">IV CICLO</option>
                                                                <option value="V CICLO">V CICLO</option>
                                                                <option value="VI CICLO">VI CICLO</option>
                                                            </select>
                                                        </div>
                                                    </div>
                                                </div>
                                                <div class="field-col mt-2" id="wrapEsp2Otra" style="display:none;">
                                                    <label class="form-label-inst">Especifique Nombre de Especialidad 2 *</label>
                                                    <div class="input-pill-box">
                                                        <i class="bi bi-pencil-square"></i>
                                                        <input type="text" name="txtEsp2Otra" id="txtEsp2Otra" placeholder="Ingrese especialidad" style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </div>

                                    <!-- 3. Maestría y Doctorado (2 Tarjetas Simétricas Lado a Lado) -->
                                    <div class="linear-row-2">
                                        <!-- Tarjeta Maestría -->
                                        <div class="modular-option-card" id="cardModuloMaestria">
                                            <div class="modular-card-top">
                                                <div class="modular-card-title">
                                                    <i class="bi bi-journal-bookmark-fill"></i>
                                                    <span>¿Cuenta con Maestría?</span>
                                                </div>
                                                <div class="header-toggle-pills">
                                                    <label class="header-pill-opt selected" id="lblMaesNo" onclick="cambiarPosgrado('MAESTRIA', 'NO')">
                                                        <input type="radio" name="txtTieneMaestria" value="NO" checked> No
                                                    </label>
                                                    <label class="header-pill-opt" id="lblMaesSi" onclick="cambiarPosgrado('MAESTRIA', 'SI')">
                                                        <input type="radio" name="txtTieneMaestria" value="SI"> Sí
                                                    </label>
                                                </div>
                                            </div>
                                            <div class="modular-card-body" id="bodyCamposMaestria" style="display:none;">
                                                <div class="field-col mb-2">
                                                    <label class="form-label-inst">Mención de la Maestría *</label>
                                                    <div class="input-pill-box">
                                                        <i class="bi bi-book-half"></i>
                                                        <input type="text" name="txtMencionMaestria" id="txtMencionMaestria" placeholder="Ej: GESTIÓN DE LOS SERVICIOS DE LA SALUD" style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                                    </div>
                                                </div>
                                                <div class="field-col">
                                                    <label class="form-label-inst">Condición *</label>
                                                    <div class="input-pill-box">
                                                        <i class="bi bi-check2-square"></i>
                                                        <select name="cboEstadoMaestria" id="cboEstadoMaestria">
                                                            <option value="EGRESADA/O" selected>EGRESADA/O</option>
                                                            <option value="TITULADA/O">TITULADA/O</option>
                                                            <option value="ESTUDIANTE">ESTUDIANTE</option>
                                                        </select>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>

                                        <!-- Tarjeta Doctorado -->
                                        <div class="modular-option-card" id="cardModuloDoctorado">
                                            <div class="modular-card-top">
                                                <div class="modular-card-title">
                                                    <i class="bi bi-mortarboard-fill"></i>
                                                    <span>¿Cuenta con Doctorado?</span>
                                                </div>
                                                <div class="header-toggle-pills">
                                                    <label class="header-pill-opt selected" id="lblDocNo" onclick="cambiarPosgrado('DOCTORADO', 'NO')">
                                                        <input type="radio" name="txtTieneDoctorado" value="NO" checked> No
                                                    </label>
                                                    <label class="header-pill-opt" id="lblDocSi" onclick="cambiarPosgrado('DOCTORADO', 'SI')">
                                                        <input type="radio" name="txtTieneDoctorado" value="SI"> Sí
                                                    </label>
                                                </div>
                                            </div>
                                            <div class="modular-card-body" id="bodyCamposDoctorado" style="display:none;">
                                                <div class="field-col mb-2">
                                                    <label class="form-label-inst">Mención del Doctorado *</label>
                                                    <div class="input-pill-box">
                                                        <i class="bi bi-mortarboard"></i>
                                                        <input type="text" name="txtMencionDoctorado" id="txtMencionDoctorado" placeholder="Ej: CIENCIAS DE LA SALUD" style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                                    </div>
                                                </div>
                                                <div class="field-col">
                                                    <label class="form-label-inst">Condición *</label>
                                                    <div class="input-pill-box">
                                                        <i class="bi bi-check2-square"></i>
                                                        <select name="cboEstadoDoctorado" id="cboEstadoDoctorado">
                                                            <option value="EGRESADA/O" selected>EGRESADA/O</option>
                                                            <option value="TITULADA/O">TITULADA/O</option>
                                                            <option value="ESTUDIANTE">ESTUDIANTE</option>
                                                        </select>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <!-- MODO B: PERSONAL ADMINISTRATIVO (3 Columnas Simétricas: Nivel, Carrera y Universidad) -->
                                <div id="bloqueFormacionAdmin" class="linear-stack" style="display:none;">
                                    <div class="linear-row-3">
                                        <div class="field-col">
                                            <label class="form-label-inst">Nivel de Instrucción *</label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-mortarboard"></i>
                                                <select id="cboGradoAdmin" onchange="sincronizarFormacionAdmin()">
                                                    <option value="SECUNDARIA COMPLETA">SECUNDARIA COMPLETA</option>
                                                    <option value="ESTUDIANTE TECNICO">ESTUDIANTE TÉCNICO</option>
                                                    <option value="ESTUDIANTE UNIVERSITARIO">ESTUDIANTE UNIVERSITARIO</option>
                                                    <option value="TECNICO TITULADO">TÉCNICO TITULADO</option>
                                                    <option value="EGRESADO UNIVERSITARIO">EGRESADO UNIVERSITARIO</option>
                                                    <option value="BACHILLER" selected>BACHILLER</option>
                                                    <option value="LICENCIADO">LICENCIADO / TITULADO</option>
                                                </select>
                                            </div>
                                        </div>

                                        <div class="field-col">
                                            <label class="form-label-inst" id="lblCarreraAdmin">Carrera Profesional o Técnica *</label>
                                            <div class="input-pill-box" id="boxCarreraAdmin">
                                                <i class="bi bi-briefcase"></i>
                                                <select id="cboCarreraAdmin" onchange="sincronizarFormacionAdmin()">
                                                    <option value="NO APLICA" id="optSinCarreraAdmin" style="display:none;">NO APLICA</option>
                                                    <option value="ADMINISTRACIÓN" selected>ADMINISTRACIÓN</option>
                                                    <option value="CONTABILIDAD">CONTABILIDAD</option>
                                                    <option value="ECONOMÍA">ECONOMÍA</option>
                                                    <option value="INGENIERÍA DE SISTEMAS E INFORMÁTICA">INGENIERÍA DE SISTEMAS E INFORMÁTICA</option>
                                                    <option value="INGENIERÍA INDUSTRIAL">INGENIERÍA INDUSTRIAL</option>
                                                    <option value="SECRETARIADO EJECUTIVO">SECRETARIADO EJECUTIVO</option>
                                                    <option value="COMPUTACIÓN E INFORMÁTICA">COMPUTACIÓN E INFORMÁTICA</option>
                                                    <option value="ARCHIVÍSTICA Y GESTIÓN DOCUMENTAL">ARCHIVÍSTICA Y GESTIÓN DOCUMENTAL</option>
                                                    <option value="DERECHO">DERECHO</option>
                                                    <option value="COMUNICACIONES">COMUNICACIONES</option>
                                                    <option value="GESTIÓN PÚBLICA">GESTIÓN PÚBLICA</option>
                                                    <option value="OTRA CARRERA">OTRA CARRERA</option>
                                                </select>
                                            </div>
                                        </div>

                                        <div class="field-col">
                                            <label class="form-label-inst" id="lblUnivAdmin">Universidad o Instituto *</label>
                                            <div class="input-pill-box" id="boxUnivAdmin">
                                                <i class="bi bi-bank2"></i>
                                                <input type="text" name="txtUniversidad" id="txtUniversidad" placeholder="Ej: UTP, UNMSM, SISE..." style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                            </div>
                                        </div>
                                    </div>

                                    <div class="linear-row-2" id="rowExtrasAdmin" style="display:none;">
                                        <div class="field-col" id="wrapCicloAdmin" style="display:none;">
                                            <label class="form-label-inst">Ciclo Actual *</label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-calendar3-week"></i>
                                                <select name="txtCicloAdmin" id="txtCicloAdmin" onchange="sincronizarFormacionAdmin()">
                                                    <option value="I CICLO">I CICLO</option>
                                                    <option value="II CICLO">II CICLO</option>
                                                    <option value="III CICLO">III CICLO</option>
                                                    <option value="IV CICLO">IV CICLO</option>
                                                    <option value="V CICLO">V CICLO</option>
                                                    <option value="VI CICLO" selected>VI CICLO</option>
                                                    <option value="VII CICLO">VII CICLO</option>
                                                    <option value="VIII CICLO">VIII CICLO</option>
                                                    <option value="IX CICLO">IX CICLO</option>
                                                    <option value="X CICLO">X CICLO</option>
                                                </select>
                                            </div>
                                        </div>

                                        <div class="field-col" id="wrapCarreraOtraAdmin" style="display:none;">
                                            <label class="form-label-inst">Especifique Nombre de la Carrera *</label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-pencil-square"></i>
                                                <input type="text" name="txtCarreraOtra" id="txtCarreraOtra" placeholder="Ingrese nombre de su carrera" style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase(); sincronizarFormacionAdmin();">
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <!-- MODO C: TÉCNICO EN ENFERMERÍA -->
                                <div id="bloqueFormacionTecnico" class="linear-stack" style="display:none;">
                                    <div class="linear-row-2">
                                        <div class="field-col">
                                            <label class="form-label-inst">Grado Académico</label>
                                            <div class="input-pill-box disabled-box">
                                                <i class="bi bi-patch-check-fill"></i>
                                                <input type="text" value="TITULADO TÉCNICO" readonly>
                                            </div>
                                        </div>
                                        <div class="field-col">
                                            <label class="form-label-inst">Carrera Técnica</label>
                                            <div class="input-pill-box disabled-box">
                                                <i class="bi bi-award-fill"></i>
                                                <input type="text" value="TÉCNICA EN ENFERMERÍA" readonly>
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <!-- IDIOMAS ADICIONALES (Permite agregar múltiples idiomas con su nivel) -->
                                <div class="modular-option-card" id="cardModuloIdiomas">
                                    <div class="modular-card-top">
                                        <div class="modular-card-title">
                                            <i class="bi bi-translate"></i>
                                            <span>¿Domina otros idiomas además del español?</span>
                                        </div>
                                        <div class="header-toggle-pills">
                                            <label class="header-pill-opt selected" id="lblIdiomaNo" onclick="cambiarTieneIdiomas('NO')">
                                                <input type="radio" name="txtTieneIdiomas" value="NO" checked> No (Solo Español)
                                            </label>
                                            <label class="header-pill-opt" id="lblIdiomaSi" onclick="cambiarTieneIdiomas('SI')">
                                                <input type="radio" name="txtTieneIdiomas" value="SI"> Sí
                                            </label>
                                        </div>
                                    </div>

                                    <div class="modular-card-body" id="bodyCamposIdiomas" style="display:none;">
                                        <div class="linear-row-idioma">
                                            <div class="field-col">
                                                <label class="form-label-inst">Seleccione Idioma</label>
                                                <div class="input-pill-box">
                                                    <i class="bi bi-globe2"></i>
                                                    <select id="cboIdiomaSel" onchange="evaluarOtroIdiomaMulti()">
                                                        <option value="INGLES" selected>INGLÉS</option>
                                                        <option value="QUECHUA">QUECHUA</option>
                                                        <option value="AYMARA">AYMARA</option>
                                                        <option value="PORTUGUES">PORTUGUÉS</option>
                                                        <option value="FRANCES">FRANCÉS</option>
                                                        <option value="ITALIANO">ITALIANO</option>
                                                        <option value="ALEMAN">ALEMÁN</option>
                                                        <option value="CHINO MANDARIN">CHINO MANDARÍN</option>
                                                        <option value="OTRO">OTRO IDIOMA</option>
                                                    </select>
                                                </div>
                                            </div>

                                            <div class="field-col">
                                                <label class="form-label-inst">Nivel de Dominio</label>
                                                <div class="input-pill-box">
                                                    <i class="bi bi-bar-chart-fill"></i>
                                                    <select id="cboNivelIdiomaSel">
                                                        <option value="BASICO" selected>BÁSICO</option>
                                                        <option value="INTERMEDIO">INTERMEDIO</option>
                                                        <option value="AVANZADO">AVANZADO</option>
                                                    </select>
                                                </div>
                                            </div>

                                            <button type="button" class="btn-upload-pdf-uniform" style="height:43px;" onclick="agregarIdiomaMulti()">
                                                <i class="bi bi-plus-circle-fill"></i> Añadir Idioma
                                            </button>
                                        </div>

                                        <div class="field-col mt-2" id="wrapOtroIdiomaMulti" style="display:none;">
                                            <label class="form-label-inst">Especifique el Nombre del Idioma *</label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-pencil"></i>
                                                <input type="text" id="txtOtroIdiomaMulti" placeholder="Ej: JAPONÉS" style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                            </div>
                                        </div>

                                        <div class="idiomas-chips-container" id="listaChipsIdiomas"></div>
                                    </div>
                                </div>

                                <!-- CONSTANCIA SUNEDU BIEN DEFINIDA CON GUÍA (Exclusivo Licenciados) -->
                                <div class="upload-structured-box" id="bloqueAdjuntoSuneduFinal">
                                    <div class="upload-box-header">
                                        <div class="upload-box-header-title">
                                            <i class="bi bi-file-earmark-check-fill"></i>
                                            <span>Constancia de Grados y Títulos SUNEDU (PDF o Captura) *</span>
                                        </div>
                                        <a href="javascript:void(0)" onclick="abrirGuiaSunedu()" class="btn-guia-doc">
                                            <i class="bi bi-question-circle-fill"></i> Ver Guía / Ejemplos SUNEDU
                                        </a>
                                    </div>

                                    <div class="upload-box-content">
                                        <div class="upload-steps-grid">
                                            <div class="upload-step-pill">
                                                <span class="num">1</span>
                                                <span>Ingrese a <a href="https://enlinea.sunedu.gob.pe/" target="_blank" rel="noopener noreferrer" class="fw-bold text-decoration-none" style="color:var(--inen-blue-mid);">enlinea.sunedu.gob.pe ↗</a></span>
                                            </div>
                                            <div class="upload-step-pill">
                                                <span class="num">2</span>
                                                <span>Consulte su inscripción con su <strong>N° de DNI</strong></span>
                                            </div>
                                            <div class="upload-step-pill">
                                                <span class="num">3</span>
                                                <span>Descargue el <strong>PDF</strong> o suba una <strong>captura legible</strong></span>
                                            </div>
                                        </div>

                                        <div>
                                            <button type="button" id="btnSubirSuneduUnico" class="btn-upload-pdf-uniform" onclick="document.getElementById('fileSuneduInput').click()">
                                                <i class="bi bi-cloud-arrow-up-fill"></i> <span id="lblBtnSubirSuneduUnico">Subir PDF o Captura</span>
                                            </button>

                                            <div class="pdf-mini-preview-wrap" id="boxPreviewInlineSunedu">
                                                <div class="pdf-mini-thumb-box" onclick="verVistaPreviaPdf('SUNEDU')" style="cursor:pointer;" title="Ver documento">
                                                    <iframe id="iframeInlineSunedu" title="Miniatura SUNEDU"></iframe>
                                                </div>
                                                <div class="pdf-mini-meta">
                                                    <div class="pdf-mini-name" id="lblArchivoSunedu">constancia_sunedu.pdf</div>
                                                    <div class="pdf-mini-status">
                                                        <i class="bi bi-check-circle-fill"></i>
                                                        <span id="lblTamanoSunedu">Cargado</span>
                                                    </div>
                                                    <div class="pdf-mini-btns">
                                                        <button type="button" class="btn btn-sm btn-primary py-0 px-2 fw-bold" style="font-size:0.7rem; border-radius:5px; background:var(--inen-blue-deep); border:none;" onclick="verVistaPreviaPdf('SUNEDU')">
                                                            <i class="bi bi-eye-fill me-1"></i>Ver
                                                        </button>
                                                        <button type="button" class="btn btn-sm btn-outline-secondary py-0 px-2 fw-bold" style="font-size:0.7rem; border-radius:5px;" onclick="document.getElementById('fileSuneduInput').click()">
                                                            Cambiar
                                                        </button>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>

                            </div>
                        </div>

                        <!-- =================================================================== -->
                        <!-- PASO 5: COLEGIATURA Y HABILITACIÓN CEP (Solo Licenciados)           -->
                        <!-- =================================================================== -->
                        <div class="wizard-step-pane" id="step-5">
                            <div class="step-header-linear">
                                <h2><i class="bi bi-shield-check"></i> 5. Colegiatura y Habilitación CEP</h2>
                                <span class="step-tag">Paso 5 de 6</span>
                            </div>

                            <input type="hidden" name="cboEstadoHab" id="cboEstadoHab" value="HABIL">
                            <input type="file" name="fileHabilitacion" id="fileCepInput" accept="application/pdf" class="d-none" onchange="seleccionarPdfAdjunto(this, 'CEP')">

                            <div class="linear-stack">
                                <div class="linear-row-2">
                                    <div class="field-col">
                                        <label class="form-label-inst">N° de Colegiatura CEP (6 dígitos) *</label>
                                        <div class="input-pill-box">
                                            <i class="bi bi-patch-check"></i>
                                            <input type="text" name="txtColegiaturaCep" id="txtColegiaturaCep" placeholder="Ej: 108450" maxlength="6" oninput="this.value = this.value.replace(/[^0-9]/g, '')" onblur="normalizarInputCep6Digitos(this)">
                                        </div>
                                    </div>

                                    <div class="field-col">
                                        <label class="form-label-inst">
                                            <span>Fecha de Vigencia de Habilitación *</span>
                                            <span id="badgeEstadoCepVivo" class="badge bg-success-subtle text-success border border-success-subtle px-2 py-0">HÁBIL</span>
                                        </label>
                                        <div class="input-pill-box">
                                            <i class="bi bi-calendar-range"></i>
                                            <input type="date" name="txtVigenciaHab" id="txtVigenciaHab" onchange="evaluarVigenciaCepAutomatica()">
                                        </div>
                                    </div>
                                </div>

                                <!-- BLOQUE ESTRUCTURADO DE SUBIDA DE HABILITACIÓN CEP CON GUÍA -->
                                <div class="upload-structured-box" id="bloqueAdjuntoCepFinal">
                                    <div class="upload-box-header">
                                        <div class="upload-box-header-title">
                                            <i class="bi bi-file-earmark-pdf-fill"></i>
                                            <span>Constancia de Habilitación CEP Vigente (PDF) *</span>
                                        </div>
                                        <span class="badge bg-white text-dark border px-2 py-1" style="font-size:0.72rem; color:var(--inen-blue-deep) !important;">Formato PDF Oficial</span>
                                    </div>

                                    <div class="upload-box-content">
                                        <div class="upload-steps-grid">
                                            <div class="upload-step-pill">
                                                <span class="num">1</span>
                                                <span>Verifique que su constancia del <strong>CEP</strong> se encuentre vigente</span>
                                            </div>
                                            <div class="upload-step-pill">
                                                <span class="num">2</span>
                                                <span>Asegúrese de que la fecha coincida con la registrada arriba</span>
                                            </div>
                                            <div class="upload-step-pill">
                                                <span class="num">3</span>
                                                <span>Adjunte el documento en formato <strong>PDF</strong></span>
                                            </div>
                                        </div>

                                        <div>
                                            <button type="button" id="btnSubirCepUnico" class="btn-upload-pdf-uniform" onclick="document.getElementById('fileCepInput').click()">
                                                <i class="bi bi-cloud-arrow-up-fill"></i> <span id="lblBtnSubirCep">Subir Constancia PDF</span>
                                            </button>

                                            <div class="pdf-mini-preview-wrap" id="boxPreviewInlineCep">
                                                <div class="pdf-mini-thumb-box" onclick="verVistaPreviaPdf('CEP')" style="cursor:pointer;" title="Ver documento">
                                                    <iframe id="iframeInlineCep" title="Miniatura CEP"></iframe>
                                                </div>
                                                <div class="pdf-mini-meta">
                                                    <div class="pdf-mini-name" id="lblArchivoCep">constancia_cep.pdf</div>
                                                    <div class="pdf-mini-status">
                                                        <i class="bi bi-check-circle-fill"></i>
                                                        <span id="lblTamanoCep">Cargado</span>
                                                    </div>
                                                    <div class="pdf-mini-btns">
                                                        <button type="button" class="btn btn-sm btn-primary py-0 px-2 fw-bold" style="font-size:0.7rem; border-radius:5px; background:var(--inen-blue-deep); border:none;" onclick="verVistaPreviaPdf('CEP')">
                                                            <i class="bi bi-eye-fill me-1"></i>Ver
                                                        </button>
                                                        <button type="button" class="btn btn-sm btn-outline-secondary py-0 px-2 fw-bold" style="font-size:0.7rem; border-radius:5px;" onclick="document.getElementById('fileCepInput').click()">
                                                            Cambiar
                                                        </button>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- =================================================================== -->
                        <!-- PASO 6: CONFIRMACIÓN DE REGISTRO                                    -->
                        <!-- =================================================================== -->
                        <div class="wizard-step-pane" id="step-6">
                            <div class="step-header-linear">
                                <h2><i class="bi bi-clipboard2-check-fill"></i> 6. Confirmación de Registro</h2>
                                <span class="step-tag">Paso 6 de 6</span>
                            </div>

                            <!-- Encabezado con Foto y Datos Principales -->
                            <div class="ficha-hero-compact">
                                <div class="ficha-hero-photo-sm">
                                    <img id="resFotoImg" src="" alt="Foto">
                                    <i class="bi bi-person-fill" id="resFotoIcon"></i>
                                </div>
                                <div class="ficha-hero-meta-col">
                                    <div class="d-flex align-items-center gap-2 flex-wrap">
                                        <h4 class="ficha-hero-name-compact" id="resNombreCompleto">-</h4>
                                        <span class="ficha-hero-cargo-badge" id="resCargoBadge">-</span>
                                    </div>
                                    <div class="ficha-hero-chips-unified mt-1">
                                        <span class="ficha-micro-chip"><i class="bi bi-card-heading"></i> <span id="resChipDoc">-</span></span>
                                        <span class="ficha-micro-chip"><i class="bi bi-gender-ambiguous"></i> <span id="resChipSexo">-</span></span>
                                        <span class="ficha-micro-chip"><i class="bi bi-calendar-event"></i> <span id="resChipFechaNac">-</span></span>
                                        <span class="ficha-micro-chip"><i class="bi bi-phone-fill"></i> <span id="resChipCelPersonal">-</span></span>
                                        <span class="ficha-micro-chip"><i class="bi bi-telephone-plus-fill"></i> <span id="resChipCelEmergencia">-</span></span>
                                        <span class="ficha-micro-chip"><i class="bi bi-building-fill"></i> <span id="resChipCelInst">-</span></span>
                                        <span class="ficha-micro-chip"><i class="bi bi-envelope-fill"></i> <span id="resChipCorreo">-</span></span>
                                    </div>
                                </div>
                            </div>

                            <div class="ficha-summary-grid-2">
                                <!-- Columna 1: Datos Laborales y Domicilio -->
                                <div class="ficha-linear-summary-section">
                                    <div class="ficha-dense-header">
                                        <i class="bi bi-briefcase-fill"></i> 1. Datos Laborales y Domicilio
                                    </div>
                                    <div class="ficha-dense-table">
                                        <div class="ficha-dense-row">
                                            <div>
                                                <span class="dense-label">Régimen Laboral</span>
                                                <span class="dense-val" id="resRegimen">-</span>
                                            </div>
                                            <div>
                                                <span class="dense-label">Código de Marcaje (4 dígitos)</span>
                                                <span class="dense-val" id="resMarcaje">-</span>
                                            </div>
                                        </div>
                                        <div class="ficha-dense-row">
                                            <div>
                                                <span class="dense-label">Fecha de Ingreso</span>
                                                <span class="dense-val" id="resFechaIngreso">-</span>
                                            </div>
                                            <div>
                                                <span class="dense-label">N° Convocatoria / Ingreso</span>
                                                <span class="dense-val" id="resConvocatoria">-</span>
                                            </div>
                                        </div>
                                        <div class="ficha-dense-row">
                                            <div>
                                                <span class="dense-label">Servicio Anterior</span>
                                                <span class="dense-val" id="resServicioPrevio">-</span>
                                            </div>
                                            <div id="boxResRemuneracionAdmin" style="display:none;">
                                                <span class="dense-label">Remuneración Declarada</span>
                                                <span class="dense-val" id="resRemuneracionAdmin">-</span>
                                            </div>
                                        </div>
                                        <div class="ficha-dense-row">
                                            <div>
                                                <span class="dense-label">Tallas de Uniforme</span>
                                                <span class="dense-val" id="resTallas">-</span>
                                            </div>
                                            <div>
                                                <span class="dense-label">Estado Civil / Hijos</span>
                                                <span class="dense-val" id="resFamiliar">-</span>
                                            </div>
                                        </div>
                                        <div class="ficha-dense-row">
                                            <div>
                                                <span class="dense-label">Casillero (Locker)</span>
                                                <span class="dense-val" id="resLocker">-</span>
                                            </div>
                                            <div>
                                                <span class="dense-label">Condición de Salud / Riesgo</span>
                                                <span class="dense-val" id="resRiesgo">-</span>
                                            </div>
                                        </div>
                                        <div class="ficha-dense-row full">
                                            <div>
                                                <span class="dense-label">Distrito y Dirección Actual</span>
                                                <span class="dense-val"><span id="resDistrito">-</span> — <span id="resDireccionCompleta">-</span></span>
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <!-- Columna 2: Formación Académica y Colegiatura -->
                                <div class="ficha-linear-summary-section">
                                    <div class="ficha-dense-header">
                                        <i class="bi bi-mortarboard-fill"></i> 2. Formación Académica y Colegiatura
                                    </div>
                                    <div class="ficha-dense-table">
                                        <div class="ficha-dense-row full">
                                            <div>
                                                <span class="dense-label">Grado y Carrera</span>
                                                <span class="dense-val" id="resGradoCarrera">-</span>
                                            </div>
                                        </div>
                                        <div class="ficha-dense-row full" id="rowResEsp1">
                                            <div>
                                                <span class="dense-label">Especialidad 1</span>
                                                <span class="dense-val" id="resEspecialidad1">-</span>
                                            </div>
                                        </div>
                                        <div class="ficha-dense-row full" id="rowResEsp2" style="display:none;">
                                            <div>
                                                <span class="dense-label">Especialidad 2</span>
                                                <span class="dense-val" id="resEspecialidad2">-</span>
                                            </div>
                                        </div>
                                        <div class="ficha-dense-row">
                                            <div>
                                                <span class="dense-label">Estudios de Posgrado</span>
                                                <span class="dense-val" id="resPosgrados">-</span>
                                            </div>
                                            <div>
                                                <span class="dense-label">Idiomas Adicionales</span>
                                                <span class="dense-val" id="resIdiomas">-</span>
                                            </div>
                                        </div>
                                        <div class="ficha-dense-row full">
                                            <div>
                                                <span class="dense-label">Colegiatura CEP</span>
                                                <span class="dense-val" id="resColegiaturaCep">-</span>
                                            </div>
                                        </div>
                                        <div class="ficha-dense-row full">
                                            <div>
                                                <span class="dense-label">Documentos Adjuntos</span>
                                                <div class="dense-val d-flex align-items-center gap-2 flex-wrap mt-1" id="resDocsAdjuntos">-</div>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>

                        </div>

                    </div>

                    <!-- PIE DE NAVEGACIÓN -->
                    <div class="wizard-footer-bar">
                        <button type="button" class="btn-wiz-nav btn-wiz-prev" id="btnAnterior" onclick="cambiarPaso(-1)" style="visibility:hidden;">
                            <i class="bi bi-arrow-left"></i> Anterior
                        </button>
                        <div class="small fw-bold text-secondary" id="lblPasoActual">Paso 1 de 6</div>
                        <div>
                            <button type="button" class="btn-wiz-nav btn-wiz-next" id="btnSiguiente" onclick="cambiarPaso(1)">
                                Siguiente <i class="bi bi-arrow-right"></i>
                            </button>
                            <button type="submit" class="btn-wiz-nav btn-wiz-submit" id="btnEnviarRegistro" style="display:none;">
                                <i class="bi bi-check2-circle"></i> Finalizar Registro
                            </button>
                        </div>
                    </div>
                </form>
            </div>
        </main>

        <!-- MODAL CÁMARA WEB -->
        <div class="modal fade" id="modalCamaraWeb" tabindex="-1" aria-hidden="true" data-bs-backdrop="static">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content border-0 shadow-lg rounded-4 overflow-hidden">
                    <div class="modal-header text-white py-2 px-3" style="background:var(--inen-blue-deep);">
                        <h6 class="modal-title fw-bold mb-0"><i class="bi bi-camera-video-fill me-2"></i>Capturar Foto</h6>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" onclick="detenerCamaraWeb()"></button>
                    </div>
                    <div class="modal-body text-center p-3 bg-dark">
                        <video id="webcamVideo" autoplay playsinline style="width:100%; max-width:340px; height:340px; object-fit:cover; border-radius:12px; border:2px solid #ffffff;"></video>
                        <canvas id="webcamCanvas" width="500" height="500" class="d-none"></canvas>
                        <div id="webcamStatusMsg" class="text-light small mt-2">Iniciando cámara...</div>
                    </div>
                    <div class="modal-footer py-2 px-3 bg-light d-flex justify-content-between">
                        <button type="button" class="btn btn-sm btn-secondary fw-semibold" data-bs-dismiss="modal" onclick="detenerCamaraWeb()">Cancelar</button>
                        <button type="button" class="btn btn-sm btn-primary fw-bold px-3" style="background:var(--inen-blue-deep); border:none;" onclick="capturarFotoCamara()">
                            <i class="bi bi-camera-fill me-1"></i>Capturar Foto
                        </button>
                    </div>
                </div>
            </div>
        </div>

        <!-- MODAL GUÍA SUNEDU -->
        <div class="modal fade" id="modalGuiaSunedu" tabindex="-1" aria-hidden="true">
            <div class="modal-dialog modal-lg modal-dialog-centered modal-dialog-scrollable">
                <div class="modal-content border-0 shadow-lg rounded-4 overflow-hidden">
                    <div class="modal-header text-white py-2 px-3" style="background:linear-gradient(90deg, var(--inen-blue-deep), var(--inen-blue-mid));">
                        <h6 class="modal-title fw-bold mb-0">
                            <i class="bi bi-file-earmark-check-fill me-2"></i>Guía SUNEDU: Cómo descargar su Constancia
                        </h6>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body p-3">
                        <ul class="nav nav-pills nav-fill mb-3 p-1 bg-light rounded-3 border" id="pills-sunedu-tab" role="tablist">
                            <li class="nav-item" role="presentation">
                                <button class="nav-link active fw-bold py-1 px-3" id="tab-sunedu-pdf-btn" data-bs-toggle="pill" data-bs-target="#tab-sunedu-pdf" type="button" role="tab" style="font-size:0.82rem;">
                                    <i class="bi bi-file-earmark-pdf-fill me-1"></i>Opción 1: Reporte PDF Oficial
                                </button>
                            </li>
                            <li class="nav-item" role="presentation">
                                <button class="nav-link fw-bold py-1 px-3" id="tab-sunedu-img-btn" data-bs-toggle="pill" data-bs-target="#tab-sunedu-img" type="button" role="tab" style="font-size:0.82rem;">
                                    <i class="bi bi-image-fill me-1"></i>Opción 2: Captura de Pantalla / Foto
                                </button>
                            </li>
                        </ul>

                        <div class="tab-content" id="pills-sunedu-tabContent">
                            <div class="tab-pane fade show active" id="tab-sunedu-pdf" role="tabpanel">
                                <div class="row g-3 align-items-center">
                                    <div class="col-md-5">
                                        <div class="p-3 rounded-3 bg-light border">
                                            <div class="fw-bold text-dark mb-2" style="font-size:0.88rem;"><i class="bi bi-check-circle-fill text-primary me-1"></i>Pasos para descargar el PDF</div>
                                            <ol class="small text-secondary mb-3 ps-3" style="line-height:1.6;">
                                                <li>Ingrese a <a href="https://enlinea.sunedu.gob.pe/" target="_blank" rel="noopener noreferrer" class="fw-bold text-primary">enlinea.sunedu.gob.pe</a></li>
                                                <li>Elija <strong>Verifica si estás inscrito en el Registro Nacional de Grados y Títulos</strong>.</li>
                                                <li>Ingrese su <strong>DNI</strong> y el código de seguridad.</li>
                                                <li>Pulse <strong>Imprimir</strong> y elija <strong>Guardar como PDF</strong>.</li>
                                            </ol>
                                            <a href="https://enlinea.sunedu.gob.pe/" target="_blank" rel="noopener noreferrer" class="btn btn-sm w-100 fw-bold text-white" style="background:var(--inen-blue-deep);">
                                                <i class="bi bi-box-arrow-up-right me-1"></i> Abrir SUNEDU en Línea
                                            </a>
                                        </div>
                                    </div>
                                    <div class="col-md-7 text-center">
                                        <img src="${pageContext.request.contextPath}/img/guia_sunedu_ejemplo.png" alt="Ejemplo PDF SUNEDU" class="img-fluid rounded-3 border shadow-sm" style="max-height:320px; object-fit:contain;">
                                    </div>
                                </div>
                            </div>

                            <div class="tab-pane fade" id="tab-sunedu-img" role="tabpanel">
                                <div class="row g-3 align-items-center">
                                    <div class="col-md-5">
                                        <div class="p-3 rounded-3 bg-light border">
                                            <div class="fw-bold text-dark mb-2" style="font-size:0.88rem;"><i class="bi bi-check-circle-fill text-primary me-1"></i>También puede subir una captura</div>
                                            <p class="small text-secondary mb-3" style="line-height:1.5;">Si ingresa desde su celular o PC, puede tomar una captura de pantalla donde se visualice su nombre, grado académico e institución.</p>
                                            <a href="https://enlinea.sunedu.gob.pe/" target="_blank" rel="noopener noreferrer" class="btn btn-sm w-100 fw-bold text-white" style="background:var(--inen-blue-mid);">
                                                <i class="bi bi-box-arrow-up-right me-1"></i> Consultar en SUNEDU
                                            </a>
                                        </div>
                                    </div>
                                    <div class="col-md-7 text-center">
                                        <img src="${pageContext.request.contextPath}/img/guia_sunedu_captura.png" alt="Ejemplo Captura SUNEDU" class="img-fluid rounded-3 border shadow-sm" style="max-height:320px; object-fit:contain;">
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer py-2 px-3 bg-light">
                        <button type="button" class="btn btn-sm btn-secondary fw-bold" data-bs-dismiss="modal">Entendido</button>
                    </div>
                </div>
            </div>
        </div>

        <!-- MODAL PREVIEW PDF LOCAL -->
        <div class="modal fade" id="modalPreviewPdfLocal" tabindex="-1" aria-hidden="true">
            <div class="modal-dialog modal-xl modal-dialog-centered">
                <div class="modal-content border-0 shadow-lg rounded-4 overflow-hidden">
                    <div class="modal-header text-white py-2 px-3" style="background:var(--inen-blue-deep);">
                        <h6 class="modal-title fw-bold mb-0" id="tituloModalPdfLocal">
                            <i class="bi bi-file-earmark-pdf-fill me-2"></i>Vista Previa del Documento
                        </h6>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body p-0" style="height:75vh; background:#334155;">
                        <iframe id="iframePreviewPdfLocal" src="" style="width:100%; height:100%; border:none;"></iframe>
                    </div>
                    <div class="modal-footer py-2 px-3 bg-light">
                        <button type="button" class="btn btn-sm btn-secondary fw-bold" data-bs-dismiss="modal">Cerrar</button>
                    </div>
                </div>
            </div>
        </div>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
        <script>
            let pasoActual = 1;
            const totalPasos = 6;
            let fotoCargadaOk = false;
            let streamCamara = null;
            let urlBlobSunedu = null;
            let urlBlobCep = null;
            let listaIdiomasSeleccionados = [];

            function esPlazaTecnicaEnfermeria() {
                const plaza = document.getElementById('cboCargo').value.toUpperCase();
                return (plaza.includes('TECNIC') && plaza.includes('ENFERMER')) || plaza.includes('AUXILIAR ENFERMER');
            }

            function esPlazaAdministrativa() {
                const plaza = document.getElementById('cboCargo').value.toUpperCase();
                return plaza.includes('ADMINISTR') || plaza.includes('SECRETAR') || plaza.includes('DIGITADOR');
            }

            function requierePasoColegiaturaCep() {
                return !esPlazaTecnicaEnfermeria() && !esPlazaAdministrativa();
            }

            function normalizarInputCep6Digitos(input) {
                let val = input.value.replace(/[^0-9]/g, '').trim();
                if (val.length > 0 && val.length < 6) {
                    input.value = val.padStart(6, '0');
                }
            }

            function normalizarMarcaje4Digitos(input) {
                const reg = document.getElementById('cboRegimen').value;
                if (reg === 'TERCERO') {
                    input.value = '0000';
                    return;
                }
                let val = input.value.replace(/[^0-9]/g, '').slice(0, 4);
                if (val.length > 0 && val.length < 4) {
                    input.value = val.padStart(4, '0');
                }
            }

            // 1. Fotografía de perfil
            function procesarFotoSubida(input) {
                if (input.files && input.files[0]) {
                    const file = input.files[0];
                    const reader = new FileReader();
                    reader.onload = function (e) {
                        mostrarPreviewFoto(e.target.result);
                        document.getElementById('txtFotoBase64').value = e.target.result;
                        document.getElementById('txtFotoPerfil').value = file.name;
                    };
                    reader.readAsDataURL(file);
                }
            }

            function mostrarPreviewFoto(dataUrl) {
                const img = document.getElementById('imgFotoPreview');
                const placeholder = document.getElementById('photoPlaceholder');
                const frame = document.getElementById('photoPreviewCircle');
                const lbl = document.getElementById('lblEstadoFoto');

                img.src = dataUrl;
                img.style.display = 'block';
                placeholder.style.display = 'none';
                frame.classList.add('has-photo');
                lbl.innerHTML = '<span style="color:var(--inen-blue-deep); font-weight:700;"><i class="bi bi-check-circle-fill"></i> Foto lista</span>';
                fotoCargadaOk = true;
            }

            function abrirModalCamara() {
                const modalEl = document.getElementById('modalCamaraWeb');
                const modal = bootstrap.Modal.getOrCreateInstance(modalEl);
                modal.show();
                const video = document.getElementById('webcamVideo');
                const msg = document.getElementById('webcamStatusMsg');
                if (navigator.mediaDevices && navigator.mediaDevices.getUserMedia) {
                    navigator.mediaDevices.getUserMedia({ video: { facingMode: 'user', width: 500, height: 500 } })
                        .then(function (stream) {
                            streamCamara = stream;
                            video.srcObject = stream;
                            msg.textContent = 'Cámara activa.';
                        })
                        .catch(function () {
                            msg.textContent = 'No se pudo acceder a la cámara.';
                        });
                }
            }

            function capturarFotoCamara() {
                const video = document.getElementById('webcamVideo');
                const canvas = document.getElementById('webcamCanvas');
                if (!streamCamara) return;
                const ctx = canvas.getContext('2d');
                const size = Math.min(video.videoWidth || 500, video.videoHeight || 500);
                const sx = ((video.videoWidth || 500) - size) / 2;
                const sy = ((video.videoHeight || 500) - size) / 2;
                ctx.drawImage(video, sx, sy, size, size, 0, 0, 500, 500);
                const dataUrl = canvas.toDataURL('image/jpeg', 0.9);
                document.getElementById('txtFotoBase64').value = dataUrl;
                document.getElementById('txtFotoPerfil').value = 'foto_camara.jpg';
                mostrarPreviewFoto(dataUrl);
                detenerCamaraWeb();
                bootstrap.Modal.getInstance(document.getElementById('modalCamaraWeb')).hide();
            }

            function detenerCamaraWeb() {
                if (streamCamara) {
                    streamCamara.getTracks().forEach(t => t.stop());
                    streamCamara = null;
                }
            }

            // 2. Validación de Documento (Sin deformar la fila)
            function ajustarValidacionDocumento() {
                const tipo = document.getElementById('txtTipoDoc').value;
                const input = document.getElementById('txtDni');
                input.value = '';
                input.maxLength = (tipo === 'DNI') ? 8 : 12;
                document.getElementById('msgAlertaDni').style.display = 'none';
                document.getElementById('bannerInfoDni').style.display = 'none';
            }

            let timerCheckDni = null;
            function validarInputDocumento(input) {
                const tipo = document.getElementById('txtTipoDoc').value;
                if (tipo === 'DNI') {
                    input.value = input.value.replace(/[^0-9]/g, '');
                } else {
                    input.value = input.value.replace(/[^0-9a-zA-Z]/g, '').toUpperCase();
                }

                const badge = document.getElementById('msgAlertaDni');
                const banner = document.getElementById('bannerInfoDni');
                if (timerCheckDni) clearTimeout(timerCheckDni);

                if (tipo === 'DNI' && input.value.length === 8) {
                    badge.style.display = 'inline';
                    badge.style.color = '#0067b1';
                    badge.innerHTML = 'Verificando...';

                    timerCheckDni = setTimeout(function () {
                        fetch('Controlador?accion=verificardni&dni=' + encodeURIComponent(input.value))
                            .then(r => r.json())
                            .then(data => {
                                if (data && data.existe) {
                                    badge.style.color = '#d97706';
                                    badge.innerHTML = '<i class="bi bi-info-circle-fill"></i> Registrado';
                                    banner.style.display = 'block';
                                    banner.innerHTML = '<i class="bi bi-info-circle-fill me-1"></i> DNI registrado a nombre de <strong>' + (data.nombres || '') + ' ' + (data.apellidos || '') + '</strong>. Puede continuar para actualizar su expediente.';
                                    const inpNom = document.getElementById('txtNombres');
                                    const inpApe = document.getElementById('txtApellidos');
                                    if (inpNom && !inpNom.value) inpNom.value = data.nombres || '';
                                    if (inpApe && !inpApe.value) inpApe.value = data.apellidos || '';
                                } else {
                                    badge.style.color = '#059669';
                                    badge.innerHTML = '<i class="bi bi-check-circle-fill"></i> Habilitado';
                                    banner.style.display = 'none';
                                }
                            })
                            .catch(() => {
                                badge.style.display = 'none';
                                banner.style.display = 'none';
                            });
                    }, 350);
                } else {
                    badge.style.display = 'none';
                    banner.style.display = 'none';
                }
            }

            // 3. Contacto y Dirección
            function cambiarTieneCelInst(valor) {
                const lblNo = document.getElementById('lblCelInstNo');
                const lblSi = document.getElementById('lblCelInstSi');
                const box = document.getElementById('boxInputCelInst');
                const inp = document.getElementById('txtCelInstitucional');

                if (valor === 'SI') {
                    lblSi.classList.add('selected');
                    lblNo.classList.remove('selected');
                    lblSi.querySelector('input').checked = true;
                    box.classList.remove('disabled-box');
                    inp.disabled = false;
                    if (inp.value === 'NO TIENE') inp.value = '';
                    inp.placeholder = '9 dígitos';
                    inp.focus();
                } else {
                    lblNo.classList.add('selected');
                    lblSi.classList.remove('selected');
                    lblNo.querySelector('input').checked = true;
                    box.classList.add('disabled-box');
                    inp.value = 'NO TIENE';
                    inp.disabled = true;
                }
            }

            function evaluarDistritoSeleccionado() {
                const dist = document.getElementById('cboDistrito').value;
                const wrapOtro = document.getElementById('wrapOtroDistrito');
                const inpOtro = document.getElementById('txtOtroDistrito');
                if (dist === 'OTRO DISTRITO') {
                    wrapOtro.style.display = 'flex';
                    inpOtro.focus();
                } else {
                    wrapOtro.style.display = 'none';
                    inpOtro.value = '';
                }
            }

            // 4. Datos Laborales, Locker y Salud
            function evaluarRegimenLaboral() {
                const reg = document.getElementById('cboRegimen').value;
                const inpMarcaje = document.getElementById('txtCodigoMarcaje');
                const boxMarcaje = document.getElementById('boxCodigoMarcaje');
                const astMarcaje = document.getElementById('astMarcaje');
                const lblConv = document.getElementById('lblNumeroConvocatoria');
                const inpConv = document.getElementById('txtNumeroConvocatoria');

                if (reg === 'TERCERO') {
                    inpMarcaje.value = '0000';
                    inpMarcaje.disabled = true;
                    boxMarcaje.classList.add('disabled-box');
                    astMarcaje.style.display = 'none';
                } else {
                    if (inpMarcaje.value === '0000') inpMarcaje.value = '';
                    inpMarcaje.disabled = false;
                    inpMarcaje.placeholder = '4 dígitos (Ej: 1234)';
                    boxMarcaje.classList.remove('disabled-box');
                    astMarcaje.style.display = 'inline';
                }

                if (lblConv && inpConv) {
                    if (reg.indexOf('CAS') === 0) {
                        lblConv.textContent = '¿En qué Convocatoria CAS ingresó?';
                        inpConv.placeholder = 'Ej: CAS N° 015-2025-INEN';
                    } else if (reg.indexOf('NOMBRADO') === 0) {
                        lblConv.textContent = 'N° Convocatoria o RJ de Nombramiento';
                        inpConv.placeholder = 'Ej: RJ-136-2025-J/INEN';
                    } else {
                        lblConv.textContent = 'N° Orden de Servicio / Referencia (Opcional)';
                        inpConv.placeholder = 'Ej: O/S 2026 o dejar en blanco';
                    }
                }
            }

            function cambiarHistorialLaboral(valor) {
                const lblNo = document.getElementById('lblLabNo');
                const lblSi = document.getElementById('lblLabSi');
                const box = document.getElementById('boxServicioAnterior');
                const sel = document.getElementById('txtServicioAnt');

                if (valor === 'SI') {
                    lblSi.classList.add('selected');
                    lblNo.classList.remove('selected');
                    lblSi.querySelector('input').checked = true;
                    box.classList.remove('disabled-box');
                    sel.disabled = false;
                    if (sel.value === 'PERSONAL NUEVO' && sel.options.length > 1) {
                        sel.selectedIndex = 1;
                    }
                } else {
                    lblNo.classList.add('selected');
                    lblSi.classList.remove('selected');
                    lblNo.querySelector('input').checked = true;
                    box.classList.add('disabled-box');
                    sel.value = 'PERSONAL NUEVO';
                    sel.disabled = true;
                }
            }

            function cambiarTieneLocker(valor) {
                const lblNo = document.getElementById('lblLockerNo');
                const lblSi = document.getElementById('lblLockerSi');
                const boxNum = document.getElementById('boxNumeroLocker');
                const inpNum = document.getElementById('txtNumeroLocker');
                const rowExtra = document.getElementById('rowExtraLocker');

                if (valor === 'SI') {
                    lblSi.classList.add('selected');
                    lblNo.classList.remove('selected');
                    lblSi.querySelector('input').checked = true;
                    boxNum.classList.remove('disabled-box');
                    inpNum.disabled = false;
                    if (inpNum.value === 'NO TIENE') inpNum.value = '';
                    inpNum.placeholder = 'Ej: L-104';
                    rowExtra.style.display = 'grid';
                    inpNum.focus();
                } else {
                    lblNo.classList.add('selected');
                    lblSi.classList.remove('selected');
                    lblNo.querySelector('input').checked = true;
                    boxNum.classList.add('disabled-box');
                    inpNum.value = 'NO TIENE';
                    inpNum.disabled = true;
                    rowExtra.style.display = 'none';
                }
            }

            function cambiarPersonalRiesgo(valor) {
                const lblNo = document.getElementById('lblRiesgoNo');
                const lblSi = document.getElementById('lblRiesgoSi');
                const boxDiag = document.getElementById('boxDiagComorbilidad');
                const selDiag = document.getElementById('cboDiagnosticoComorbilidad');
                const optSin = document.getElementById('optSinComorbilidad');

                if (valor === 'SI') {
                    lblSi.classList.add('selected');
                    lblNo.classList.remove('selected');
                    lblSi.querySelector('input').checked = true;
                    boxDiag.classList.remove('disabled-box');
                    selDiag.disabled = false;
                    optSin.style.display = 'none';
                    if (selDiag.value === 'NINGUNO') selDiag.value = 'HIPERTENSIÓN ARTERIAL';
                } else {
                    lblNo.classList.add('selected');
                    lblSi.classList.remove('selected');
                    lblNo.querySelector('input').checked = true;
                    boxDiag.classList.add('disabled-box');
                    optSin.style.display = 'block';
                    selDiag.value = 'NINGUNO';
                    selDiag.disabled = true;
                    document.getElementById('txtOtraComorbilidad').value = '';
                }
                evaluarOtraComorbilidad();
            }

            function evaluarOtraComorbilidad() {
                const tieneRiesgo = document.querySelector('input[name="txtEsPersonalRiesgo"]:checked').value === 'SI';
                const diag = document.getElementById('cboDiagnosticoComorbilidad').value;
                document.getElementById('colOtraComorbilidad').style.display = (tieneRiesgo && diag === 'OTRO') ? 'flex' : 'none';
            }

            // 5. Formación Académica según Cargo
            function evaluarPlazaSeleccionada() {
                const plaza = document.getElementById('cboCargo').value;
                const esTecEnf = esPlazaTecnicaEnfermeria();
                const esAdmin = esPlazaAdministrativa();
                const esEspecialista = plaza.toUpperCase().includes('ESPECIALISTA');

                // Mostrar campo de monto salarial únicamente al Personal Administrativo
                const colRemAdmin = document.getElementById('colRemuneracionAdmin');
                const inpRemAdmin = document.getElementById('txtRemuneracionAdmin');
                if (colRemAdmin && inpRemAdmin) {
                    if (esAdmin) {
                        colRemAdmin.style.display = 'flex';
                    } else {
                        colRemAdmin.style.display = 'none';
                        inpRemAdmin.value = '';
                    }
                }

                const optTercero = document.getElementById('optRegimenTercero');
                const cboReg = document.getElementById('cboRegimen');
                if (optTercero) {
                    if (esAdmin) {
                        optTercero.disabled = true;
                        optTercero.style.display = 'none';
                        if (cboReg.value === 'TERCERO') {
                            cboReg.value = 'CAS REGULAR';
                            evaluarRegimenLaboral();
                        }
                    } else {
                        optTercero.disabled = false;
                        optTercero.style.display = 'block';
                    }
                }

                const indStep5 = document.getElementById('ind-step-5');
                const bloqueLic = document.getElementById('bloqueFormacionLicenciado');
                const bloqueAdm = document.getElementById('bloqueFormacionAdmin');
                const bloqueTec = document.getElementById('bloqueFormacionTecnico');
                const bloqueSunedu = document.getElementById('bloqueAdjuntoSuneduFinal');

                if (esTecEnf) {
                    indStep5.classList.add('skipped');
                    bloqueLic.style.display = 'none';
                    bloqueAdm.style.display = 'none';
                    bloqueTec.style.display = 'flex';
                    bloqueSunedu.style.display = 'none';

                    cambiarTieneEspecialidad('NO');
                    cambiarPosgrado('MAESTRIA', 'NO');
                    cambiarPosgrado('DOCTORADO', 'NO');

                    document.getElementById('txtGradoAcademico').value = 'TITULADO TECNICO';
                    document.getElementById('txtCarrera').value = 'TÉCNICA EN ENFERMERÍA';
                } else if (esAdmin) {
                    indStep5.classList.add('skipped');
                    bloqueLic.style.display = 'none';
                    bloqueAdm.style.display = 'flex';
                    bloqueTec.style.display = 'none';
                    bloqueSunedu.style.display = 'none';

                    cambiarTieneEspecialidad('NO');
                    cambiarPosgrado('MAESTRIA', 'NO');
                    cambiarPosgrado('DOCTORADO', 'NO');

                    sincronizarFormacionAdmin();
                } else {
                    indStep5.classList.remove('skipped');
                    bloqueLic.style.display = 'flex';
                    bloqueAdm.style.display = 'none';
                    bloqueTec.style.display = 'none';
                    bloqueSunedu.style.display = 'block';

                    document.getElementById('txtGradoAcademico').value = 'LICENCIADO';
                    document.getElementById('txtCarrera').value = 'ENFERMERÍA';

                    const badgeOblig = document.getElementById('badgeEspObligatoria');
                    const lblEspNo = document.getElementById('lblEspNo');
                    if (esEspecialista) {
                        badgeOblig.style.display = 'inline-block';
                        lblEspNo.style.pointerEvents = 'none';
                        lblEspNo.style.opacity = '0.45';
                        cambiarTieneEspecialidad('SI');
                    } else {
                        badgeOblig.style.display = 'none';
                        lblEspNo.style.pointerEvents = 'auto';
                        lblEspNo.style.opacity = '1';
                    }
                }
            }

            function sincronizarFormacionAdmin() {
                if (!esPlazaAdministrativa()) return;
                const grado = document.getElementById('cboGradoAdmin').value;
                const selCarrera = document.getElementById('cboCarreraAdmin');
                const optSinCarrera = document.getElementById('optSinCarreraAdmin');
                const boxCarrera = document.getElementById('boxCarreraAdmin');

                const boxUniv = document.getElementById('boxUnivAdmin');
                const inpUniv = document.getElementById('txtUniversidad');

                const rowExtras = document.getElementById('rowExtrasAdmin');
                const wrapCiclo = document.getElementById('wrapCicloAdmin');
                const selCiclo = document.getElementById('txtCicloAdmin');
                const wrapOtra = document.getElementById('wrapCarreraOtraAdmin');
                const inpOtra = document.getElementById('txtCarreraOtra');

                const esSecundaria = (grado === 'SECUNDARIA COMPLETA');
                const esEstudiante = (grado === 'ESTUDIANTE UNIVERSITARIO' || grado === 'ESTUDIANTE TECNICO');

                if (esSecundaria) {
                    optSinCarrera.style.display = 'block';
                    selCarrera.value = 'NO APLICA';
                    selCarrera.disabled = true;
                    boxCarrera.classList.add('disabled-box');

                    inpUniv.value = 'NO APLICA';
                    inpUniv.disabled = true;
                    boxUniv.classList.add('disabled-box');

                    wrapCiclo.style.display = 'none';
                    wrapOtra.style.display = 'none';
                    rowExtras.style.display = 'none';

                    document.getElementById('txtGradoAcademico').value = 'SECUNDARIA COMPLETA';
                    document.getElementById('txtCarrera').value = 'NO APLICA';
                } else {
                    optSinCarrera.style.display = 'none';
                    if (selCarrera.value === 'NO APLICA') {
                        selCarrera.value = 'ADMINISTRACIÓN';
                    }
                    selCarrera.disabled = false;
                    boxCarrera.classList.remove('disabled-box');

                    if (inpUniv.value === 'NO APLICA') inpUniv.value = '';
                    inpUniv.disabled = false;
                    boxUniv.classList.remove('disabled-box');

                    const pideOtra = (selCarrera.value === 'OTRA CARRERA');
                    wrapCiclo.style.display = esEstudiante ? 'flex' : 'none';
                    wrapOtra.style.display = pideOtra ? 'flex' : 'none';
                    rowExtras.style.display = (esEstudiante || pideOtra) ? 'grid' : 'none';

                    document.getElementById('txtGradoAcademico').value = esEstudiante
                        ? (grado + ' (' + selCiclo.value + ')')
                        : grado;

                    document.getElementById('txtCarrera').value = pideOtra
                        ? (inpOtra.value.trim().toUpperCase() || 'OTRA CARRERA')
                        : selCarrera.value;
                }
            }

            // Especialidades
            function cambiarTieneEspecialidad(valor) {
                const lblNo = document.getElementById('lblEspNo');
                const lblSi = document.getElementById('lblEspSi');
                const card = document.getElementById('cardModuloEspecialidad');
                const body = document.getElementById('bodyCamposEspecialidad');
                const btnAdd2 = document.getElementById('btnShowEsp2');

                if (valor === 'SI') {
                    lblSi.classList.add('selected');
                    lblNo.classList.remove('selected');
                    lblSi.querySelector('input').checked = true;
                    card.classList.add('is-active');
                    body.style.display = 'block';
                    btnAdd2.style.display = (document.getElementById('txtTieneEsp2').value === 'SI') ? 'none' : 'inline-block';
                    ajustarCondicionEsp1();
                    evaluarOtraEspecialidad(1);
                } else {
                    lblNo.classList.add('selected');
                    lblSi.classList.remove('selected');
                    lblNo.querySelector('input').checked = true;
                    card.classList.remove('is-active');
                    body.style.display = 'none';
                    btnAdd2.style.display = 'none';
                    document.getElementById('wrapEsp1Otra').style.display = 'none';
                    document.getElementById('txtEsp1Otra').value = '';
                    mostrarSegundaEspecialidad(false);
                }
            }

            function evaluarOtraEspecialidad(num) {
                const sel = document.getElementById('txtEsp' + num);
                const wrap = document.getElementById('wrapEsp' + num + 'Otra');
                const inp = document.getElementById('txtEsp' + num + 'Otra');
                if (sel && wrap) {
                    if (sel.value === 'OTRA ESPECIALIDAD') {
                        wrap.style.display = 'flex';
                        if (inp) inp.focus();
                    } else {
                        wrap.style.display = 'none';
                        if (inp) inp.value = '';
                    }
                }
            }

            function ajustarCondicionEsp1() {
                const cond = document.getElementById('cboEstadoEsp1').value;
                const colRne = document.getElementById('colRneEsp1');
                const colTramite = document.getElementById('colTramiteEsp1');
                const colCiclo = document.getElementById('colCicloEsp1');
                if (cond === 'ESTUDIANTE') {
                    colRne.style.display = 'none';
                    colTramite.style.display = 'none';
                    colCiclo.style.display = 'flex';
                } else if (cond === 'REGISTRADO EN EL CEP' || cond === 'TITULADO') {
                    colRne.style.display = 'flex';
                    colTramite.style.display = 'none';
                    colCiclo.style.display = 'none';
                } else {
                    colRne.style.display = 'none';
                    colTramite.style.display = 'flex';
                    colCiclo.style.display = 'none';
                }
            }

            function ajustarCondicionEsp2() {
                const cond = document.getElementById('cboEstadoEsp2').value;
                const colRne = document.getElementById('colRneEsp2');
                const colTramite = document.getElementById('colTramiteEsp2');
                const colCiclo = document.getElementById('colCicloEsp2');
                if (cond === 'ESTUDIANTE') {
                    colRne.style.display = 'none';
                    colTramite.style.display = 'none';
                    colCiclo.style.display = 'flex';
                } else if (cond === 'REGISTRADO EN EL CEP' || cond === 'TITULADO') {
                    colRne.style.display = 'flex';
                    colTramite.style.display = 'none';
                    colCiclo.style.display = 'none';
                } else {
                    colRne.style.display = 'none';
                    colTramite.style.display = 'flex';
                    colCiclo.style.display = 'none';
                }
            }

            function mostrarSegundaEspecialidad(mostrar) {
                const box2 = document.getElementById('boxEspecialidad2');
                const btnAdd = document.getElementById('btnShowEsp2');
                const hid2 = document.getElementById('txtTieneEsp2');
                const tieneEsp1 = document.querySelector('input[name="txtTieneEsp"]:checked').value === 'SI';
                if (mostrar && tieneEsp1) {
                    box2.style.display = 'block';
                    btnAdd.style.display = 'none';
                    hid2.value = 'SI';
                    ajustarCondicionEsp2();
                } else {
                    box2.style.display = 'none';
                    btnAdd.style.display = tieneEsp1 ? 'inline-block' : 'none';
                    hid2.value = 'NO';
                    document.getElementById('txtRneEsp2').value = '';
                    document.getElementById('wrapEsp2Otra').style.display = 'none';
                    document.getElementById('txtEsp2Otra').value = '';
                }
            }

            // Maestría y Doctorado
            function cambiarPosgrado(tipo, valor) {
                if (tipo === 'MAESTRIA') {
                    const lNo = document.getElementById('lblMaesNo');
                    const lSi = document.getElementById('lblMaesSi');
                    const card = document.getElementById('cardModuloMaestria');
                    const body = document.getElementById('bodyCamposMaestria');
                    const inpMenc = document.getElementById('txtMencionMaestria');

                    if (valor === 'SI') {
                        lSi.classList.add('selected');
                        lNo.classList.remove('selected');
                        lSi.querySelector('input').checked = true;
                        card.classList.add('is-active');
                        body.style.display = 'block';
                        inpMenc.focus();
                    } else {
                        lNo.classList.add('selected');
                        lSi.classList.remove('selected');
                        lNo.querySelector('input').checked = true;
                        card.classList.remove('is-active');
                        body.style.display = 'none';
                        inpMenc.value = '';
                    }
                } else {
                    const lNo = document.getElementById('lblDocNo');
                    const lSi = document.getElementById('lblDocSi');
                    const card = document.getElementById('cardModuloDoctorado');
                    const body = document.getElementById('bodyCamposDoctorado');
                    const inpMenc = document.getElementById('txtMencionDoctorado');

                    if (valor === 'SI') {
                        lSi.classList.add('selected');
                        lNo.classList.remove('selected');
                        lSi.querySelector('input').checked = true;
                        card.classList.add('is-active');
                        body.style.display = 'block';
                        inpMenc.focus();
                    } else {
                        lNo.classList.add('selected');
                        lSi.classList.remove('selected');
                        lNo.querySelector('input').checked = true;
                        card.classList.remove('is-active');
                        body.style.display = 'none';
                        inpMenc.value = '';
                    }
                }
            }

            // Multi-Idiomas con Nivel (Permite agregar 1 o varios idiomas, ej. Inglés Básico + Quechua Intermedio)
            function cambiarTieneIdiomas(valor) {
                const lblNo = document.getElementById('lblIdiomaNo');
                const lblSi = document.getElementById('lblIdiomaSi');
                const card = document.getElementById('cardModuloIdiomas');
                const body = document.getElementById('bodyCamposIdiomas');
                const inpHid = document.getElementById('txtIdiomas');

                if (valor === 'SI') {
                    lblSi.classList.add('selected');
                    lblNo.classList.remove('selected');
                    lblSi.querySelector('input').checked = true;
                    card.classList.add('is-active');
                    body.style.display = 'block';
                    sincronizarInputIdiomasMulti();
                } else {
                    lblNo.classList.add('selected');
                    lblSi.classList.remove('selected');
                    lblNo.querySelector('input').checked = true;
                    card.classList.remove('is-active');
                    body.style.display = 'none';
                    listaIdiomasSeleccionados = [];
                    renderizarChipsIdiomasMulti();
                    inpHid.value = 'NINGUNO';
                }
            }

            function evaluarOtroIdiomaMulti() {
                const sel = document.getElementById('cboIdiomaSel').value;
                const wrap = document.getElementById('wrapOtroIdiomaMulti');
                const inp = document.getElementById('txtOtroIdiomaMulti');
                if (sel === 'OTRO') {
                    wrap.style.display = 'flex';
                    inp.focus();
                } else {
                    wrap.style.display = 'none';
                    inp.value = '';
                }
            }

            function agregarIdiomaMulti() {
                const selIdioma = document.getElementById('cboIdiomaSel').value;
                const selNivel = document.getElementById('cboNivelIdiomaSel').value;
                const inpOtro = document.getElementById('txtOtroIdiomaMulti');
                let nombreIdioma = selIdioma;

                if (selIdioma === 'OTRO') {
                    const otroTxt = inpOtro.value.trim().toUpperCase();
                    if (!otroTxt) {
                        alert('Especifique el nombre del idioma.');
                        inpOtro.focus();
                        return;
                    }
                    nombreIdioma = otroTxt;
                }

                const idx = listaIdiomasSeleccionados.findIndex(item => item.idioma === nombreIdioma);
                if (idx >= 0) {
                    listaIdiomasSeleccionados[idx].nivel = selNivel;
                } else {
                    listaIdiomasSeleccionados.push({ idioma: nombreIdioma, nivel: selNivel });
                }

                if (selIdioma === 'OTRO') {
                    inpOtro.value = '';
                    document.getElementById('cboIdiomaSel').value = 'INGLES';
                    document.getElementById('wrapOtroIdiomaMulti').style.display = 'none';
                }

                renderizarChipsIdiomasMulti();
                sincronizarInputIdiomasMulti();
            }

            function quitarIdiomaMulti(idx) {
                listaIdiomasSeleccionados.splice(idx, 1);
                renderizarChipsIdiomasMulti();
                sincronizarInputIdiomasMulti();
            }

            function renderizarChipsIdiomasMulti() {
                const cont = document.getElementById('listaChipsIdiomas');
                if (listaIdiomasSeleccionados.length === 0) {
                    cont.innerHTML = '<span class="text-muted small">Seleccione un idioma y pulse <strong>+ Añadir Idioma</strong> (puede agregar varios).</span>';
                    return;
                }
                cont.innerHTML = listaIdiomasSeleccionados.map(function (item, i) {
                    return '<span class="idioma-chip-item">' +
                           '<i class="bi bi-translate"></i> ' + item.idioma + ' (' + item.nivel + ')' +
                           '<button type="button" onclick="quitarIdiomaMulti(' + i + ')" title="Quitar"><i class="bi bi-x-circle-fill"></i></button>' +
                           '</span>';
                }).join('');
            }

            function sincronizarInputIdiomasMulti() {
                const inpHid = document.getElementById('txtIdiomas');
                const tiene = document.querySelector('input[name="txtTieneIdiomas"]:checked').value;
                if (tiene === 'NO') {
                    inpHid.value = 'NINGUNO';
                    return;
                }
                if (listaIdiomasSeleccionados.length === 0) {
                    // Si marcó Sí pero olvidó darle clic a "+ Añadir Idioma", tomamos el que está seleccionado
                    const selIdioma = document.getElementById('cboIdiomaSel').value;
                    const selNivel = document.getElementById('cboNivelIdiomaSel').value;
                    const otroTxt = document.getElementById('txtOtroIdiomaMulti').value.trim().toUpperCase();
                    const nom = (selIdioma === 'OTRO') ? (otroTxt || 'OTRO IDIOMA') : selIdioma;
                    inpHid.value = nom + ' (' + selNivel + ')';
                } else {
                    inpHid.value = listaIdiomasSeleccionados.map(i => i.idioma + ' (' + i.nivel + ')').join(', ');
                }
            }

            // 6. PDF Adjuntos y Guía SUNEDU
            function abrirGuiaSunedu() {
                bootstrap.Modal.getOrCreateInstance(document.getElementById('modalGuiaSunedu')).show();
            }

            function seleccionarPdfAdjunto(input, tipo) {
                if (input.files && input.files[0]) {
                    const file = input.files[0];
                    const blobUrl = URL.createObjectURL(file);
                    const miniPreviewUrl = blobUrl + '#toolbar=0&navpanes=0&scrollbar=0&view=Fit';
                    const sizeKb = Math.max(1, Math.round(file.size / 1024)) + ' KB';
                    if (tipo === 'SUNEDU') {
                        if (urlBlobSunedu) URL.revokeObjectURL(urlBlobSunedu);
                        urlBlobSunedu = blobUrl;
                        document.getElementById('txtArchivoSunedu').value = file.name;
                        document.getElementById('lblArchivoSunedu').textContent = file.name;
                        document.getElementById('lblTamanoSunedu').textContent = 'Listo (' + sizeKb + ')';
                        document.getElementById('btnSubirSuneduUnico').style.display = 'none';
                        document.getElementById('bloqueAdjuntoSuneduFinal').classList.add('has-file');
                        document.getElementById('iframeInlineSunedu').src = miniPreviewUrl;
                        document.getElementById('boxPreviewInlineSunedu').style.display = 'flex';
                    } else if (tipo === 'CEP') {
                        if (urlBlobCep) URL.revokeObjectURL(urlBlobCep);
                        urlBlobCep = blobUrl;
                        document.getElementById('txtArchivoHabilitacion').value = file.name;
                        document.getElementById('lblArchivoCep').textContent = file.name;
                        document.getElementById('lblTamanoCep').textContent = 'Listo (' + sizeKb + ')';
                        document.getElementById('btnSubirCepUnico').style.display = 'none';
                        document.getElementById('bloqueAdjuntoCepFinal').classList.add('has-file');
                        document.getElementById('iframeInlineCep').src = miniPreviewUrl;
                        document.getElementById('boxPreviewInlineCep').style.display = 'flex';
                    }
                }
            }

            function verVistaPreviaPdf(tipo) {
                const url = (tipo === 'SUNEDU') ? urlBlobSunedu : urlBlobCep;
                if (!url) return;
                document.getElementById('tituloModalPdfLocal').innerHTML =
                    '<i class="bi bi-file-earmark-pdf-fill me-2"></i>Vista Previa — Constancia ' + tipo;
                document.getElementById('iframePreviewPdfLocal').src = url + '#toolbar=0&navpanes=0&view=Fit';
                bootstrap.Modal.getOrCreateInstance(document.getElementById('modalPreviewPdfLocal')).show();
            }

            function evaluarVigenciaCepAutomatica() {
                const val = document.getElementById('txtVigenciaHab').value;
                const hidEstado = document.getElementById('cboEstadoHab');
                const badgeVivo = document.getElementById('badgeEstadoCepVivo');
                if (!val) {
                    hidEstado.value = 'HABIL';
                    badgeVivo.className = 'badge bg-success-subtle text-success border border-success-subtle px-2 py-0';
                    badgeVivo.textContent = 'HÁBIL';
                    return;
                }
                const hoy = new Date();
                hoy.setHours(0, 0, 0, 0);
                const partes = val.split('-');
                const fechaVig = new Date(parseInt(partes[0]), parseInt(partes[1]) - 1, parseInt(partes[2]));
                const diffDias = Math.ceil((fechaVig - hoy) / (1000 * 60 * 60 * 24));
                if (diffDias < 0) {
                    hidEstado.value = 'NO HABIL';
                    badgeVivo.className = 'badge bg-danger-subtle text-danger border border-danger-subtle px-2 py-0';
                    badgeVivo.textContent = 'NO HÁBIL';
                } else if (diffDias <= 30) {
                    hidEstado.value = 'POR VENCER';
                    badgeVivo.className = 'badge bg-warning-subtle text-warning-emphasis border border-warning-subtle px-2 py-0';
                    badgeVivo.textContent = 'POR VENCER';
                } else {
                    hidEstado.value = 'HABIL';
                    badgeVivo.className = 'badge bg-success-subtle text-success border border-success-subtle px-2 py-0';
                    badgeVivo.textContent = 'HÁBIL';
                }
            }

            // 7. Validación por Paso (1 al 6)
            function validarPasoActual() {
                if (pasoActual === 1) {
                    if (!fotoCargadaOk) {
                        alert('Suba o capture su foto de perfil antes de continuar.');
                        return false;
                    }
                    const tipo = document.getElementById('txtTipoDoc').value;
                    const dni = document.getElementById('txtDni').value.trim();
                    const nom = document.getElementById('txtNombres').value.trim();
                    const ape = document.getElementById('txtApellidos').value.trim();
                    const fnac = document.getElementById('txtFechaNac').value;
                    if (tipo === 'DNI' && dni.length !== 8) {
                        alert('El N° de DNI debe tener exactamente 8 dígitos.');
                        return false;
                    }
                    if (dni.length < 6 || !nom || !ape || !fnac) {
                        alert('Complete todos sus datos personales de identificación.');
                        return false;
                    }
                } else if (pasoActual === 2) {
                    const cel = document.getElementById('txtCelPersonal').value.trim();
                    const celEme = document.getElementById('txtCelEmergencia').value.trim();
                    const cor = document.getElementById('txtCorreo').value.trim();
                    const dir = document.getElementById('txtDireccion').value.trim();
                    const dist = document.getElementById('cboDistrito').value;
                    const otroDist = document.getElementById('txtOtroDistrito').value.trim();
                    const tieneInst = document.querySelector('input[name="txtTieneCelInst"]:checked').value;
                    const celInst = document.getElementById('txtCelInstitucional').value.trim();

                    if (cel.length !== 9 || celEme.length !== 9 || !cor.includes('@') || !dir) {
                        alert('Verifique su N° de Celular (9 dígitos), Celular de Emergencia (9 dígitos), Correo Electrónico y Dirección.');
                        return false;
                    }
                    if (dist === 'OTRO DISTRITO' && !otroDist) {
                        alert('Especifique su Distrito y Provincia.');
                        return false;
                    }
                    if (tieneInst === 'SI' && celInst.length !== 9) {
                        alert('Ingrese los 9 dígitos de su N° de Celular Institucional.');
                        return false;
                    }
                } else if (pasoActual === 3) {
                    const reg = document.getElementById('cboRegimen').value;
                    const inpMarc = document.getElementById('txtCodigoMarcaje');
                    normalizarMarcaje4Digitos(inpMarc);
                    const marc = inpMarc.value.trim();
                    const fing = document.getElementById('txtFechaInicio').value;

                    if (esPlazaAdministrativa() && reg === 'TERCERO') {
                        alert('El régimen TERCERO no aplica para Personal Administrativo.');
                        return false;
                    }
                    if (reg !== 'TERCERO' && (marc.length !== 4 || marc === '0000')) {
                        alert('Ingrese su Código de Marcaje de 4 dígitos.');
                        inpMarc.focus();
                        return false;
                    }
                    if (!fing) {
                        alert('Seleccione su Fecha de Ingreso al INEN.');
                        return false;
                    }
                    if (esPlazaAdministrativa()) {
                        const remAdm = parseFloat(document.getElementById('txtRemuneracionAdmin').value || '0');
                        if (!(remAdm > 0)) {
                            alert('Ingrese el monto de su Remuneración Mensual (S/).');
                            document.getElementById('txtRemuneracionAdmin').focus();
                            return false;
                        }
                    }

                    const tieneLock = document.querySelector('input[name="txtTieneLocker"]:checked').value;
                    if (tieneLock === 'SI') {
                        const numL = document.getElementById('txtNumeroLocker').value.trim();
                        if (!numL || numL === 'NO TIENE') {
                            alert('Ingrese el N° de su Casillero (Locker).');
                            return false;
                        }
                    }

                    const tieneRiesgo = document.querySelector('input[name="txtEsPersonalRiesgo"]:checked').value;
                    if (tieneRiesgo === 'SI') {
                        const dSel = document.getElementById('cboDiagnosticoComorbilidad').value;
                        const dOtro = document.getElementById('txtOtraComorbilidad').value.trim();
                        if (dSel === 'OTRO' && !dOtro) {
                            alert('Especifique su diagnóstico de salud / comorbilidad.');
                            return false;
                        }
                    }
                } else if (pasoActual === 4) {
                    const tieneIdioma = document.querySelector('input[name="txtTieneIdiomas"]:checked').value;
                    if (tieneIdioma === 'SI') {
                        if (listaIdiomasSeleccionados.length === 0) {
                            agregarIdiomaMulti();
                            if (listaIdiomasSeleccionados.length === 0) return false;
                        }
                        sincronizarInputIdiomasMulti();
                    }

                    if (esPlazaAdministrativa()) {
                        sincronizarFormacionAdmin();
                        const grado = document.getElementById('cboGradoAdmin').value;
                        const carr = document.getElementById('cboCarreraAdmin').value;
                        const otra = document.getElementById('txtCarreraOtra').value.trim();
                        const univ = document.getElementById('txtUniversidad').value.trim();

                        if (grado !== 'SECUNDARIA COMPLETA') {
                            if (carr === 'OTRA CARRERA' && !otra) {
                                alert('Ingrese el nombre de su carrera.');
                                return false;
                            }
                            if (!univ || univ === 'NO APLICA') {
                                alert('Ingrese su Universidad o Instituto.');
                                document.getElementById('txtUniversidad').focus();
                                return false;
                            }
                        }
                    } else if (!esPlazaTecnicaEnfermeria()) {
                        const tieneEsp = document.querySelector('input[name="txtTieneEsp"]:checked').value;
                        if (tieneEsp === 'SI') {
                            const espSel1 = document.getElementById('txtEsp1').value;
                            const espOtra1 = document.getElementById('txtEsp1Otra').value.trim();
                            if (espSel1 === 'OTRA ESPECIALIDAD' && !espOtra1) {
                                alert('Ingrese el nombre de la Especialidad 1.');
                                return false;
                            }
                            if (document.getElementById('txtTieneEsp2').value === 'SI') {
                                const espSel2 = document.getElementById('txtEsp2').value;
                                const espOtra2 = document.getElementById('txtEsp2Otra').value.trim();
                                if (espSel2 === 'OTRA ESPECIALIDAD' && !espOtra2) {
                                    alert('Ingrese el nombre de la Especialidad 2.');
                                    return false;
                                }
                            }
                        }

                        const tieneM = document.querySelector('input[name="txtTieneMaestria"]:checked').value;
                        if (tieneM === 'SI') {
                            const mencM = document.getElementById('txtMencionMaestria').value.trim();
                            if (!mencM) {
                                alert('Ingrese la mención de su Maestría.');
                                return false;
                            }
                        }

                        const tieneD = document.querySelector('input[name="txtTieneDoctorado"]:checked').value;
                        if (tieneD === 'SI') {
                            const mencD = document.getElementById('txtMencionDoctorado').value.trim();
                            if (!mencD) {
                                alert('Ingrese la mención de su Doctorado.');
                                return false;
                            }
                        }

                        if (!urlBlobSunedu) {
                            alert('Adjunte su Constancia SUNEDU en formato PDF o Captura.');
                            return false;
                        }
                    }
                } else if (pasoActual === 5) {
                    if (requierePasoColegiaturaCep()) {
                        const inpCep = document.getElementById('txtColegiaturaCep');
                        normalizarInputCep6Digitos(inpCep);
                        const cep = inpCep.value.trim();
                        const vig = document.getElementById('txtVigenciaHab').value;
                        if (cep.length !== 6 || !vig) {
                            alert('Complete su N° de Colegiatura CEP (6 dígitos) y Fecha de Vigencia.');
                            inpCep.focus();
                            return false;
                        }
                        if (!urlBlobCep) {
                            alert('Adjunte su Constancia de Habilitación CEP en formato PDF.');
                            return false;
                        }
                    }
                }
                return true;
            }

            function validarEnvioFinal() {
                sincronizarInputIdiomasMulti();
                return true;
            }

            function cambiarPaso(delta) {
                if (delta > 0 && !validarPasoActual()) return;

                let siguiente = pasoActual + delta;
                if (siguiente === 5 && !requierePasoColegiaturaCep()) {
                    siguiente = delta > 0 ? 6 : 4;
                }
                if (siguiente < 1 || siguiente > totalPasos) return;

                document.getElementById('step-' + pasoActual).classList.remove('active');
                pasoActual = siguiente;
                document.getElementById('step-' + pasoActual).classList.add('active');

                actualizarBarraStepper();
                if (pasoActual === 6) {
                    generarResumenConfirmacion();
                }
                window.scrollTo({ top: 0, behavior: 'smooth' });
            }

            function actualizarBarraStepper() {
                for (let i = 1; i <= totalPasos; i++) {
                    const ind = document.getElementById('ind-step-' + i);
                    if (!ind) continue;
                    ind.classList.remove('active', 'done');
                    if (i < pasoActual) {
                        if (!(i === 5 && !requierePasoColegiaturaCep())) {
                            ind.classList.add('done');
                        }
                    } else if (i === pasoActual) {
                        ind.classList.add('active');
                    }
                }
                const pct = Math.round((pasoActual / totalPasos) * 100);
                document.getElementById('linearProgressFill').style.width = pct + '%';

                document.getElementById('btnAnterior').style.visibility = (pasoActual === 1) ? 'hidden' : 'visible';
                document.getElementById('lblPasoActual').textContent = 'Paso ' + pasoActual + ' de ' + totalPasos;

                if (pasoActual === totalPasos) {
                    document.getElementById('btnSiguiente').style.display = 'none';
                    document.getElementById('btnEnviarRegistro').style.display = 'inline-flex';
                } else {
                    document.getElementById('btnSiguiente').style.display = 'inline-flex';
                    document.getElementById('btnEnviarRegistro').style.display = 'none';
                }
            }

            function formatearFechaVisual(fechaIso) {
                if (!fechaIso || typeof fechaIso !== 'string') return '-';
                const partes = fechaIso.trim().split('-');
                if (partes.length === 3 && partes[0].length === 4) {
                    return partes[2] + '/' + partes[1] + '/' + partes[0];
                }
                return fechaIso;
            }

            function obtenerDetalleEspecialidadResumen(num) {
                const selEsp = document.getElementById('txtEsp' + num).value;
                const otraEsp = document.getElementById('txtEsp' + num + 'Otra').value.trim().toUpperCase();
                const nombreEsp = (selEsp === 'OTRA ESPECIALIDAD') ? (otraEsp || 'OTRA ESPECIALIDAD') : selEsp;

                const cond = document.getElementById('cboEstadoEsp' + num).value;
                let detalleCond = cond;
                if (cond === 'REGISTRADO EN EL CEP') {
                    const rne = document.getElementById('txtRneEsp' + num).value.trim();
                    detalleCond = 'REGISTRADO EN EL CEP' + (rne && rne !== 'NO APLICA' ? ' (RNE: ' + rne + ')' : '');
                } else if (cond === 'ESTUDIANTE') {
                    const ciclo = document.getElementById('txtCicloEsp' + num).value;
                    detalleCond = 'ESTUDIANTE (' + ciclo + ')';
                } else {
                    const tram = document.getElementById('cboTramiteEsp' + num).value;
                    detalleCond = cond + ' (' + tram + ')';
                }
                return nombreEsp + ' — ' + detalleCond;
            }

            function generarResumenConfirmacion() {
                const fotoData = document.getElementById('txtFotoBase64').value;
                const resImg = document.getElementById('resFotoImg');
                const resIcon = document.getElementById('resFotoIcon');
                if (fotoData) {
                    resImg.src = fotoData;
                    resImg.style.display = 'block';
                    resIcon.style.display = 'none';
                } else {
                    resImg.style.display = 'none';
                    resIcon.style.display = 'block';
                }

                const nom = document.getElementById('txtNombres').value.trim().toUpperCase();
                const ape = document.getElementById('txtApellidos').value.trim().toUpperCase();
                const tdoc = document.getElementById('txtTipoDoc').value;
                const ndoc = document.getElementById('txtDni').value.trim();
                const sexo = document.getElementById('txtSexo').value;
                const fnac = formatearFechaVisual(document.getElementById('txtFechaNac').value);
                const cargo = document.getElementById('cboCargo').value;
                const reg = document.getElementById('cboRegimen').value;
                const marc = (reg === 'TERCERO') ? '0000' : (document.getElementById('txtCodigoMarcaje').value.trim() || '-');
                const fing = formatearFechaVisual(document.getElementById('txtFechaInicio').value);

                document.getElementById('resNombreCompleto').textContent = (ape || nom) ? (ape + ', ' + nom) : '-';
                document.getElementById('resCargoBadge').textContent = cargo;
                document.getElementById('resChipDoc').textContent = tdoc + ': ' + ndoc;
                document.getElementById('resChipSexo').textContent = sexo;
                document.getElementById('resChipFechaNac').textContent = fnac;
                document.getElementById('resChipCelPersonal').textContent = 'Cel: ' + document.getElementById('txtCelPersonal').value.trim();
                document.getElementById('resChipCelEmergencia').textContent = 'Emerg: ' + document.getElementById('txtCelEmergencia').value.trim();
                document.getElementById('resChipCorreo').textContent = document.getElementById('txtCorreo').value.trim();

                const tieneCelInst = document.querySelector('input[name="txtTieneCelInst"]:checked').value;
                const celInstTxt = (tieneCelInst === 'SI') ? ('Inst: ' + document.getElementById('txtCelInstitucional').value.trim()) : 'Inst: NO TIENE';
                document.getElementById('resChipCelInst').textContent = celInstTxt;

                document.getElementById('resRegimen').textContent = reg;
                document.getElementById('resMarcaje').textContent = marc;
                document.getElementById('resFechaIngreso').textContent = fing;

                const convVal = (document.getElementById('txtNumeroConvocatoria').value || '').trim().toUpperCase();
                document.getElementById('resConvocatoria').textContent = convVal || 'SIN ESPECIFICAR';

                const boxResRem = document.getElementById('boxResRemuneracionAdmin');
                if (esPlazaAdministrativa()) {
                    const remVal = parseFloat(document.getElementById('txtRemuneracionAdmin').value || '0');
                    boxResRem.style.display = 'block';
                    document.getElementById('resRemuneracionAdmin').textContent = remVal > 0 ? ('S/ ' + remVal.toFixed(2)) : '-';
                } else {
                    boxResRem.style.display = 'none';
                }

                const labAnt = document.querySelector('input[name="txtLaboroAnt"]:checked').value;
                document.getElementById('resServicioPrevio').textContent = (labAnt === 'SI') ? document.getElementById('txtServicioAnt').value : 'PERSONAL NUEVO';

                const distSel = document.getElementById('cboDistrito').value;
                const distFinal = (distSel === 'OTRO DISTRITO') ? (document.getElementById('txtOtroDistrito').value.trim().toUpperCase() || 'OTRO DISTRITO') : distSel;
                document.getElementById('resDistrito').textContent = distFinal;
                document.getElementById('resDireccionCompleta').textContent = document.getElementById('txtDireccion').value.trim().toUpperCase();

                const tChaq = document.getElementById('cboTallaChaqueta').value;
                const tPant = document.getElementById('cboTallaPantalon').value;
                document.getElementById('resTallas').textContent = 'Chaqueta ' + tChaq + ' / Pantalón ' + tPant;

                const estCiv = document.getElementById('cboEstadoCivil').value;
                const nHijos = document.getElementById('txtNumeroHijos').value;
                document.getElementById('resFamiliar').textContent = estCiv + ' (' + nHijos + ' ' + (parseInt(nHijos) === 1 ? 'hijo' : 'hijos') + ')';

                const tieneLock = document.querySelector('input[name="txtTieneLocker"]:checked').value;
                if (tieneLock === 'SI') {
                    const numLock = document.getElementById('txtNumeroLocker').value.trim().toUpperCase() || '-';
                    const condLock = document.getElementById('cboCondicionLocker').value;
                    const ubicLock = document.getElementById('cboUbicacionLocker').value;
                    document.getElementById('resLocker').textContent = 'N° ' + numLock + ' (' + condLock + ' — ' + ubicLock + ')';
                } else {
                    document.getElementById('resLocker').textContent = 'SIN CASILLERO ASIGNADO';
                }

                const tieneRiesgo = document.querySelector('input[name="txtEsPersonalRiesgo"]:checked').value;
                if (tieneRiesgo === 'SI') {
                    const dSel = document.getElementById('cboDiagnosticoComorbilidad').value;
                    const dOtro = document.getElementById('txtOtraComorbilidad').value.trim().toUpperCase();
                    const diagFinal = (dSel === 'OTRO') ? (dOtro || 'OTRO') : dSel;
                    document.getElementById('resRiesgo').textContent = 'SÍ: ' + diagFinal;
                } else {
                    document.getElementById('resRiesgo').textContent = 'SIN FACTOR DE RIESGO';
                }

                sincronizarInputIdiomasMulti();
                const idVal = document.getElementById('txtIdiomas').value;
                document.getElementById('resIdiomas').textContent = (idVal === 'NINGUNO') ? 'SOLO ESPAÑOL' : idVal;

                const rowEsp1 = document.getElementById('rowResEsp1');
                const rowEsp2 = document.getElementById('rowResEsp2');
                const resDocs = document.getElementById('resDocsAdjuntos');

                if (esPlazaTecnicaEnfermeria()) {
                    document.getElementById('resGradoCarrera').textContent = 'TITULADO TÉCNICO — TÉCNICA EN ENFERMERÍA';
                    rowEsp1.style.display = 'none';
                    rowEsp2.style.display = 'none';
                    document.getElementById('resPosgrados').textContent = 'NO APLICA';
                    document.getElementById('resColegiaturaCep').textContent = 'NO APLICA';
                    if (resDocs) resDocs.innerHTML = '<span class="badge bg-light text-secondary border">No requiere adjuntos</span>';
                } else if (esPlazaAdministrativa()) {
                    sincronizarFormacionAdmin();
                    const g = document.getElementById('txtGradoAcademico').value;
                    const c = document.getElementById('txtCarrera').value;
                    const univ = document.getElementById('txtUniversidad').value.trim().toUpperCase();
                    let txtForm = (g === 'SECUNDARIA COMPLETA') ? 'SECUNDARIA COMPLETA' : (g + ' — ' + c);
                    if (univ && univ !== 'NO APLICA') txtForm += ' (' + univ + ')';
                    document.getElementById('resGradoCarrera').textContent = txtForm;
                    rowEsp1.style.display = 'none';
                    rowEsp2.style.display = 'none';
                    document.getElementById('resPosgrados').textContent = 'NO APLICA';
                    document.getElementById('resColegiaturaCep').textContent = 'NO APLICA';
                    if (resDocs) resDocs.innerHTML = '<span class="badge bg-light text-secondary border">No requiere adjuntos</span>';
                } else {
                    document.getElementById('resGradoCarrera').textContent = 'LICENCIADO — ENFERMERÍA';
                    rowEsp1.style.display = 'grid';

                    const tieneEsp = document.querySelector('input[name="txtTieneEsp"]:checked').value;
                    if (tieneEsp === 'SI') {
                        document.getElementById('resEspecialidad1').textContent = obtenerDetalleEspecialidadResumen(1);
                        if (document.getElementById('txtTieneEsp2').value === 'SI') {
                            rowEsp2.style.display = 'grid';
                            document.getElementById('resEspecialidad2').textContent = obtenerDetalleEspecialidadResumen(2);
                        } else {
                            rowEsp2.style.display = 'none';
                        }
                    } else {
                        document.getElementById('resEspecialidad1').textContent = 'NINGUNA';
                        rowEsp2.style.display = 'none';
                    }

                    const tM = document.querySelector('input[name="txtTieneMaestria"]:checked').value;
                    const tD = document.querySelector('input[name="txtTieneDoctorado"]:checked').value;
                    let pos = [];
                    if (tM === 'SI') pos.push('MAESTRÍA: ' + (document.getElementById('txtMencionMaestria').value.trim().toUpperCase() || 'SÍ'));
                    if (tD === 'SI') pos.push('DOCTORADO: ' + (document.getElementById('txtMencionDoctorado').value.trim().toUpperCase() || 'SÍ'));
                    document.getElementById('resPosgrados').textContent = pos.length > 0 ? pos.join(' / ') : 'NINGUNO';

                    const cep = document.getElementById('txtColegiaturaCep').value.trim() || '-';
                    const vigRaw = document.getElementById('txtVigenciaHab').value;
                    const vigVisual = formatearFechaVisual(vigRaw);
                    const estadoHab = document.getElementById('cboEstadoHab').value;
                    let badgeHab = '<span class="badge bg-success-subtle text-success border border-success-subtle ms-1 px-2 py-0">HÁBIL</span>';
                    if (estadoHab === 'POR VENCER') {
                        badgeHab = '<span class="badge bg-warning-subtle text-warning-emphasis border border-warning-subtle ms-1 px-2 py-0">POR VENCER</span>';
                    } else if (estadoHab === 'NO HABIL') {
                        badgeHab = '<span class="badge bg-danger-subtle text-danger border border-danger-subtle ms-1 px-2 py-0">NO HÁBIL</span>';
                    }
                    document.getElementById('resColegiaturaCep').innerHTML = '<span>CEP ' + cep + '</span> &bull; <span>Vig: ' + vigVisual + '</span> ' + badgeHab;

                    if (resDocs) {
                        let pills = '';
                        if (urlBlobSunedu) {
                            pills += '<a href="javascript:void(0)" class="ficha-doc-pill" onclick="verVistaPreviaPdf(\'SUNEDU\')"><i class="bi bi-file-earmark-pdf-fill"></i> Constancia SUNEDU</a>';
                        }
                        if (urlBlobCep) {
                            pills += '<a href="javascript:void(0)" class="ficha-doc-pill" onclick="verVistaPreviaPdf(\'CEP\')"><i class="bi bi-shield-check"></i> Habilitación CEP</a>';
                        }
                        resDocs.innerHTML = pills || '<span class="text-muted small">Sin adjuntos</span>';
                    }
                }
            }

            document.addEventListener('DOMContentLoaded', function () {
                evaluarRegimenLaboral();
                evaluarPlazaSeleccionada();
                cambiarTieneEspecialidad('NO');
                cambiarPosgrado('MAESTRIA', 'NO');
                cambiarPosgrado('DOCTORADO', 'NO');
                cambiarTieneLocker('NO');
                cambiarPersonalRiesgo('NO');
                cambiarTieneIdiomas('NO');
                renderizarChipsIdiomasMulti();
                actualizarBarraStepper();
            });
        </script>
    </body>
</html>
