package Config;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.io.PrintWriter;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.Base64;
import javax.net.ssl.SSLSocket;
import javax.net.ssl.SSLSocketFactory;

/**
 * Servicio hibrido de envio de correo para SIGPE-INEN.
 * - Si hay credenciales SMTP (Gmail + Contrase\u00f1a de Aplicacion de 16 caracteres) configuradas,
 *   envia el correo HTML real mediante SSL/TLS directo (smtp.gmail.com:465) sin requerir librerias externas.
 * - Si no se ha configurado SMTP o no hay salida a internet, activa automaticamente el Modo Respaldo Local
 *   para que el flujo de recuperacion de contrase\u00f1a funcione siempre en sustentaciones y pruebas.
 */
public class CorreoService {

    public static class ConfigSmtp {
        public String host = "smtp.gmail.com";
        public int port = 465;
        public String user = "";
        public String pass = "";

        public boolean estaConfigurado() {
            return user != null && !user.trim().isEmpty()
                && pass != null && !pass.trim().isEmpty();
        }
    }

    public static class ResultadoEnvio {
        public final boolean enviadoSmtpReal;
        public final String mensaje;
        public final String errorSmtp;

        public ResultadoEnvio(boolean enviadoSmtpReal, String mensaje, String errorSmtp) {
            this.enviadoSmtpReal = enviadoSmtpReal;
            this.mensaje = mensaje;
            this.errorSmtp = errorSmtp;
        }
    }

    public static ConfigSmtp obtenerConfig() {
        ConfigSmtp cfg = new ConfigSmtp();
        String sql = "SELECT smtp_host, smtp_port, smtp_user, smtp_pass FROM config_smtp WHERE id = 1";
        try (Connection con = new Conexion().getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                cfg.host = rs.getString("smtp_host") != null ? rs.getString("smtp_host").trim() : "smtp.gmail.com";
                cfg.port = rs.getInt("smtp_port") > 0 ? rs.getInt("smtp_port") : 465;
                cfg.user = rs.getString("smtp_user") != null ? rs.getString("smtp_user").trim() : "";
                cfg.pass = rs.getString("smtp_pass") != null ? rs.getString("smtp_pass").replace(" ", "").trim() : "";
            }
        } catch (Exception e) {
            System.err.println("Aviso CorreoService.obtenerConfig: " + e.getMessage());
        }
        return cfg;
    }

    public static boolean guardarConfig(String smtpUser, String smtpPass) {
        String sql = "INSERT INTO config_smtp (id, smtp_host, smtp_port, smtp_user, smtp_pass) "
                   + "VALUES (1, 'smtp.gmail.com', 465, ?, ?) "
                   + "ON DUPLICATE KEY UPDATE smtp_user = VALUES(smtp_user), smtp_pass = VALUES(smtp_pass)";
        try (Connection con = new Conexion().getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, smtpUser != null ? smtpUser.trim() : "");
            ps.setString(2, smtpPass != null ? smtpPass.replace(" ", "").trim() : "");
            return ps.executeUpdate() >= 0;
        } catch (Exception e) {
            System.err.println("Error en CorreoService.guardarConfig: " + e.getMessage());
            return false;
        }
    }

    public static ResultadoEnvio enviarCodigoRecuperacion(String correoDestino, String nombreCompleto, String usuario, String codigo) {
        ConfigSmtp cfg = obtenerConfig();
        if (!cfg.estaConfigurado()) {
            return new ResultadoEnvio(
                false,
                "Codigo generado en Modo Hibrido (configure su Gmail + Contrase\u00f1a de Aplicacion si desea envio SMTP externo).",
                null
            );
        }

        String asunto = "Codigo de recuperacion SIGPE-INEN: " + codigo;
        String html = construirHtmlCorreo(nombreCompleto, usuario, codigo);

        try {
            enviarPorSmtpSsl(cfg, correoDestino, asunto, html);
            return new ResultadoEnvio(
                true,
                "Hemos enviado el codigo de 6 digitos a su correo " + correoDestino + ".",
                null
            );
        } catch (Exception ex) {
            System.err.println("Fallo SMTP real (" + ex.getMessage() + "), activando respaldo local.");
            return new ResultadoEnvio(
                false,
                "No se pudo conectar al servidor SMTP (" + ex.getMessage() + "). Se activo la vista previa de respaldo para continuar.",
                ex.getMessage()
            );
        }
    }

    private static void enviarPorSmtpSsl(ConfigSmtp cfg, String destino, String asunto, String htmlBody) throws Exception {
        SSLSocketFactory factory = (SSLSocketFactory) SSLSocketFactory.getDefault();
        try (SSLSocket socket = (SSLSocket) factory.createSocket()) {
            socket.connect(new InetSocketAddress(cfg.host, cfg.port), 7000);
            socket.setSoTimeout(8000);
            socket.startHandshake();

            BufferedReader in = new BufferedReader(new InputStreamReader(socket.getInputStream(), StandardCharsets.UTF_8));
            PrintWriter out = new PrintWriter(new OutputStreamWriter(socket.getOutputStream(), StandardCharsets.UTF_8), false);

            esperarCodigo(in, "220");
            enviarComando(out, in, "EHLO sigpe-inen.local", "250");
            enviarComando(out, in, "AUTH LOGIN", "334");

            String userB64 = Base64.getEncoder().encodeToString(cfg.user.getBytes(StandardCharsets.UTF_8));
            String passB64 = Base64.getEncoder().encodeToString(cfg.pass.getBytes(StandardCharsets.UTF_8));
            enviarComando(out, in, userB64, "334");
            enviarComando(out, in, passB64, "235");

            enviarComando(out, in, "MAIL FROM:<" + cfg.user + ">", "250");
            enviarComando(out, in, "RCPT TO:<" + destino + ">", "250");
            enviarComando(out, in, "DATA", "354");

            String subjectB64 = "=?UTF-8?B?" + Base64.getEncoder().encodeToString(asunto.getBytes(StandardCharsets.UTF_8)) + "?=";
            out.print("From: \"SIGPE-INEN Departamento de Enfermeria\" <" + cfg.user + ">\r\n");
            out.print("To: <" + destino + ">\r\n");
            out.print("Subject: " + subjectB64 + "\r\n");
            out.print("MIME-Version: 1.0\r\n");
            out.print("Content-Type: text/html; charset=UTF-8\r\n");
            out.print("Content-Transfer-Encoding: 8bit\r\n");
            out.print("\r\n");
            out.print(htmlBody);
            out.print("\r\n.\r\n");
            out.flush();

            esperarCodigo(in, "250");
            out.print("QUIT\r\n");
            out.flush();
        }
    }

    private static void enviarComando(PrintWriter out, BufferedReader in, String cmd, String codigoEsperado) throws Exception {
        out.print(cmd + "\r\n");
        out.flush();
        esperarCodigo(in, codigoEsperado);
    }

    private static void esperarCodigo(BufferedReader in, String codigoEsperado) throws Exception {
        String linea;
        String ultima = "";
        while ((linea = in.readLine()) != null) {
            ultima = linea;
            if (linea.length() >= 4 && linea.charAt(3) == ' ') {
                break;
            }
        }
        if (!ultima.startsWith(codigoEsperado)) {
            throw new Exception("Respuesta SMTP inesperada: " + ultima);
        }
    }

    private static String construirHtmlCorreo(String nombreCompleto, String usuario, String codigo) {
        return "<div style='font-family:Segoe UI,Arial,sans-serif;max-width:540px;margin:0 auto;border:1px solid #dbe4f0;border-radius:14px;overflow:hidden;background:#ffffff;'>"
             + "  <div style='background:linear-gradient(135deg,#003366,#004884);padding:20px 24px;color:#ffffff;'>"
             + "    <div style='font-size:11px;letter-spacing:1.5px;text-transform:uppercase;color:#93c5fd;font-weight:700;'>Instituto Nacional de Enfermedades Neoplasicas</div>"
             + "    <div style='font-size:18px;font-weight:800;margin-top:4px;'>Sistema SIGPE-INEN - Recuperacion de Acceso</div>"
             + "  </div>"
             + "  <div style='padding:24px;color:#1e293b;font-size:14px;line-height:1.55;'>"
             + "    <p style='margin:0 0 12px;'>Estimado(a) <strong>" + (nombreCompleto != null ? nombreCompleto : usuario) + "</strong> (Usuario: <strong>" + usuario + "</strong>),</p>"
             + "    <p style='margin:0 0 18px;'>Recibimos una solicitud para restablecer la contrase\u00f1a de su cuenta en el <strong>Sistema Integrado de Gestion de Personal de Enfermeria (SIGPE-INEN)</strong>. Ingrese el siguiente codigo de verificacion de 6 digitos:</p>"
             + "    <div style='background:#f0f9ff;border:2px dashed #0284c7;border-radius:12px;padding:16px;text-align:center;margin:18px 0;'>"
             + "      <span style='font-family:Consolas,monospace;font-size:30px;font-weight:800;letter-spacing:8px;color:#003366;'>" + codigo + "</span>"
             + "      <div style='font-size:11px;color:#64748b;margin-top:6px;'>Este codigo expira en 10 minutos</div>"
             + "    </div>"
             + "    <p style='margin:0;font-size:12px;color:#64748b;'>Si usted no solicito este cambio, puede ignorar este mensaje con total tranquilidad.</p>"
             + "  </div>"
             + "  <div style='background:#f8fafc;border-top:1px solid #e2e8f0;padding:12px 24px;font-size:11px;color:#64748b;text-align:center;'>"
             + "    Departamento de Enfermeria - Av. Angamos Este 2520, Surquillo 15038"
             + "  </div>"
             + "</div>";
    }
}
