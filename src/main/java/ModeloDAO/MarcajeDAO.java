package ModeloDAO;

import Config.Conexion;
import Config.Feriados;
import Modelo.FilaMarcaje;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Time;
import java.sql.Types;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

// DAO para el control de marcaje (cruza programacion_turno + matriz_turno con marcaje_asistencia)
public class MarcajeDAO {

    private final Conexion cn = new Conexion();
    private static final DateTimeFormatter FMT_PE = DateTimeFormatter.ofPattern("dd/MM/yyyy");

    public void asegurarTablaMarcaje() {
        try (Connection con = cn.getConnection()) {
            if (con != null) {
                inicializarTablaMarcaje(con);
            }
        } catch (Exception e) {
            System.err.println("Error al inicializar tabla marcaje_asistencia: " + e.getMessage());
        }
    }

    private void inicializarTablaMarcaje(Connection con) throws SQLException {
        String ddl = "CREATE TABLE IF NOT EXISTS marcaje_asistencia ("
                + "id_marcaje INT NOT NULL AUTO_INCREMENT PRIMARY KEY, "
                + "id_personal INT NOT NULL, "
                + "fecha DATE NOT NULL, "
                + "entrada_registrada TIME DEFAULT NULL, "
                + "salida_registrada TIME DEFAULT NULL, "
                + "observacion VARCHAR(150) DEFAULT NULL, "
                + "origen VARCHAR(40) DEFAULT 'BIOMETRICO_INEN', "
                + "actualizado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, "
                + "UNIQUE KEY uk_marcaje_personal_fecha (id_personal, fecha), "
                + "CONSTRAINT fk_marcaje_personal FOREIGN KEY (id_personal) REFERENCES personal(id_personal) ON DELETE CASCADE"
                + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4";
        try (Statement st = con.createStatement()) {
            st.executeUpdate(ddl);
        }
    }

    /**
     * Genera la tarjeta mensual completa (del dia 1 al ultimo dia del mes)
     * cruzando Rol de Turnos (Entrada/Salida Programada) + Marcaje Real (Entrada/Salida Registrada).
     */
    public List<FilaMarcaje> obtenerTarjetaMensual(int idPersonal, int anio, int mes) {
        List<FilaMarcaje> tarjeta = new ArrayList<>();
        if (idPersonal <= 0) {
            return tarjeta;
        }

        YearMonth ym = YearMonth.of(anio, mes);
        int diasMes = ym.lengthOfMonth();
        LocalDate hoy = LocalDate.now();

        Map<Integer, String[]> progPorDia = new HashMap<>(); // [codigo, tipoGuardia, horaIni, horaFin]
        Map<Integer, String[]> marcPorDia = new HashMap<>(); // [entradaReg, salidaReg]

        try (Connection con = cn.getConnection()) {
            if (con != null) {
                inicializarTablaMarcaje(con);

                // 1. Leer programacion del Rol de Turnos + horarios de matriz_turno
                String sqlProg = "SELECT DAY(pt.fecha) AS dia, pt.codigo_turno, pt.tipo_guardia, "
                        + "TIME_FORMAT(mt.hora_inicio, '%H:%i') AS h_ini, "
                        + "TIME_FORMAT(mt.hora_fin, '%H:%i') AS h_fin "
                        + "FROM programacion_turno pt "
                        + "LEFT JOIN matriz_turno mt ON mt.codigo = pt.codigo_turno "
                        + "WHERE pt.id_personal = ? AND YEAR(pt.fecha) = ? AND MONTH(pt.fecha) = ?";
                try (PreparedStatement ps = con.prepareStatement(sqlProg)) {
                    ps.setInt(1, idPersonal);
                    ps.setInt(2, anio);
                    ps.setInt(3, mes);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            int d = rs.getInt("dia");
                            progPorDia.put(d, new String[]{
                                rs.getString("codigo_turno") != null ? rs.getString("codigo_turno") : "",
                                rs.getString("tipo_guardia") != null ? rs.getString("tipo_guardia") : "",
                                rs.getString("h_ini") != null ? rs.getString("h_ini") : "",
                                rs.getString("h_fin") != null ? rs.getString("h_fin") : ""
                            });
                        }
                    }
                }

                // 2. Leer marcaciones registradas (entrada / salida real)
                String sqlMarc = "SELECT DAY(fecha) AS dia, "
                        + "TIME_FORMAT(entrada_registrada, '%H:%i') AS e_reg, "
                        + "TIME_FORMAT(salida_registrada, '%H:%i') AS s_reg "
                        + "FROM marcaje_asistencia "
                        + "WHERE id_personal = ? AND YEAR(fecha) = ? AND MONTH(fecha) = ?";
                try (PreparedStatement ps = con.prepareStatement(sqlMarc)) {
                    ps.setInt(1, idPersonal);
                    ps.setInt(2, anio);
                    ps.setInt(3, mes);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            int d = rs.getInt("dia");
                            marcPorDia.put(d, new String[]{
                                rs.getString("e_reg") != null ? rs.getString("e_reg") : "",
                                rs.getString("s_reg") != null ? rs.getString("s_reg") : ""
                            });
                        }
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("Error en MarcajeDAO.obtenerTarjetaMensual: " + e.getMessage());
        }

        // 3. Construir las filas del 1 al 28/30/31 del mes
        for (int d = 1; d <= diasMes; d++) {
            LocalDate fechaDia = LocalDate.of(anio, mes, d);
            FilaMarcaje f = new FilaMarcaje();
            f.setFechaIso(fechaDia.toString());
            f.setFechaFormateada(fechaDia.format(FMT_PE));

            DayOfWeek dow = fechaDia.getDayOfWeek();
            f.setFinDeSemana(dow == DayOfWeek.SATURDAY || dow == DayOfWeek.SUNDAY);
            f.setFeriado(Feriados.esFeriado(anio, mes, d) ? "Feriado" : "");

            String[] prog = progPorDia.get(d);
            if (prog != null) {
                f.setCodigoTurno(prog[0]);
                f.setTipoGuardia(prog[1]);
                if (!"AUSENTISMO".equalsIgnoreCase(prog[1])) {
                    f.setEntradaProgramada(prog[2]);
                    f.setSalidaProgramada(prog[3]);
                }
            }

            String[] marc = marcPorDia.get(d);
            if (marc != null) {
                f.setEntradaRegistrada(marc[0]);
                f.setSalidaRegistrada(marc[1]);
            }

            f.evaluarEstadoAsistencia(fechaDia, hoy);
            tarjeta.add(f);
        }

        return tarjeta;
    }

    /**
     * Registra o actualiza la marcacion de Entrada y/o Salida para un colaborador en una fecha.
     */
    public boolean registrarMarcacion(int idPersonal, String fechaIso, String horaEntrada, String horaSalida, String observacion) {
        if (idPersonal <= 0 || fechaIso == null || fechaIso.trim().isEmpty()) {
            return false;
        }
        String sql = "INSERT INTO marcaje_asistencia (id_personal, fecha, entrada_registrada, salida_registrada, observacion) "
                + "VALUES (?, ?, ?, ?, ?) "
                + "ON DUPLICATE KEY UPDATE "
                + "entrada_registrada = COALESCE(VALUES(entrada_registrada), entrada_registrada), "
                + "salida_registrada = COALESCE(VALUES(salida_registrada), salida_registrada), "
                + "observacion = COALESCE(VALUES(observacion), observacion)";
        try (Connection con = cn.getConnection()) {
            if (con == null) return false;
            inicializarTablaMarcaje(con);
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, idPersonal);
                ps.setDate(2, Date.valueOf(fechaIso.trim()));
                setTimeSeguro(ps, 3, horaEntrada);
                setTimeSeguro(ps, 4, horaSalida);
                if (observacion != null && !observacion.trim().isEmpty()) {
                    ps.setString(5, observacion.trim());
                } else {
                    ps.setNull(5, Types.VARCHAR);
                }
                return ps.executeUpdate() > 0;
            }
        } catch (Exception e) {
            System.err.println("Error en MarcajeDAO.registrarMarcacion: " + e.getMessage());
            return false;
        }
    }

    private void setTimeSeguro(PreparedStatement ps, int idx, String hhmm) throws SQLException {
        if (hhmm != null && !hhmm.trim().isEmpty()) {
            String t = hhmm.trim();
            if (t.length() == 5) {
                t = t + ":00";
            }
            try {
                ps.setTime(idx, Time.valueOf(t));
                return;
            } catch (IllegalArgumentException ignored) {
            }
        }
        ps.setNull(idx, Types.TIME);
    }

    /**
     * Consulta en tiempo real los datos del colaborador, su turno programado de HOY
     * y sus marcaciones de HOY buscando por DNI o Codigo de Marcaje (o por idPersonal).
     */
    public Map<String, String> consultarEstadoHoyColaborador(String identificadorDniOCodigo, int idPersonalDirecto) {
        Map<String, String> info = new LinkedHashMap<>();
        LocalDate hoy = LocalDate.now();
        String sqlPer;
        if (idPersonalDirecto > 0) {
            sqlPer = "SELECT p.id_personal, p.dni, p.codigo_marcaje, p.apellidos, p.nombres, p.cargo, p.regimen, "
                   + "p.foto_perfil, COALESCE(s.nombre, 'ENFERMERIA') AS servicio "
                   + "FROM personal p LEFT JOIN servicio s ON s.id_servicio = p.id_servicio "
                   + "WHERE p.id_personal = ? AND p.estado_registro = 'APROBADO' LIMIT 1";
        } else {
            sqlPer = "SELECT p.id_personal, p.dni, p.codigo_marcaje, p.apellidos, p.nombres, p.cargo, p.regimen, "
                   + "p.foto_perfil, COALESCE(s.nombre, 'ENFERMERIA') AS servicio "
                   + "FROM personal p LEFT JOIN servicio s ON s.id_servicio = p.id_servicio "
                   + "WHERE p.estado_registro = 'APROBADO' AND p.regimen <> 'FALTANTE' "
                   + "AND (p.dni = ? OR (p.codigo_marcaje = ? AND p.codigo_marcaje <> '0000')) LIMIT 1";
        }

        try (Connection con = cn.getConnection()) {
            if (con == null) return null;
            inicializarTablaMarcaje(con);
            int idPer = 0;
            try (PreparedStatement ps = con.prepareStatement(sqlPer)) {
                if (idPersonalDirecto > 0) {
                    ps.setInt(1, idPersonalDirecto);
                } else {
                    String limpio = identificadorDniOCodigo != null ? identificadorDniOCodigo.trim() : "";
                    ps.setString(1, limpio);
                    ps.setString(2, limpio);
                }
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        return null;
                    }
                    idPer = rs.getInt("id_personal");
                    info.put("idPersonal", String.valueOf(idPer));
                    info.put("dni", rs.getString("dni"));
                    info.put("codigoMarcaje", rs.getString("codigo_marcaje") != null ? rs.getString("codigo_marcaje") : "0000");
                    info.put("nombreCompleto", rs.getString("apellidos") + ", " + rs.getString("nombres"));
                    info.put("cargo", rs.getString("cargo"));
                    info.put("regimen", rs.getString("regimen"));
                    info.put("servicio", rs.getString("servicio"));
                    info.put("fotoPerfil", rs.getString("foto_perfil") != null ? rs.getString("foto_perfil") : "default_nurse.png");
                }
            }

            info.put("fechaHoy", hoy.format(FMT_PE));
            info.put("codigoTurnoHoy", "");
            info.put("entradaProgHoy", "");
            info.put("salidaProgHoy", "");
            info.put("entradaRegHoy", "");
            info.put("salidaRegHoy", "");

            String sqlTurnoHoy = "SELECT pt.codigo_turno, pt.tipo_guardia, "
                    + "TIME_FORMAT(mt.hora_inicio, '%H:%i') AS h_ini, TIME_FORMAT(mt.hora_fin, '%H:%i') AS h_fin "
                    + "FROM programacion_turno pt LEFT JOIN matriz_turno mt ON mt.codigo = pt.codigo_turno "
                    + "WHERE pt.id_personal = ? AND pt.fecha = ? LIMIT 1";
            try (PreparedStatement psT = con.prepareStatement(sqlTurnoHoy)) {
                psT.setInt(1, idPer);
                psT.setDate(2, Date.valueOf(hoy));
                try (ResultSet rsT = psT.executeQuery()) {
                    if (rsT.next()) {
                        info.put("codigoTurnoHoy", rsT.getString("codigo_turno") != null ? rsT.getString("codigo_turno") : "");
                        if (!"AUSENTISMO".equalsIgnoreCase(rsT.getString("tipo_guardia"))) {
                            info.put("entradaProgHoy", rsT.getString("h_ini") != null ? rsT.getString("h_ini") : "");
                            info.put("salidaProgHoy", rsT.getString("h_fin") != null ? rsT.getString("h_fin") : "");
                        }
                    }
                }
            }

            String sqlMarcHoy = "SELECT TIME_FORMAT(entrada_registrada, '%H:%i') AS e_reg, "
                    + "TIME_FORMAT(salida_registrada, '%H:%i') AS s_reg "
                    + "FROM marcaje_asistencia WHERE id_personal = ? AND fecha = ? LIMIT 1";
            try (PreparedStatement psM = con.prepareStatement(sqlMarcHoy)) {
                psM.setInt(1, idPer);
                psM.setDate(2, Date.valueOf(hoy));
                try (ResultSet rsM = psM.executeQuery()) {
                    if (rsM.next()) {
                        info.put("entradaRegHoy", rsM.getString("e_reg") != null ? rsM.getString("e_reg") : "");
                        info.put("salidaRegHoy", rsM.getString("s_reg") != null ? rsM.getString("s_reg") : "");
                    }
                }
            }
            return info;
        } catch (Exception e) {
            System.err.println("Error en consultarEstadoHoyColaborador: " + e.getMessage());
            return null;
        }
    }

    /**
     * Registra en tiempo real la ENTRADA o SALIDA del colaborador con la hora exacta del servidor,
     * quedando inmediatamente reflejado en su Tarjeta de Control mensual.
     */
    public String marcarAsistenciaEnVivo(int idPersonal, String tipoMarca) {
        if (idPersonal <= 0) return null;
        LocalDate hoy = LocalDate.now();
        String horaAhora = LocalTime.now().format(DateTimeFormatter.ofPattern("HH:mm"));
        boolean esSalida = "SALIDA".equalsIgnoreCase(tipoMarca);

        String sql = esSalida
                ? "INSERT INTO marcaje_asistencia (id_personal, fecha, salida_registrada, origen) VALUES (?, ?, ?, 'RELOJ_WEB_INEN') "
                  + "ON DUPLICATE KEY UPDATE salida_registrada = VALUES(salida_registrada), origen = 'RELOJ_WEB_INEN'"
                : "INSERT INTO marcaje_asistencia (id_personal, fecha, entrada_registrada, origen) VALUES (?, ?, ?, 'RELOJ_WEB_INEN') "
                  + "ON DUPLICATE KEY UPDATE entrada_registrada = VALUES(entrada_registrada), origen = 'RELOJ_WEB_INEN'";

        try (Connection con = cn.getConnection()) {
            if (con == null) return null;
            inicializarTablaMarcaje(con);
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, idPersonal);
                ps.setDate(2, Date.valueOf(hoy));
                ps.setTime(3, Time.valueOf(horaAhora + ":00"));
                if (ps.executeUpdate() > 0) {
                    return horaAhora;
                }
            }
        } catch (Exception e) {
            System.err.println("Error en marcarAsistenciaEnVivo: " + e.getMessage());
        }
        return null;
    }

    /**
     * Lista las ultimas marcaciones realizadas en el dia actual para el panel del Reloj de Marcaje.
     */
    public List<Map<String, String>> listarMarcacionesHoy(int limite) {
        List<Map<String, String>> lista = new ArrayList<>();
        String sql = "SELECT p.dni, p.codigo_marcaje, CONCAT(p.apellidos, ', ', p.nombres) AS colaborador, "
                + "p.regimen, COALESCE(s.nombre, 'ENFERMERIA') AS servicio, "
                + "TIME_FORMAT(m.entrada_registrada, '%H:%i') AS entrada, "
                + "TIME_FORMAT(m.salida_registrada, '%H:%i') AS salida "
                + "FROM marcaje_asistencia m "
                + "INNER JOIN personal p ON p.id_personal = m.id_personal "
                + "LEFT JOIN servicio s ON s.id_servicio = p.id_servicio "
                + "WHERE m.fecha = CURDATE() "
                + "ORDER BY m.actualizado_en DESC LIMIT ?";
        try (Connection con = cn.getConnection()) {
            if (con == null) return lista;
            inicializarTablaMarcaje(con);
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, Math.max(1, limite));
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, String> item = new LinkedHashMap<>();
                        item.put("dni", rs.getString("dni"));
                        item.put("codigoMarcaje", rs.getString("codigo_marcaje") != null ? rs.getString("codigo_marcaje") : "0000");
                        item.put("colaborador", rs.getString("colaborador"));
                        item.put("regimen", rs.getString("regimen"));
                        item.put("servicio", rs.getString("servicio"));
                        item.put("entrada", rs.getString("entrada") != null ? rs.getString("entrada") : "--:--");
                        item.put("salida", rs.getString("salida") != null ? rs.getString("salida") : "--:--");
                        lista.add(item);
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("Error en listarMarcacionesHoy: " + e.getMessage());
        }
        return lista;
    }
}
