package ModeloDAO;

import Config.Conexion;
import Modelo.HistorialAsignacion;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import util.CatalogoInenUtil;

/**
 * DAO del modulo Asignacion de Personal a Servicios con Historial Mensual.
 * Garantiza la regla institucional de 1 solo servicio activo por colaborador
 * mediante transacciones JDBC (Labs 07 y 08).
 */
public class AsignacionDAO {

    private final Conexion cn = new Conexion();

    public void asegurarTablaHistorial() {
        try (Connection con = cn.getConnection()) {
            if (con != null) {
                inicializarTablaHistorial(con);
            }
        } catch (Exception e) {
            System.err.println("Error al inicializar historial_asignacion_servicio: " + e.getMessage());
        }
    }

    private void inicializarTablaHistorial(Connection con) throws SQLException {
        String ddl = "CREATE TABLE IF NOT EXISTS historial_asignacion_servicio ("
                + "id_historial INT NOT NULL AUTO_INCREMENT PRIMARY KEY, "
                + "id_personal INT NOT NULL, "
                + "id_servicio INT NOT NULL, "
                + "fecha_inicio DATE NOT NULL, "
                + "fecha_fin DATE DEFAULT NULL, "
                + "activo TINYINT(1) NOT NULL DEFAULT 1, "
                + "motivo VARCHAR(180) DEFAULT 'ASIGNACION INICIAL', "
                + "asignado_por VARCHAR(60) DEFAULT 'SISTEMA', "
                + "fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP, "
                + "INDEX idx_hist_personal (id_personal, activo), "
                + "CONSTRAINT fk_hist_personal FOREIGN KEY (id_personal) REFERENCES personal(id_personal) ON DELETE CASCADE, "
                + "CONSTRAINT fk_hist_servicio FOREIGN KEY (id_servicio) REFERENCES servicio(id_servicio) ON DELETE CASCADE"
                + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4";
        try (Statement st = con.createStatement()) {
            st.executeUpdate(ddl);
        }

        // Sembrar linea base para todo colaborador aprobado que aun no tenga registro en el historial
        String sqlSeed = "INSERT INTO historial_asignacion_servicio (id_personal, id_servicio, fecha_inicio, activo, motivo, asignado_por) "
                + "SELECT p.id_personal, p.id_servicio, COALESCE(p.fecha_inicio_laboral, CURDATE()), 1, 'ASIGNACION INICIAL EN DIRECTORIO', 'SISTEMA' "
                + "FROM personal p "
                + "WHERE p.estado_registro = 'APROBADO' AND p.regimen <> 'FALTANTE' "
                + "AND NOT EXISTS (SELECT 1 FROM historial_asignacion_servicio h WHERE h.id_personal = p.id_personal)";
        try (Statement st = con.createStatement()) {
            st.executeUpdate(sqlSeed);
        } catch (SQLException ignored) {
        }
    }

    /**
     * Asigna o traslada a un colaborador a UN SOLO servicio activo, cerrando
     * automaticamente su asignacion anterior y registrando la nueva en el historial.
     */
    public boolean asignarServicioConHistorial(int idPersonal, int idServicioNuevo, String fechaInicioIso, String motivo, String asignadoPor) {
        if (idPersonal <= 0 || idServicioNuevo <= 0) {
            return false;
        }
        LocalDate fechaVigencia = LocalDate.now();
        if (CatalogoInenUtil.noVacio(fechaInicioIso)) {
            try {
                fechaVigencia = LocalDate.parse(fechaInicioIso.trim());
            } catch (Exception ignored) {
            }
        }
        String motivoLimpio = CatalogoInenUtil.noVacio(motivo)
                ? CatalogoInenUtil.sanitizarMayusculas(motivo, "ASIGNACION DE SERVICIO")
                : "ASIGNACION / ROTACION DE SERVICIO";
        String actor = CatalogoInenUtil.noVacio(asignadoPor) ? asignadoPor.trim().toUpperCase() : "ADMINISTRATIVO";

        Connection con = null;
        try {
            con = cn.getConnection();
            if (con == null) return false;
            inicializarTablaHistorial(con);
            con.setAutoCommit(false);

            int servicioActual = -1;
            try (PreparedStatement psCur = con.prepareStatement("SELECT id_servicio FROM personal WHERE id_personal = ?")) {
                psCur.setInt(1, idPersonal);
                try (ResultSet rs = psCur.executeQuery()) {
                    if (rs.next()) {
                        servicioActual = rs.getInt("id_servicio");
                    }
                }
            }

            if (servicioActual == idServicioNuevo) {
                // Asegurar que exista al menos un registro activo para ese servicio
                try (PreparedStatement psCheck = con.prepareStatement(
                        "SELECT id_historial FROM historial_asignacion_servicio WHERE id_personal = ? AND activo = 1")) {
                    psCheck.setInt(1, idPersonal);
                    try (ResultSet rs = psCheck.executeQuery()) {
                        if (!rs.next()) {
                            try (PreparedStatement psIns = con.prepareStatement(
                                    "INSERT INTO historial_asignacion_servicio (id_personal, id_servicio, fecha_inicio, activo, motivo, asignado_por) VALUES (?, ?, ?, 1, ?, ?)")) {
                                psIns.setInt(1, idPersonal);
                                psIns.setInt(2, idServicioNuevo);
                                psIns.setDate(3, Date.valueOf(fechaVigencia));
                                psIns.setString(4, motivoLimpio);
                                psIns.setString(5, actor);
                                psIns.executeUpdate();
                            }
                        }
                    }
                }
                con.commit();
                return true;
            }

            // 1. Cerrar asignacion anterior activa
            try (PreparedStatement psClose = con.prepareStatement(
                    "UPDATE historial_asignacion_servicio SET activo = 0, fecha_fin = ? WHERE id_personal = ? AND activo = 1")) {
                psClose.setDate(1, Date.valueOf(fechaVigencia));
                psClose.setInt(2, idPersonal);
                psClose.executeUpdate();
            }

            // 2. Registrar nueva asignacion activa
            try (PreparedStatement psNew = con.prepareStatement(
                    "INSERT INTO historial_asignacion_servicio (id_personal, id_servicio, fecha_inicio, activo, motivo, asignado_por) VALUES (?, ?, ?, 1, ?, ?)")) {
                psNew.setInt(1, idPersonal);
                psNew.setInt(2, idServicioNuevo);
                psNew.setDate(3, Date.valueOf(fechaVigencia));
                psNew.setString(4, motivoLimpio);
                psNew.setString(5, actor);
                psNew.executeUpdate();
            }

            // 3. Actualizar servicio activo unico en tabla personal
            try (PreparedStatement psUpd = con.prepareStatement("UPDATE personal SET id_servicio = ? WHERE id_personal = ?")) {
                psUpd.setInt(1, idServicioNuevo);
                psUpd.setInt(2, idPersonal);
                psUpd.executeUpdate();
            }

            con.commit();
            return true;
        } catch (Exception e) {
            if (con != null) {
                try { con.rollback(); } catch (SQLException ignored) {}
            }
            System.err.println("Error en AsignacionDAO.asignarServicioConHistorial: " + e.getMessage());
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

    public List<HistorialAsignacion> listarHistorialPorPersonal(int idPersonal) {
        List<HistorialAsignacion> lista = new ArrayList<>();
        String sql = "SELECT h.id_historial, h.id_personal, h.id_servicio, s.nombre AS nombre_servicio, "
                + "h.fecha_inicio, h.fecha_fin, h.activo, h.motivo, h.asignado_por "
                + "FROM historial_asignacion_servicio h "
                + "INNER JOIN servicio s ON s.id_servicio = h.id_servicio "
                + "WHERE h.id_personal = ? "
                + "ORDER BY h.activo DESC, h.fecha_inicio DESC, h.id_historial DESC";
        try (Connection con = cn.getConnection()) {
            if (con == null) return lista;
            inicializarTablaHistorial(con);
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, idPersonal);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        HistorialAsignacion h = new HistorialAsignacion();
                        h.setIdHistorial(rs.getInt("id_historial"));
                        h.setIdPersonal(rs.getInt("id_personal"));
                        h.setIdServicio(rs.getInt("id_servicio"));
                        h.setNombreServicio(rs.getString("nombre_servicio"));
                        h.setFechaInicio(rs.getString("fecha_inicio") != null ? rs.getString("fecha_inicio") : "");
                        h.setFechaFin(rs.getString("fecha_fin") != null ? rs.getString("fecha_fin") : "");
                        h.setActivo(rs.getInt("activo") == 1);
                        h.setMotivo(rs.getString("motivo") != null ? rs.getString("motivo") : "");
                        h.setAsignadoPor(rs.getString("asignado_por") != null ? rs.getString("asignado_por") : "SISTEMA");
                        lista.add(h);
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("Error al listar historial de asignacion: " + e.getMessage());
        }
        return lista;
    }
}
