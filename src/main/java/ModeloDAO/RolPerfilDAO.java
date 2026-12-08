package ModeloDAO;

import Config.Conexion;
import Modelo.RolPerfil;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import util.CatalogoInenUtil;

/**
 * DAO de Roles y Accesos estilo Discord para SIGPE-INEN.
 * Aplica JDBC con PreparedStatement y transacciones atomicas (Labs 07 y 08).
 */
public class RolPerfilDAO {

    private final Conexion cn = new Conexion();

    public void asegurarEsquemaRoles() {
        try (Connection con = cn.getConnection()) {
            if (con != null) {
                inicializarTablaRoles(con);
            }
        } catch (Exception e) {
            System.err.println("Error al verificar esquema de roles: " + e.getMessage());
        }
    }

    private void inicializarTablaRoles(Connection con) throws SQLException {
        String ddlRol = "CREATE TABLE IF NOT EXISTS rol_sistema ("
                + "id_rol INT NOT NULL AUTO_INCREMENT PRIMARY KEY, "
                + "nombre_rol VARCHAR(60) NOT NULL UNIQUE, "
                + "descripcion VARCHAR(180) DEFAULT '', "
                + "color_hex VARCHAR(15) NOT NULL DEFAULT '#0284c7', "
                + "tipo_alcance VARCHAR(20) NOT NULL DEFAULT 'PROPIO', "
                + "es_protegido TINYINT(1) NOT NULL DEFAULT 0, "
                + "perm_directorio TINYINT(1) NOT NULL DEFAULT 0, "
                + "perm_solicitudes TINYINT(1) NOT NULL DEFAULT 0, "
                + "perm_roles TINYINT(1) NOT NULL DEFAULT 0, "
                + "perm_asignacion TINYINT(1) NOT NULL DEFAULT 0, "
                + "perm_turnos TINYINT(1) NOT NULL DEFAULT 1, "
                + "perm_vacaciones TINYINT(1) NOT NULL DEFAULT 1, "
                + "perm_descansos TINYINT(1) NOT NULL DEFAULT 1, "
                + "perm_cambios TINYINT(1) NOT NULL DEFAULT 1, "
                + "perm_marcaje TINYINT(1) NOT NULL DEFAULT 0, "
                + "perm_micuenta TINYINT(1) NOT NULL DEFAULT 1"
                + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4";

        String ddlAlcance = "CREATE TABLE IF NOT EXISTS usuario_servicio_alcance ("
                + "id_alcance INT NOT NULL AUTO_INCREMENT PRIMARY KEY, "
                + "id_personal INT NOT NULL, "
                + "id_servicio INT NOT NULL, "
                + "UNIQUE KEY uk_personal_servicio (id_personal, id_servicio), "
                + "CONSTRAINT fk_alcance_personal FOREIGN KEY (id_personal) REFERENCES personal(id_personal) ON DELETE CASCADE, "
                + "CONSTRAINT fk_alcance_servicio FOREIGN KEY (id_servicio) REFERENCES servicio(id_servicio) ON DELETE CASCADE"
                + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4";

        try (Statement st = con.createStatement()) {
            st.executeUpdate(ddlRol);
            st.executeUpdate(ddlAlcance);
            try {
                st.executeUpdate("ALTER TABLE usuario MODIFY COLUMN rol VARCHAR(60) NOT NULL DEFAULT 'TECNICO EN ENFERMERIA'");
            } catch (SQLException ignored) {
            }
            try {
                st.executeUpdate("ALTER TABLE personal MODIFY COLUMN nivel_rol VARCHAR(60) DEFAULT 'LICENCIADO EN ENFERMERIA'");
            } catch (SQLException ignored) {
            }
        }

        // Semilla inicial de los 7 roles institucionales del Departamento de Enfermeria INEN
        String sqlSeed = "INSERT IGNORE INTO rol_sistema "
                + "(nombre_rol, descripcion, color_hex, tipo_alcance, es_protegido, "
                + "perm_directorio, perm_solicitudes, perm_roles, perm_asignacion, perm_turnos, "
                + "perm_vacaciones, perm_descansos, perm_cambios, perm_marcaje, perm_micuenta) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        Object[][] seeds = {
            {"ADMINISTRATIVO", "Equipo administrativo y dotación con control integral de módulos", "#0284c7", "TODOS", 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1},
            {"DIRECTORA DEL DEPARTAMENTO", "Jefatura máxima del Departamento de Enfermería con acceso global", "#b45309", "TODOS", 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1},
            {"SUPERVISOR GENERAL", "Supervisión transversal de todos los servicios de enfermería", "#7c3aed", "TODOS", 0, 1, 0, 0, 1, 1, 1, 1, 1, 1, 1},
            {"SUPERVISORA II", "Supervisora coordinadora de un bloque de múltiples servicios", "#6d28d9", "MULTIPLES", 0, 1, 0, 0, 1, 1, 1, 0, 1, 1, 1},
            {"SUPERVISORA I", "Jefa operativa de un único servicio hospitalario asignado", "#0d9488", "PROPIO", 0, 1, 0, 0, 0, 1, 1, 0, 1, 1, 1},
            {"LICENCIADO EN ENFERMERIA", "Personal profesional asistencial (consulta y trámites propios)", "#0369a1", "PROPIO", 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1},
            {"TECNICO EN ENFERMERIA", "Personal técnico asistencial (consulta de turnos y solicitudes propias)", "#15803d", "PROPIO", 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1}
        };

        try (PreparedStatement ps = con.prepareStatement(sqlSeed)) {
            for (Object[] row : seeds) {
                ps.setString(1, (String) row[0]);
                ps.setString(2, (String) row[1]);
                ps.setString(3, (String) row[2]);
                ps.setString(4, (String) row[3]);
                ps.setInt(5, (Integer) row[4]);
                for (int i = 5; i < 15; i++) {
                    ps.setInt(i + 1, (Integer) row[i]);
                }
                ps.executeUpdate();
            }
        }

        // Normalizar alias antiguos si existieran en usuario o personal
        try (Statement stNorm = con.createStatement()) {
            stNorm.executeUpdate("UPDATE usuario SET rol = 'DIRECTORA DEL DEPARTAMENTO' WHERE UPPER(rol) = 'DIRECTORA'");
            stNorm.executeUpdate("UPDATE usuario SET rol = 'LICENCIADO EN ENFERMERIA' WHERE UPPER(rol) = 'LICENCIADO'");
            stNorm.executeUpdate("UPDATE usuario SET rol = 'TECNICO EN ENFERMERIA' WHERE UPPER(rol) = 'TECNICO'");
            stNorm.executeUpdate("UPDATE personal SET nivel_rol = 'DIRECTORA DEL DEPARTAMENTO' WHERE UPPER(nivel_rol) = 'DIRECTORA'");
            stNorm.executeUpdate("UPDATE personal SET nivel_rol = 'LICENCIADO EN ENFERMERIA' WHERE UPPER(nivel_rol) = 'LICENCIADO'");
            stNorm.executeUpdate("UPDATE personal SET nivel_rol = 'TECNICO EN ENFERMERIA' WHERE UPPER(nivel_rol) = 'TECNICO'");
        } catch (SQLException ignored) {
        }
    }

    private RolPerfil mapearRol(ResultSet rs) throws SQLException {
        RolPerfil r = new RolPerfil();
        r.setIdRol(rs.getInt("id_rol"));
        r.setNombreRol(rs.getString("nombre_rol"));
        r.setDescripcion(rs.getString("descripcion") != null ? rs.getString("descripcion") : "");
        r.setColorHex(rs.getString("color_hex") != null ? rs.getString("color_hex") : "#0284c7");
        r.setTipoAlcance(rs.getString("tipo_alcance") != null ? rs.getString("tipo_alcance") : "PROPIO");
        r.setEsProtegido(rs.getInt("es_protegido") == 1);
        r.setPermDirectorio(rs.getInt("perm_directorio") == 1);
        r.setPermSolicitudes(rs.getInt("perm_solicitudes") == 1);
        r.setPermRoles(rs.getInt("perm_roles") == 1);
        r.setPermAsignacion(rs.getInt("perm_asignacion") == 1);
        r.setPermTurnos(rs.getInt("perm_turnos") == 1);
        r.setPermVacaciones(rs.getInt("perm_vacaciones") == 1);
        r.setPermDescansos(rs.getInt("perm_descansos") == 1);
        r.setPermCambios(rs.getInt("perm_cambios") == 1);
        r.setPermMarcaje(rs.getInt("perm_marcaje") == 1);
        r.setPermMiCuenta(rs.getInt("perm_micuenta") == 1);
        try {
            r.setTotalMiembros(rs.getInt("total_miembros"));
        } catch (SQLException ignored) {
            r.setTotalMiembros(0);
        }
        return r;
    }

    public List<RolPerfil> listarRoles() {
        List<RolPerfil> lista = new ArrayList<>();
        String sql = "SELECT r.*, "
                + "(SELECT COUNT(*) FROM personal p LEFT JOIN usuario u ON u.id_personal = p.id_personal "
                + " WHERE p.estado_registro = 'APROBADO' AND p.regimen <> 'FALTANTE' "
                + " AND UPPER(COALESCE(u.rol, p.nivel_rol)) = UPPER(r.nombre_rol)) AS total_miembros "
                + "FROM rol_sistema r "
                + "ORDER BY r.es_protegido DESC, r.id_rol ASC";
        try (Connection con = cn.getConnection()) {
            if (con == null) return lista;
            inicializarTablaRoles(con);
            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapearRol(rs));
                }
            }
        } catch (Exception e) {
            System.err.println("Error al listar roles: " + e.getMessage());
        }
        return lista;
    }

    public RolPerfil obtenerPorId(int idRol) {
        String sql = "SELECT r.*, "
                + "(SELECT COUNT(*) FROM personal p LEFT JOIN usuario u ON u.id_personal = p.id_personal "
                + " WHERE p.estado_registro = 'APROBADO' AND p.regimen <> 'FALTANTE' "
                + " AND UPPER(COALESCE(u.rol, p.nivel_rol)) = UPPER(r.nombre_rol)) AS total_miembros "
                + "FROM rol_sistema r WHERE r.id_rol = ?";
        try (Connection con = cn.getConnection()) {
            if (con == null) return null;
            inicializarTablaRoles(con);
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, idRol);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        return mapearRol(rs);
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("Error al obtener rol por ID: " + e.getMessage());
        }
        return null;
    }

    public RolPerfil obtenerPorNombre(String nombreRol) {
        String buscado = normalizarAliasRol(nombreRol);
        String sql = "SELECT r.*, 0 AS total_miembros FROM rol_sistema r WHERE UPPER(r.nombre_rol) = UPPER(?) LIMIT 1";
        try (Connection con = cn.getConnection()) {
            if (con != null) {
                inicializarTablaRoles(con);
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setString(1, buscado);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            return mapearRol(rs);
                        }
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("Error al obtener rol por nombre: " + e.getMessage());
        }
        // Respaldo seguro en memoria si el rol aun no estuviera registrado
        RolPerfil respaldo = new RolPerfil();
        respaldo.setNombreRol(buscado);
        boolean esTotal = buscado.contains("ADMIN") || buscado.contains("DIRECTOR");
        respaldo.setPermDirectorio(esTotal || buscado.contains("SUPERVISOR"));
        respaldo.setPermSolicitudes(esTotal);
        respaldo.setPermRoles(esTotal);
        respaldo.setPermAsignacion(esTotal || buscado.contains("SUPERVISOR"));
        respaldo.setPermTurnos(true);
        respaldo.setPermVacaciones(true);
        respaldo.setPermDescansos(true);
        respaldo.setPermCambios(true);
        respaldo.setPermMarcaje(esTotal || buscado.contains("SUPERVISOR"));
        respaldo.setPermMiCuenta(true);
        respaldo.setTipoAlcance(esTotal ? "TODOS" : "PROPIO");
        return respaldo;
    }

    public static String normalizarAliasRol(String rolRaw) {
        if (rolRaw == null || rolRaw.trim().isEmpty()) {
            return "LICENCIADO EN ENFERMERIA";
        }
        String r = rolRaw.trim().toUpperCase();
        if ("DIRECTORA".equals(r)) return "DIRECTORA DEL DEPARTAMENTO";
        if ("LICENCIADO".equals(r)) return "LICENCIADO EN ENFERMERIA";
        if ("TECNICO".equals(r)) return "TECNICO EN ENFERMERIA";
        return r;
    }

    public int crearRol(RolPerfil nuevo) {
        String nombreLimpio = CatalogoInenUtil.sanitizarMayusculas(nuevo.getNombreRol(), "");
        if (nombreLimpio.isEmpty()) return -1;

        String sql = "INSERT INTO rol_sistema (nombre_rol, descripcion, color_hex, tipo_alcance, es_protegido, "
                + "perm_directorio, perm_solicitudes, perm_roles, perm_asignacion, perm_turnos, "
                + "perm_vacaciones, perm_descansos, perm_cambios, perm_marcaje, perm_micuenta) "
                + "VALUES (?, ?, ?, ?, 0, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection con = cn.getConnection()) {
            if (con == null) return -1;
            inicializarTablaRoles(con);
            try (PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, nombreLimpio);
                ps.setString(2, nuevo.getDescripcion() != null ? nuevo.getDescripcion().trim() : "");
                ps.setString(3, nuevo.getColorHex() != null ? nuevo.getColorHex().trim() : "#0284c7");
                ps.setString(4, nuevo.getTipoAlcance() != null ? nuevo.getTipoAlcance().trim().toUpperCase() : "PROPIO");
                ps.setInt(5, nuevo.isPermDirectorio() ? 1 : 0);
                ps.setInt(6, nuevo.isPermSolicitudes() ? 1 : 0);
                ps.setInt(7, nuevo.isPermRoles() ? 1 : 0);
                ps.setInt(8, nuevo.isPermAsignacion() ? 1 : 0);
                ps.setInt(9, nuevo.isPermTurnos() ? 1 : 0);
                ps.setInt(10, nuevo.isPermVacaciones() ? 1 : 0);
                ps.setInt(11, nuevo.isPermDescansos() ? 1 : 0);
                ps.setInt(12, nuevo.isPermCambios() ? 1 : 0);
                ps.setInt(13, nuevo.isPermMarcaje() ? 1 : 0);
                ps.setInt(14, nuevo.isPermMiCuenta() ? 1 : 0);
                int filas = ps.executeUpdate();
                if (filas > 0) {
                    try (ResultSet keys = ps.getGeneratedKeys()) {
                        if (keys.next()) {
                            return keys.getInt(1);
                        }
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("Error al crear rol nuevo: " + e.getMessage());
        }
        return -1;
    }

    public boolean actualizarPermisosYDatosRol(RolPerfil rol) {
        RolPerfil existente = obtenerPorId(rol.getIdRol());
        if (existente == null) return false;

        String nombreFinal = existente.isEsProtegido()
                ? existente.getNombreRol()
                : CatalogoInenUtil.sanitizarMayusculas(rol.getNombreRol(), existente.getNombreRol());

        // Garantizar que ADMINISTRATIVO nunca pierda acceso a Roles y Accesos por accidente
        boolean permRolesFinal = rol.isPermRoles();
        boolean permMiCuentaFinal = rol.isPermMiCuenta();
        if ("ADMINISTRATIVO".equalsIgnoreCase(nombreFinal)) {
            permRolesFinal = true;
            permMiCuentaFinal = true;
        }

        String sqlUpdate = "UPDATE rol_sistema SET nombre_rol = ?, descripcion = ?, color_hex = ?, tipo_alcance = ?, "
                + "perm_directorio = ?, perm_solicitudes = ?, perm_roles = ?, perm_asignacion = ?, "
                + "perm_turnos = ?, perm_vacaciones = ?, perm_descansos = ?, perm_cambios = ?, "
                + "perm_marcaje = ?, perm_micuenta = ? WHERE id_rol = ?";

        Connection con = null;
        try {
            con = cn.getConnection();
            if (con == null) return false;
            con.setAutoCommit(false);

            try (PreparedStatement ps = con.prepareStatement(sqlUpdate)) {
                ps.setString(1, nombreFinal);
                ps.setString(2, rol.getDescripcion() != null ? rol.getDescripcion().trim() : "");
                ps.setString(3, rol.getColorHex() != null ? rol.getColorHex().trim() : "#0284c7");
                ps.setString(4, rol.getTipoAlcance() != null ? rol.getTipoAlcance().trim().toUpperCase() : "PROPIO");
                ps.setInt(5, rol.isPermDirectorio() ? 1 : 0);
                ps.setInt(6, rol.isPermSolicitudes() ? 1 : 0);
                ps.setInt(7, permRolesFinal ? 1 : 0);
                ps.setInt(8, rol.isPermAsignacion() ? 1 : 0);
                ps.setInt(9, rol.isPermTurnos() ? 1 : 0);
                ps.setInt(10, rol.isPermVacaciones() ? 1 : 0);
                ps.setInt(11, rol.isPermDescansos() ? 1 : 0);
                ps.setInt(12, rol.isPermCambios() ? 1 : 0);
                ps.setInt(13, rol.isPermMarcaje() ? 1 : 0);
                ps.setInt(14, permMiCuentaFinal ? 1 : 0);
                ps.setInt(15, rol.getIdRol());
                ps.executeUpdate();
            }

            if (!existente.getNombreRol().equalsIgnoreCase(nombreFinal)) {
                try (PreparedStatement psU = con.prepareStatement("UPDATE usuario SET rol = ? WHERE UPPER(rol) = UPPER(?)");
                     PreparedStatement psP = con.prepareStatement("UPDATE personal SET nivel_rol = ? WHERE UPPER(nivel_rol) = UPPER(?)")) {
                    psU.setString(1, nombreFinal);
                    psU.setString(2, existente.getNombreRol());
                    psU.executeUpdate();

                    psP.setString(1, nombreFinal);
                    psP.setString(2, existente.getNombreRol());
                    psP.executeUpdate();
                }
            }

            con.commit();
            return true;
        } catch (Exception e) {
            if (con != null) {
                try { con.rollback(); } catch (SQLException ignored) {}
            }
            System.err.println("Error al actualizar permisos del rol: " + e.getMessage());
            return false;
        } finally {
            if (con != null) {
                try {
                    con.setAutoCommit(true);
                    con.close();
                } catch (SQLException ignored) {}
            }
        }
    }

    public boolean eliminarRolPersonalizado(int idRol) {
        RolPerfil existente = obtenerPorId(idRol);
        if (existente == null || existente.isEsProtegido()) {
            return false;
        }
        Connection con = null;
        try {
            con = cn.getConnection();
            if (con == null) return false;
            con.setAutoCommit(false);

            try (PreparedStatement psU = con.prepareStatement(
                    "UPDATE usuario u INNER JOIN personal p ON p.id_personal = u.id_personal "
                    + "SET u.rol = CASE WHEN p.grupo_ocupacional = 'ADMINISTRATIVO' THEN 'ADMINISTRATIVO' "
                    + "WHEN p.grupo_ocupacional = 'TECNICO' THEN 'TECNICO EN ENFERMERIA' "
                    + "ELSE 'LICENCIADO EN ENFERMERIA' END "
                    + "WHERE UPPER(u.rol) = UPPER(?)");
                 PreparedStatement psP = con.prepareStatement(
                    "UPDATE personal SET nivel_rol = CASE WHEN grupo_ocupacional = 'ADMINISTRATIVO' THEN 'ADMINISTRATIVO' "
                    + "WHEN grupo_ocupacional = 'TECNICO' THEN 'TECNICO EN ENFERMERIA' "
                    + "ELSE 'LICENCIADO EN ENFERMERIA' END "
                    + "WHERE UPPER(nivel_rol) = UPPER(?)");
                 PreparedStatement psDel = con.prepareStatement("DELETE FROM rol_sistema WHERE id_rol = ? AND es_protegido = 0")) {

                psU.setString(1, existente.getNombreRol());
                psU.executeUpdate();

                psP.setString(1, existente.getNombreRol());
                psP.executeUpdate();

                psDel.setInt(1, idRol);
                int borrados = psDel.executeUpdate();
                con.commit();
                return borrados > 0;
            }
        } catch (Exception e) {
            if (con != null) {
                try { con.rollback(); } catch (SQLException ignored) {}
            }
            System.err.println("Error al eliminar rol personalizado: " + e.getMessage());
            return false;
        } finally {
            if (con != null) {
                try {
                    con.setAutoCommit(true);
                    con.close();
                } catch (SQLException ignored) {}
            }
        }
    }

    /**
     * Transaccion JDBC que asigna Cargo y Rol (estilo Discord) a un colaborador del Directorio,
     * actualizando personal, usuario y su alcance de servicios supervisados si aplica.
     */
    public boolean asignarCargoYRolPersonal(int idPersonal, String nuevoCargo, String nuevoRol, List<Integer> idsServiciosAlcance) {
        String cargoLimpio = CatalogoInenUtil.sanitizarMayusculas(nuevoCargo, "ENFERMERA/O");
        String grupoNuevo = CatalogoInenUtil.determinarGrupoOcupacional(cargoLimpio);
        String rolFinal = normalizarAliasRol(nuevoRol);

        Connection con = null;
        try {
            con = cn.getConnection();
            if (con == null) return false;
            inicializarTablaRoles(con);
            con.setAutoCommit(false);

            double sueldoActual = 0.0;
            try (PreparedStatement psLee = con.prepareStatement("SELECT remuneracion_mensual FROM personal WHERE id_personal = ?")) {
                psLee.setInt(1, idPersonal);
                try (ResultSet rs = psLee.executeQuery()) {
                    if (rs.next()) {
                        sueldoActual = rs.getDouble("remuneracion_mensual");
                    }
                }
            }
            double nuevoSueldo = CatalogoInenUtil.calcularRemuneracionPorCargo(cargoLimpio, sueldoActual);

            try (PreparedStatement psPer = con.prepareStatement(
                    "UPDATE personal SET cargo = ?, grupo_ocupacional = ?, nivel_rol = ?, remuneracion_mensual = ? WHERE id_personal = ?");
                 PreparedStatement psUsu = con.prepareStatement(
                    "UPDATE usuario SET rol = ? WHERE id_personal = ?")) {

                psPer.setString(1, cargoLimpio);
                psPer.setString(2, grupoNuevo);
                psPer.setString(3, rolFinal);
                psPer.setDouble(4, nuevoSueldo);
                psPer.setInt(5, idPersonal);
                psPer.executeUpdate();

                psUsu.setString(1, rolFinal);
                psUsu.setInt(2, idPersonal);
                psUsu.executeUpdate();
            }

            if (idsServiciosAlcance != null) {
                try (PreparedStatement psClear = con.prepareStatement("DELETE FROM usuario_servicio_alcance WHERE id_personal = ?")) {
                    psClear.setInt(1, idPersonal);
                    psClear.executeUpdate();
                }
                if (!idsServiciosAlcance.isEmpty()) {
                    try (PreparedStatement psIns = con.prepareStatement(
                            "INSERT IGNORE INTO usuario_servicio_alcance (id_personal, id_servicio) VALUES (?, ?)")) {
                        for (Integer idSrv : idsServiciosAlcance) {
                            if (idSrv != null && idSrv > 0) {
                                psIns.setInt(1, idPersonal);
                                psIns.setInt(2, idSrv);
                                psIns.addBatch();
                            }
                        }
                        psIns.executeBatch();
                    }
                }
            }

            con.commit();
            return true;
        } catch (Exception e) {
            if (con != null) {
                try { con.rollback(); } catch (SQLException ignored) {}
            }
            System.err.println("Error al asignar cargo y rol al personal: " + e.getMessage());
            return false;
        } finally {
            if (con != null) {
                try {
                    con.setAutoCommit(true);
                    con.close();
                } catch (SQLException ignored) {}
            }
        }
    }

    public Map<Integer, List<Integer>> obtenerMapaAlcanceServicios() {
        Map<Integer, List<Integer>> mapa = new HashMap<>();
        String sql = "SELECT id_personal, id_servicio FROM usuario_servicio_alcance ORDER BY id_servicio ASC";
        try (Connection con = cn.getConnection()) {
            if (con == null) return mapa;
            inicializarTablaRoles(con);
            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int idP = rs.getInt("id_personal");
                    int idS = rs.getInt("id_servicio");
                    mapa.computeIfAbsent(idP, k -> new ArrayList<>()).add(idS);
                }
            }
        } catch (Exception e) {
            System.err.println("Error al obtener alcance de servicios: " + e.getMessage());
        }
        return mapa;
    }
}
