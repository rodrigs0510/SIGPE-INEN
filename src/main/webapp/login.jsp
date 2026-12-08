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
            min-height: 100vh;
            width: 100%;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 1.5rem 1.25rem;
            overflow-y: auto;
        }

        /* 3. Cuadro / Tarjeta de Login Completa (Fiel a Figma, flexible y adaptable) */
        .login-card-figma {
            width: 100%;
            max-width: 980px;
            min-height: 520px;
            height: auto;
            max-height: 94vh;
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
            body, html {
                height: auto;
                min-height: 100dvh;
                overflow-y: auto;
            }
            .login-wrapper {
                height: auto;
                min-height: 100dvh;
                padding: 1rem 0.85rem;
                overflow-y: visible;
            }
            .login-right-illustration {
                display: none;
            }
            .login-card-figma {
                max-width: 440px;
                height: auto;
                min-height: auto;
                max-height: none;
                overflow: visible;
                border-radius: 18px;
            }
            .login-left-form {
                min-width: 100%;
                max-width: 100%;
                padding: 1.65rem 1.35rem;
                border-radius: 18px;
            }
            .rec-modal {
                max-height: 92dvh;
                overflow-y: auto;
            }
        }

        @media (max-width: 480px) {
            .login-wrapper {
                padding: 0.65rem;
            }
            .login-left-form {
                padding: 1.35rem 1.1rem;
            }
            .title-bienvenidos {
                font-size: 1.55rem;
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
            .rec-header {
                padding: 1rem 1.15rem;
            }
            .rec-steps {
                padding: 0.5rem 0.85rem;
            }
            .rec-body {
                padding: 1.1rem 1.15rem;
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
                        <div style="background-color: #ecfdf5; border: 1.5px solid #6ee7b7; color: #065f46; padding: 0.65rem 0.9rem; border-radius: 10px; margin-bottom: 0.85rem; font-size: 0.82rem; line-height: 1.35; display: flex; align-items: flex-start; gap: 0.55rem; box-shadow: 0 2px 6px rgba(16, 185, 129, 0.08);">
                            <i class="fa fa-circle-check" style="color: #10b981; font-size: 1rem; margin-top: 2px; flex-shrink: 0;"></i>
                            <div>${mensajeExito}</div>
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
                        </div>

                        <button type="submit" class="btn-login-main">
                            Ingresar <i class="fa fa-arrow-right"></i>
                        </button>
                    </form>

                    <!-- Tarjeta Inferior de Nuevo Registro (Figma) -->
                    <div class="first-time-card">
                        <div>
                            <h5>¿Primera vez?</h5>
                            <p>Cree su cuenta completando su ficha de personal. El personal administrativo validara su informacion para habilitar su acceso.</p>
                        </div>
                        <a href="Controlador?accion=registro" class="btn-registrarse-pill">Registrarse</a>
                    </div>
                </div>
            </div>

            <!-- Panel Derecho: Ilustración Oficial del Hospital INEN y Enfermera -->
            <div class="login-right-illustration"></div>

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
    </script>
</body>
</html>
