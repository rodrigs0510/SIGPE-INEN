package ModeloDAO;

import Config.Conexion;
import Modelo.Usuario;
import java.security.SecureRandom;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.HashMap;
import java.util.Map;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * DAO de autenticacion y recuperacion de cuentas de usuario en SIGPE-INEN.
 * Aplica consultas parametrizadas (PreparedStatement) y validacion estricta SHA-256 (Semana 14).
 */
public class UsuarioDAO {

    private static final Logger LOG = LoggerFactory.getLogger(UsuarioDAO.class);
    private static final SecureRandom RNG = new SecureRandom();
    private final Conexion cn = new Conexion();

    /**
     * Valida credenciales del usuario exclusivamente contra su hash SHA-256 almacenado
     * y verifica que la cuenta este ACTIVA. Nunca registra la contrasena en logs.
     */
    public Usuario validar(String username, String password) {
        if (username == null || username.trim().isEmpty() || password == null || password.trim().isEmpty()) {
            return null;
        }
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        Usuario u = null;
        String sql = "SELECT u.id_usuario, u.id_personal, u.nombre_usuario, u.rol, u.estado_cuenta, "
                   + "CONCAT(p.nombres, ' ', p.apellidos) AS nombre_completo, p.foto_perfil "
                   + "FROM usuario u "
                   + "INNER JOIN personal p ON u.id_personal = p.id_personal "
                   + "WHERE (LOWER(u.nombre_usuario) = LOWER(?) OR p.dni = ?) "
                   + "  AND u.password_hash = SHA2(?, 256) "
                   + "  AND UPPER(u.estado_cuenta) = 'ACTIVA'";
        try {
            con = cn.getConnection();
            if (con == null) {
                LOG.error("No hay conexion disponible a MySQL durante validacion de usuario.");
                return null;
            }
            ps = con.prepareStatement(sql);
            ps.setString(1, username.trim());
            ps.setString(2, username.trim());
            ps.setString(3, password.trim());
            rs = ps.executeQuery();
            if (rs.next()) {
                u = new Usuario();
                u.setIdUsuario(rs.getInt("id_usuario"));
                u.setIdPersonal(rs.getInt("id_personal"));
                u.setNombreUsuario(rs.getString("nombre_usuario"));
                u.setRol(rs.getString("rol"));
                u.setEstadoCuenta(rs.getString("estado_cuenta"));
                u.setNombreCompleto(rs.getString("nombre_completo"));
                try {
                    u.setFotoPerfil(rs.getString("foto_perfil"));
                } catch (Exception ignored) {
                }
                LOG.info("Autenticacion exitosa para usuario={} rol={}", u.getNombreUsuario(), u.getRol());
            } else {
                LOG.warn("Intento de autenticacion fallido para identificador={}", username.trim());
            }
        } catch (Exception e) {
            LOG.error("Error en UsuarioDAO.validar: {}", e.getMessage());
        } finally {
            cerrar(con, ps, rs);
        }
        return u;
    }

    /**
     * Busca una cuenta por usuario o DNI y genera un codigo temporal de recuperacion de 6 digitos.
     */
    public Map<String, Object> buscarCuentaParaRecuperacion(String identificador, String correoIngresado) {
        Map<String, Object> res = new HashMap<>();
        if (identificador == null || identificador.trim().isEmpty()) {
            res.put("ok", false);
            res.put("msg", "Ingrese su nombre de usuario o numero de DNI.");
            return res;
        }
        if (correoIngresado == null || !correoIngresado.contains("@")) {
            res.put("ok", false);
            res.put("msg", "Ingrese un correo electronico valido.");
            return res;
        }

        String idLimpio = identificador.trim();
        String correoLimpio = correoIngresado.trim().toLowerCase();

        String sql = "SELECT u.id_usuario, u.id_personal, u.nombre_usuario, "
                   + "CONCAT(p.nombres, ' ', p.apellidos) AS nombre_completo, p.correo "
                   + "FROM usuario u "
                   + "INNER JOIN personal p ON p.id_personal = u.id_personal "
                   + "WHERE LOWER(u.nombre_usuario) = LOWER(?) OR p.dni = ? "
                   + "LIMIT 1";

        try (Connection con = cn.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, idLimpio);
            ps.setString(2, idLimpio);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    res.put("ok", false);
                    res.put("msg", "No existe ninguna cuenta asociada al usuario o DNI ingresado.");
                    return res;
                }

                int idUsuario = rs.getInt("id_usuario");
                int idPersonal = rs.getInt("id_personal");
                String nombreUsuario = rs.getString("nombre_usuario");
                String nombreCompleto = rs.getString("nombre_completo");
                String correoRegistrado = rs.getString("correo") != null ? rs.getString("correo").trim().toLowerCase() : "";

                boolean esPorDefecto = correoRegistrado.isEmpty() || correoRegistrado.endsWith("@inen.sld.pe");
                if (!esPorDefecto && !correoRegistrado.equalsIgnoreCase(correoLimpio)) {
                    res.put("ok", false);
                    res.put("msg", "El correo ingresado no coincide con el correo registrado (" + enmascararCorreo(correoRegistrado) + ").");
                    return res;
                }

                if (esPorDefecto && !correoRegistrado.equalsIgnoreCase(correoLimpio)) {
                    try (PreparedStatement psUp = con.prepareStatement("UPDATE personal SET correo = ? WHERE id_personal = ?")) {
                        psUp.setString(1, correoLimpio);
                        psUp.setInt(2, idPersonal);
                        psUp.executeUpdate();
                    }
                }

                String codigo = String.format("%06d", 100000 + RNG.nextInt(900000));
                try (PreparedStatement psCod = con.prepareStatement(
                        "UPDATE usuario SET codigo_recuperacion = ?, expiracion_codigo = DATE_ADD(NOW(), INTERVAL 10 MINUTE) WHERE id_usuario = ?")) {
                    psCod.setString(1, codigo);
                    psCod.setInt(2, idUsuario);
                    psCod.executeUpdate();
                }

                LOG.info("Codigo de recuperacion generado para usuario={}", nombreUsuario);
                res.put("ok", true);
                res.put("idUsuario", idUsuario);
                res.put("nombreUsuario", nombreUsuario);
                res.put("nombreCompleto", nombreCompleto);
                res.put("correoDestino", correoLimpio);
                res.put("codigo", codigo);
                return res;
            }
        } catch (Exception e) {
            LOG.error("Error en UsuarioDAO.buscarCuentaParaRecuperacion: {}", e.getMessage());
            res.put("ok", false);
            res.put("msg", "No se pudo procesar la solicitud en este momento.");
            return res;
        }
    }

    public boolean verificarCodigoRecuperacion(String identificador, String codigo) {
        if (identificador == null || codigo == null || codigo.trim().isEmpty()) {
            return false;
        }
        String sql = "SELECT u.id_usuario FROM usuario u "
                   + "INNER JOIN personal p ON p.id_personal = u.id_personal "
                   + "WHERE (LOWER(u.nombre_usuario) = LOWER(?) OR p.dni = ?) "
                   + "  AND u.codigo_recuperacion = ? "
                   + "  AND u.expiracion_codigo >= NOW()";
        try (Connection con = cn.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, identificador.trim());
            ps.setString(2, identificador.trim());
            ps.setString(3, codigo.trim());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) {
            LOG.error("Error en UsuarioDAO.verificarCodigoRecuperacion: {}", e.getMessage());
            return false;
        }
    }

    public boolean restablecerPasswordConCodigo(String identificador, String codigo, String nuevaPassword) {
        if (!verificarCodigoRecuperacion(identificador, codigo)) {
            return false;
        }
        String sql = "UPDATE usuario u "
                   + "INNER JOIN personal p ON p.id_personal = u.id_personal "
                   + "SET u.password_hash = SHA2(?, 256), "
                   + "    u.codigo_recuperacion = NULL, "
                   + "    u.expiracion_codigo = NULL "
                   + "WHERE (LOWER(u.nombre_usuario) = LOWER(?) OR p.dni = ?) "
                   + "  AND u.codigo_recuperacion = ?";
        try (Connection con = cn.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, nuevaPassword.trim());
            ps.setString(2, identificador.trim());
            ps.setString(3, identificador.trim());
            ps.setString(4, codigo.trim());
            boolean ok = ps.executeUpdate() > 0;
            if (ok) {
                LOG.info("Contrasena restablecida correctamente para identificador={}", identificador.trim());
            }
            return ok;
        } catch (Exception e) {
            LOG.error("Error en UsuarioDAO.restablecerPasswordConCodigo: {}", e.getMessage());
            return false;
        }
    }

    private static String enmascararCorreo(String correo) {
        int at = correo.indexOf('@');
        if (at <= 2) {
            return "***" + (at >= 0 ? correo.substring(at) : "");
        }
        return correo.substring(0, 2) + "***" + correo.substring(at);
    }

    private void cerrar(Connection con, PreparedStatement ps, ResultSet rs) {
        try {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
            if (con != null) con.close();
        } catch (Exception ex) {
            LOG.warn("Error cerrando recursos JDBC en UsuarioDAO: {}", ex.getMessage());
        }
    }
}
