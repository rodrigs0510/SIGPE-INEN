<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>SIGPE-INEN | Registro de Personal</title>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/sigpe.css">
        <style>
            body.registro-screen {
                margin: 0;
                padding: 0.85rem 1rem;
                min-height: 100vh;
                display: flex !important;
                flex-direction: column;
                align-items: center;
                justify-content: center;
                overflow-x: hidden;
            }
            @media (min-width: 992px) {
                body.registro-screen {
                    height: 100vh;
                    overflow: hidden;
                }
            }
            @media (max-width: 991.98px) {
                body.registro-screen {
                    height: auto;
                    justify-content: flex-start;
                    padding: 0.5rem;
                    overflow-y: auto;
                }
            }
            .registro-full-wrapper {
                width: 100% !important;
                max-width: 1120px !important;
                margin: 0 auto;
                display: flex;
                flex-direction: column;
                justify-content: center;
            }
            .registro-card-container {
                width: 100% !important;
                max-width: 1120px !important;
                background: #ffffff;
                border-radius: 16px;
                box-shadow: 0 22px 50px rgba(0, 20, 50, 0.35);
                overflow: hidden;
                display: flex;
                flex-direction: column;
                max-height: calc(100vh - 1.7rem);
            }
            .registro-form-layout {
                display: flex;
                flex-direction: column;
                flex: 1;
                overflow: hidden;
            }
            @media (max-width: 991.98px) {
                .registro-card-container {
                    max-height: none;
                    border-radius: 12px;
                }
                .registro-form-layout {
                    overflow: visible;
                }
            }

            /* Barra superior institucional con Logo Oficial INEN */
            .reg-top-bar {
                background: linear-gradient(135deg, #003060 0%, #00458b 100%);
                color: #ffffff;
                padding: 0.85rem 1.5rem;
                display: flex;
                align-items: center;
                justify-content: space-between;
                gap: 0.85rem;
                flex-shrink: 0;
                flex-wrap: wrap;
            }
            .reg-brand-left {
                display: flex;
                align-items: center;
                gap: 0.85rem;
                min-width: 0;
            }
            .reg-logo-badge {
                height: 44px;
                padding: 4px 10px;
                border-radius: 10px;
                background: #ffffff;
                display: flex;
                align-items: center;
                justify-content: center;
                flex-shrink: 0;
                box-shadow: 0 3px 8px rgba(0, 0, 0, 0.18);
            }
            .reg-logo-badge img {
                height: 36px;
                width: auto;
                object-fit: contain;
                display: block;
            }
            .reg-brand-titles h1 {
                font-size: 1.02rem;
                font-weight: 800;
                margin: 0;
                letter-spacing: -0.2px;
                color: #ffffff;
            }
            .reg-brand-titles p {
                font-size: 0.76rem;
                margin: 0;
                color: rgba(255, 255, 255, 0.85);
                font-weight: 500;
            }
            .btn-volver-login {
                background: rgba(255, 255, 255, 0.14);
                color: #ffffff;
                border: 1px solid rgba(255, 255, 255, 0.28);
                border-radius: 8px;
                padding: 0.42rem 0.9rem;
                font-size: 0.82rem;
                font-weight: 700;
                text-decoration: none;
                display: inline-flex;
                align-items: center;
                gap: 0.4rem;
                transition: all 0.2s;
                white-space: nowrap;
            }
            .btn-volver-login:hover {
                background: #ffffff;
                color: #003060;
            }
            @media (max-width: 575.98px) {
                .reg-top-bar {
                    padding: 0.75rem 1rem;
                }
                .reg-brand-titles h1 {
                    font-size: 0.92rem;
                }
                .reg-brand-titles p {
                    font-size: 0.7rem;
                }
            }

            /* Stepper horizontal adaptable */
            .stepper-bar {
                background: #f8fafc;
                border-bottom: 1px solid #e2e8f0;
                padding: 0.6rem 1.4rem;
                display: flex;
                align-items: center;
                justify-content: space-between;
                gap: 0.45rem;
                flex-shrink: 0;
                overflow-x: auto;
                scrollbar-width: thin;
            }
            .step-indicator {
                display: flex;
                align-items: center;
                gap: 0.45rem;
                padding: 0.32rem 0.7rem;
                border-radius: 999px;
                font-size: 0.79rem;
                font-weight: 700;
                color: #64748b;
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
                font-size: 0.75rem;
                font-weight: 800;
            }
            .step-indicator.active {
                background: #eff6ff;
                color: #00458b;
                box-shadow: inset 0 0 0 1px #bfdbfe;
            }
            .step-indicator.active .step-num {
                background: #00458b;
                color: #ffffff;
            }
            .step-indicator.done {
                color: #059669;
            }
            .step-indicator.done .step-num {
                background: #10b981;
                color: #ffffff;
            }
            .step-indicator.skipped {
                opacity: 0.42;
                text-decoration: line-through;
            }

            /* Cuerpo del paso activo */
            .wizard-body-area {
                padding: 1.25rem 1.65rem;
                overflow-y: auto;
                flex: 1;
            }
            @media (max-width: 991.98px) {
                .wizard-body-area {
                    overflow-y: visible;
                    padding: 1rem;
                }
            }
            .wizard-step-pane {
                display: none;
                animation: fadeStep 0.2s ease-out;
            }
            .wizard-step-pane.active {
                display: block;
            }
            @keyframes fadeStep {
                from { opacity: 0; transform: translateY(4px); }
                to { opacity: 1; transform: translateY(0); }
            }

            .step-header-compact {
                display: flex;
                align-items: center;
                justify-content: space-between;
                margin-bottom: 1rem;
                padding-bottom: 0.6rem;
                border-bottom: 1px solid #e2e8f0;
                gap: 0.5rem;
                flex-wrap: wrap;
            }
            .step-header-compact h2 {
                font-size: 1.12rem;
                font-weight: 800;
                color: #0f172a;
                margin: 0;
                display: flex;
                align-items: center;
                gap: 0.5rem;
            }
            .step-header-compact h2 i {
                color: #00458b;
            }
            .step-header-compact span.step-sub {
                font-size: 0.82rem;
                color: #64748b;
                font-weight: 500;
            }

            /* Grids responsivos para PC, Tablet y Celular */
            .grid-4-cols {
                display: grid;
                grid-template-columns: repeat(4, minmax(0, 1fr));
                gap: 0.95rem 1rem;
                align-items: end;
            }
            .grid-3-cols {
                display: grid;
                grid-template-columns: repeat(3, minmax(0, 1fr));
                gap: 1rem 1.1rem;
                align-items: end;
            }
            .grid-2-cols {
                display: grid;
                grid-template-columns: repeat(2, minmax(0, 1fr));
                gap: 1rem 1.2rem;
                align-items: end;
            }
            @media (max-width: 991.98px) {
                .grid-4-cols {
                    grid-template-columns: repeat(2, minmax(0, 1fr));
                }
            }
            @media (max-width: 767.98px) {
                .grid-4-cols, .grid-3-cols, .grid-2-cols {
                    grid-template-columns: 1fr;
                    gap: 0.85rem;
                }
            }

            .field-col {
                display: flex;
                flex-direction: column;
                justify-content: flex-end;
                min-width: 0;
            }
            .form-label-inst {
                font-size: 0.83rem;
                font-weight: 700;
                color: #1e293b;
                margin-bottom: 0.35rem;
                display: flex;
                align-items: center;
                justify-content: space-between;
                line-height: 1.25;
                gap: 0.35rem;
            }

            /* Cajas de entrada uniformes de 45px */
            .wizard-body-area .input-pill-box {
                margin-bottom: 0 !important;
                position: relative !important;
                display: flex !important;
                align-items: center !important;
                background: #f8fafc;
                border: 1.5px solid #cbd5e1;
                border-radius: 10px;
                padding: 0 0.85rem !important;
                height: 45px !important;
                min-height: 45px !important;
                max-height: 45px !important;
                box-sizing: border-box !important;
                transition: border-color 0.2s, box-shadow 0.2s, background 0.2s;
            }
            .wizard-body-area .input-pill-box:focus-within {
                background: #ffffff;
                border-color: #00458b;
                box-shadow: 0 0 0 3px rgba(0, 69, 139, 0.12);
            }
            .wizard-body-area .input-pill-box.disabled-box {
                background: #f1f5f9 !important;
                border-color: #e2e8f0 !important;
                opacity: 0.9;
            }
            .wizard-body-area .input-pill-box i {
                position: static !important;
                transform: none !important;
                color: #64748b;
                font-size: 1rem !important;
                margin-right: 0.6rem !important;
                flex-shrink: 0;
            }
            .wizard-body-area .input-pill-box input,
            .wizard-body-area .input-pill-box select {
                border: none !important;
                background: transparent !important;
                width: 100% !important;
                height: 100% !important;
                padding: 0 !important;
                margin: 0 !important;
                font-size: 0.9rem !important;
                font-weight: 600 !important;
                color: #0f172a !important;
                outline: none !important;
                box-shadow: none !important;
            }

            /* Paso 1: Tarjeta Unificada Institucional */
            .step1-unified-container {
                display: grid;
                grid-template-columns: 220px 1fr;
                background: #ffffff;
                border: 1.5px solid #cbd5e1;
                border-radius: 14px;
                box-shadow: 0 4px 16px rgba(15, 23, 42, 0.04);
                overflow: hidden;
            }
            @media (max-width: 860px) {
                .step1-unified-container {
                    grid-template-columns: 1fr;
                }
            }
            .step1-photo-pane {
                background: #f8fafc;
                border-right: 1.5px solid #e2e8f0;
                padding: 1.2rem 1rem;
                display: flex;
                flex-direction: column;
                align-items: center;
                justify-content: center;
                text-align: center;
                gap: 0.6rem;
            }
            @media (max-width: 860px) {
                .step1-photo-pane {
                    border-right: none;
                    border-bottom: 1.5px solid #e2e8f0;
                }
            }
            .photo-square-title {
                font-size: 0.76rem;
                font-weight: 800;
                color: #003060;
                text-transform: uppercase;
                letter-spacing: 0.4px;
            }
            .photo-square-frame {
                width: 144px;
                height: 144px;
                border-radius: 12px;
                background: #ffffff;
                border: 2px dashed #94a3b8;
                display: flex;
                flex-direction: column;
                align-items: center;
                justify-content: center;
                overflow: hidden;
                position: relative;
                box-shadow: 0 3px 12px rgba(15, 23, 42, 0.08);
                cursor: pointer;
                transition: all 0.2s;
            }
            .photo-square-frame:hover {
                border-color: #00458b;
                box-shadow: 0 4px 16px rgba(0, 69, 139, 0.15);
            }
            .photo-square-frame.has-photo {
                border-style: solid;
                border-color: #059669;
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
                gap: 0.3rem;
                color: #64748b;
                padding: 0.5rem;
            }
            .photo-square-placeholder i {
                font-size: 2.5rem;
                color: #94a3b8;
                line-height: 1;
            }
            .photo-square-placeholder span {
                font-size: 0.72rem;
                font-weight: 600;
                color: #64748b;
            }
            .photo-square-actions {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 0.45rem;
                width: 144px;
            }
            .btn-photo-act {
                border-radius: 8px;
                padding: 0.42rem 0.5rem;
                font-size: 0.76rem;
                font-weight: 700;
                display: inline-flex;
                align-items: center;
                justify-content: center;
                gap: 0.3rem;
                cursor: pointer;
                transition: all 0.18s;
                border: 1px solid transparent;
                white-space: nowrap;
            }
            .btn-photo-act.primary {
                background: #00458b;
                color: #ffffff;
            }
            .btn-photo-act.primary:hover {
                background: #003060;
            }
            .btn-photo-act.outline {
                background: #ffffff;
                color: #00458b;
                border-color: #cbd5e1;
            }
            .btn-photo-act.outline:hover {
                background: #eff6ff;
                border-color: #93c5fd;
            }

            .step1-fields-pane {
                background: #ffffff;
                padding: 1.35rem 1.4rem;
                display: flex;
                flex-direction: column;
                justify-content: center;
                gap: 1.15rem;
            }
            .step1-row-top {
                display: grid;
                grid-template-columns: 1.1fr 1.1fr 1fr;
                gap: 1rem;
                align-items: end;
            }
            .step1-row-bottom {
                display: grid;
                grid-template-columns: 1.3fr 1.3fr 0.9fr;
                gap: 1rem;
                align-items: end;
            }
            @media (max-width: 767.98px) {
                .step1-fields-pane {
                    padding: 1rem;
                }
                .step1-row-top, .step1-row-bottom {
                    grid-template-columns: 1fr;
                    gap: 0.85rem;
                }
            }

            /* Botones Toggle Sí / No de 45px */
            .radio-toggle-group {
                display: flex;
                gap: 0.5rem;
                height: 45px !important;
                min-height: 45px !important;
                max-height: 45px !important;
                margin-bottom: 0 !important;
                box-sizing: border-box;
            }
            .radio-toggle-btn {
                flex: 1;
                border: 1.5px solid #cbd5e1;
                background: #f8fafc;
                color: #475569;
                border-radius: 10px;
                font-size: 0.88rem;
                font-weight: 700;
                display: flex;
                align-items: center;
                justify-content: center;
                gap: 0.35rem;
                cursor: pointer;
                transition: all 0.15s;
                user-select: none;
                margin: 0 !important;
                height: 100%;
            }
            .radio-toggle-btn input {
                display: none;
            }
            .radio-toggle-btn.selected {
                background: #eff6ff;
                border-color: #00458b;
                color: #00458b;
                box-shadow: 0 0 0 2px rgba(0, 69, 139, 0.1);
            }

            /* Tarjetas limpias para Especialidades, Posgrado e Idiomas */
            .esp-item-card {
                background: #ffffff;
                border: 1.5px solid #cbd5e1;
                border-radius: 12px;
                padding: 0.85rem 1rem;
                margin-top: 0.75rem;
                box-shadow: 0 2px 8px rgba(15, 23, 42, 0.03);
            }
            .esp-item-top {
                display: flex;
                align-items: center;
                justify-content: space-between;
                margin-bottom: 0.65rem;
                padding-bottom: 0.4rem;
                border-bottom: 1px dashed #e2e8f0;
                flex-wrap: wrap;
                gap: 0.5rem;
            }
            .esp-badge-title {
                font-size: 0.8rem;
                font-weight: 800;
                color: #00458b;
                background: #eff6ff;
                border: 1px solid #bfdbfe;
                padding: 0.2rem 0.65rem;
                border-radius: 6px;
                display: inline-flex;
                align-items: center;
                gap: 0.35rem;
            }

            /* Chips de Idiomas */
            .idiomas-chips-container {
                display: flex;
                flex-wrap: wrap;
                gap: 0.45rem;
                margin-top: 0.65rem;
            }
            .idioma-chip-badge {
                background: #eff6ff;
                color: #00458b;
                border: 1px solid #93c5fd;
                border-radius: 8px;
                padding: 0.3rem 0.65rem;
                font-size: 0.78rem;
                font-weight: 700;
                display: inline-flex;
                align-items: center;
                gap: 0.45rem;
            }
            .idioma-chip-badge button {
                background: transparent;
                border: none;
                color: #dc2626;
                font-size: 0.85rem;
                padding: 0;
                line-height: 1;
                cursor: pointer;
                display: inline-flex;
                align-items: center;
            }

            /* Bloque de Subida de Documento PDF */
            .doc-upload-footer-card {
                margin-top: 0.85rem;
                background: linear-gradient(90deg, #f8fafc 0%, #eff6ff 100%);
                border: 1.5px solid #cbd5e1;
                border-radius: 12px;
                padding: 0.8rem 1.05rem;
                display: flex;
                align-items: center;
                justify-content: space-between;
                gap: 1rem;
                flex-wrap: wrap;
                transition: border-color 0.2s, background 0.2s;
            }
            .doc-upload-footer-card.has-file {
                background: linear-gradient(90deg, #f0fdf4 0%, #f8fafc 100%);
                border-color: #86efac;
            }
            .doc-upload-info-col {
                flex: 1;
                min-width: 240px;
                display: flex;
                flex-direction: column;
                gap: 0.32rem;
            }
            .doc-upload-title-row {
                display: flex;
                align-items: center;
                gap: 0.55rem;
                flex-wrap: wrap;
            }
            .doc-upload-title {
                font-size: 0.88rem;
                font-weight: 800;
                color: #0f172a;
                display: inline-flex;
                align-items: center;
                gap: 0.4rem;
            }
            .doc-guide-inline {
                font-size: 0.77rem;
                color: #334155;
                display: flex;
                align-items: center;
                flex-wrap: wrap;
                gap: 0.35rem;
                line-height: 1.35;
            }
            .guide-step-num {
                width: 18px;
                height: 18px;
                border-radius: 50%;
                background: #00458b;
                color: #ffffff;
                font-size: 0.66rem;
                font-weight: 800;
                display: inline-flex;
                align-items: center;
                justify-content: center;
                flex-shrink: 0;
            }
            .doc-upload-actions-col {
                display: flex;
                align-items: center;
                gap: 0.75rem;
                flex-shrink: 0;
            }
            @media (max-width: 575.98px) {
                .doc-upload-actions-col {
                    width: 100%;
                    justify-content: stretch;
                }
                .doc-upload-actions-col .btn-upload-pdf-uniform {
                    width: 100%;
                }
            }
            .btn-upload-pdf-uniform {
                height: 42px;
                padding: 0 1.15rem;
                border-radius: 9px;
                font-size: 0.85rem;
                font-weight: 700;
                display: inline-flex;
                align-items: center;
                justify-content: center;
                gap: 0.4rem;
                white-space: nowrap;
            }
            .pdf-mini-preview-wrap {
                display: none;
                align-items: center;
                gap: 0.65rem;
                background: #ffffff;
                border: 1px solid #86efac;
                border-radius: 10px;
                padding: 0.35rem 0.55rem;
                box-shadow: 0 2px 6px rgba(22, 163, 74, 0.08);
                flex-wrap: wrap;
            }
            .pdf-mini-thumb-box {
                width: 130px;
                height: 84px;
                border-radius: 6px;
                overflow: hidden;
                border: 1px solid #cbd5e1;
                background: #f1f5f9;
                position: relative;
                flex-shrink: 0;
            }
            .pdf-mini-thumb-box iframe {
                width: 200%;
                height: 200%;
                transform: scale(0.5);
                transform-origin: 0 0;
                border: none;
                pointer-events: none;
                background: #ffffff;
            }
            .pdf-mini-meta {
                display: flex;
                flex-direction: column;
                gap: 0.25rem;
                min-width: 120px;
                max-width: 185px;
            }
            .pdf-mini-name {
                font-size: 0.76rem;
                font-weight: 800;
                color: #0f172a;
                white-space: nowrap;
                overflow: hidden;
                text-overflow: ellipsis;
            }
            .pdf-mini-status {
                font-size: 0.7rem;
                font-weight: 700;
                color: #15803d;
                display: flex;
                align-items: center;
                gap: 0.25rem;
            }
            .pdf-mini-btns {
                display: flex;
                align-items: center;
                gap: 0.35rem;
            }

            /* ========================================================= */
            /* PASO 6: FICHA DE CONFIRMACIÓN (ADAPTABLE A CELULAR Y PC)  */
            /* ========================================================= */
            .ficha-hero-card {
                background: linear-gradient(135deg, #002b56 0%, #00458b 100%);
                border-radius: 14px;
                padding: 1.1rem 1.3rem;
                color: #ffffff;
                display: flex;
                align-items: center;
                gap: 1.15rem;
                box-shadow: 0 4px 16px rgba(0, 43, 86, 0.18);
                margin-bottom: 0.95rem;
            }
            @media (max-width: 575.98px) {
                .ficha-hero-card {
                    flex-direction: column;
                    text-align: center;
                    padding: 1rem;
                }
                .ficha-hero-name-row, .ficha-hero-chips {
                    justify-content: center;
                }
            }
            .ficha-hero-photo-wrap {
                width: 92px;
                height: 92px;
                border-radius: 12px;
                border: 2.5px solid #ffffff;
                background: #ffffff;
                overflow: hidden;
                flex-shrink: 0;
                box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
                display: flex;
                align-items: center;
                justify-content: center;
            }
            .ficha-hero-photo-wrap img {
                width: 100%;
                height: 100%;
                object-fit: cover;
                display: none;
            }
            .ficha-hero-photo-wrap i {
                font-size: 2.5rem;
                color: #94a3b8;
            }
            .ficha-hero-info {
                flex: 1;
                min-width: 0;
            }
            .ficha-hero-name-row {
                display: flex;
                align-items: center;
                gap: 0.6rem;
                flex-wrap: wrap;
                margin-bottom: 0.45rem;
            }
            .ficha-hero-name {
                font-size: 1.12rem;
                font-weight: 800;
                letter-spacing: -0.2px;
                color: #ffffff;
                margin: 0;
                word-break: break-word;
            }
            .ficha-hero-cargo-badge {
                background: #38bdf8;
                color: #082f49;
                font-size: 0.72rem;
                font-weight: 800;
                padding: 0.22rem 0.6rem;
                border-radius: 6px;
                text-transform: uppercase;
                letter-spacing: 0.3px;
            }
            .ficha-hero-chips {
                display: flex;
                flex-wrap: wrap;
                gap: 0.45rem;
            }
            .ficha-hero-chip {
                background: rgba(255, 255, 255, 0.15);
                border: 1px solid rgba(255, 255, 255, 0.25);
                border-radius: 6px;
                padding: 0.22rem 0.55rem;
                font-size: 0.74rem;
                font-weight: 600;
                color: #f8fafc;
                display: inline-flex;
                align-items: center;
                gap: 0.32rem;
            }
            .ficha-hero-chip i {
                color: #7dd3fc;
                font-size: 0.8rem;
            }

            .ficha-sections-grid {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 1rem;
                align-items: start;
            }
            @media (max-width: 860px) {
                .ficha-sections-grid {
                    grid-template-columns: 1fr;
                }
            }
            .ficha-block-card {
                background: #ffffff;
                border: 1.5px solid #e2e8f0;
                border-radius: 12px;
                box-shadow: 0 3px 12px rgba(15, 23, 42, 0.04);
                display: flex;
                flex-direction: column;
                overflow: hidden;
            }
            .ficha-block-header {
                background: #f8fafc;
                border-bottom: 1px solid #e2e8f0;
                padding: 0.6rem 0.95rem;
                font-size: 0.78rem;
                font-weight: 800;
                color: #003060;
                display: flex;
                align-items: center;
                gap: 0.45rem;
                text-transform: uppercase;
                letter-spacing: 0.3px;
            }
            .ficha-block-body {
                padding: 0.8rem 0.95rem;
                display: flex;
                flex-direction: column;
                gap: 0.55rem;
            }
            .ficha-kv-row {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 0.6rem;
            }
            .ficha-kv-row.single-col {
                grid-template-columns: 1fr;
            }
            @media (max-width: 575.98px) {
                .ficha-kv-row {
                    grid-template-columns: 1fr;
                }
            }
            .ficha-kv-box {
                background: #f8fafc;
                border: 1px solid #e2e8f0;
                border-radius: 8px;
                padding: 0.45rem 0.68rem;
                min-width: 0;
            }
            .ficha-kv-box .k-label {
                font-size: 0.68rem;
                font-weight: 700;
                text-transform: uppercase;
                letter-spacing: 0.03em;
                color: #64748b;
                margin-bottom: 0.14rem;
            }
            .ficha-kv-box .k-value {
                font-size: 0.82rem;
                font-weight: 700;
                color: #0f172a;
                word-break: break-word;
                line-height: 1.35;
            }
            .ficha-doc-pill {
                display: inline-flex;
                align-items: center;
                gap: 0.3rem;
                padding: 0.22rem 0.6rem;
                border-radius: 6px;
                font-size: 0.74rem;
                font-weight: 700;
                cursor: pointer;
                transition: all 0.18s;
                text-decoration: none !important;
            }
            .ficha-doc-pill.pdf-sunedu {
                background: #ecfdf5;
                color: #047857;
                border: 1px solid #a7f3d0;
            }
            .ficha-doc-pill.pdf-cep {
                background: #eff6ff;
                color: #00458b;
                border: 1px solid #bfdbfe;
            }

            /* Pie de navegación del Wizard */
            .wizard-footer-bar {
                background: #f8fafc;
                border-top: 1px solid #e2e8f0;
                padding: 0.85rem 1.65rem;
                display: flex;
                align-items: center;
                justify-content: space-between;
                gap: 0.75rem;
                flex-shrink: 0;
                flex-wrap: wrap;
            }
            @media (max-width: 575.98px) {
                .wizard-footer-bar {
                    padding: 0.75rem 1rem;
                }
            }
            .btn-wiz-nav {
                border-radius: 10px;
                padding: 0.58rem 1.25rem;
                font-size: 0.88rem;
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
                background: #00458b;
                color: #ffffff;
                box-shadow: 0 4px 12px rgba(0, 69, 139, 0.25);
            }
            .btn-wiz-next:hover {
                background: #003060;
            }
            .btn-wiz-submit {
                background: #059669;
                color: #ffffff;
                box-shadow: 0 4px 14px rgba(5, 150, 105, 0.3);
            }
            .btn-wiz-submit:hover {
                background: #047857;
            }
        </style>
    </head>
    <body class="registro-screen">

        <div class="registro-full-wrapper">
            <div class="registro-card-container">

                <!-- CABECERA INSTITUCIONAL -->
                <div class="reg-top-bar">
                    <div class="reg-brand-left">
                        <div class="reg-logo-badge">
                            <img src="${pageContext.request.contextPath}/img/logo-inen.png" alt="Logo INEN" onerror="this.src='${pageContext.request.contextPath}/img/logo_inen_oficial.png'">
                        </div>
                        <div class="reg-brand-titles">
                            <h1>Registro de Personal — Departamento de Enfermería</h1>
                            <p>Instituto Nacional de Enfermedades Neoplásicas | SIGPE-INEN</p>
                        </div>
                    </div>
                    <a href="Controlador?accion=login" class="btn-volver-login">
                        <i class="bi bi-arrow-left"></i> Volver al Login
                    </a>
                </div>

                <!-- STEPPER DE PROGRESO -->
                <div class="stepper-bar" id="wizardStepper">
                    <div class="step-indicator active" id="ind-step-1">
                        <span class="step-num">1</span> <span>Identificación</span>
                    </div>
                    <div class="step-indicator" id="ind-step-2">
                        <span class="step-num">2</span> <span>Contacto</span>
                    </div>
                    <div class="step-indicator" id="ind-step-3">
                        <span class="step-num">3</span> <span>Datos Laborales</span>
                    </div>
                    <div class="step-indicator" id="ind-step-4">
                        <span class="step-num">4</span> <span>Formación</span>
                    </div>
                    <div class="step-indicator" id="ind-step-5">
                        <span class="step-num">5</span> <span>Colegiatura CEP</span>
                    </div>
                    <div class="step-indicator" id="ind-step-6">
                        <span class="step-num">6</span> <span>Confirmación</span>
                    </div>
                </div>

                <% String errorMsg = (String) request.getAttribute("errorRegistro");
                   if (errorMsg != null && !errorMsg.isEmpty()) { %>
                <div class="alert alert-danger m-2 py-2 px-3 small fw-semibold border-0 rounded-3 d-flex align-items-center gap-2">
                    <i class="bi bi-exclamation-octagon-fill fs-6"></i>
                    <span><%= errorMsg %></span>
                </div>
                <% } %>

                <form action="Controlador" method="POST" enctype="multipart/form-data" id="formRegistro" class="registro-form-layout">
                    <input type="hidden" name="accion" value="guardarregistro">
                    <input type="hidden" name="txtFotoBase64" id="txtFotoBase64" value="">
                    <input type="hidden" name="txtFotoPerfil" id="txtFotoPerfil" value="default_nurse.png">
                    <input type="hidden" name="txtArchivoSunedu" id="txtArchivoSunedu" value="constancia_sunedu.pdf">
                    <input type="hidden" name="txtArchivoHabilitacion" id="txtArchivoHabilitacion" value="constancia_cep.pdf">
                    <input type="hidden" name="txtArchivoDni" id="txtArchivoDni" value="documento_identidad.pdf">

                    <div class="wizard-body-area">

                        <!-- ========================================================= -->
                        <!-- PASO 1: IDENTIFICACIÓN PERSONAL                           -->
                        <!-- ========================================================= -->
                        <div class="wizard-step-pane active" id="step-1">
                            <div class="step-header-compact">
                                <h2><i class="bi bi-person-vcard-fill"></i> 1. Identificación Personal</h2>
                                <span class="step-sub">Fotografía de perfil y datos personales</span>
                            </div>

                            <div class="step1-unified-container">
                                <!-- Panel Izquierdo: Fotografía -->
                                <div class="step1-photo-pane">
                                    <div class="photo-square-title"><i class="bi bi-person-bounding-box me-1"></i> Foto de Perfil *</div>
                                    <div class="photo-square-frame" id="photoPreviewCircle" onclick="document.getElementById('fileFotoInput').click()" title="Subir fotografía">
                                        <div class="photo-square-placeholder" id="photoPlaceholder">
                                            <i class="bi bi-person-square"></i>
                                            <span>Seleccionar foto</span>
                                        </div>
                                        <img id="imgFotoPreview" src="" alt="Vista previa">
                                    </div>
                                    <div style="font-size:0.7rem; color:#64748b; font-weight:600;" id="lblEstadoFoto">Tamaño carnet</div>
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

                                <!-- Panel Derecho: Datos de Identidad -->
                                <div class="step1-fields-pane">
                                    <div class="step1-row-top">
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
                                            <label class="form-label-inst">N° de Documento *</label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-123"></i>
                                                <input type="text" name="txtDni" id="txtDni" placeholder="Ingrese número" required maxlength="8" oninput="validarInputDocumento(this)">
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

                                    <div class="step1-row-bottom">
                                        <div class="field-col">
                                            <label class="form-label-inst">Apellidos *</label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-person-badge"></i>
                                                <input type="text" name="txtApellidos" id="txtApellidos" placeholder="Ingrese apellidos" required style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                            </div>
                                        </div>

                                        <div class="field-col">
                                            <label class="form-label-inst">Nombres *</label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-person"></i>
                                                <input type="text" name="txtNombres" id="txtNombres" placeholder="Ingrese nombres" required style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                            </div>
                                        </div>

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
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- ========================================================= -->
                        <!-- PASO 2: CONTACTO Y DIRECCIÓN                              -->
                        <!-- ========================================================= -->
                        <div class="wizard-step-pane" id="step-2">
                            <div class="step-header-compact">
                                <h2><i class="bi bi-geo-alt-fill"></i> 2. Contacto y Dirección</h2>
                                <span class="step-sub">Teléfonos, correo electrónico y domicilio</span>
                            </div>

                            <div class="grid-3-cols">
                                <div class="field-col">
                                    <label class="form-label-inst">N° de Celular *</label>
                                    <div class="input-pill-box">
                                        <i class="bi bi-phone"></i>
                                        <input type="text" name="txtCelPersonal" id="txtCelPersonal" placeholder="Ingrese celular" required maxlength="9" oninput="this.value = this.value.replace(/[^0-9]/g, '')">
                                    </div>
                                </div>

                                <div class="field-col">
                                    <label class="form-label-inst">N° de Celular de Emergencia *</label>
                                    <div class="input-pill-box">
                                        <i class="bi bi-telephone-plus"></i>
                                        <input type="text" name="txtCelEmergencia" id="txtCelEmergencia" placeholder="Ingrese celular de emergencia" required maxlength="9" oninput="this.value = this.value.replace(/[^0-9]/g, '')">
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

                            <div class="grid-2-cols mt-3">
                                <div class="field-col">
                                    <label class="form-label-inst">¿Cuenta con Celular Institucional? *</label>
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
                                    <label class="form-label-inst" id="lblInputCelInst">N° de Celular Institucional</label>
                                    <div class="input-pill-box disabled-box" id="boxInputCelInst">
                                        <i class="bi bi-telephone-inbound"></i>
                                        <input type="text" name="txtCelInstitucional" id="txtCelInstitucional" value="NO TIENE" placeholder="NO TIENE" disabled maxlength="9" oninput="this.value = this.value.replace(/[^0-9]/g, '')">
                                    </div>
                                </div>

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
                                    <label class="form-label-inst">Dirección Actual *</label>
                                    <div class="input-pill-box">
                                        <i class="bi bi-house-door"></i>
                                        <input type="text" name="txtDireccion" id="txtDireccion" placeholder="Ingrese dirección" required style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                    </div>
                                </div>
                            </div>

                            <div class="field-col mt-3" id="wrapOtroDistrito" style="display:none;">
                                <label class="form-label-inst">Distrito y Provincia *</label>
                                <div class="input-pill-box">
                                    <i class="bi bi-geo"></i>
                                    <input type="text" name="txtOtroDistrito" id="txtOtroDistrito" placeholder="Ingrese distrito y provincia" style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                </div>
                            </div>
                        </div>

                        <!-- ========================================================= -->
                        <!-- PASO 3: DATOS LABORALES                                   -->
                        <!-- ========================================================= -->
                        <div class="wizard-step-pane" id="step-3">
                            <div class="step-header-compact">
                                <h2><i class="bi bi-hospital-fill"></i> 3. Datos Laborales</h2>
                                <span class="step-sub">Cargo, régimen laboral, código de marcaje e ingreso</span>
                            </div>

                            <div class="grid-2-cols">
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

                                <div class="field-col" id="wrapCodigoMarcaje">
                                    <label class="form-label-inst">
                                        <span>Código de Marcaje <span id="astMarcaje">*</span></span>
                                    </label>
                                    <div class="input-pill-box" id="boxCodigoMarcaje">
                                        <i class="bi bi-fingerprint"></i>
                                        <input type="text" name="txtCodigoMarcaje" id="txtCodigoMarcaje" placeholder="Ingrese código" maxlength="10" oninput="this.value = this.value.replace(/[^0-9]/g, '')">
                                    </div>
                                </div>

                                <div class="field-col">
                                    <label class="form-label-inst">Fecha de Ingreso *</label>
                                    <div class="input-pill-box">
                                        <i class="bi bi-calendar-check"></i>
                                        <input type="date" name="txtFechaInicio" id="txtFechaInicio" required>
                                    </div>
                                </div>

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

                                <div class="field-col" id="wrapServicioAnterior">
                                    <label class="form-label-inst" id="lblServicioAnterior">Servicio Anterior</label>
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
                        </div>

                        <!-- ========================================================= -->
                        <!-- PASO 4: FORMACIÓN ACADÉMICA                               -->
                        <!-- ========================================================= -->
                        <div class="wizard-step-pane" id="step-4">
                            <div class="step-header-compact">
                                <h2><i class="bi bi-mortarboard-fill"></i> 4. Formación Académica</h2>
                                <span class="step-sub" id="subStep4">Grado académico, especialidad, posgrado e idiomas</span>
                            </div>

                            <input type="file" name="fileSunedu" id="fileSuneduInput" accept="application/pdf" class="d-none" onchange="seleccionarPdfAdjunto(this, 'SUNEDU')">
                            <input type="hidden" name="txtGradoAcademico" id="txtGradoAcademico" value="LICENCIADO">
                            <input type="hidden" name="txtCarrera" id="txtCarrera" value="ENFERMERÍA">
                            <input type="hidden" name="txtIdiomas" id="txtIdiomas" value="NINGUNO">

                            <!-- MODO TÉCNICO EN ENFERMERÍA -->
                            <div id="bloqueFormacionTecnico" style="display:none;">
                                <div class="grid-2-cols">
                                    <div class="field-col">
                                        <label class="form-label-inst">Grado Académico</label>
                                        <div class="input-pill-box disabled-box">
                                            <i class="bi bi-patch-check-fill text-success"></i>
                                            <input type="text" value="TITULADO TÉCNICO" readonly>
                                        </div>
                                    </div>
                                    <div class="field-col">
                                        <label class="form-label-inst">Carrera Técnica</label>
                                        <div class="input-pill-box disabled-box">
                                            <i class="bi bi-award-fill text-success"></i>
                                            <input type="text" value="TÉCNICA EN ENFERMERÍA" readonly>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <!-- MODO PERSONAL ADMINISTRATIVO -->
                            <div id="bloqueFormacionAdmin" style="display:none;">
                                <div class="grid-2-cols" id="gridAdminPrincipal">
                                    <div class="field-col">
                                        <label class="form-label-inst">Nivel de Instrucción *</label>
                                        <div class="input-pill-box">
                                            <i class="bi bi-mortarboard"></i>
                                            <select id="cboGradoAdmin" onchange="sincronizarFormacionAdmin()">
                                                <option value="SECUNDARIA COMPLETA">SECUNDARIA COMPLETA</option>
                                                <option value="ESTUDIANTE UNIVERSITARIO">ESTUDIANTE UNIVERSITARIO</option>
                                                <option value="ESTUDIANTE TECNICO">ESTUDIANTE TÉCNICO</option>
                                                <option value="TECNICO TITULADO">TÉCNICO TITULADO</option>
                                                <option value="EGRESADO UNIVERSITARIO">EGRESADO UNIVERSITARIO</option>
                                                <option value="BACHILLER" selected>BACHILLER</option>
                                                <option value="LICENCIADO">LICENCIADO / TITULADO</option>
                                            </select>
                                        </div>
                                    </div>

                                    <div class="field-col" id="colCarreraAdmin">
                                        <label class="form-label-inst" id="lblCarreraAdmin">Carrera *</label>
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
                                </div>

                                <!-- Fila exclusiva para Personal Administrativo Estudiante (Ciclo + Universidad/Instituto) o Otra Carrera -->
                                <div class="grid-2-cols mt-3" id="rowExtrasAdmin" style="display:none;">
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

                                    <div class="field-col" id="wrapUniversidadInst" style="display:none;">
                                        <label class="form-label-inst">Universidad o Instituto *</label>
                                        <div class="input-pill-box">
                                            <i class="bi bi-bank2"></i>
                                            <input type="text" name="txtUniversidad" id="txtUniversidad" placeholder="Ingrese institución" style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                        </div>
                                    </div>

                                    <div class="field-col" id="wrapCarreraOtraAdmin" style="display:none;">
                                        <label class="form-label-inst">Nombre de la Carrera *</label>
                                        <div class="input-pill-box">
                                            <i class="bi bi-pencil-square"></i>
                                            <input type="text" name="txtCarreraOtra" id="txtCarreraOtra" placeholder="Ingrese carrera" style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase(); sincronizarFormacionAdmin();">
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <!-- MODO LICENCIADO EN ENFERMERÍA -->
                            <div id="bloqueFormacionLicenciado">
                                <div class="grid-2-cols">
                                    <div class="field-col">
                                        <label class="form-label-inst">Grado Académico</label>
                                        <div class="input-pill-box disabled-box">
                                            <i class="bi bi-mortarboard-fill text-primary"></i>
                                            <input type="text" id="txtGradoVistaLic" value="LICENCIADO EN ENFERMERÍA" readonly>
                                        </div>
                                    </div>
                                    <div class="field-col">
                                        <label class="form-label-inst">Carrera Profesional</label>
                                        <div class="input-pill-box disabled-box">
                                            <i class="bi bi-heart-pulse-fill text-primary"></i>
                                            <input type="text" id="txtCarreraVistaLic" value="ENFERMERÍA" readonly>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <!-- FILA ORDENADA DE PREGUNTAS (Especialidad, Maestría, Doctorado e Idiomas) -->
                            <div class="grid-4-cols mt-3" id="filaTogglesFormacion">
                                <div class="field-col" id="colToggleSegundaEsp">
                                    <label class="form-label-inst">
                                        <span>¿Cuenta con Especialidad?</span>
                                        <span class="badge bg-primary-subtle text-primary border border-primary-subtle px-2 py-0" id="badgeEspObligatoria" style="display:none; font-size:0.68rem;">Especialista</span>
                                    </label>
                                    <div class="radio-toggle-group" id="wrapToggleEsp">
                                        <label class="radio-toggle-btn selected" id="lblEspNo" onclick="cambiarTieneEspecialidad('NO')">
                                            <input type="radio" name="txtTieneEsp" value="NO" checked>
                                            <i class="bi bi-x-circle"></i> No
                                        </label>
                                        <label class="radio-toggle-btn" id="lblEspSi" onclick="cambiarTieneEspecialidad('SI')">
                                            <input type="radio" name="txtTieneEsp" value="SI">
                                            <i class="bi bi-check-circle-fill"></i> Sí
                                        </label>
                                    </div>
                                </div>

                                <div class="field-col" id="colToggleMaestria">
                                    <label class="form-label-inst">¿Cuenta con Maestría?</label>
                                    <div class="radio-toggle-group">
                                        <label class="radio-toggle-btn selected" id="lblMaesNo" onclick="cambiarPosgrado('MAESTRIA', 'NO')">
                                            <input type="radio" name="txtTieneMaestria" value="NO" checked>
                                            <i class="bi bi-x-circle"></i> No
                                        </label>
                                        <label class="radio-toggle-btn" id="lblMaesSi" onclick="cambiarPosgrado('MAESTRIA', 'SI')">
                                            <input type="radio" name="txtTieneMaestria" value="SI">
                                            <i class="bi bi-check-circle-fill"></i> Sí
                                        </label>
                                    </div>
                                </div>

                                <div class="field-col" id="colToggleDoctorado">
                                    <label class="form-label-inst">¿Cuenta con Doctorado?</label>
                                    <div class="radio-toggle-group">
                                        <label class="radio-toggle-btn selected" id="lblDocNo" onclick="cambiarPosgrado('DOCTORADO', 'NO')">
                                            <input type="radio" name="txtTieneDoctorado" value="NO" checked>
                                            <i class="bi bi-x-circle"></i> No
                                        </label>
                                        <label class="radio-toggle-btn" id="lblDocSi" onclick="cambiarPosgrado('DOCTORADO', 'SI')">
                                            <input type="radio" name="txtTieneDoctorado" value="SI">
                                            <i class="bi bi-check-circle-fill"></i> Sí
                                        </label>
                                    </div>
                                </div>

                                <div class="field-col" id="colToggleIdiomas">
                                    <label class="form-label-inst">¿Domina otro idioma?</label>
                                    <div class="radio-toggle-group">
                                        <label class="radio-toggle-btn selected" id="lblIdiomaNo" onclick="cambiarTieneIdiomas('NO')">
                                            <input type="radio" name="txtTieneIdiomas" value="NO" checked>
                                            <i class="bi bi-x-circle"></i> No
                                        </label>
                                        <label class="radio-toggle-btn" id="lblIdiomaSi" onclick="cambiarTieneIdiomas('SI')">
                                            <input type="radio" name="txtTieneIdiomas" value="SI">
                                            <i class="bi bi-check-circle-fill"></i> Sí
                                        </label>
                                    </div>
                                </div>
                            </div>

                            <!-- PANEL DESPLEGABLE: ESPECIALIDADES (ESPECIALIDAD 1 Y ESPECIALIDAD 2) -->
                            <div id="bloqueSegundaEspWrapper">
                                <div id="panelCamposEspecialidad" style="display:none;">
                                    <!-- ESPECIALIDAD 1 -->
                                    <div class="esp-item-card">
                                        <div class="esp-item-top">
                                            <span class="esp-badge-title"><i class="bi bi-1-square-fill"></i> Especialidad 1</span>
                                            <input type="hidden" name="txtTieneEsp2" id="txtTieneEsp2" value="NO">
                                            <button type="button" id="btnShowEsp2" class="btn btn-sm btn-outline-primary py-1 px-2 fw-bold" style="font-size:0.75rem;" onclick="mostrarSegundaEspecialidad(true)">
                                                <i class="bi bi-plus-lg"></i> Agregar Especialidad 2
                                            </button>
                                        </div>
                                        <div class="grid-3-cols">
                                            <div class="field-col">
                                                <label class="form-label-inst">Especialidad 1 *</label>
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
                                                <label class="form-label-inst">Trámite en el CEP *</label>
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
                                        <div class="field-col mt-3" id="wrapEsp1Otra" style="display:none;">
                                            <label class="form-label-inst">Nombre de Especialidad 1 *</label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-pencil-square"></i>
                                                <input type="text" name="txtEsp1Otra" id="txtEsp1Otra" placeholder="Ingrese especialidad" style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                            </div>
                                        </div>
                                    </div>

                                    <!-- ESPECIALIDAD 2 -->
                                    <div class="esp-item-card" id="boxEspecialidad2" style="display:none;">
                                        <div class="esp-item-top">
                                            <span class="esp-badge-title"><i class="bi bi-2-square-fill"></i> Especialidad 2</span>
                                            <button type="button" class="btn btn-sm btn-outline-danger py-1 px-2 fw-bold" style="font-size:0.75rem;" onclick="mostrarSegundaEspecialidad(false)">
                                                <i class="bi bi-trash3"></i> Quitar
                                            </button>
                                        </div>
                                        <div class="grid-3-cols">
                                            <div class="field-col">
                                                <label class="form-label-inst">Especialidad 2 *</label>
                                                <div class="input-pill-box">
                                                    <i class="bi bi-journal-plus"></i>
                                                    <select name="txtEsp2" id="txtEsp2" onchange="evaluarOtraEspecialidad(2)">
                                                        <option value="ENFERMERÍA EN CUIDADOS INTENSIVOS (UCI)" selected>ENFERMERÍA EN CUIDADOS INTENSIVOS (UCI)</option>
                                                        <option value="ENFERMERÍA ONCOLÓGICA">ENFERMERÍA ONCOLÓGICA</option>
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
                                                <label class="form-label-inst">Trámite en el CEP *</label>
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
                                        <div class="field-col mt-3" id="wrapEsp2Otra" style="display:none;">
                                            <label class="form-label-inst">Nombre de Especialidad 2 *</label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-pencil-square"></i>
                                                <input type="text" name="txtEsp2Otra" id="txtEsp2Otra" placeholder="Ingrese especialidad" style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <!-- PANELES DESPLEGABLES: MAESTRÍA Y DOCTORADO -->
                            <div id="bloquePosgradoYSunedu">
                                <div class="esp-item-card" id="camposMaestria" style="display:none;">
                                    <div class="esp-item-top">
                                        <span class="esp-badge-title"><i class="bi bi-journal-bookmark-fill"></i> Maestría</span>
                                    </div>
                                    <div class="grid-2-cols">
                                        <div class="field-col">
                                            <label class="form-label-inst">Mención de la Maestría *</label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-book-half"></i>
                                                <input type="text" name="txtMencionMaestria" id="txtMencionMaestria" placeholder="Ingrese maestría" style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                            </div>
                                        </div>
                                        <div class="field-col">
                                            <label class="form-label-inst">Condición *</label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-check2-square"></i>
                                                <select name="cboEstadoMaestria" id="cboEstadoMaestria">
                                                    <option value="TITULADA/O">TITULADA/O</option>
                                                    <option value="EGRESADA/O" selected>EGRESADA/O</option>
                                                    <option value="ESTUDIANTE">ESTUDIANTE</option>
                                                </select>
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <div class="esp-item-card" id="camposDoctorado" style="display:none;">
                                    <div class="esp-item-top">
                                        <span class="esp-badge-title"><i class="bi bi-mortarboard-fill"></i> Doctorado</span>
                                    </div>
                                    <div class="grid-2-cols">
                                        <div class="field-col">
                                            <label class="form-label-inst">Mención del Doctorado *</label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-mortarboard"></i>
                                                <input type="text" name="txtMencionDoctorado" id="txtMencionDoctorado" placeholder="Ingrese doctorado" style="text-transform:uppercase;" oninput="this.value = this.value.toUpperCase()">
                                            </div>
                                        </div>
                                        <div class="field-col">
                                            <label class="form-label-inst">Condición *</label>
                                            <div class="input-pill-box">
                                                <i class="bi bi-check2-square"></i>
                                                <select name="cboEstadoDoctorado" id="cboEstadoDoctorado">
                                                    <option value="TITULADA/O">TITULADA/O</option>
                                                    <option value="EGRESADA/O" selected>EGRESADA/O</option>
                                                    <option value="ESTUDIANTE">ESTUDIANTE</option>
                                                </select>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <!-- PANEL DESPLEGABLE: IDIOMAS -->
                            <div class="esp-item-card" id="panelCamposIdiomas" style="display:none;">
                                <div class="esp-item-top">
                                    <span class="esp-badge-title"><i class="bi bi-translate"></i> Idiomas</span>
                                </div>
                                <div class="grid-3-cols">
                                    <div class="field-col">
                                        <label class="form-label-inst">Idioma *</label>
                                        <div class="input-pill-box">
                                            <i class="bi bi-translate"></i>
                                            <select id="cboIdiomaSel">
                                                <option value="INGLES" selected>INGLÉS</option>
                                                <option value="QUECHUA">QUECHUA</option>
                                                <option value="AYMARA">AYMARA</option>
                                                <option value="PORTUGUES">PORTUGUÉS</option>
                                                <option value="FRANCES">FRANCÉS</option>
                                                <option value="ITALIANO">ITALIANO</option>
                                                <option value="ALEMAN">ALEMÁN</option>
                                                <option value="CHINO MANDARIN">CHINO MANDARÍN</option>
                                                <option value="JAPONES">JAPONÉS</option>
                                                <option value="COREANO">COREANO</option>
                                            </select>
                                        </div>
                                    </div>
                                    <div class="field-col">
                                        <label class="form-label-inst">Nivel *</label>
                                        <div class="input-pill-box">
                                            <i class="bi bi-bar-chart-line"></i>
                                            <select id="cboNivelIdiomaSel">
                                                <option value="BASICO">BÁSICO</option>
                                                <option value="INTERMEDIO" selected>INTERMEDIO</option>
                                                <option value="AVANZADO">AVANZADO</option>
                                            </select>
                                        </div>
                                    </div>
                                    <div class="field-col">
                                        <button type="button" class="btn btn-primary fw-bold w-100" style="height:45px; border-radius:10px; font-size:0.86rem;" onclick="agregarIdiomaLista()">
                                            <i class="bi bi-plus-circle me-1"></i> Agregar Idioma
                                        </button>
                                    </div>
                                </div>
                                <div class="idiomas-chips-container" id="listaChipsIdiomas"></div>
                            </div>

                            <!-- SUBIDA DE CONSTANCIA SUNEDU -->
                            <div class="doc-upload-footer-card" id="bloqueAdjuntoSuneduFinal">
                                <div class="doc-upload-info-col">
                                    <div class="doc-upload-title-row">
                                        <span class="doc-upload-title">
                                            <i class="bi bi-file-earmark-pdf-fill text-primary"></i>
                                            Constancia SUNEDU (PDF) *
                                        </span>
                                        <a href="javascript:void(0)" onclick="abrirGuiaSunedu()" class="badge bg-white text-primary border border-primary-subtle text-decoration-none fw-bold" style="font-size:0.72rem;">
                                            <i class="bi bi-question-circle-fill me-1"></i>Guía SUNEDU
                                        </a>
                                    </div>
                                    <div class="doc-guide-inline">
                                        <span class="guide-step-num">1</span>
                                        <span>Ingrese a <a href="https://enlinea.sunedu.gob.pe/" target="_blank" rel="noopener noreferrer" class="fw-bold text-primary text-decoration-none">SUNEDU en línea ↗</a></span>
                                        <span class="text-muted">•</span>
                                        <span class="guide-step-num">2</span>
                                        <span>Consulte por <strong>DNI</strong></span>
                                        <span class="text-muted">•</span>
                                        <span class="guide-step-num">3</span>
                                        <span>Descargue el <strong>PDF</strong> y adjúntelo aquí</span>
                                    </div>
                                </div>

                                <div class="doc-upload-actions-col">
                                    <button type="button" id="btnSubirSuneduUnico" class="btn btn-primary btn-upload-pdf-uniform" onclick="document.getElementById('fileSuneduInput').click()">
                                        <i class="bi bi-cloud-arrow-up-fill"></i> <span id="lblBtnSubirSuneduUnico">Subir PDF</span>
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
                                                <button type="button" class="btn btn-sm btn-primary py-0 px-2 fw-bold" style="font-size:0.72rem; border-radius:6px;" onclick="verVistaPreviaPdf('SUNEDU')">
                                                    <i class="bi bi-eye-fill me-1"></i>Ver
                                                </button>
                                                <button type="button" class="btn btn-sm btn-outline-secondary py-0 px-2 fw-bold" style="font-size:0.72rem; border-radius:6px;" onclick="document.getElementById('fileSuneduInput').click()">
                                                    Cambiar
                                                </button>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- ========================================================= -->
                        <!-- PASO 5: COLEGIATURA CEP                                   -->
                        <!-- ========================================================= -->
                        <div class="wizard-step-pane" id="step-5">
                            <div class="step-header-compact">
                                <h2><i class="bi bi-shield-check"></i> 5. Colegiatura y Habilitación CEP</h2>
                                <span class="step-sub">N° de colegiatura, fecha de vigencia y constancia de habilitación</span>
                            </div>

                            <input type="hidden" name="cboEstadoHab" id="cboEstadoHab" value="HABIL">
                            <input type="file" name="fileHabilitacion" id="fileCepInput" accept="application/pdf" class="d-none" onchange="seleccionarPdfAdjunto(this, 'CEP')">

                            <div class="grid-2-cols">
                                <div class="field-col">
                                    <label class="form-label-inst">N° de Colegiatura CEP *</label>
                                    <div class="input-pill-box">
                                        <i class="bi bi-patch-check"></i>
                                        <input type="text" name="txtColegiaturaCep" id="txtColegiaturaCep" placeholder="Ingrese N° CEP" maxlength="6" oninput="this.value = this.value.replace(/[^0-9]/g, '')" onblur="normalizarInputCep6Digitos(this)">
                                    </div>
                                </div>

                                <div class="field-col">
                                    <label class="form-label-inst">
                                        <span>Fecha de Vigencia *</span>
                                        <span id="badgeEstadoCepVivo" class="badge bg-success-subtle text-success border border-success-subtle px-2 py-0">HÁBIL</span>
                                    </label>
                                    <div class="input-pill-box">
                                        <i class="bi bi-calendar-range"></i>
                                        <input type="date" name="txtVigenciaHab" id="txtVigenciaHab" onchange="evaluarVigenciaCepAutomatica()">
                                    </div>
                                </div>
                            </div>

                            <div class="doc-upload-footer-card" id="bloqueAdjuntoCepFinal">
                                <div class="doc-upload-info-col">
                                    <div class="doc-upload-title-row">
                                        <span class="doc-upload-title">
                                            <i class="bi bi-file-earmark-pdf-fill text-primary"></i>
                                            Constancia de Habilitación CEP (PDF) *
                                        </span>
                                    </div>
                                    <div class="doc-guide-inline">
                                        <span>Adjunte su constancia de habilitación vigente en formato <strong>PDF</strong>.</span>
                                    </div>
                                </div>

                                <div class="doc-upload-actions-col">
                                    <button type="button" id="btnSubirCepUnico" class="btn btn-primary btn-upload-pdf-uniform" onclick="document.getElementById('fileCepInput').click()">
                                        <i class="bi bi-cloud-arrow-up-fill"></i> <span id="lblBtnSubirCep">Subir PDF</span>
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
                                                <button type="button" class="btn btn-sm btn-primary py-0 px-2 fw-bold" style="font-size:0.72rem; border-radius:6px;" onclick="verVistaPreviaPdf('CEP')">
                                                    <i class="bi bi-eye-fill me-1"></i>Ver
                                                </button>
                                                <button type="button" class="btn btn-sm btn-outline-secondary py-0 px-2 fw-bold" style="font-size:0.72rem; border-radius:6px;" onclick="document.getElementById('fileCepInput').click()">
                                                    Cambiar
                                                </button>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- ========================================================= -->
                        <!-- PASO 6: CONFIRMACIÓN DE FICHA DE REGISTRO                 -->
                        <!-- ========================================================= -->
                        <div class="wizard-step-pane" id="step-6">
                            <div class="step-header-compact">
                                <h2><i class="bi bi-clipboard2-check-fill"></i> 6. Confirmación de Registro</h2>
                                <span class="step-sub">Verifique sus datos antes de finalizar el registro</span>
                            </div>

                            <!-- Encabezado Resumen -->
                            <div class="ficha-hero-card">
                                <div class="ficha-hero-photo-wrap">
                                    <img id="resFotoImg" src="" alt="Foto">
                                    <i class="bi bi-person-square" id="resFotoIcon"></i>
                                </div>
                                <div class="ficha-hero-info">
                                    <div class="ficha-hero-name-row">
                                        <h4 class="ficha-hero-name" id="resNombreCompleto">-</h4>
                                        <span class="ficha-hero-cargo-badge" id="resCargoBadge">-</span>
                                    </div>
                                    <div class="ficha-hero-chips mb-2">
                                        <span class="ficha-hero-chip">
                                            <i class="bi bi-card-heading"></i>
                                            <span id="resChipDoc">-</span>
                                        </span>
                                        <span class="ficha-hero-chip">
                                            <i class="bi bi-gender-ambiguous"></i>
                                            <span id="resChipSexo">-</span>
                                        </span>
                                        <span class="ficha-hero-chip">
                                            <i class="bi bi-calendar-event"></i>
                                            <span id="resChipFechaNac">-</span>
                                        </span>
                                    </div>
                                    <div class="ficha-hero-chips">
                                        <span class="ficha-hero-chip">
                                            <i class="bi bi-phone-fill"></i>
                                            <span id="resChipCelPersonal">-</span>
                                        </span>
                                        <span class="ficha-hero-chip">
                                            <i class="bi bi-telephone-plus-fill"></i>
                                            <span id="resChipCelEmergencia">-</span>
                                        </span>
                                        <span class="ficha-hero-chip">
                                            <i class="bi bi-building-fill"></i>
                                            <span id="resChipCelInst">-</span>
                                        </span>
                                        <span class="ficha-hero-chip">
                                            <i class="bi bi-envelope-fill"></i>
                                            <span id="resChipCorreo">-</span>
                                        </span>
                                    </div>
                                </div>
                            </div>

                            <!-- Cuadrícula Ordenada y Adaptable (PC y Celular) -->
                            <div class="ficha-sections-grid">
                                <!-- Bloque 1: Datos Laborales y Domicilio -->
                                <div class="ficha-block-card">
                                    <div class="ficha-block-header">
                                        <i class="bi bi-briefcase-fill text-primary"></i> 1. Datos Laborales y Domicilio
                                    </div>
                                    <div class="ficha-block-body">
                                        <div class="ficha-kv-row">
                                            <div class="ficha-kv-box">
                                                <div class="k-label">Régimen Laboral</div>
                                                <div class="k-value" id="resRegimen">-</div>
                                            </div>
                                            <div class="ficha-kv-box">
                                                <div class="k-label">Código de Marcaje</div>
                                                <div class="k-value" id="resMarcaje">-</div>
                                            </div>
                                        </div>

                                        <div class="ficha-kv-row">
                                            <div class="ficha-kv-box">
                                                <div class="k-label">Fecha de Ingreso</div>
                                                <div class="k-value" id="resFechaIngreso">-</div>
                                            </div>
                                            <div class="ficha-kv-box">
                                                <div class="k-label">Servicio Anterior</div>
                                                <div class="k-value" id="resServicioPrevio">-</div>
                                            </div>
                                        </div>

                                        <div class="ficha-kv-row single-col">
                                            <div class="ficha-kv-box">
                                                <div class="k-label">Distrito de Residencia</div>
                                                <div class="k-value" id="resDistrito">-</div>
                                            </div>
                                        </div>

                                        <div class="ficha-kv-row single-col">
                                            <div class="ficha-kv-box">
                                                <div class="k-label">Dirección Actual</div>
                                                <div class="k-value" id="resDireccionCompleta">-</div>
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <!-- Bloque 2: Formación Académica y Colegiatura -->
                                <div class="ficha-block-card">
                                    <div class="ficha-block-header">
                                        <i class="bi bi-mortarboard-fill text-primary"></i> 2. Formación Académica y Colegiatura
                                    </div>
                                    <div class="ficha-block-body">
                                        <div class="ficha-kv-row single-col">
                                            <div class="ficha-kv-box">
                                                <div class="k-label">Grado Académico y Carrera</div>
                                                <div class="k-value" id="resGradoCarrera">-</div>
                                            </div>
                                        </div>

                                        <div class="ficha-kv-row single-col" id="rowResEsp1">
                                            <div class="ficha-kv-box">
                                                <div class="k-label">Especialidad 1</div>
                                                <div class="k-value" id="resEspecialidad1">-</div>
                                            </div>
                                        </div>

                                        <div class="ficha-kv-row single-col" id="rowResEsp2" style="display:none;">
                                            <div class="ficha-kv-box">
                                                <div class="k-label">Especialidad 2</div>
                                                <div class="k-value" id="resEspecialidad2">-</div>
                                            </div>
                                        </div>

                                        <div class="ficha-kv-row">
                                            <div class="ficha-kv-box">
                                                <div class="k-label">Posgrado</div>
                                                <div class="k-value" id="resPosgrados">-</div>
                                            </div>
                                            <div class="ficha-kv-box">
                                                <div class="k-label">Idiomas</div>
                                                <div class="k-value" id="resIdiomas">-</div>
                                            </div>
                                        </div>

                                        <div class="ficha-kv-row single-col">
                                            <div class="ficha-kv-box">
                                                <div class="k-label">Colegiatura CEP</div>
                                                <div class="k-value" id="resColegiaturaCep">-</div>
                                            </div>
                                        </div>

                                        <div class="ficha-kv-row single-col">
                                            <div class="ficha-kv-box">
                                                <div class="k-label">Documentos Adjuntos</div>
                                                <div class="k-value d-flex align-items-center gap-2 flex-wrap" id="resDocsAdjuntos">-</div>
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
        </div>

        <!-- MODAL CÁMARA WEB -->
        <div class="modal fade" id="modalCamaraWeb" tabindex="-1" aria-hidden="true" data-bs-backdrop="static">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content border-0 shadow-lg rounded-4 overflow-hidden">
                    <div class="modal-header text-white py-2 px-3" style="background:#003060;">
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
                        <button type="button" class="btn btn-sm btn-primary fw-bold px-3" onclick="capturarFotoCamara()">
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
                    <div class="modal-header text-white py-2 px-3" style="background:linear-gradient(135deg,#003060,#00458b);">
                        <h6 class="modal-title fw-bold mb-0">
                            <i class="bi bi-mortarboard-fill me-2"></i>Cómo obtener su Constancia SUNEDU en PDF
                        </h6>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body p-3">
                        <div class="row g-3 align-items-center">
                            <div class="col-md-6">
                                <div class="p-3 rounded-3 bg-light border">
                                    <div class="fw-bold text-dark mb-2" style="font-size:0.88rem;">Pasos en SUNEDU en Línea:</div>
                                    <ol class="small text-secondary mb-3 ps-3" style="line-height:1.6;">
                                        <li>Ingrese a <a href="https://enlinea.sunedu.gob.pe/" target="_blank" rel="noopener noreferrer" class="fw-bold text-primary">enlinea.sunedu.gob.pe</a> y elija <strong>"Verifica si estás inscrito en el Registro Nacional de Grados y Títulos"</strong>.</li>
                                        <li>Escriba su <strong>DNI</strong>, complete el código captcha y pulse <strong>Buscar</strong>.</li>
                                        <li>En los resultados, pulse el ícono de <strong>Impresora</strong> y elija <strong>"Guardar como PDF"</strong>.</li>
                                    </ol>
                                    <a href="https://enlinea.sunedu.gob.pe/" target="_blank" rel="noopener noreferrer" class="btn btn-sm btn-primary w-100 fw-bold">
                                        <i class="bi bi-box-arrow-up-right me-1"></i> Ir a SUNEDU en Línea
                                    </a>
                                </div>
                            </div>
                            <div class="col-md-6 text-center">
                                <div class="small fw-bold text-secondary mb-1">Ejemplo de Constancia SUNEDU:</div>
                                <img src="${pageContext.request.contextPath}/img/ejemplo_sunedu.png" alt="Ejemplo Constancia SUNEDU" class="img-fluid rounded-3 border shadow-sm" style="max-height:280px; object-fit:contain;">
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer py-2 px-3 bg-light">
                        <button type="button" class="btn btn-sm btn-primary fw-bold px-3" data-bs-dismiss="modal">Entendido</button>
                    </div>
                </div>
            </div>
        </div>

        <!-- MODAL VISTA PREVIA PDF -->
        <div class="modal fade" id="modalPreviewPdfLocal" tabindex="-1" aria-hidden="true">
            <div class="modal-dialog modal-xl modal-dialog-centered">
                <div class="modal-content border-0 shadow-lg rounded-4 overflow-hidden">
                    <div class="modal-header text-white py-2 px-3" style="background:#003060;">
                        <h6 class="modal-title fw-bold mb-0" id="tituloModalPdfLocal">
                            <i class="bi bi-file-earmark-pdf-fill me-2"></i>Vista Previa del Documento PDF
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

            // Gestión ordenada de Idiomas
            function cambiarTieneIdiomas(valor) {
                const lblNo = document.getElementById('lblIdiomaNo');
                const lblSi = document.getElementById('lblIdiomaSi');
                const panel = document.getElementById('panelCamposIdiomas');
                const inpHid = document.getElementById('txtIdiomas');

                if (valor === 'SI') {
                    lblSi.classList.add('selected');
                    lblNo.classList.remove('selected');
                    lblSi.querySelector('input').checked = true;
                    panel.style.display = 'block';
                    sincronizarInputIdiomas();
                } else {
                    lblNo.classList.add('selected');
                    lblSi.classList.remove('selected');
                    lblNo.querySelector('input').checked = true;
                    panel.style.display = 'none';
                    listaIdiomasSeleccionados = [];
                    renderizarChipsIdiomas();
                    inpHid.value = 'NINGUNO';
                }
            }

            function agregarIdiomaLista() {
                const selIdioma = document.getElementById('cboIdiomaSel');
                const selNivel = document.getElementById('cboNivelIdiomaSel');
                const idioma = selIdioma.value;
                const nivel = selNivel.value;
                if (!idioma) return;

                const idxExistente = listaIdiomasSeleccionados.findIndex(item => item.idioma === idioma);
                if (idxExistente >= 0) {
                    listaIdiomasSeleccionados[idxExistente].nivel = nivel;
                } else {
                    listaIdiomasSeleccionados.push({ idioma: idioma, nivel: nivel });
                }
                renderizarChipsIdiomas();
                sincronizarInputIdiomas();
            }

            function quitarIdiomaLista(idx) {
                listaIdiomasSeleccionados.splice(idx, 1);
                renderizarChipsIdiomas();
                sincronizarInputIdiomas();
            }

            function renderizarChipsIdiomas() {
                const cont = document.getElementById('listaChipsIdiomas');
                if (!cont) return;
                if (listaIdiomasSeleccionados.length === 0) {
                    cont.innerHTML = '';
                    return;
                }
                cont.innerHTML = listaIdiomasSeleccionados.map(function (item, i) {
                    return '<span class="idioma-chip-badge">' +
                           '<span>' + item.idioma + ' — ' + item.nivel + '</span>' +
                           '<button type="button" onclick="quitarIdiomaLista(' + i + ')" title="Quitar"><i class="bi bi-x-circle-fill"></i></button>' +
                           '</span>';
                }).join('');
            }

            function sincronizarInputIdiomas() {
                const inpHid = document.getElementById('txtIdiomas');
                if (listaIdiomasSeleccionados.length === 0) {
                    inpHid.value = 'NINGUNO';
                } else {
                    inpHid.value = listaIdiomasSeleccionados.map(i => i.idioma + ' (' + i.nivel + ')').join(', ');
                }
            }

            function normalizarInputCep6Digitos(input) {
                let val = input.value.replace(/[^0-9]/g, '').trim();
                if (val.length > 0 && val.length < 6) {
                    input.value = val.padStart(6, '0');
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
                lbl.innerHTML = '<span class="text-success fw-bold"><i class="bi bi-check-circle-fill"></i> Foto cargada</span>';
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

            // 2. Validación de Documento
            function ajustarValidacionDocumento() {
                const tipo = document.getElementById('txtTipoDoc').value;
                const input = document.getElementById('txtDni');
                input.value = '';
                if (tipo === 'DNI') {
                    input.maxLength = 8;
                } else {
                    input.maxLength = 12;
                }
            }

            function validarInputDocumento(input) {
                const tipo = document.getElementById('txtTipoDoc').value;
                if (tipo === 'DNI') {
                    input.value = input.value.replace(/[^0-9]/g, '');
                } else {
                    input.value = input.value.replace(/[^0-9a-zA-Z]/g, '').toUpperCase();
                }
            }

            // 3. Celular Institucional y Distrito (Paso 2)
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
                    inp.value = '';
                    inp.placeholder = 'Ingrese número';
                    inp.focus();
                } else {
                    lblNo.classList.add('selected');
                    lblSi.classList.remove('selected');
                    lblNo.querySelector('input').checked = true;
                    box.classList.add('disabled-box');
                    inp.value = 'NO TIENE';
                    inp.disabled = true;
                    inp.placeholder = 'NO TIENE';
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

            // 4. Régimen, Plaza e Historial en el INEN (Paso 3 y Paso 4)
            function evaluarRegimenLaboral() {
                const reg = document.getElementById('cboRegimen').value;
                const inpMarcaje = document.getElementById('txtCodigoMarcaje');
                const boxMarcaje = document.getElementById('boxCodigoMarcaje');
                const astMarcaje = document.getElementById('astMarcaje');

                if (reg === 'TERCERO') {
                    inpMarcaje.value = '0000';
                    inpMarcaje.disabled = true;
                    inpMarcaje.placeholder = '0000';
                    boxMarcaje.classList.add('disabled-box');
                    astMarcaje.style.display = 'none';
                } else {
                    if (inpMarcaje.value === '0000') inpMarcaje.value = '';
                    inpMarcaje.disabled = false;
                    inpMarcaje.placeholder = 'Ingrese código';
                    boxMarcaje.classList.remove('disabled-box');
                    astMarcaje.style.display = 'inline';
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

            function evaluarPlazaSeleccionada() {
                const plaza = document.getElementById('cboCargo').value;
                const esTecEnf = esPlazaTecnicaEnfermeria();
                const esAdmin = esPlazaAdministrativa();
                const esEspecialista = plaza.toUpperCase().includes('ESPECIALISTA');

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
                const bloqueTec = document.getElementById('bloqueFormacionTecnico');
                const bloqueAdm = document.getElementById('bloqueFormacionAdmin');
                const bloqueLic = document.getElementById('bloqueFormacionLicenciado');
                const filaToggles = document.getElementById('filaTogglesFormacion');
                const colToggleEsp = document.getElementById('colToggleSegundaEsp');
                const colToggleMaes = document.getElementById('colToggleMaestria');
                const colToggleDoc = document.getElementById('colToggleDoctorado');
                const colToggleIdiom = document.getElementById('colToggleIdiomas');
                const bloqueEspWrapper = document.getElementById('bloqueSegundaEspWrapper');
                const bloquePosgrado = document.getElementById('bloquePosgradoYSunedu');
                const bloqueSuneduFinal = document.getElementById('bloqueAdjuntoSuneduFinal');
                const subStep4 = document.getElementById('subStep4');
                const inpUniv = document.getElementById('txtUniversidad');

                if (esTecEnf) {
                    indStep5.classList.add('skipped');
                    bloqueTec.style.display = 'block';
                    bloqueAdm.style.display = 'none';
                    bloqueLic.style.display = 'none';
                    filaToggles.style.display = 'grid';
                    filaToggles.className = 'grid-2-cols mt-3';
                    colToggleEsp.style.display = 'none';
                    colToggleMaes.style.display = 'none';
                    colToggleDoc.style.display = 'none';
                    colToggleIdiom.style.display = 'flex';
                    bloqueEspWrapper.style.display = 'none';
                    bloquePosgrado.style.display = 'none';
                    bloqueSuneduFinal.style.display = 'none';
                    if (inpUniv) inpUniv.value = '';
                    subStep4.textContent = 'Formación técnica e idiomas';
                    document.getElementById('txtGradoAcademico').value = 'TITULADO TECNICO';
                    document.getElementById('txtCarrera').value = 'TÉCNICA EN ENFERMERÍA';
                } else if (esAdmin) {
                    indStep5.classList.add('skipped');
                    bloqueTec.style.display = 'none';
                    bloqueAdm.style.display = 'block';
                    bloqueLic.style.display = 'none';
                    colToggleEsp.style.display = 'none';
                    bloqueEspWrapper.style.display = 'none';
                    subStep4.textContent = 'Nivel de instrucción, carrera e idiomas';
                    sincronizarFormacionAdmin();
                } else {
                    indStep5.classList.remove('skipped');
                    bloqueTec.style.display = 'none';
                    bloqueAdm.style.display = 'none';
                    bloqueLic.style.display = 'block';
                    filaToggles.style.display = 'grid';
                    filaToggles.className = 'grid-4-cols mt-3';
                    colToggleEsp.style.display = 'flex';
                    colToggleMaes.style.display = 'flex';
                    colToggleDoc.style.display = 'flex';
                    colToggleIdiom.style.display = 'flex';
                    bloqueEspWrapper.style.display = 'block';
                    bloquePosgrado.style.display = 'block';
                    bloqueSuneduFinal.style.display = 'flex';
                    if (inpUniv) inpUniv.value = '';
                    subStep4.textContent = 'Grado académico, especialidad, posgrado, idiomas y constancia SUNEDU';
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

            // Formación para Personal Administrativo (Universidad/Instituto solo si está estudiando)
            function sincronizarFormacionAdmin() {
                if (!esPlazaAdministrativa()) return;
                const grado = document.getElementById('cboGradoAdmin').value;
                const selCarrera = document.getElementById('cboCarreraAdmin');
                const optSinCarrera = document.getElementById('optSinCarreraAdmin');
                const boxCarrera = document.getElementById('boxCarreraAdmin');
                const lblCarrera = document.getElementById('lblCarreraAdmin');

                const rowExtras = document.getElementById('rowExtrasAdmin');
                const wrapCiclo = document.getElementById('wrapCicloAdmin');
                const selCiclo = document.getElementById('txtCicloAdmin');
                const wrapUniv = document.getElementById('wrapUniversidadInst');
                const inpUniv = document.getElementById('txtUniversidad');
                const wrapOtra = document.getElementById('wrapCarreraOtraAdmin');
                const inpOtra = document.getElementById('txtCarreraOtra');

                const filaToggles = document.getElementById('filaTogglesFormacion');
                const colToggleEsp = document.getElementById('colToggleSegundaEsp');
                const colToggleMaes = document.getElementById('colToggleMaestria');
                const colToggleDoc = document.getElementById('colToggleDoctorado');
                const colToggleIdiom = document.getElementById('colToggleIdiomas');
                const bloquePosgrado = document.getElementById('bloquePosgradoYSunedu');
                const bloqueSuneduFinal = document.getElementById('bloqueAdjuntoSuneduFinal');

                const esSecundaria = (grado === 'SECUNDARIA COMPLETA');
                const esEstudiante = (grado === 'ESTUDIANTE UNIVERSITARIO' || grado === 'ESTUDIANTE TECNICO');
                const tieneGradoUniversitario = (grado === 'BACHILLER' || grado === 'LICENCIADO');

                if (esSecundaria) {
                    optSinCarrera.style.display = 'block';
                    selCarrera.value = 'NO APLICA';
                    selCarrera.disabled = true;
                    boxCarrera.classList.add('disabled-box');
                    lblCarrera.textContent = 'Carrera';
                    wrapCiclo.style.display = 'none';
                    wrapUniv.style.display = 'none';
                    wrapOtra.style.display = 'none';
                    rowExtras.style.display = 'none';
                    if (inpUniv) inpUniv.value = '';
                    document.getElementById('txtGradoAcademico').value = 'SECUNDARIA COMPLETA';
                    document.getElementById('txtCarrera').value = 'NO APLICA';
                } else {
                    optSinCarrera.style.display = 'none';
                    if (selCarrera.value === 'NO APLICA') {
                        selCarrera.value = 'ADMINISTRACIÓN';
                    }
                    selCarrera.disabled = false;
                    boxCarrera.classList.remove('disabled-box');
                    lblCarrera.textContent = 'Carrera *';

                    const pideOtra = (selCarrera.value === 'OTRA CARRERA');
                    wrapCiclo.style.display = esEstudiante ? 'flex' : 'none';
                    wrapUniv.style.display = esEstudiante ? 'flex' : 'none';
                    if (!esEstudiante && inpUniv) {
                        inpUniv.value = '';
                    }
                    wrapOtra.style.display = pideOtra ? 'flex' : 'none';
                    rowExtras.style.display = (esEstudiante || pideOtra) ? 'grid' : 'none';

                    if (esEstudiante) {
                        document.getElementById('txtGradoAcademico').value = grado + ' (' + selCiclo.value + ')';
                    } else {
                        document.getElementById('txtGradoAcademico').value = grado;
                    }

                    if (pideOtra) {
                        document.getElementById('txtCarrera').value = inpOtra.value.trim() !== '' ? inpOtra.value.trim().toUpperCase() : 'OTRA CARRERA';
                    } else {
                        document.getElementById('txtCarrera').value = selCarrera.value;
                    }
                }

                colToggleEsp.style.display = 'none';
                colToggleIdiom.style.display = 'flex';
                if (tieneGradoUniversitario) {
                    filaToggles.style.display = 'grid';
                    filaToggles.className = 'grid-3-cols mt-3';
                    colToggleMaes.style.display = 'flex';
                    colToggleDoc.style.display = 'flex';
                    bloquePosgrado.style.display = 'block';
                    bloqueSuneduFinal.style.display = 'flex';
                } else {
                    filaToggles.style.display = 'grid';
                    filaToggles.className = 'grid-2-cols mt-3';
                    colToggleMaes.style.display = 'none';
                    colToggleDoc.style.display = 'none';
                    bloquePosgrado.style.display = 'none';
                    bloqueSuneduFinal.style.display = 'none';
                    cambiarPosgrado('MAESTRIA', 'NO');
                    cambiarPosgrado('DOCTORADO', 'NO');
                }
            }

            // 5. Especialidad 1 y Especialidad 2
            function cambiarTieneEspecialidad(valor) {
                const lblNo = document.getElementById('lblEspNo');
                const lblSi = document.getElementById('lblEspSi');
                const panel = document.getElementById('panelCamposEspecialidad');

                if (valor === 'SI') {
                    lblSi.classList.add('selected');
                    lblNo.classList.remove('selected');
                    lblSi.querySelector('input').checked = true;
                    panel.style.display = 'block';
                    ajustarCondicionEsp1();
                } else {
                    lblNo.classList.add('selected');
                    lblSi.classList.remove('selected');
                    lblNo.querySelector('input').checked = true;
                    panel.style.display = 'none';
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
                    if (colTramite) colTramite.style.display = 'none';
                    colCiclo.style.display = 'flex';
                } else if (cond === 'REGISTRADO EN EL CEP' || cond === 'TITULADO') {
                    colRne.style.display = 'flex';
                    if (colTramite) colTramite.style.display = 'none';
                    colCiclo.style.display = 'none';
                } else {
                    colRne.style.display = 'none';
                    if (colTramite) colTramite.style.display = 'flex';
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
                    if (colTramite) colTramite.style.display = 'none';
                    colCiclo.style.display = 'flex';
                } else if (cond === 'REGISTRADO EN EL CEP' || cond === 'TITULADO') {
                    colRne.style.display = 'flex';
                    if (colTramite) colTramite.style.display = 'none';
                    colCiclo.style.display = 'none';
                } else {
                    colRne.style.display = 'none';
                    if (colTramite) colTramite.style.display = 'flex';
                    colCiclo.style.display = 'none';
                }
            }

            function mostrarSegundaEspecialidad(mostrar) {
                const box2 = document.getElementById('boxEspecialidad2');
                const btnAdd = document.getElementById('btnShowEsp2');
                const hid2 = document.getElementById('txtTieneEsp2');
                if (mostrar) {
                    box2.style.display = 'block';
                    btnAdd.style.display = 'none';
                    hid2.value = 'SI';
                    ajustarCondicionEsp2();
                } else {
                    box2.style.display = 'none';
                    btnAdd.style.display = 'inline-block';
                    hid2.value = 'NO';
                    document.getElementById('txtRneEsp2').value = '';
                    const wrapOtra2 = document.getElementById('wrapEsp2Otra');
                    const inpOtra2 = document.getElementById('txtEsp2Otra');
                    if (wrapOtra2) wrapOtra2.style.display = 'none';
                    if (inpOtra2) inpOtra2.value = '';
                }
            }

            function cambiarPosgrado(tipo, valor) {
                if (tipo === 'MAESTRIA') {
                    const lNo = document.getElementById('lblMaesNo');
                    const lSi = document.getElementById('lblMaesSi');
                    const campos = document.getElementById('camposMaestria');
                    if (valor === 'SI') {
                        lSi.classList.add('selected');
                        lNo.classList.remove('selected');
                        lSi.querySelector('input').checked = true;
                        campos.style.display = 'block';
                    } else {
                        lNo.classList.add('selected');
                        lSi.classList.remove('selected');
                        lNo.querySelector('input').checked = true;
                        campos.style.display = 'none';
                    }
                } else {
                    const lNo = document.getElementById('lblDocNo');
                    const lSi = document.getElementById('lblDocSi');
                    const campos = document.getElementById('camposDoctorado');
                    if (valor === 'SI') {
                        lSi.classList.add('selected');
                        lNo.classList.remove('selected');
                        lSi.querySelector('input').checked = true;
                        campos.style.display = 'block';
                    } else {
                        lNo.classList.add('selected');
                        lSi.classList.remove('selected');
                        lNo.querySelector('input').checked = true;
                        campos.style.display = 'none';
                    }
                }
            }

            // 6. PDF Adjuntos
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
                        const lblSize = document.getElementById('lblTamanoSunedu');
                        if (lblSize) lblSize.textContent = 'Listo (' + sizeKb + ')';
                        const btnUnico = document.getElementById('btnSubirSuneduUnico');
                        if (btnUnico) btnUnico.style.display = 'none';
                        const cardFooter = document.getElementById('bloqueAdjuntoSuneduFinal');
                        if (cardFooter) cardFooter.classList.add('has-file');
                        document.getElementById('iframeInlineSunedu').src = miniPreviewUrl;
                        document.getElementById('boxPreviewInlineSunedu').style.display = 'flex';
                    } else if (tipo === 'CEP') {
                        if (urlBlobCep) URL.revokeObjectURL(urlBlobCep);
                        urlBlobCep = blobUrl;
                        document.getElementById('txtArchivoHabilitacion').value = file.name;
                        document.getElementById('lblArchivoCep').textContent = file.name;
                        const lblSizeCep = document.getElementById('lblTamanoCep');
                        if (lblSizeCep) lblSizeCep.textContent = 'Listo (' + sizeKb + ')';
                        const btnCep = document.getElementById('btnSubirCepUnico');
                        if (btnCep) btnCep.style.display = 'none';
                        const cardCep = document.getElementById('bloqueAdjuntoCepFinal');
                        if (cardCep) cardCep.classList.add('has-file');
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

            // 7. Cálculo automático de vigencia CEP
            function evaluarVigenciaCepAutomatica() {
                const val = document.getElementById('txtVigenciaHab').value;
                const hidEstado = document.getElementById('cboEstadoHab');
                const badgeVivo = document.getElementById('badgeEstadoCepVivo');
                if (!val) {
                    hidEstado.value = 'HABIL';
                    if (badgeVivo) {
                        badgeVivo.className = 'badge bg-success-subtle text-success border border-success-subtle px-2 py-0';
                        badgeVivo.textContent = 'HÁBIL';
                    }
                    return;
                }
                const hoy = new Date();
                hoy.setHours(0, 0, 0, 0);
                const partes = val.split('-');
                const fechaVig = new Date(parseInt(partes[0]), parseInt(partes[1]) - 1, parseInt(partes[2]));
                const diffDias = Math.ceil((fechaVig - hoy) / (1000 * 60 * 60 * 24));
                if (diffDias < 0) {
                    hidEstado.value = 'NO HABIL';
                    if (badgeVivo) {
                        badgeVivo.className = 'badge bg-danger-subtle text-danger border border-danger-subtle px-2 py-0';
                        badgeVivo.textContent = 'NO HÁBIL';
                    }
                } else if (diffDias <= 30) {
                    hidEstado.value = 'POR VENCER';
                    if (badgeVivo) {
                        badgeVivo.className = 'badge bg-warning-subtle text-warning-emphasis border border-warning-subtle px-2 py-0';
                        badgeVivo.textContent = 'POR VENCER';
                    }
                } else {
                    hidEstado.value = 'HABIL';
                    if (badgeVivo) {
                        badgeVivo.className = 'badge bg-success-subtle text-success border border-success-subtle px-2 py-0';
                        badgeVivo.textContent = 'HÁBIL';
                    }
                }
            }

            // 8. Validación por Paso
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
                        alert('El N° de DNI debe tener 8 dígitos.');
                        return false;
                    }
                    if (dni.length < 6 || !nom || !ape || !fnac) {
                        alert('Complete todos los campos de identificación.');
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
                        alert('Verifique su N° de Celular, N° de Celular de Emergencia, Correo Electrónico y Dirección.');
                        return false;
                    }
                    if (dist === 'OTRO DISTRITO' && !otroDist) {
                        alert('Ingrese su Distrito y Provincia.');
                        return false;
                    }
                    if (tieneInst === 'SI' && celInst.length !== 9) {
                        alert('Ingrese su N° de Celular Institucional.');
                        return false;
                    }
                } else if (pasoActual === 3) {
                    const reg = document.getElementById('cboRegimen').value;
                    const marc = document.getElementById('txtCodigoMarcaje').value.trim();
                    const fing = document.getElementById('txtFechaInicio').value;
                    if (esPlazaAdministrativa() && reg === 'TERCERO') {
                        alert('El régimen TERCERO no aplica para Personal Administrativo.');
                        return false;
                    }
                    if (reg !== 'TERCERO' && (!marc || marc === '0000')) {
                        alert('Ingrese su Código de Marcaje.');
                        return false;
                    }
                    if (!fing) {
                        alert('Seleccione su Fecha de Ingreso.');
                        return false;
                    }
                } else if (pasoActual === 4) {
                    const tieneIdiomas = document.querySelector('input[name="txtTieneIdiomas"]:checked').value;
                    if (tieneIdiomas === 'SI' && listaIdiomasSeleccionados.length === 0) {
                        agregarIdiomaLista();
                    }
                    if (esPlazaAdministrativa()) {
                        sincronizarFormacionAdmin();
                        const grado = document.getElementById('cboGradoAdmin').value;
                        const carr = document.getElementById('cboCarreraAdmin').value;
                        const otra = document.getElementById('txtCarreraOtra').value.trim();
                        const univ = document.getElementById('txtUniversidad').value.trim();
                        if (grado !== 'SECUNDARIA COMPLETA' && carr === 'OTRA CARRERA' && !otra) {
                            alert('Ingrese el nombre de su carrera.');
                            return false;
                        }
                        if ((grado === 'ESTUDIANTE UNIVERSITARIO' || grado === 'ESTUDIANTE TECNICO') && !univ) {
                            alert('Ingrese su Universidad o Instituto.');
                            return false;
                        }
                        if ((grado === 'BACHILLER' || grado === 'LICENCIADO') && !urlBlobSunedu) {
                            alert('Adjunte su Constancia SUNEDU en formato PDF.');
                            return false;
                        }
                    } else if (!esPlazaTecnicaEnfermeria()) {
                        if (!urlBlobSunedu) {
                            alert('Adjunte su Constancia SUNEDU en formato PDF.');
                            return false;
                        }
                        const tieneEsp = document.querySelector('input[name="txtTieneEsp"]:checked').value;
                        const esEspCargo = document.getElementById('cboCargo').value.includes('ESPECIALISTA');
                        if (tieneEsp === 'SI' || esEspCargo) {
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
                    }
                } else if (pasoActual === 5) {
                    if (requierePasoColegiaturaCep()) {
                        const inpCep = document.getElementById('txtColegiaturaCep');
                        normalizarInputCep6Digitos(inpCep);
                        const cep = inpCep.value.trim();
                        const vig = document.getElementById('txtVigenciaHab').value;
                        if (cep.length !== 6 || !vig) {
                            alert('Complete su N° de Colegiatura CEP y Fecha de Vigencia.');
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
                    ind.classList.remove('active', 'done');
                    if (i < pasoActual) {
                        if (!(i === 5 && !requierePasoColegiaturaCep())) {
                            ind.classList.add('done');
                        }
                    } else if (i === pasoActual) {
                        ind.classList.add('active');
                    }
                }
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
                    detalleCond = 'REGISTRADO EN EL CEP' + (rne ? ' (RNE: ' + rne + ')' : '');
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

                // Bloque 1: Datos Laborales y Domicilio
                document.getElementById('resRegimen').textContent = reg;
                document.getElementById('resMarcaje').textContent = marc;
                document.getElementById('resFechaIngreso').textContent = fing;

                const labAnt = document.querySelector('input[name="txtLaboroAnt"]:checked').value;
                if (labAnt === 'SI') {
                    document.getElementById('resServicioPrevio').textContent = document.getElementById('txtServicioAnt').value;
                } else {
                    document.getElementById('resServicioPrevio').textContent = 'PERSONAL NUEVO';
                }

                const distSel = document.getElementById('cboDistrito').value;
                const distFinal = (distSel === 'OTRO DISTRITO') ? (document.getElementById('txtOtroDistrito').value.trim().toUpperCase() || 'OTRO DISTRITO') : distSel;
                document.getElementById('resDistrito').textContent = distFinal;
                document.getElementById('resDireccionCompleta').textContent = document.getElementById('txtDireccion').value.trim().toUpperCase();

                // Bloque 2: Formación Académica y Colegiatura
                const rowEsp1 = document.getElementById('rowResEsp1');
                const rowEsp2 = document.getElementById('rowResEsp2');
                const resDocs = document.getElementById('resDocsAdjuntos');
                const valIdiomas = document.getElementById('txtIdiomas').value || 'NINGUNO';
                document.getElementById('resIdiomas').textContent = valIdiomas;

                if (esPlazaTecnicaEnfermeria()) {
                    document.getElementById('resGradoCarrera').textContent = 'TITULADO TÉCNICO — TÉCNICA EN ENFERMERÍA';
                    rowEsp1.style.display = 'none';
                    rowEsp2.style.display = 'none';
                    document.getElementById('resPosgrados').textContent = 'NO APLICA';
                    document.getElementById('resColegiaturaCep').textContent = '0000 (NO APLICA)';
                    if (resDocs) resDocs.innerHTML = '<span class="badge bg-light text-muted border px-2 py-1">No requiere adjuntos</span>';
                } else if (esPlazaAdministrativa()) {
                    sincronizarFormacionAdmin();
                    const g = document.getElementById('txtGradoAcademico').value;
                    const c = document.getElementById('txtCarrera').value;
                    const univ = document.getElementById('txtUniversidad').value.trim().toUpperCase();
                    let txtForm = (g === 'SECUNDARIA COMPLETA') ? 'SECUNDARIA COMPLETA' : (g + ' — ' + c);
                    if (univ) txtForm += ' (' + univ + ')';
                    document.getElementById('resGradoCarrera').textContent = txtForm;
                    rowEsp1.style.display = 'none';
                    rowEsp2.style.display = 'none';

                    const tM = document.querySelector('input[name="txtTieneMaestria"]:checked').value;
                    const tD = document.querySelector('input[name="txtTieneDoctorado"]:checked').value;
                    let pos = [];
                    if (tM === 'SI') pos.push('MAESTRÍA: ' + (document.getElementById('txtMencionMaestria').value.trim().toUpperCase() || 'SÍ'));
                    if (tD === 'SI') pos.push('DOCTORADO: ' + (document.getElementById('txtMencionDoctorado').value.trim().toUpperCase() || 'SÍ'));
                    document.getElementById('resPosgrados').textContent = pos.length > 0 ? pos.join(' / ') : 'NINGUNO';
                    document.getElementById('resColegiaturaCep').textContent = '0000 (NO APLICA)';

                    if (resDocs) {
                        if (urlBlobSunedu && (g === 'BACHILLER' || g === 'LICENCIADO')) {
                            resDocs.innerHTML = '<a href="javascript:void(0)" class="ficha-doc-pill pdf-sunedu" onclick="verVistaPreviaPdf(\'SUNEDU\')"><i class="bi bi-file-earmark-pdf-fill"></i> Constancia SUNEDU</a>';
                        } else {
                            resDocs.innerHTML = '<span class="badge bg-light text-muted border px-2 py-1">No requiere adjuntos</span>';
                        }
                    }
                } else {
                    document.getElementById('resGradoCarrera').textContent = 'LICENCIADO — ENFERMERÍA';
                    rowEsp1.style.display = 'grid';

                    const tieneEsp = document.querySelector('input[name="txtTieneEsp"]:checked').value;
                    const esEspCargo = cargo.includes('ESPECIALISTA');
                    if (tieneEsp === 'SI' || esEspCargo) {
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
                    document.getElementById('resColegiaturaCep').innerHTML = '<span>CEP ' + cep + '</span> &bull; <span>Vigencia: ' + vigVisual + '</span> ' + badgeHab;

                    if (resDocs) {
                        let pills = '';
                        if (urlBlobSunedu) {
                            pills += '<a href="javascript:void(0)" class="ficha-doc-pill pdf-sunedu" onclick="verVistaPreviaPdf(\'SUNEDU\')"><i class="bi bi-file-earmark-pdf-fill"></i> Constancia SUNEDU</a>';
                        }
                        if (urlBlobCep) {
                            pills += '<a href="javascript:void(0)" class="ficha-doc-pill pdf-cep" onclick="verVistaPreviaPdf(\'CEP\')"><i class="bi bi-shield-check"></i> Habilitación CEP</a>';
                        }
                        resDocs.innerHTML = pills || '<span class="badge bg-light text-muted border px-2 py-1">Sin archivos adjuntos</span>';
                    }
                }
            }

            document.addEventListener('DOMContentLoaded', function () {
                evaluarRegimenLaboral();
                evaluarPlazaSeleccionada();
            });
        </script>
    </body>
</html>
