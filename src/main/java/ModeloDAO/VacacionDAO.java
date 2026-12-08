package ModeloDAO;

import Config.Conexion;
import Modelo.FilaVacacion;
import Modelo.VacacionRegistro;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

// DAO para la programacion anual de vacaciones (valida antiguedad, cupo personal/12 y marca VC en turnos)
public class VacacionDAO {

    private static final DateTimeFormatter FMT_DMY = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final String[] MESES_NOMBRE = {"", "ENERO", "FEBRERO", "MARZO", "ABRIL", "MAYO", "JUNIO",
        "JULIO", "AGOSTO", "SETIEMBRE", "OCTUBRE", "NOVIEMBRE", "DICIEMBRE"};

    private static final String SQL_GRUPO =
        "CASE WHEN (p.cargo LIKE '%SUPERVISOR%' OR p.nivel_rol = 'SUPERVISORA I') THEN 0 "
      + "     WHEN p.cargo LIKE '%TECNIC%' THEN 2 "
      + "     WHEN p.cargo LIKE '%ENFERMER%' THEN 1 ELSE 3 END";

    private Connection abrir() throws SQLException {
        Connection c = new Conexion().getConnection();
        if (c == null) {
            throw new SQLException("No se pudo conectar a la base de datos.");
        }
        return c;
    }

    /** Crea la tabla de vacaciones si no existe y siembra ejemplos iniciales una sola vez. */
    public void asegurarEsquemaVacaciones() {
        String ddl = "CREATE TABLE IF NOT EXISTS programacion_vacaciones ("
                + "id_vacacion INT NOT NULL AUTO_INCREMENT PRIMARY KEY, "
                + "id_personal INT NOT NULL, "
                + "id_servicio INT NOT NULL, "
                + "periodo_anio INT NOT NULL, "
                + "fecha_inicio DATE NOT NULL, "
                + "fecha_fin DATE NOT NULL, "
                + "dias INT NOT NULL, "
                + "tipo_vacacion VARCHAR(25) NOT NULL DEFAULT 'PROGRAMADA', "
                + "es_excepcional TINYINT(1) NOT NULL DEFAULT 0, "
                + "motivo_excepcional VARCHAR(250) DEFAULT '', "
                + "registrado_por VARCHAR(80) DEFAULT '', "
                + "fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP, "
                + "KEY idx_vac_srv_anio (id_servicio, periodo_anio), "
                + "KEY idx_vac_per_fechas (id_personal, fecha_inicio, fecha_fin), "
                + "CONSTRAINT fk_vac_personal FOREIGN KEY (id_personal) REFERENCES personal(id_personal) ON DELETE CASCADE, "
                + "CONSTRAINT fk_vac_servicio FOREIGN KEY (id_servicio) REFERENCES servicio(id_servicio) ON DELETE CASCADE"
                + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4";
        try (Connection con = abrir(); Statement st = con.createStatement()) {
            st.executeUpdate(ddl);
            sembrarEjemplosSiVacio(con);
        } catch (Exception e) {
            System.err.println("Error en VacacionDAO.asegurarEsquemaVacaciones: " + e.getMessage());
        }
    }

    // Regla del cupo mensual: total de personal del servicio entre 12 (minimo 1)
    public static int calcularCupoMensual(int totalPersonalServicio) {
        if (totalPersonalServicio <= 0) return 1;
        return Math.max(1, totalPersonalServicio / 12);
    }

    private void sembrarEjemplosSiVacio(Connection con) throws SQLException {
        try (PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM programacion_vacaciones");
             ResultSet rs = ps.executeQuery()) {
            if (rs.next() && rs.getInt(1) > 0) {
                return;
            }
        }
        // Sembrar 2 ejemplos realistas en 2026 (en meses futuros/tempranos que no choquen con los turnos demo de Dic 2026)
        // 1) En Cirugia Ambulatoria (id_servicio = 26): una enfermera en Febrero 2026 (15 dias) y Julio 2026 (15 dias)
        // 2) En Pediatria (id_servicio = 3): una tecnica en Marzo 2026 (15 dias)
        Object[][] seeds = {
            {26, "BERNAL", 2026, "2026-02-01", "2026-02-15", 15},
            {26, "BERNAL", 2026, "2026-07-01", "2026-07-15", 15},
            {26, "OLIVARES", 2026, "2026-04-01", "2026-04-30", 30},
            {3,  "CHAUCA", 2026, "2026-03-01", "2026-03-15", 15},
            {2,  "TORRES", 2026, "2026-05-01", "2026-05-15", 15}
        };
        double horasVc = obtenerHorasVc(con);
        for (Object[] s : seeds) {
            int sid = (Integer) s[0];
            String ape = (String) s[1];
            int anio = (Integer) s[2];
            LocalDate ini = LocalDate.parse((String) s[3]);
            LocalDate fin = LocalDate.parse((String) s[4]);
            int dias = (Integer) s[5];

            int idPer = 0;
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT id_personal FROM personal WHERE id_servicio = ? AND UPPER(apellidos) LIKE ? AND estado_registro = 'APROBADO' AND regimen <> 'FALTANTE' LIMIT 1")) {
                ps.setInt(1, sid);
                ps.setString(2, "%" + ape + "%");
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) idPer = rs.getInt("id_personal");
                }
            }
            if (idPer <= 0) continue;

            try (PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO programacion_vacaciones (id_personal, id_servicio, periodo_anio, fecha_inicio, fecha_fin, dias, tipo_vacacion, es_excepcional, motivo_excepcional, registrado_por) "
                  + "VALUES (?, ?, ?, ?, ?, ?, 'PROGRAMADA', 0, '', 'SISTEMA')")) {
                ps.setInt(1, idPer);
                ps.setInt(2, sid);
                ps.setInt(3, anio);
                ps.setDate(4, Date.valueOf(ini));
                ps.setDate(5, Date.valueOf(fin));
                ps.setInt(6, dias);
                ps.executeUpdate();
            }
            sincronizarVcEnRolTurnos(con, idPer, sid, ini, fin, horasVc, null);
        }
    }

    private double obtenerHorasVc(Connection con) {
        try (PreparedStatement ps = con.prepareStatement("SELECT total_horas FROM matriz_turno WHERE codigo = 'VC' LIMIT 1");
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getDouble("total_horas");
            }
        } catch (Exception ignored) {
        }
        return 0.0;
    }

    /**
     * Superpone el codigo 'VC' en programacion_turno para todos los dias de la vacacion.
     */
    private void sincronizarVcEnRolTurnos(Connection con, int idPersonal, int idServicio,
            LocalDate inicio, LocalDate fin, double horasVc, Integer idUsuario) throws SQLException {
        String sql = "INSERT INTO programacion_turno (id_personal, id_servicio, fecha, codigo_turno, tipo_guardia, horas, id_usuario_programador) "
                   + "VALUES (?, ?, ?, 'VC', 'AUSENTISMO', ?, ?) "
                   + "ON DUPLICATE KEY UPDATE id_servicio = VALUES(id_servicio), codigo_turno = 'VC', "
                   + "tipo_guardia = 'AUSENTISMO', horas = VALUES(horas), id_usuario_programador = VALUES(id_usuario_programador)";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            LocalDate d = inicio;
            while (!d.isAfter(fin)) {
                ps.setInt(1, idPersonal);
                ps.setInt(2, idServicio);
                ps.setDate(3, Date.valueOf(d));
                ps.setDouble(4, horasVc);
                if (idUsuario != null && idUsuario > 0) {
                    ps.setInt(5, idUsuario);
                } else {
                    ps.setNull(5, java.sql.Types.INTEGER);
                }
                ps.addBatch();
                d = d.plusDays(1);
            }
            ps.executeBatch();
        }
    }

    /**
     * Carga la matriz anual de vacaciones para un servicio especifico (idServicio > 0)
     * o para todos los servicios / bloque permitido (idServicio == 0).
     */
    public Map<String, Object> obtenerVistaVacaciones(int anio, int idServicio,
            List<Integer> serviciosPermitidos, String cargoFiltro) {
        asegurarEsquemaVacaciones();

        Map<String, Object> data = new HashMap<>();
        List<FilaVacacion> filas = new ArrayList<>();
        Map<Integer, FilaVacacion> porPersonal = new HashMap<>();
        Map<Integer, Integer> dotacionPorServicio = new LinkedHashMap<>();
        Map<Integer, Integer> cupoPorServicio = new LinkedHashMap<>();

        // ocupantesPorSrvMes: idServicio -> (mes 1..12 -> lista de {idPersonal, nombre, rango, tipo})
        Map<Integer, Map<Integer, List<Map<String, String>>>> ocupantesPorSrvMes = new HashMap<>();
        int[] conteoTotalMes = new int[13];

        boolean soloTecnicos = "TECNICA/O EN ENFERMERIA".equalsIgnoreCase(cargoFiltro);
        boolean soloLicenciados = "ENFERMERA/O".equalsIgnoreCase(cargoFiltro);
        boolean filtraBloque = (idServicio == 0) && serviciosPermitidos != null && !serviciosPermitidos.isEmpty();

        try (Connection con = abrir()) {
            // 1) Dotacion real por servicio (SIN discriminar enfermeras ni tecnicas, excluyendo faltantes)
            StringBuilder sqlDot = new StringBuilder(
                "SELECT p.id_servicio, COUNT(*) AS total FROM personal p "
              + "WHERE p.estado_registro = 'APROBADO' AND UPPER(p.regimen) <> 'FALTANTE' "
              + "  AND (" + SQL_GRUPO + ") IN (0, 1, 2) ");
            if (idServicio > 0) {
                sqlDot.append("AND p.id_servicio = ? ");
            } else if (filtraBloque) {
                sqlDot.append("AND p.id_servicio IN (");
                for (int k = 0; k < serviciosPermitidos.size(); k++) {
                    if (k > 0) sqlDot.append(',');
                    sqlDot.append('?');
                }
                sqlDot.append(") ");
            }
            sqlDot.append("GROUP BY p.id_servicio");

            try (PreparedStatement ps = con.prepareStatement(sqlDot.toString())) {
                int idx = 1;
                if (idServicio > 0) {
                    ps.setInt(idx++, idServicio);
                } else if (filtraBloque) {
                    for (Integer sid : serviciosPermitidos) ps.setInt(idx++, sid);
                }
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        int sid = rs.getInt("id_servicio");
                        int tot = rs.getInt("total");
                        dotacionPorServicio.put(sid, tot);
                        cupoPorServicio.put(sid, calcularCupoMensual(tot));
                    }
                }
            }

            // 2) Listado ordenado: Supervisora I (0), Enfermeras/os (alfabetico), Tecnicas/os (alfabetico)
            StringBuilder sqlPer = new StringBuilder();
            sqlPer.append("SELECT * FROM (")
                  .append("  SELECT p.id_personal, p.id_servicio, s.nombre AS nombre_servicio, ")
                  .append("         p.dni, p.nombres, p.apellidos, p.regimen, p.cargo, ")
                  .append("         p.fecha_inicio_laboral, ").append(SQL_GRUPO).append(" AS grupo_enf ")
                  .append("  FROM personal p ")
                  .append("  INNER JOIN servicio s ON s.id_servicio = p.id_servicio ")
                  .append("  WHERE p.estado_registro = 'APROBADO' AND UPPER(p.regimen) <> 'FALTANTE' ");
            if (idServicio > 0) {
                sqlPer.append(" AND p.id_servicio = ? ");
            } else if (filtraBloque) {
                sqlPer.append(" AND p.id_servicio IN (");
                for (int k = 0; k < serviciosPermitidos.size(); k++) {
                    if (k > 0) sqlPer.append(',');
                    sqlPer.append('?');
                }
                sqlPer.append(") ");
            }
            sqlPer.append(") t WHERE ");
            if (soloTecnicos) {
                sqlPer.append("t.grupo_enf = 2 ");
            } else if (soloLicenciados) {
                sqlPer.append("t.grupo_enf IN (0, 1) ");
            } else {
                sqlPer.append("t.grupo_enf IN (0, 1, 2) ");
            }
            sqlPer.append("ORDER BY CASE WHEN t.id_servicio = 26 THEN 0 WHEN t.id_servicio = 2 THEN 1 ELSE t.id_servicio + 10 END, ")
                  .append("t.grupo_enf, t.apellidos, t.nombres");

            try (PreparedStatement ps = con.prepareStatement(sqlPer.toString())) {
                int idx = 1;
                if (idServicio > 0) {
                    ps.setInt(idx++, idServicio);
                } else if (filtraBloque) {
                    for (Integer sid : serviciosPermitidos) ps.setInt(idx++, sid);
                }
                try (ResultSet rs = ps.executeQuery()) {
                    int ultimoSrv = -1;
                    int[] corr = new int[3];
                    while (rs.next()) {
                        int sid = rs.getInt("id_servicio");
                        if (sid != ultimoSrv) {
                            ultimoSrv = sid;
                            corr = new int[3];
                        }
                        FilaVacacion f = new FilaVacacion();
                        f.setAnioConsulta(anio);
                        f.setIdPersonal(rs.getInt("id_personal"));
                        f.setIdServicio(sid);
                        f.setNombreServicio(rs.getString("nombre_servicio"));
                        f.setDni(rs.getString("dni"));
                        f.setApellidosNombres(rs.getString("apellidos") + " " + rs.getString("nombres"));
                        f.setRegimen(rs.getString("regimen"));
                        int grpEnf = rs.getInt("grupo_enf");
                        f.setCargo(grpEnf == 0 ? "SUPERVISORA I" : rs.getString("cargo"));
                        f.setFechaIngresoStr(rs.getString("fecha_inicio_laboral"));
                        if (f.isEsSupervisora()) {
                            f.setNumeroFila(0);
                        } else {
                            f.setNumeroFila(++corr[f.getGrupo()]);
                        }
                        filas.add(f);
                        porPersonal.put(f.getIdPersonal(), f);
                    }
                }
            }

            // 3) Cargar todas las vacaciones que tocan el anio consultado (y/o pertenecen al periodo consultado)
            //    Nota: tambien cargamos los ocupantes de TODOS los grupos del servicio para el conteo real de cupo (sin discriminar enfermeras/tecnicas)
            StringBuilder sqlVac = new StringBuilder(
                "SELECT v.id_vacacion, v.id_personal, v.id_servicio, v.periodo_anio, "
              + "       v.fecha_inicio, v.fecha_fin, v.dias, v.tipo_vacacion, v.es_excepcional, "
              + "       v.motivo_excepcional, v.registrado_por, "
              + "       CONCAT(p.apellidos, ' ', p.nombres) AS nombre_completo, p.cargo "
              + "FROM programacion_vacaciones v "
              + "INNER JOIN personal p ON p.id_personal = v.id_personal "
              + "WHERE (YEAR(v.fecha_inicio) = ? OR YEAR(v.fecha_fin) = ? OR v.periodo_anio = ?) ");
            if (idServicio > 0) {
                sqlVac.append("AND v.id_servicio = ? ");
            } else if (filtraBloque) {
                sqlVac.append("AND v.id_servicio IN (");
                for (int k = 0; k < serviciosPermitidos.size(); k++) {
                    if (k > 0) sqlVac.append(',');
                    sqlVac.append('?');
                }
                sqlVac.append(") ");
            }
            sqlVac.append("ORDER BY v.fecha_inicio ASC, p.apellidos ASC");

            // Track unique persons per (srv, mes) so 2 tramos of the same person in the same month count once
            Map<String, Set<Integer>> unicosSrvMes = new HashMap<>();
            Map<Integer, Set<Integer>> unicosGlobalMes = new HashMap<>();
            for (int m = 1; m <= 12; m++) unicosGlobalMes.put(m, new HashSet<Integer>());

            try (PreparedStatement ps = con.prepareStatement(sqlVac.toString())) {
                int idx = 1;
                ps.setInt(idx++, anio);
                ps.setInt(idx++, anio);
                ps.setInt(idx++, anio);
                if (idServicio > 0) {
                    ps.setInt(idx++, idServicio);
                } else if (filtraBloque) {
                    for (Integer sid : serviciosPermitidos) ps.setInt(idx++, sid);
                }
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        VacacionRegistro v = new VacacionRegistro();
                        v.setIdVacacion(rs.getInt("id_vacacion"));
                        v.setIdPersonal(rs.getInt("id_personal"));
                        v.setIdServicio(rs.getInt("id_servicio"));
                        v.setPeriodoAnio(rs.getInt("periodo_anio"));
                        Date di = rs.getDate("fecha_inicio");
                        Date df = rs.getDate("fecha_fin");
                        if (di != null) v.setFechaInicio(di.toLocalDate());
                        if (df != null) v.setFechaFin(df.toLocalDate());
                        v.setDias(rs.getInt("dias"));
                        v.setTipoVacacion(rs.getString("tipo_vacacion"));
                        v.setEsExcepcional(rs.getInt("es_excepcional") == 1);
                        v.setMotivoExcepcional(rs.getString("motivo_excepcional"));
                        v.setRegistradoPor(rs.getString("registrado_por"));

                        FilaVacacion fila = porPersonal.get(v.getIdPersonal());
                        if (fila != null) {
                            fila.agregarTramo(v);
                        }

                        // Conteo mensual real por servicio (sin discriminar enfermeros ni tecnicos)
                        int sid = v.getIdServicio();
                        String nomComp = rs.getString("nombre_completo");
                        String cargoPer = rs.getString("cargo");
                        for (int m = 1; m <= 12; m++) {
                            if (v.cubreMes(anio, m)) {
                                String key = sid + "_" + m;
                                unicosSrvMes.computeIfAbsent(key, k -> new HashSet<Integer>()).add(v.getIdPersonal());
                                unicosGlobalMes.get(m).add(v.getIdPersonal());

                                Map<Integer, List<Map<String, String>>> mapMes =
                                        ocupantesPorSrvMes.computeIfAbsent(sid, k -> new HashMap<Integer, List<Map<String, String>>>());
                                List<Map<String, String>> listaMes =
                                        mapMes.computeIfAbsent(m, k -> new ArrayList<Map<String, String>>());
                                Map<String, String> item = new LinkedHashMap<>();
                                item.put("idPersonal", String.valueOf(v.getIdPersonal()));
                                item.put("nombre", nomComp);
                                item.put("cargo", cargoPer != null ? cargoPer : "");
                                item.put("rango", v.getRangoCompleto());
                                item.put("dias", String.valueOf(v.getDias()));
                                item.put("tipo", v.getTipoVacacion());
                                listaMes.add(item);
                            }
                        }
                    }
                }
            }

            // Totales mensuales para la cabecera
            if (idServicio > 0) {
                for (int m = 1; m <= 12; m++) {
                    Set<Integer> s = unicosSrvMes.get(idServicio + "_" + m);
                    conteoTotalMes[m] = (s != null) ? s.size() : 0;
                }
            } else {
                for (int m = 1; m <= 12; m++) {
                    conteoTotalMes[m] = unicosGlobalMes.get(m).size();
                }
            }

        } catch (Exception e) {
            System.err.println("Error en VacacionDAO.obtenerVistaVacaciones: " + e.getMessage());
        }

        int dotacionActual = (idServicio > 0) ? dotacionPorServicio.getOrDefault(idServicio, filas.size()) : filas.size();
        int cupoActual = (idServicio > 0) ? cupoPorServicio.getOrDefault(idServicio, calcularCupoMensual(dotacionActual)) : 0;

        data.put("filasVacaciones", filas);
        data.put("dotacionPorServicio", dotacionPorServicio);
        data.put("cupoPorServicio", cupoPorServicio);
        data.put("dotacionActual", dotacionActual);
        data.put("cupoMensualActual", cupoActual);
        data.put("conteoMes", conteoTotalMes);
        data.put("ocupantesPorSrvMes", ocupantesPorSrvMes);
        return data;
    }

    // Registra las vacaciones y actualiza automaticamente VC en programacion_turno
    public Map<String, Object> registrarVacacion(int idPersonal, int periodoAnio, LocalDate fechaInicio, int dias,
            String tipoVacacion, boolean esExcepcional, String motivoExcepcional,
            String usuarioActor, Integer idUsuarioActor,
            boolean esGlobal, boolean esMultiple, int miServicioAsignado, List<Integer> serviciosPermitidos) {
        asegurarEsquemaVacaciones();
        Map<String, Object> res = new LinkedHashMap<>();

        if (dias < 1 || dias > 30) {
            res.put("success", false);
            res.put("msg", "La cantidad de dias debe estar entre 1 y 30.");
            return res;
        }
        String tipoNorm = (tipoVacacion != null) ? tipoVacacion.trim().toUpperCase() : "PROGRAMADA";
        if (!"PROGRAMADA".equals(tipoNorm) && !"ADELANTO".equals(tipoNorm) && !"PENDIENTE".equals(tipoNorm)) {
            tipoNorm = "PROGRAMADA";
        }
        if (esExcepcional || !"PROGRAMADA".equals(tipoNorm)) {
            esExcepcional = true;
            if (motivoExcepcional == null || motivoExcepcional.trim().length() < 4) {
                res.put("success", false);
                res.put("msg", "Para casos excepcionales (Adelanto o Pendientes) debe indicar el motivo o documento de sustento.");
                return res;
            }
        }

        LocalDate fechaFin = fechaInicio.plusDays(dias - 1);

        try (Connection con = abrir()) {
            // 1) Obtener datos reales del colaborador y verificar alcance territorial
            int idServicio;
            String nombrePer;
            LocalDate fechaIngreso = null;
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT id_servicio, CONCAT(apellidos, ' ', nombres) AS nom, fecha_inicio_laboral, estado_registro, regimen "
                  + "FROM personal WHERE id_personal = ?")) {
                ps.setInt(1, idPersonal);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        res.put("success", false);
                        res.put("msg", "No se encontro al colaborador seleccionado.");
                        return res;
                    }
                    if (!"APROBADO".equalsIgnoreCase(rs.getString("estado_registro"))
                            || "FALTANTE".equalsIgnoreCase(rs.getString("regimen"))) {
                        res.put("success", false);
                        res.put("msg", "Solo se pueden programar vacaciones para personal activo.");
                        return res;
                    }
                    idServicio = rs.getInt("id_servicio");
                    nombrePer = rs.getString("nom");
                    Date fi = rs.getDate("fecha_inicio_laboral");
                    if (fi != null) fechaIngreso = fi.toLocalDate();
                }
            }

            // Seguridad territorial por rol
            if (!esGlobal) {
                if (esMultiple) {
                    if (serviciosPermitidos == null || !serviciosPermitidos.contains(idServicio)) {
                        res.put("success", false);
                        res.put("msg", "No tiene permisos para programar vacaciones fuera de su bloque de servicios.");
                        return res;
                    }
                } else if (idServicio != miServicioAsignado) {
                    res.put("success", false);
                    res.put("msg", "Solo puede programar vacaciones para personal de su servicio asignado.");
                    return res;
                }
            }

            // 2) Validar regla de 1 ano de antiguedad desde fecha_inicio_laboral (para programacion ordinaria)
            if (!esExcepcional && fechaIngreso != null) {
                LocalDate fechaHabilitada = fechaIngreso.plusYears(1);
                if (fechaInicio.isBefore(fechaHabilitada)) {
                    res.put("success", false);
                    res.put("msg", nombrePer + " aun no cumple 1 ano de servicio (ingreso: "
                            + fechaIngreso.format(FMT_DMY) + "). Puede programar vacaciones ordinarias a partir del "
                            + fechaHabilitada.format(FMT_DMY) + ", o usar 'Caso Excepcional' para tramitar un adelanto.");
                    return res;
                }
            }

            // 3) Validar que no se cruce con otra vacacion ya registrada para el mismo colaborador
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT fecha_inicio, fecha_fin FROM programacion_vacaciones "
                  + "WHERE id_personal = ? AND fecha_fin >= ? AND fecha_inicio <= ? LIMIT 1")) {
                ps.setInt(1, idPersonal);
                ps.setDate(2, Date.valueOf(fechaInicio));
                ps.setDate(3, Date.valueOf(fechaFin));
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        LocalDate c1 = rs.getDate("fecha_inicio").toLocalDate();
                        LocalDate c2 = rs.getDate("fecha_fin").toLocalDate();
                        res.put("success", false);
                        res.put("msg", "Las fechas se cruzan con otra vacacion ya programada para este colaborador ("
                                + c1.format(FMT_DMY) + " al " + c2.format(FMT_DMY) + ").");
                        return res;
                    }
                }
            }

            // 4) Validar saldo de 30 dias en el periodo (aplica a PROGRAMADA y ADELANTO)
            if (!"PENDIENTE".equals(tipoNorm)) {
                int usadosPeriodo = 0;
                try (PreparedStatement ps = con.prepareStatement(
                        "SELECT COALESCE(SUM(dias), 0) AS total FROM programacion_vacaciones "
                      + "WHERE id_personal = ? AND periodo_anio = ? AND tipo_vacacion <> 'PENDIENTE'")) {
                    ps.setInt(1, idPersonal);
                    ps.setInt(2, periodoAnio);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) usadosPeriodo = rs.getInt("total");
                    }
                }
                int saldo = Math.max(0, FilaVacacion.DIAS_ANUALES - usadosPeriodo);
                if (dias > saldo) {
                    res.put("success", false);
                    res.put("msg", "Saldo insuficiente para el periodo " + periodoAnio + ". "
                            + nombrePer + " tiene " + saldo + " dias disponibles (ya programo " + usadosPeriodo + " de 30).");
                    return res;
                }
            }

            // 5) Validar cupo mensual del servicio = Total Personal / 12 (sin discriminar enfermeras ni tecnicas)
            //    En casos excepcionales (Adelanto / Pendientes por emergencia), la jefatura puede programar con sustento.
            if (!esExcepcional) {
                int totalPersonalSrv = 0;
                try (PreparedStatement ps = con.prepareStatement(
                        "SELECT COUNT(*) FROM personal p WHERE p.id_servicio = ? AND p.estado_registro = 'APROBADO' "
                      + "AND UPPER(p.regimen) <> 'FALTANTE' AND (" + SQL_GRUPO + ") IN (0, 1, 2)")) {
                    ps.setInt(1, idServicio);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) totalPersonalSrv = rs.getInt(1);
                    }
                }
                int cupoMensual = calcularCupoMensual(totalPersonalSrv);

                // Evaluar cada mes cubierto por el rango [fechaInicio..fechaFin]
                LocalDate cursorMes = fechaInicio.withDayOfMonth(1);
                LocalDate ultimoMes = fechaFin.withDayOfMonth(1);
                while (!cursorMes.isAfter(ultimoMes)) {
                    int y = cursorMes.getYear();
                    int m = cursorMes.getMonthValue();
                    LocalDate mIni = cursorMes;
                    LocalDate mFin = cursorMes.withDayOfMonth(cursorMes.lengthOfMonth());

                    List<Map<String, String>> ocupantes = new ArrayList<>();
                    Set<Integer> idsOcupantes = new HashSet<>();
                    try (PreparedStatement ps = con.prepareStatement(
                            "SELECT v.id_personal, CONCAT(p.apellidos, ' ', p.nombres) AS nom, p.cargo, "
                          + "       v.fecha_inicio, v.fecha_fin, v.dias, v.tipo_vacacion "
                          + "FROM programacion_vacaciones v "
                          + "INNER JOIN personal p ON p.id_personal = v.id_personal "
                          + "WHERE v.id_servicio = ? AND v.fecha_fin >= ? AND v.fecha_inicio <= ? "
                          + "ORDER BY v.fecha_inicio ASC")) {
                        ps.setInt(1, idServicio);
                        ps.setDate(2, Date.valueOf(mIni));
                        ps.setDate(3, Date.valueOf(mFin));
                        try (ResultSet rs = ps.executeQuery()) {
                            while (rs.next()) {
                                int pidOc = rs.getInt("id_personal");
                                idsOcupantes.add(pidOc);
                                Map<String, String> oc = new LinkedHashMap<>();
                                oc.put("nombre", rs.getString("nom"));
                                oc.put("cargo", rs.getString("cargo"));
                                LocalDate fiOc = rs.getDate("fecha_inicio").toLocalDate();
                                LocalDate ffOc = rs.getDate("fecha_fin").toLocalDate();
                                oc.put("rango", fiOc.format(FMT_DMY) + " al " + ffOc.format(FMT_DMY));
                                oc.put("dias", String.valueOf(rs.getInt("dias")));
                                oc.put("tipo", rs.getString("tipo_vacacion"));
                                ocupantes.add(oc);
                            }
                        }
                    }

                    // Si el colaborador actual NO estaba ya contado en ese mes y ya se alcanzo el cupo, bloquear y devolver quienes estan
                    if (!idsOcupantes.contains(idPersonal) && idsOcupantes.size() >= cupoMensual) {
                        res.put("success", false);
                        res.put("cupoLleno", true);
                        res.put("mesBloqueado", MESES_NOMBRE[m] + " " + y);
                        res.put("cupoActual", idsOcupantes.size() + "/" + cupoMensual);
                        res.put("ocupantes", ocupantes);
                        res.put("msg", "Cupo mensual alcanzado en " + MESES_NOMBRE[m] + " " + y
                                + " (" + idsOcupantes.size() + "/" + cupoMensual + " persona" + (cupoMensual == 1 ? "" : "s")
                                + " por servicio). No se puede programar mas personal en este mes.");
                        return res;
                    }
                    cursorMes = cursorMes.plusMonths(1);
                }
            }

            // Transaccion JDBC: guarda en programacion_vacaciones y marca VC en programacion_turno
            con.setAutoCommit(false);
            try {
                try (PreparedStatement ps = con.prepareStatement(
                        "INSERT INTO programacion_vacaciones "
                      + "(id_personal, id_servicio, periodo_anio, fecha_inicio, fecha_fin, dias, tipo_vacacion, es_excepcional, motivo_excepcional, registrado_por) "
                      + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)")) {
                    ps.setInt(1, idPersonal);
                    ps.setInt(2, idServicio);
                    ps.setInt(3, periodoAnio);
                    ps.setDate(4, Date.valueOf(fechaInicio));
                    ps.setDate(5, Date.valueOf(fechaFin));
                    ps.setInt(6, dias);
                    ps.setString(7, tipoNorm);
                    ps.setInt(8, esExcepcional ? 1 : 0);
                    ps.setString(9, motivoExcepcional != null ? motivoExcepcional.trim() : "");
                    ps.setString(10, usuarioActor != null ? usuarioActor : "SISTEMA");
                    ps.executeUpdate();
                }

                double horasVc = obtenerHorasVc(con);
                sincronizarVcEnRolTurnos(con, idPersonal, idServicio, fechaInicio, fechaFin, horasVc, idUsuarioActor);
                con.commit();
            } catch (Exception ex) {
                con.rollback();
                throw ex;
            }

            res.put("success", true);
            res.put("msg", "Vacaciones registradas (" + fechaInicio.format(FMT_DMY) + " al "
                    + fechaFin.format(FMT_DMY) + ", " + dias + " dias) y reflejadas automaticamente como VC en el Rol de Turnos.");
            return res;
        } catch (Exception e) {
            System.err.println("Error en VacacionDAO.registrarVacacion: " + e.getMessage());
            res.put("success", false);
            res.put("msg", "No se pudo guardar la programacion de vacaciones. Intente nuevamente.");
            return res;
        }
    }

    /**
     * Elimina una programacion de vacaciones y limpia los codigos 'VC' correspondientes en programacion_turno.
     */
    public String eliminarVacacion(int idVacacion, boolean esGlobal, boolean esMultiple,
            int miServicioAsignado, List<Integer> serviciosPermitidos) {
        asegurarEsquemaVacaciones();
        try (Connection con = abrir()) {
            int idPersonal;
            int idServicio;
            LocalDate ini;
            LocalDate fin;
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT id_personal, id_servicio, fecha_inicio, fecha_fin FROM programacion_vacaciones WHERE id_vacacion = ?")) {
                ps.setInt(1, idVacacion);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        return "El registro de vacaciones no existe.";
                    }
                    idPersonal = rs.getInt("id_personal");
                    idServicio = rs.getInt("id_servicio");
                    ini = rs.getDate("fecha_inicio").toLocalDate();
                    fin = rs.getDate("fecha_fin").toLocalDate();
                }
            }

            if (!esGlobal) {
                if (esMultiple) {
                    if (serviciosPermitidos == null || !serviciosPermitidos.contains(idServicio)) {
                        return "No tiene permisos para eliminar vacaciones fuera de su bloque de servicios.";
                    }
                } else if (idServicio != miServicioAsignado) {
                    return "Solo puede eliminar vacaciones de su servicio asignado.";
                }
            }

            con.setAutoCommit(false);
            try {
                try (PreparedStatement ps = con.prepareStatement("DELETE FROM programacion_vacaciones WHERE id_vacacion = ?")) {
                    ps.setInt(1, idVacacion);
                    ps.executeUpdate();
                }
                try (PreparedStatement ps = con.prepareStatement(
                        "DELETE FROM programacion_turno WHERE id_personal = ? AND fecha BETWEEN ? AND ? AND codigo_turno = 'VC'")) {
                    ps.setInt(1, idPersonal);
                    ps.setDate(2, Date.valueOf(ini));
                    ps.setDate(3, Date.valueOf(fin));
                    ps.executeUpdate();
                }
                con.commit();
            } catch (Exception ex) {
                con.rollback();
                throw ex;
            }
            return null;
        } catch (Exception e) {
            System.err.println("Error en VacacionDAO.eliminarVacacion: " + e.getMessage());
            return "No se pudo eliminar el registro de vacaciones.";
        }
    }
}
