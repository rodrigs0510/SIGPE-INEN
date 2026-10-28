<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Inicio de Sesión | SIGPE-INEN</title>
    <!-- Iconos FontAwesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
        * {
            box-sizing: border-box;
        }
        body, html {
            margin: 0;
            padding: 0;
            width: 100%;
            height: 100%;
            font-family: 'Segoe UI', -apple-system, BlinkMacSystemFont, Roboto, sans-serif;
            background-color: #001a33;
            overflow-x: hidden;
        }

        /* 1. Fondo de pantalla completa: Foto Real del INEN desenfocada */
        .bg-blur-real {
            position: fixed;
            top: -40px;
            left: -40px;
            right: -40px;
            bottom: -40px;
            background: url('img/foto_real_inen.png') no-repeat center center;
            background-size: cover;
            filter: blur(12px) brightness(0.62) saturate(1.15);
            transform: scale(1.06);
            z-index: 1;
            pointer-events: none;
        }

        /* Velo de contraste azul institucional */
        .bg-overlay-tint {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: radial-gradient(circle at center, rgba(0, 54, 102, 0.45) 0%, rgba(0, 18, 40, 0.8) 100%);
            z-index: 2;
            pointer-events: none;
        }

        /* 2. Contenedor que centra el cuadro de login en la pantalla (sin barra vertical en escritorio) */
        .login-wrapper {
            position: relative;
            z-index: 10;
            height: 100vh;
            width: 100%;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 1rem 1.25rem;
            overflow: hidden;
        }

        /* 3. Cuadro / Tarjeta de Login Completa (Fiel a Figma, ajustado sin scroll) */
        .login-card-figma {
            width: 100%;
            max-width: 980px;
            height: min(540px, calc(100vh - 2rem));
            min-height: 470px;
            background: #ffffff;
            border-radius: 22px;
            overflow: hidden;
            display: flex;
            box-shadow: 0 30px 80px rgba(0, 0, 0, 0.55), 0 0 0 1px rgba(255, 255, 255, 0.2);
            animation: modalAppear 0.45s ease-out;
        }

        @keyframes modalAppear {
            from {
                opacity: 0;
                transform: scale(0.96) translateY(16px);
            }
            to {
                opacity: 1;
                transform: scale(1) translateY(0);
            }
        }

        /* Lado Izquierdo: Formulario de Login */
        .login-left-form {
            flex: 1;
            min-width: 400px;
            max-width: 470px;
            padding: 1.65rem 2.65rem;
            display: flex;
            flex-direction: column;
            justify-content: center;
            background: #ffffff;
            position: relative;
        }

        /* Lado Derecho: Ilustración Figma del INEN y Enfermera (Calce 100% sin recortes) */
        .login-right-illustration {
            flex: 1.12;
            background: #e0f2fe url('img/login_illustration.png?v=3') no-repeat center center;
            background-size: 100% 100%;
            position: relative;
        }

        .logo-inen {
            max-height: 52px;
            width: auto;
            margin-bottom: 0.75rem;
            display: block;
            object-fit: contain;
        }

        .title-bienvenidos {
            font-size: 1.95rem;
            font-weight: 800;
            color: #003666;
            margin: 0 0 0.2rem 0;
            line-height: 1.15;
        }

        .subtitle-bienvenidos {
            font-size: 0.92rem;
            color: #64748b;
            margin: 0 0 1.1rem 0;
        }

        .input-pill-box {
            position: relative;
            margin-bottom: 0.8rem;
        }

        .input-pill-box i.left-ico {
            position: absolute;
            left: 16px;
            top: 50%;
            transform: translateY(-50%);
            color: #004884;
            font-size: 1.05rem;
            pointer-events: none;
        }

        .input-pill-box input {
            width: 100%;
            height: 44px;
            padding: 0.45rem 2.6rem 0.45rem 2.75rem;
            border: 1.5px solid #cbd5e1;
            border-radius: 8px;
            font-size: 0.92rem;
            color: #1e293b;
            outline: none;
            transition: all 0.2s;
            background: #ffffff;
        }

        .input-pill-box input:focus {
            border-color: #008DD2;
            box-shadow: 0 0 0 3px rgba(0, 141, 210, 0.18);
        }

        .btn-eye {
            position: absolute;
            right: 12px;
            top: 50%;
            transform: translateY(-50%);
            background: none;
            border: none;
            color: #64748b;
            cursor: pointer;
            font-size: 1rem;
            padding: 4px;
        }
        .btn-eye:hover { color: #004884; }

        .options-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.1rem;
            font-size: 0.82rem;
            gap: 0.5rem;
            flex-wrap: wrap;
        }

        .options-row label {
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 0.4rem;
            color: #475569;
            margin: 0;
            user-select: none;
        }

        .options-row a, .options-row .link-disabled {
            color: #94a3b8;
            text-decoration: none;
            font-weight: 600;
            cursor: not-allowed;
            opacity: 0.7;
            user-select: none;
        }

        .btn-login-main {
            width: 100%;
            height: 44px;
            background-color: #004884;
            color: #ffffff;
            font-size: 1rem;
            font-weight: 700;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.6rem;
            transition: background 0.2s, transform 0.1s;
        }

        .btn-login-main:hover {
            background-color: #003666;
        }

        .btn-login-main:active {
            transform: scale(0.99);
        }

        .btn-login-main:disabled {
            opacity: 0.65;
            cursor: not-allowed;
        }

        .first-time-card {
            background-color: #f0f9ff;
            border: 1.5px solid #bae6fd;
            border-radius: 10px;
            padding: 0.85rem 1.05rem;
            margin-top: 1.15rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 0.85rem;
        }

        .first-time-card h5 {
            margin: 0 0 0.15rem 0;
            color: #004884;
            font-weight: 800;
            font-size: 0.9rem;
        }

        .first-time-card p {
            margin: 0;
            color: #0369a1;
            font-size: 0.76rem;
            line-height: 1.3;
        }

        .btn-registrarse-pill {
            background-color: #bae6fd;
            color: #004884;
            border: none;
            border-radius: 6px;
            padding: 0.55rem 1.2rem;
            font-weight: 700;
            font-size: 0.85rem;
            text-decoration: none;
            white-space: nowrap;
            transition: all 0.2s;
        }

        .btn-registrarse-pill:hover {
            background-color: #93c5fd;
            color: #003666;
        }

        /* ================= MODAL RECUPERACIÓN DE CONTRASEÑA ================= */
        .rec-backdrop {
            display: none;
            position: fixed;
            inset: 0;
            z-index: 9999;
            background: rgba(0, 20, 44, 0.72);
            backdrop-filter: blur(5px);
            align-items: center;
            justify-content: center;
            padding: 1rem;
        }
        .rec-backdrop.open {
            display: flex;
        }
        .rec-modal {
            width: 100%;
            max-width: 490px;
            background: #ffffff;
            border-radius: 20px;
            box-shadow: 0 25px 70px rgba(0, 0, 0, 0.5);
            overflow: hidden;
            animation: modalAppear 0.25s ease-out;
        }
        .rec-header {
            background: linear-gradient(135deg, #003366 0%, #004884 65%, #0284c7 100%);
            color: #ffffff;
            padding: 1.25rem 1.5rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        .rec-header h3 {
            margin: 0;
            font-size: 1.1rem;
            font-weight: 800;
            display: flex;
            align-items: center;
            gap: 0.55rem;
        }
        .rec-header small {
            display: block;
            font-size: 0.76rem;
            color: #bae6fd;
            font-weight: 500;
            margin-top: 2px;
        }
        .rec-close {
            background: rgba(255,255,255,0.15);
            border: none;
            color: #ffffff;
            width: 32px;
            height: 32px;
            border-radius: 50%;
            font-size: 1.1rem;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .rec-close:hover { background: rgba(255,255,255,0.28); }

        .rec-steps {
            display: flex;
            background: #f8fafc;
            border-bottom: 1px solid #e2e8f0;
            padding: 0.65rem 1.5rem;
            gap: 0.5rem;
        }
        .rec-step-pill {
            flex: 1;
            text-align: center;
            font-size: 0.72rem;
            font-weight: 700;
            color: #94a3b8;
            padding: 0.3rem 0.4rem;
            border-radius: 6px;
            background: #f1f5f9;
        }
        .rec-step-pill.active {
            background: #e0f2fe;
            color: #004884;
        }
        .rec-step-pill.done {
            background: #dcfce7;
            color: #166534;
        }

        .rec-body {
            padding: 1.4rem 1.6rem 1.6rem;
        }
        .rec-pane { display: none; }
        .rec-pane.active { display: block; }

        .rec-alert {
            display: none;
            padding: 0.65rem 0.9rem;
            border-radius: 9px;
            font-size: 0.82rem;
            font-weight: 600;
            margin-bottom: 1rem;
            align-items: flex-start;
            gap: 0.5rem;
        }
        .rec-alert.err {
            display: flex;
            background: #fee2e2;
            border: 1px solid #fca5a5;
            color: #991b1b;
        }
        .rec-alert.ok {
            display: flex;
            background: #dcfce7;
            border: 1px solid #86efac;
            color: #166534;
        }
        .rec-alert.info {
            display: flex;
            background: #eff6ff;
            border: 1px solid #bfdbfe;
            color: #1e40af;
        }

        .rec-label {
            display: block;
            font-size: 0.8rem;
            font-weight: 700;
            color: #334155;
            margin-bottom: 0.35rem;
        }

        /* Tarjeta de vista previa de correo (Modo Híbrido) */
        .mail-preview-box {
            background: #f8fafc;
            border: 1.5px dashed #0284c7;
            border-radius: 12px;
            padding: 0.85rem 1rem;
            margin-bottom: 1rem;
            font-size: 0.8rem;
        }
        .mail-preview-top {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 0.45rem;
            color: #0369a1;
            font-weight: 700;
            font-size: 0.74rem;
        }
        .mail-code-chip {
            display: flex;
            align-items: center;
            justify-content: space-between;
            background: #ffffff;
            border: 1px solid #bae6fd;
            border-radius: 8px;
            padding: 0.5rem 0.85rem;
            margin-top: 0.45rem;
        }
        .mail-code-num {
            font-family: Consolas, monospace;
            font-size: 1.35rem;
            font-weight: 800;
            letter-spacing: 5px;
            color: #003366;
        }
        .btn-copy-code {
            background: #e0f2fe;
            color: #004884;
            border: none;
            border-radius: 6px;
            padding: 0.35rem 0.7rem;
            font-size: 0.74rem;
            font-weight: 700;
            cursor: pointer;
        }
        .btn-copy-code:hover { background: #bae6fd; }

        .code-input-big {
            text-align: center;
            font-family: Consolas, monospace;
            font-size: 1.45rem !important;
            font-weight: 800;
            letter-spacing: 8px;
            padding-left: 1rem !important;
            padding-right: 1rem !important;
        }

        /* Configuración opcional SMTP */
        .smtp-box {
            margin-top: 1.1rem;
            border-top: 1px solid #e2e8f0;
            padding-top: 0.75rem;
        }
        .smtp-toggle {
            background: none;
            border: none;
            color: #64748b;
            font-size: 0.76rem;
            font-weight: 600;
            cursor: pointer;
            padding: 0;
            display: flex;
            align-items: center;
            gap: 0.4rem;
        }
        .smtp-toggle:hover { color: #004884; }
        .smtp-panel {
            display: none;
            margin-top: 0.65rem;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            padding: 0.85rem;
            font-size: 0.76rem;
        }
        .smtp-panel.open { display: block; }
        .smtp-panel input {
            width: 100%;
            height: 36px;
            padding: 0.35rem 0.65rem;
            border: 1px solid #cbd5e1;
            border-radius: 6px;
            font-size: 0.8rem;
            margin-bottom: 0.5rem;
        }

        @media (max-width: 992px) {
            .login-wrapper {
                height: auto;
                min-height: 100dvh;
                padding: 1rem;
                overflow-y: auto;
            }
            .login-right-illustration {
                display: none;
            }
            .login-card-figma {
                max-width: 440px;
                height: auto;
                min-height: auto;
                border-radius: 18px;
            }
            .login-left-form {
                min-width: 100%;
                max-width: 100%;
                padding: 1.75rem 1.5rem;
            }
        }

        @media (max-width: 480px) {
            .login-wrapper {
                padding: 0.75rem;
            }
            .login-left-form {
                padding: 1.4rem 1.15rem;
            }
            .title-bienvenidos {
                font-size: 1.65rem;
            }
            .first-time-card {
                flex-direction: column;
                align-items: stretch;
                text-align: center;
                gap: 0.65rem;
            }
            .btn-registrarse-pill {
                text-align: center;
                display: block;
            }
        }
    </style>
</head>
<body>

    <!-- 1. Fondo de Pantalla Completa: Foto Real del INEN con Desenfoque (Blur) -->
    <div class="bg-blur-real"></div>
    <div class="bg-overlay-tint"></div>

    <!-- 2. Contenedor que centra la tarjeta -->
    <div class="login-wrapper">

        <!-- 3. Cuadro / Tarjeta de Login Completa (Fiel a Prototipo Figma) -->
        <div class="login-card-figma">

            <!-- Panel Izquierdo: Formulario de Autenticación -->
            <div class="login-left-form">
                <div>
                    <img src="img/logo_inen_oficial.png?v=3" alt="Logo INEN" class="logo-inen">
                    <h1 class="title-bienvenidos">Bienvenidos</h1>
                    <p class="subtitle-bienvenidos">Accede a tu cuenta INEN</p>

                    <!-- Alerta dinámica tras restablecer contraseña -->
                    <div id="loginResetSuccess" style="display:none; background-color: #d1fae5; border: 1px solid #86efac; color: #065f46; padding: 0.75rem 1rem; border-radius: 8px; margin-bottom: 1rem; font-size: 0.875rem; font-weight: 600;">
                        <i class="fa fa-check-circle"></i> <span id="loginResetSuccessTxt"></span>
                    </div>

                    <!-- Mensajes de Estado / Alertas -->
                    <c:if test="${not empty error}">
                        <div style="background-color: #fee2e2; border: 1px solid #fca5a5; color: #991b1b; padding: 0.75rem 1rem; border-radius: 8px; margin-bottom: 1rem; font-size: 0.875rem;">
                            <i class="fa fa-exclamation-circle"></i> ${error}
                        </div>
                    </c:if>
                    <c:if test="${not empty alerta}">
                        <div style="background-color: #fef3c7; border: 1px solid #fde047; color: #92400e; padding: 0.75rem 1rem; border-radius: 8px; margin-bottom: 1rem; font-size: 0.875rem;">
                            <i class="fa fa-clock"></i> ${alerta}
                        </div>
                    </c:if>
                    <c:if test="${not empty mensajeExito}">
                        <div style="background-color: #d1fae5; border: 1px solid #86efac; color: #065f46; padding: 0.75rem 1rem; border-radius: 8px; margin-bottom: 1rem; font-size: 0.875rem;">
                            <i class="fa fa-check-circle"></i> ${mensajeExito}
                        </div>
                    </c:if>

                    <form action="Controlador" method="POST">
                        <input type="hidden" name="accion" value="login">

                        <div class="input-pill-box">
                            <i class="fa fa-user left-ico"></i>
                            <input type="text" name="txtUsuario" id="txtLoginUsuario" placeholder="Usuario o DNI" required autofocus>
                        </div>

                        <div class="input-pill-box">
                            <i class="fa fa-lock left-ico"></i>
                            <input type="password" name="txtPassword" id="txtLoginPassword" placeholder="Contraseña" required>
                            <button type="button" class="btn-eye" onclick="togglePass('txtLoginPassword', this)" title="Mostrar / ocultar contraseña">
                                <i class="fa fa-eye"></i>
                            </button>
                        </div>

                        <div class="options-row">
                            <label>
                                <input type="checkbox" name="chkRecordar" style="width: 16px; height: 16px;"> Mantener sesión iniciada
                            </label>
                            <span id="linkOlvidaste" class="link-disabled" title="Recuperación de contraseña deshabilitada temporalmente">
                                <i class="fa fa-lock" style="font-size: 0.72rem;"></i> ¿Olvidaste tu contraseña?
                            </span>
                        </div>

                        <button type="submit" class="btn-login-main">
                            Ingresar <i class="fa fa-arrow-right"></i>
                        </button>
                    </form>

                    <!-- Tarjeta Inferior de Nuevo Registro (Figma) -->
                    <div class="first-time-card">
                        <div>
                            <h5>¿Primera vez?</h5>
                            <p>Cree su cuenta completando su ficha de personal. Un administrativo validará antes de habilitar su acceso.</p>
                        </div>
                        <a href="Controlador?accion=registro" class="btn-registrarse-pill">Registrarse</a>
                    </div>
                </div>
            </div>

            <!-- Panel Derecho: Ilustración Oficial del Hospital INEN y Enfermera -->
            <div class="login-right-illustration"></div>

        </div>

    </div>

    <!-- ================= MODAL DE RECUPERACIÓN DE CONTRASEÑA (3 PASOS) ================= -->
    <div class="rec-backdrop" id="modalRecuperar">
        <div class="rec-modal">
            <div class="rec-header">
                <div>
                    <h3><i class="fa fa-key"></i> Restablecer Contraseña</h3>
                    <small>Sistema SIGPE-INEN · Departamento de Enfermería</small>
                </div>
                <button type="button" class="rec-close" id="btnCerrarRec">&times;</button>
            </div>

            <div class="rec-steps">
                <div class="rec-step-pill active" id="pillPaso1">1. Correo</div>
                <div class="rec-step-pill" id="pillPaso2">2. Código (6 dígitos)</div>
                <div class="rec-step-pill" id="pillPaso3">3. Nueva clave</div>
            </div>

            <div class="rec-body">
                <div class="rec-alert" id="recAlert">
                    <i class="fa fa-info-circle" id="recAlertIcon" style="margin-top:2px;"></i>
                    <span id="recAlertTxt"></span>
                </div>

                <!-- PASO 1: IDENTIFICACIÓN Y CORREO -->
                <div class="rec-pane active" id="panePaso1">
                    <p style="margin: 0 0 1rem; font-size: 0.84rem; color: #475569; line-height: 1.45;">
                        Ingrese su <strong>Usuario o DNI</strong> y el <strong>correo electrónico</strong> donde desea recibir su código de seguridad de 6 dígitos:
                    </p>

                    <label class="rec-label" for="recIdentificador">Usuario o N° de DNI</label>
                    <div class="input-pill-box">
                        <i class="fa fa-id-card left-ico"></i>
                        <input type="text" id="recIdentificador" placeholder="Ej. RRUBIO o 72704535" autocomplete="off">
                    </div>

                    <label class="rec-label" for="recCorreo">Correo electrónico</label>
                    <div class="input-pill-box">
                        <i class="fa fa-envelope left-ico"></i>
                        <input type="email" id="recCorreo" placeholder="Ej. tu_correo@gmail.com" autocomplete="off">
                    </div>

                    <button type="button" class="btn-login-main" id="btnEnviarCodigo">
                        <i class="fa fa-paper-plane"></i> Enviar código al correo
                    </button>

                    <!-- Configuración opcional de servidor SMTP Gmail -->
                    <div class="smtp-box">
                        <button type="button" class="smtp-toggle" id="btnToggleSmtp">
                            <i class="fa fa-cog"></i> <span id="lblEstadoSmtp">Configurar correo remitente Gmail (SMTP opcional)</span>
                        </button>
                        <div class="smtp-panel" id="panelSmtp">
                            <div style="margin-bottom: 0.45rem; color: #334155; line-height: 1.35;">
                                Para enviar correos reales a cualquier bandeja vía <strong>Gmail SMTP</strong>, ingrese un correo Gmail y su <strong>Contraseña de Aplicación</strong> de 16 letras de Google. Si lo deja vacío, funcionará en <strong>Modo Híbrido de Demostración</strong>.
                            </div>
                            <input type="email" id="smtpUser" placeholder="Correo Gmail remitente (ej. sistema.inen@gmail.com)">
                            <input type="password" id="smtpPass" placeholder="Contraseña de aplicación Google (16 letras)">
                            <div style="display:flex; justify-content:flex-end; gap:0.5rem;">
                                <button type="button" id="btnGuardarSmtp" style="background:#0284c7; color:#fff; border:none; border-radius:6px; padding:0.4rem 0.85rem; font-size:0.76rem; font-weight:700; cursor:pointer;">
                                    <i class="fa fa-save"></i> Guardar SMTP
                                </button>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- PASO 2: VERIFICAR CÓDIGO DE 6 DÍGITOS -->
                <div class="rec-pane" id="panePaso2">
                    <div style="background:#f1f5f9; border-radius:10px; padding:0.65rem 0.9rem; margin-bottom:0.9rem; font-size:0.8rem; color:#334155;">
                        <div><i class="fa fa-user-check" style="color:#0284c7;"></i> Cuenta: <strong id="lblCuentaNombre"></strong> (<span id="lblCuentaUser"></span>)</div>
                        <div style="margin-top:2px;"><i class="fa fa-envelope" style="color:#0284c7;"></i> Enviado a: <strong id="lblCuentaCorreo"></strong></div>
                    </div>

                    <!-- Bandeja Híbrida de Respaldo (se muestra cuando no hay SMTP externo configurado) -->
                    <div class="mail-preview-box" id="boxVistaPreviaCorreo" style="display:none;">
                        <div class="mail-preview-top">
                            <span><i class="fa fa-inbox"></i> BANDEJA HÍBRIDA · CORREO RECIBIDO</span>
                            <span style="background:#e0f2fe; padding:2px 6px; border-radius:4px;">Ahora mismo</span>
                        </div>
                        <div style="color:#475569; font-size:0.76rem;">
                            <strong>De:</strong> SIGPE-INEN Departamento de Enfermería<br>
                            <strong>Asunto:</strong> Código de recuperación de contraseña
                        </div>
                        <div class="mail-code-chip">
                            <span class="mail-code-num" id="lblCodigoDemo">000000</span>
                            <button type="button" class="btn-copy-code" id="btnUsarCodigoDemo">
                                <i class="fa fa-magic"></i> Autocompletar código
                            </button>
                        </div>
                    </div>

                    <label class="rec-label" for="recCodigo">Ingrese el código de 6 dígitos</label>
                    <div class="input-pill-box">
                        <input type="text" id="recCodigo" class="code-input-big" placeholder="000000" maxlength="6"
                               oninput="this.value = this.value.replace(/[^0-9]/g, '').slice(0, 6);">
                    </div>

                    <button type="button" class="btn-login-main" id="btnVerificarCodigo">
                        Verificar código <i class="fa fa-check-circle"></i>
                    </button>

                    <div style="display:flex; justify-content:space-between; margin-top:0.85rem; font-size:0.78rem;">
                        <a href="#" id="linkVolverPaso1" style="color:#64748b; text-decoration:none; font-weight:600;"><i class="fa fa-arrow-left"></i> Cambiar correo</a>
                        <a href="#" id="linkReenviarCodigo" style="color:#0284c7; text-decoration:none; font-weight:700;"><i class="fa fa-redo"></i> Reenviar código</a>
                    </div>
                </div>

                <!-- PASO 3: DEFINIR NUEVA CONTRASEÑA -->
                <div class="rec-pane" id="panePaso3">
                    <p style="margin: 0 0 1rem; font-size: 0.84rem; color: #475569;">
                        Código validado correctamente. Ahora escriba su <strong>nueva contraseña</strong> para la cuenta <strong id="lblUserPaso3"></strong>:
                    </p>

                    <label class="rec-label" for="recNuevaPass">Nueva contraseña</label>
                    <div class="input-pill-box">
                        <i class="fa fa-lock left-ico"></i>
                        <input type="password" id="recNuevaPass" placeholder="Mínimo 4 caracteres">
                        <button type="button" class="btn-eye" onclick="togglePass('recNuevaPass', this)">
                            <i class="fa fa-eye"></i>
                        </button>
                    </div>

                    <label class="rec-label" for="recConfirmarPass">Confirmar nueva contraseña</label>
                    <div class="input-pill-box">
                        <i class="fa fa-check-double left-ico"></i>
                        <input type="password" id="recConfirmarPass" placeholder="Repita la nueva contraseña">
                        <button type="button" class="btn-eye" onclick="togglePass('recConfirmarPass', this)">
                            <i class="fa fa-eye"></i>
                        </button>
                    </div>

                    <button type="button" class="btn-login-main" id="btnGuardarPassword" style="background:#16a34a;">
                        <i class="fa fa-save"></i> Actualizar contraseña
                    </button>
                </div>
            </div>
        </div>
    </div>

    <script>
        function togglePass(inputId, btn) {
            var inp = document.getElementById(inputId);
            var ico = btn.querySelector('i');
            if (inp.type === 'password') {
                inp.type = 'text';
                ico.className = 'fa fa-eye-slash';
            } else {
                inp.type = 'password';
                ico.className = 'fa fa-eye';
            }
        }

        (function () {
            var modal = document.getElementById('modalRecuperar');
            var alertBox = document.getElementById('recAlert');
            var alertTxt = document.getElementById('recAlertTxt');
            var alertIcon = document.getElementById('recAlertIcon');

            var recIdentificador = document.getElementById('recIdentificador');
            var recCorreo = document.getElementById('recCorreo');
            var recCodigo = document.getElementById('recCodigo');
            var recNuevaPass = document.getElementById('recNuevaPass');
            var recConfirmarPass = document.getElementById('recConfirmarPass');

            function mostrarAlerta(tipo, msg) {
                if (!msg) {
                    alertBox.className = 'rec-alert';
                    alertBox.style.display = 'none';
                    return;
                }
                alertBox.style.display = 'flex';
                alertBox.className = 'rec-alert ' + tipo;
                alertIcon.className = tipo === 'err' ? 'fa fa-exclamation-circle' : (tipo === 'ok' ? 'fa fa-check-circle' : 'fa fa-info-circle');
                alertTxt.textContent = msg;
            }

            function irPaso(num) {
                [1, 2, 3].forEach(function (i) {
                    document.getElementById('panePaso' + i).classList.toggle('active', i === num);
                    var pill = document.getElementById('pillPaso' + i);
                    pill.className = 'rec-step-pill' + (i === num ? ' active' : (i < num ? ' done' : ''));
                });
            }

            function postAjax(params) {
                return fetch('Controlador', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8',
                        'X-Requested-With': 'XMLHttpRequest'
                    },
                    body: new URLSearchParams(params).toString()
                }).then(function (r) { return r.json(); });
            }

            function cargarEstadoSmtp() {
                fetch('Controlador?accion=obtenersmtp')
                    .then(function (r) { return r.json(); })
                    .then(function (d) {
                        if (d && d.success) {
                            document.getElementById('smtpUser').value = d.smtpUser || '';
                            document.getElementById('lblEstadoSmtp').textContent = d.configurado
                                ? 'SMTP Gmail activo (' + d.smtpUser + ')'
                                : 'Configurar correo remitente Gmail (Modo Híbrido activo)';
                        }
                    })
                    .catch(function () {});
            }

            document.getElementById('linkOlvidaste').addEventListener('click', function (e) {
                e.preventDefault();
                // Deshabilitado temporalmente hasta integrar el envío SMTP real a Gmail
                return false;
            });

            document.getElementById('btnCerrarRec').addEventListener('click', function () {
                modal.classList.remove('open');
            });
            modal.addEventListener('click', function (e) {
                if (e.target === modal) { modal.classList.remove('open'); }
            });

            document.getElementById('btnToggleSmtp').addEventListener('click', function () {
                document.getElementById('panelSmtp').classList.toggle('open');
            });

            document.getElementById('btnGuardarSmtp').addEventListener('click', function () {
                var u = document.getElementById('smtpUser').value.trim();
                var p = document.getElementById('smtpPass').value.trim();
                postAjax({accion: 'configurarsmtp', smtpUser: u, smtpPass: p})
                    .then(function (r) {
                        mostrarAlerta(r.success ? 'ok' : 'err', r.msg);
                        document.getElementById('panelSmtp').classList.remove('open');
                        cargarEstadoSmtp();
                    });
            });

            function solicitarCodigo() {
                var id = recIdentificador.value.trim();
                var correo = recCorreo.value.trim();
                if (!id) { mostrarAlerta('err', 'Ingrese su nombre de usuario o DNI.'); recIdentificador.focus(); return; }
                if (!correo || correo.indexOf('@') < 1) { mostrarAlerta('err', 'Ingrese un correo electrónico válido.'); recCorreo.focus(); return; }

                var btn = document.getElementById('btnEnviarCodigo');
                btn.disabled = true;
                btn.innerHTML = '<i class="fa fa-spinner fa-spin"></i> Generando y enviando código...';
                mostrarAlerta('', '');

                postAjax({accion: 'solicitarrecuperacion', identificador: id, correo: correo})
                    .then(function (r) {
                        btn.disabled = false;
                        btn.innerHTML = '<i class="fa fa-paper-plane"></i> Enviar código al correo';
                        if (!r.success) {
                            mostrarAlerta('err', r.msg);
                            return;
                        }
                        document.getElementById('lblCuentaNombre').textContent = r.nombreCompleto || '';
                        document.getElementById('lblCuentaUser').textContent = r.usuario || id;
                        document.getElementById('lblUserPaso3').textContent = r.usuario || id;
                        document.getElementById('lblCuentaCorreo').textContent = r.correo || correo;
                        recCodigo.value = '';

                        var boxDemo = document.getElementById('boxVistaPreviaCorreo');
                        if (!r.enviadoReal && r.codigoDemo) {
                            document.getElementById('lblCodigoDemo').textContent = r.codigoDemo;
                            boxDemo.style.display = 'block';
                            mostrarAlerta('info', r.msg);
                        } else {
                            boxDemo.style.display = 'none';
                            mostrarAlerta('ok', r.msg);
                        }
                        irPaso(2);
                        setTimeout(function () { recCodigo.focus(); }, 80);
                    })
                    .catch(function () {
                        btn.disabled = false;
                        btn.innerHTML = '<i class="fa fa-paper-plane"></i> Enviar código al correo';
                        mostrarAlerta('err', 'Error de conexión con el servidor.');
                    });
            }

            document.getElementById('btnEnviarCodigo').addEventListener('click', solicitarCodigo);
            document.getElementById('linkReenviarCodigo').addEventListener('click', function (e) {
                e.preventDefault();
                solicitarCodigo();
            });
            document.getElementById('linkVolverPaso1').addEventListener('click', function (e) {
                e.preventDefault();
                mostrarAlerta('', '');
                irPaso(1);
            });

            document.getElementById('btnUsarCodigoDemo').addEventListener('click', function () {
                recCodigo.value = document.getElementById('lblCodigoDemo').textContent.trim();
                recCodigo.focus();
            });

            document.getElementById('btnVerificarCodigo').addEventListener('click', function () {
                var cod = recCodigo.value.trim();
                if (cod.length !== 6) {
                    mostrarAlerta('err', 'El código de verificación debe tener 6 dígitos.');
                    recCodigo.focus();
                    return;
                }
                postAjax({accion: 'verificarcodigorecuperacion', identificador: recIdentificador.value.trim(), codigo: cod})
                    .then(function (r) {
                        if (!r.success) {
                            mostrarAlerta('err', r.msg);
                            return;
                        }
                        mostrarAlerta('ok', 'Código verificado. Defina su nueva contraseña.');
                        recNuevaPass.value = '';
                        recConfirmarPass.value = '';
                        irPaso(3);
                        setTimeout(function () { recNuevaPass.focus(); }, 80);
                    });
            });

            document.getElementById('btnGuardarPassword').addEventListener('click', function () {
                var p1 = recNuevaPass.value;
                var p2 = recConfirmarPass.value;
                if (!p1 || p1.length < 4) {
                    mostrarAlerta('err', 'La nueva contraseña debe tener al menos 4 caracteres.');
                    recNuevaPass.focus();
                    return;
                }
                if (p1 !== p2) {
                    mostrarAlerta('err', 'Las contraseñas ingresadas no coinciden.');
                    recConfirmarPass.focus();
                    return;
                }
                postAjax({
                    accion: 'restablecerpassword',
                    identificador: recIdentificador.value.trim(),
                    codigo: recCodigo.value.trim(),
                    nuevaPassword: p1,
                    confirmarPassword: p2
                }).then(function (r) {
                    if (!r.success) {
                        mostrarAlerta('err', r.msg);
                        return;
                    }
                    modal.classList.remove('open');
                    document.getElementById('txtLoginUsuario').value = document.getElementById('lblCuentaUser').textContent || recIdentificador.value.trim();
                    document.getElementById('txtLoginPassword').value = '';
                    var banner = document.getElementById('loginResetSuccess');
                    document.getElementById('loginResetSuccessTxt').textContent = r.msg;
                    banner.style.display = 'block';
                    document.getElementById('txtLoginPassword').focus();
                });
            });
        })();
    </script>
</body>
</html>
