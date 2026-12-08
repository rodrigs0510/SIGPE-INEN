package ModeloDAO;

import Config.Conexion;
import Modelo.FilaRolTurno;
import Modelo.RolEstado;
import Modelo.Servicio;
import Modelo.Turno;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

// DAO para el modulo Rol de Turnos (conecta personal, servicio, matriz_turno y programacion_turno)
public class TurnoDAO {

    public static final int SERVICIO_POOL = 1;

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

    // ------------------------------------------------------------------ catalogos

    public List<Turno> listarCatalogoTurnos() {
        List<Turno> lista = new ArrayList<>();
        String sql = "SELECT id_turno, codigo, descripcion, "
                   + "       TIME_FORMAT(hora_inicio, '%H:%i') AS ini, TIME_FORMAT(hora_fin, '%H:%i') AS fin, "
                   + "       tipo_guardia, total_horas, color_badge "
                   + "FROM matriz_turno "
                   + "ORDER BY FIELD(tipo_guardia, 'DIURNA', 'NOCTURNA', 'ADMINISTRATIVO', 'AUSENTISMO'), "
                   + "         hora_inicio, hora_fin, FIELD(codigo, 'VC', 'LC', 'DM', 'LM', 'LP', 'LSG'), "
                   + "         CAST(codigo AS UNSIGNED)";
        try (Connection con = abrir(); PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Turno t = new Turno();
                t.setIdTurno(rs.getInt("id_turno"));
                t.setCodigo(rs.getString("codigo"));
                t.setDescripcion(rs.getString("descripcion"));
                t.setHoraInicio(rs.getString("ini") != null ? rs.getString("ini") : "");
                t.setHoraFin(rs.getString("fin") != null ? rs.getString("fin") : "");
                t.setTipoGuardia(rs.getString("tipo_guardia"));
                t.setTotalHoras(rs.getDouble("total_horas"));
                t.setColorBadge(rs.getString("color_badge"));
                lista.add(t);
            }
        } catch (Exception e) {
            System.err.println("Error en TurnoDAO.listarCatalogoTurnos: " + e.getMessage());
        }
        return lista;
    }

    public List<Servicio> listarServicios() {
        List<Servicio> lista = new ArrayList<>();
        String sql = "SELECT id_servicio, nombre FROM servicio "
                   + "ORDER BY CASE WHEN id_servicio = 2 THEN 0 WHEN id_servicio = 1 THEN 999 ELSE id_servicio END";
        try (Connection con = abrir(); PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                lista.add(new Servicio(rs.getInt("id_servicio"), rs.getString("nombre")));
            }
        } catch (Exception e) {
            System.err.println("Error en TurnoDAO.listarServicios: " + e.getMessage());
        }
        return lista;
    }

    public String obtenerNombreServicio(int idServicio) {
        String sql = "SELECT nombre FROM servicio WHERE id_servicio = ?";
        try (Connection con = abrir(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idServicio);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getString("nombre");
                }
            }
        } catch (Exception e) {
            System.err.println("Error en TurnoDAO.obtenerNombreServicio: " + e.getMessage());
        }
        return "SERVICIO " + idServicio;
    }

    /** Tarjetas del panel de seleccion de servicios. */
    public List<Map<String, Object>> listarServiciosConResumen(int anio, int mes) {
        List<Map<String, Object>> lista = new ArrayList<>();
        String sql = "SELECT s.id_servicio, s.nombre, "
                   + "  COUNT(CASE WHEN p.regimen <> 'FALTANTE' THEN 1 END) AS total_personal, "
                   + "  COUNT(CASE WHEN p.regimen = 'FALTANTE' THEN 1 END) AS total_faltantes, "
                   + "  COALESCE(MAX(CASE WHEN (p.cargo = 'SUPERVISORA I' OR p.nivel_rol = 'SUPERVISORA I') THEN CONCAT(p.nombres, ' ', p.apellidos) END), 'POR ASIGNAR') AS supervisora, "
                   + "  COALESCE(MAX(e.estado), 'BORRADOR') AS estado_rol "
                   + "FROM servicio s "
                   + "LEFT JOIN personal p ON p.id_servicio = s.id_servicio AND p.estado_registro = 'APROBADO' "
                   + "LEFT JOIN estado_rol_servicio e ON e.id_servicio = s.id_servicio AND e.anio = ? AND e.mes = ? "
                   + "GROUP BY s.id_servicio, s.nombre "
                   + "ORDER BY CASE WHEN s.id_servicio = 26 THEN 0 ELSE s.id_servicio END";
        try (Connection con = abrir(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, anio);
            ps.setInt(2, mes);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> m = new HashMap<>();
                    String nombre = rs.getString("nombre");
                    m.put("idServicio", rs.getInt("id_servicio"));
                    m.put("nombre", nombre);
                    m.put("totalPersonal", rs.getInt("total_personal"));
                    m.put("totalFaltantes", rs.getInt("total_faltantes"));
                    m.put("supervisora", rs.getString("supervisora"));
                    m.put("estadoRol", rs.getString("estado_rol"));
                    m.put("area", deducirArea(nombre));
                    lista.add(m);
                }
            }
        } catch (Exception e) {
            System.err.println("Error en TurnoDAO.listarServiciosConResumen: " + e.getMessage());
        }
        return lista;
    }

    private String deducirArea(String nombre) {
        String n = nombre == null ? "" : nombre.toUpperCase();
        if (n.contains("CIRUGIA") || n.contains("CIRUGIA") || n.contains("SOP") || n.contains("SALA DE OPERACIONES")
                || n.contains("PACU") || n.contains("CSR") || n.contains("ENDOSCOPIA")) {
            return "Area Quirurgica";
        } else if (n.contains("UCI") || n.contains("UTI") || n.contains("EMERGENCIA") || n.contains("CRITIC") || n.contains("CRITIC")) {
            return "Area Critica";
        } else if (n.contains("OESTE") || n.contains("ESTE") || (n.contains("PEDIATR") && !n.contains("QT AMB") && !n.contains("PROC. ESP."))) {
            return "Area Hospitalaria";
        } else if (n.equals("ENFERMERIA") || n.equals("ENFERMERIA") || n.contains("RETEN") || n.contains("RETEN")
                || n.contains("DOTACI") || n.contains("DEPARTAMENTO")) {
            return "Direccion y Dotacion";
        }
        return "Area Ambulatoria";
    }

    // ------------------------------------------------------------------ rol mensual

    /**
     * Personal del servicio con sus turnos del mes.
     * Orden: Supervisora I, licenciadas/os (alfabetico), tecnicas/os (alfabetico); los faltantes van al final de su grupo.
     */
    public List<FilaRolTurno> obtenerRolMensual(int idServicio, int anio, int mes, String cargoFiltro, String regimenFiltro) {
        List<FilaRolTurno> filas = new ArrayList<>();
        Map<Integer, FilaRolTurno> porId = new HashMap<>();

        boolean soloTecnicos = "TECNICA/O EN ENFERMERIA".equalsIgnoreCase(cargoFiltro);
        boolean soloLicenciados = "ENFERMERA/O".equalsIgnoreCase(cargoFiltro);
        String regUp = (regimenFiltro != null) ? regimenFiltro.trim().toUpperCase() : "TODOS";
        boolean filtraRegimen = !regUp.isEmpty() && !"TODOS".equals(regUp);

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT * FROM (SELECT p.id_personal, p.id_servicio, COALESCE(s.nombre, '') AS nombre_servicio, ")
           .append("p.dni, p.nombres, p.apellidos, p.regimen, p.cargo, ")
           .append("p.fecha_nacimiento, p.fecha_inicio_laboral, ").append(SQL_GRUPO).append(" AS grupo_enf ")
           .append("FROM personal p LEFT JOIN servicio s ON s.id_servicio = p.id_servicio ")
           .append("WHERE p.id_servicio = ? AND p.estado_registro = 'APROBADO') t WHERE ");
        if (soloTecnicos) {
            sql.append("t.grupo_enf = 2 ");
        } else if (soloLicenciados) {
            sql.append("t.grupo_enf IN (0, 1) ");
        } else {
            sql.append("t.grupo_enf IN (0, 1, 2) ");
        }
        if (filtraRegimen) {
            if ("FALTANTE".equals(regUp)) {
                sql.append("AND UPPER(t.regimen) = 'FALTANTE' ");
            } else if ("TERCEROS".equals(regUp) || "TERCERO".equals(regUp)) {
                sql.append("AND UPPER(t.regimen) LIKE '%TERCER%' ");
            } else if ("CAS".equals(regUp)) {
                sql.append("AND UPPER(t.regimen) LIKE '%CAS%' ");
            } else if ("NOMBRADO".equals(regUp)) {
                sql.append("AND UPPER(t.regimen) LIKE '%NOMBR%' ");
            } else {
                sql.append("AND UPPER(t.regimen) LIKE ? ");
            }
        }
        sql.append("ORDER BY t.grupo_enf, (t.regimen = 'FALTANTE'), t.apellidos, t.nombres");

        try (Connection con = abrir()) {
            try (PreparedStatement ps = con.prepareStatement(sql.toString())) {
                int i = 1;
                ps.setInt(i++, idServicio);
                if (filtraRegimen && !"FALTANTE".equals(regUp) && !"TERCEROS".equals(regUp)
                        && !"TERCERO".equals(regUp) && !"CAS".equals(regUp) && !"NOMBRADO".equals(regUp)) {
                    ps.setString(i++, "%" + regUp + "%");
                }
                try (ResultSet rs = ps.executeQuery()) {
                    int[] correlativo = new int[3];
                    while (rs.next()) {
                        FilaRolTurno f = new FilaRolTurno();
                        f.setIdPersonal(rs.getInt("id_personal"));
                        f.setIdServicio(rs.getInt("id_servicio"));
                        f.setNombreServicio(rs.getString("nombre_servicio"));
                        f.setDni(rs.getString("dni"));
                        f.setApellidosNombres(rs.getString("apellidos") + " " + rs.getString("nombres"));
                        f.setRegimen(rs.getString("regimen"));
                        int grpEnf = rs.getInt("grupo_enf");
                        f.setCargo(grpEnf == 0 ? "SUPERVISORA I" : rs.getString("cargo"));
                        f.setFechaNacimiento(rs.getString("fecha_nacimiento"));
                        f.setFechaIngreso(rs.getString("fecha_inicio_laboral"));
                        f.calcularMetaHoras(mes);
                        if (f.isEsSupervisora()) {
                            f.setNumeroFila(0);
                        } else {
                            // La numeracion arranca en 1 dentro de cada grupo (licenciadas / tecnicas)
                            f.setNumeroFila(++correlativo[f.getGrupo()]);
                        }
                        filas.add(f);
                        porId.put(f.getIdPersonal(), f);
                    }
                }
            }

            if (!filas.isEmpty()) {
                String sqlTurnos = "SELECT id_personal, DAY(fecha) AS dia, codigo_turno, tipo_guardia, horas "
                                 + "FROM programacion_turno WHERE id_servicio = ? AND YEAR(fecha) = ? AND MONTH(fecha) = ?";
                try (PreparedStatement ps = con.prepareStatement(sqlTurnos)) {
                    ps.setInt(1, idServicio);
                    ps.setInt(2, anio);
                    ps.setInt(3, mes);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            FilaRolTurno f = porId.get(rs.getInt("id_personal"));
                            if (f != null) {
                                f.asignarTurnoDia(rs.getInt("dia"), rs.getString("codigo_turno"),
                                                  rs.getString("tipo_guardia"), rs.getDouble("horas"));
                            }
                        }
                    }
                }
                for (FilaRolTurno f : filas) {
                    f.calcularTotales();
                }
            }
        } catch (Exception e) {
            System.err.println("Error en TurnoDAO.obtenerRolMensual: " + e.getMessage());
        }
        return filas;
    }

    public int[] calcularTotalesDiurnosPorDia(List<FilaRolTurno> filas) {
        return contarPorDia(filas, "DIURNA");
    }

    public int[] calcularTotalesNocturnosPorDia(List<FilaRolTurno> filas) {
        return contarPorDia(filas, "NOCTURNA");
    }

    /**
     * Rol Consolidado General de todo el Departamento de Enfermeria:
     * une todos los servicios en una sola matriz ordenada por servicio,
     * permitiendo filtrar globalmente por grupo (Licenciados/Tecnicos),
     * condicion (TERCEROS, FALTANTE, CAS, NOMBRADO), un servicio especifico
     * o un bloque permitido de servicios (SUPERVISORA II).
     */
    public List<FilaRolTurno> obtenerRolConsolidadoMensual(int anio, int mes, int idServicioFiltro,
            String cargoFiltro, String regimenFiltro) {
        return obtenerRolConsolidadoMensual(anio, mes, idServicioFiltro, cargoFiltro, regimenFiltro, null);
    }

    public List<FilaRolTurno> obtenerRolConsolidadoMensual(int anio, int mes, int idServicioFiltro,
            String cargoFiltro, String regimenFiltro, List<Integer> serviciosPermitidos) {
        List<FilaRolTurno> filas = new ArrayList<>();
        Map<Integer, FilaRolTurno> porId = new HashMap<>();

        boolean soloTecnicos = "TECNICA/O EN ENFERMERIA".equalsIgnoreCase(cargoFiltro);
        boolean soloLicenciados = "ENFERMERA/O".equalsIgnoreCase(cargoFiltro);
        String regUp = (regimenFiltro != null) ? regimenFiltro.trim().toUpperCase() : "TODOS";
        boolean filtraRegimen = !regUp.isEmpty() && !"TODOS".equals(regUp);
        boolean filtraBloque = serviciosPermitidos != null && !serviciosPermitidos.isEmpty();

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT * FROM (")
           .append("  SELECT p.id_personal, p.id_servicio, s.nombre AS nombre_servicio, ")
           .append("         p.dni, p.nombres, p.apellidos, p.regimen, p.cargo, ")
           .append("         p.fecha_nacimiento, p.fecha_inicio_laboral, ").append(SQL_GRUPO).append(" AS grupo_enf ")
           .append("  FROM personal p ")
           .append("  INNER JOIN servicio s ON s.id_servicio = p.id_servicio ")
           .append("  WHERE p.estado_registro = 'APROBADO' ");
        if (idServicioFiltro > 0) {
            sql.append(" AND p.id_servicio = ? ");
        } else if (filtraBloque) {
            sql.append(" AND p.id_servicio IN (");
            for (int k = 0; k < serviciosPermitidos.size(); k++) {
                if (k > 0) sql.append(',');
                sql.append('?');
            }
            sql.append(") ");
        }
        sql.append(") t WHERE ");
        if (soloTecnicos) {
            sql.append("t.grupo_enf = 2 ");
        } else if (soloLicenciados) {
            sql.append("t.grupo_enf IN (0, 1) ");
        } else {
            sql.append("t.grupo_enf IN (0, 1, 2) ");
        }

        if (filtraRegimen) {
            if ("FALTANTE".equals(regUp)) {
                sql.append("AND UPPER(t.regimen) = 'FALTANTE' ");
            } else if ("TERCEROS".equals(regUp) || "TERCERO".equals(regUp)) {
                sql.append("AND UPPER(t.regimen) LIKE '%TERCER%' ");
            } else if ("CAS".equals(regUp)) {
                sql.append("AND UPPER(t.regimen) LIKE '%CAS%' ");
            } else if ("NOMBRADO".equals(regUp)) {
                sql.append("AND UPPER(t.regimen) LIKE '%NOMBR%' ");
            } else {
                sql.append("AND UPPER(t.regimen) LIKE ? ");
            }
        }
        sql.append("ORDER BY CASE WHEN t.id_servicio = 26 THEN 0 WHEN t.id_servicio = 2 THEN 1 ELSE t.id_servicio + 10 END, ")
           .append("t.grupo_enf, (t.regimen = 'FALTANTE'), t.apellidos, t.nombres");

        try (Connection con = abrir()) {
            try (PreparedStatement ps = con.prepareStatement(sql.toString())) {
                int idx = 1;
                if (idServicioFiltro > 0) {
                    ps.setInt(idx++, idServicioFiltro);
                } else if (filtraBloque) {
                    for (Integer sid : serviciosPermitidos) {
                        ps.setInt(idx++, sid);
                    }
                }
                if (filtraRegimen && !"FALTANTE".equals(regUp) && !"TERCEROS".equals(regUp)
                        && !"TERCERO".equals(regUp) && !"CAS".equals(regUp) && !"NOMBRADO".equals(regUp)) {
                    ps.setString(idx++, "%" + regUp + "%");
                }
                try (ResultSet rs = ps.executeQuery()) {
                    int ultimoSrv = -1;
                    int[] correlativo = new int[3];
                    while (rs.next()) {
                        FilaRolTurno f = new FilaRolTurno();
                        int sid = rs.getInt("id_servicio");
                        if (sid != ultimoSrv) {
                            ultimoSrv = sid;
                            correlativo = new int[3];
                        }
                        f.setIdPersonal(rs.getInt("id_personal"));
                        f.setIdServicio(sid);
                        f.setNombreServicio(rs.getString("nombre_servicio"));
                        f.setDni(rs.getString("dni"));
                        f.setApellidosNombres(rs.getString("apellidos") + " " + rs.getString("nombres"));
                        f.setRegimen(rs.getString("regimen"));
                        int grpEnf = rs.getInt("grupo_enf");
                        f.setCargo(grpEnf == 0 ? "SUPERVISORA I" : rs.getString("cargo"));
                        f.setFechaNacimiento(rs.getString("fecha_nacimiento"));
                        f.setFechaIngreso(rs.getString("fecha_inicio_laboral"));
                        f.calcularMetaHoras(mes);
                        if (f.isEsSupervisora()) {
                            f.setNumeroFila(0);
                        } else {
                            f.setNumeroFila(++correlativo[f.getGrupo()]);
                        }
                        filas.add(f);
                        porId.put(f.getIdPersonal(), f);
                    }
                }
            }

            if (!filas.isEmpty()) {
                String sqlTurnos = "SELECT id_personal, DAY(fecha) AS dia, codigo_turno, tipo_guardia, horas "
                                 + "FROM programacion_turno WHERE YEAR(fecha) = ? AND MONTH(fecha) = ?";
                try (PreparedStatement ps = con.prepareStatement(sqlTurnos)) {
                    ps.setInt(1, anio);
                    ps.setInt(2, mes);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            FilaRolTurno f = porId.get(rs.getInt("id_personal"));
                            if (f != null) {
                                f.asignarTurnoDia(rs.getInt("dia"), rs.getString("codigo_turno"),
                                                  rs.getString("tipo_guardia"), rs.getDouble("horas"));
                            }
                        }
                    }
                }
                for (FilaRolTurno f : filas) {
                    f.calcularTotales();
                }
            }
        } catch (Exception e) {
            System.err.println("Error en TurnoDAO.obtenerRolConsolidadoMensual: " + e.getMessage());
        }
        return filas;
    }

    /**
     * Resume cuantos FALTANTES (plazas vacantes/brechas) existen en cada servicio
     * dentro de una consulta consolidada.
     */
    public Map<String, Integer> obtenerResumenFaltantesPorServicio(List<FilaRolTurno> filas) {
        Map<String, Integer> resumen = new LinkedHashMap<>();
        if (filas == null) return resumen;
        for (FilaRolTurno f : filas) {
            if (f.isFaltante()) {
                String srv = (f.getNombreServicio() != null && !f.getNombreServicio().isEmpty())
                        ? f.getNombreServicio() : "SIN SERVICIO";
                resumen.put(srv, resumen.getOrDefault(srv, 0) + 1);
            }
        }
        return resumen;
    }

    private int[] contarPorDia(List<FilaRolTurno> filas, String tipo) {
        int[] totales = new int[32];
        for (FilaRolTurno f : filas) {
            // La Supervisora I cumple labores administrativas; no entra en el conteo de guardias asistenciales
            if (f.isEsSupervisora()) {
                continue;
            }
            for (int d = 1; d <= 31; d++) {
                String cod = f.getCodigosPorDia()[d];
                if (cod != null && !cod.trim().isEmpty() && tipo.equalsIgnoreCase(f.getTiposGuardiaPorDia()[d])) {
                    totales[d]++;
                }
            }
        }
        return totales;
    }

    // ------------------------------------------------------------------ edicion de turnos

    /** Asigna (o borra, si codigo viene vacio) el turno de un dia. Devuelve null si todo salio bien o el mensaje de error. */
    public String asignarTurno(int idPersonal, int idServicio, String fecha, String codigoTurno, Integer idUsuario) {
        boolean borrar = codigoTurno == null || codigoTurno.trim().isEmpty() || "BORRAR".equalsIgnoreCase(codigoTurno);
        try (Connection con = abrir()) {
            try (PreparedStatement ps = con.prepareStatement("SELECT 1 FROM personal WHERE id_personal = ? AND id_servicio = ?")) {
                ps.setInt(1, idPersonal);
                ps.setInt(2, idServicio);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        return "El colaborador no pertenece a este servicio.";
                    }
                }
            }

            if (borrar) {
                try (PreparedStatement ps = con.prepareStatement("DELETE FROM programacion_turno WHERE id_personal = ? AND fecha = ?")) {
                    ps.setInt(1, idPersonal);
                    ps.setString(2, fecha);
                    ps.executeUpdate();
                }
                return null;
            }

            String tipo;
            double horas;
            String codigo = codigoTurno.trim().toUpperCase();
            try (PreparedStatement ps = con.prepareStatement("SELECT tipo_guardia, total_horas FROM matriz_turno WHERE codigo = ?")) {
                ps.setString(1, codigo);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        return "El codigo de turno '" + codigo + "' no existe en el catalogo.";
                    }
                    tipo = rs.getString("tipo_guardia");
                    horas = rs.getDouble("total_horas");
                }
            }

            String upsert = "INSERT INTO programacion_turno (id_personal, id_servicio, fecha, codigo_turno, tipo_guardia, horas, id_usuario_programador) "
                          + "VALUES (?, ?, ?, ?, ?, ?, ?) "
                          + "ON DUPLICATE KEY UPDATE id_servicio = VALUES(id_servicio), codigo_turno = VALUES(codigo_turno), "
                          + "tipo_guardia = VALUES(tipo_guardia), horas = VALUES(horas), id_usuario_programador = VALUES(id_usuario_programador)";
            try (PreparedStatement ps = con.prepareStatement(upsert)) {
                ps.setInt(1, idPersonal);
                ps.setInt(2, idServicio);
                ps.setString(3, fecha);
                ps.setString(4, codigo);
                ps.setString(5, tipo);
                ps.setDouble(6, horas);
                if (idUsuario != null && idUsuario > 0) {
                    ps.setInt(7, idUsuario);
                } else {
                    ps.setNull(7, java.sql.Types.INTEGER);
                }
                ps.executeUpdate();
            }
            return null;
        } catch (Exception e) {
            System.err.println("Error en TurnoDAO.asignarTurno: " + e.getMessage());
            return "No se pudo guardar el turno. Intente nuevamente.";
        }
    }

    // ------------------------------------------------------------------ guardado / bloqueo del rol

    public RolEstado obtenerEstadoRol(int idServicio, int anio, int mes) {
        RolEstado r = new RolEstado();
        String sql = "SELECT e.estado, DATE_FORMAT(e.fecha_modificacion, '%d/%m/%Y %H:%i') AS fecha, "
                   + "       CONCAT(p.nombres, ' ', p.apellidos) AS quien "
                   + "FROM estado_rol_servicio e LEFT JOIN personal p ON p.id_personal = e.modificado_por "
                   + "WHERE e.id_servicio = ? AND e.anio = ? AND e.mes = ?";
        try (Connection con = abrir(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idServicio);
            ps.setInt(2, anio);
            ps.setInt(3, mes);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    r.setGuardado("BLOQUEADO".equalsIgnoreCase(rs.getString("estado")));
                    r.setFechaGuardado(rs.getString("fecha"));
                    r.setGuardadoPor(rs.getString("quien"));
                }
            }
        } catch (Exception e) {
            System.err.println("Error en TurnoDAO.obtenerEstadoRol: " + e.getMessage());
        }
        return r;
    }

    public boolean rolGuardado(int idServicio, int anio, int mes) {
        return obtenerEstadoRol(idServicio, anio, mes).isGuardado();
    }

    private boolean cambiarEstadoRol(int idServicio, int anio, int mes, String estado, Integer idPersonalUsuario) {
        String sql = "INSERT INTO estado_rol_servicio (id_servicio, mes, anio, estado, modificado_por) VALUES (?, ?, ?, ?, ?) "
                   + "ON DUPLICATE KEY UPDATE estado = VALUES(estado), modificado_por = VALUES(modificado_por), fecha_modificacion = NOW()";
        try (Connection con = abrir(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idServicio);
            ps.setInt(2, mes);
            ps.setInt(3, anio);
            ps.setString(4, estado);
            if (idPersonalUsuario != null && idPersonalUsuario > 0) {
                ps.setInt(5, idPersonalUsuario);
            } else {
                ps.setNull(5, java.sql.Types.INTEGER);
            }
            ps.executeUpdate();
            return true;
        } catch (Exception e) {
            System.err.println("Error en TurnoDAO.cambiarEstadoRol: " + e.getMessage());
            return false;
        }
    }

    public boolean guardarRol(int idServicio, int anio, int mes, Integer idPersonalUsuario) {
        return cambiarEstadoRol(idServicio, anio, mes, "BLOQUEADO", idPersonalUsuario);
    }

    public boolean reabrirRol(int idServicio, int anio, int mes, Integer idPersonalUsuario) {
        return cambiarEstadoRol(idServicio, anio, mes, "BORRADOR", idPersonalUsuario);
    }

    // ------------------------------------------------------------------ altas / bajas de personal en el servicio

    /**
     * Calcula si una persona puede agregarse al servicio.
     * Devuelve {estado, mensaje}; estado = DISPONIBLE | EN_ESTE_SERVICIO | EN_OTRO_SERVICIO | NO_ELEGIBLE.
     */
    private String[] evaluarElegibilidad(Integer idServicioActual, String nombreServicioActual, String cargo,
                                         String nombreCompleto, int idServicioDestino) {
        String c = cargo == null ? "" : cargo.toUpperCase().trim();
        if (idServicioActual != null && idServicioActual == idServicioDestino) {
            return new String[]{"EN_ESTE_SERVICIO", nombreCompleto + " ya forma parte de este servicio."};
        }
        if (idServicioActual != null && idServicioActual != SERVICIO_POOL) {
            return new String[]{"EN_OTRO_SERVICIO", nombreCompleto + " ya se encuentra asignado(a) a '" + nombreServicioActual
                    + "'. Debe retirarlo(a) de ese servicio antes de agregarlo(a) a este rol."};
        }
        boolean esEnfermeria = c.contains("ENFERMER") || c.contains("TECNIC");
        boolean esSupervisora = c.contains("SUPERVISOR");
        if (esSupervisora && !c.equals("SUPERVISORA I")) {
            return new String[]{"NO_ELEGIBLE", "Su cargo (" + cargo + ") no corresponde a un servicio: solo la Supervisora I se asigna al rol."};
        }
        if (!esSupervisora && !esEnfermeria) {
            return new String[]{"NO_ELEGIBLE", "Su cargo (" + cargo + ") no corresponde al personal de enfermeria asistencial."};
        }
        return new String[]{"DISPONIBLE", ""};
    }

    /** Busqueda de personal para agregarlo al rol, con el estado de cada uno. */
    public List<Map<String, Object>> buscarPersonalParaServicio(String texto, int idServicio) {
        List<Map<String, Object>> lista = new ArrayList<>();
        String q = "%" + (texto == null ? "" : texto.trim()) + "%";
        String sql = "SELECT p.id_personal, p.dni, p.nombres, p.apellidos, p.regimen, p.cargo, p.id_servicio, s.nombre AS servicio "
                   + "FROM personal p LEFT JOIN servicio s ON s.id_servicio = p.id_servicio "
                   + "WHERE p.estado_registro = 'APROBADO' AND p.regimen <> 'FALTANTE' "
                   + "  AND (p.dni LIKE ? OR p.apellidos LIKE ? OR p.nombres LIKE ? OR CONCAT(p.apellidos, ' ', p.nombres) LIKE ?) "
                   + "ORDER BY (p.id_servicio IS NULL OR p.id_servicio = ?) DESC, p.apellidos, p.nombres LIMIT 30";
        try (Connection con = abrir(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, q);
            ps.setString(2, q);
            ps.setString(3, q);
            ps.setString(4, q);
            ps.setInt(5, SERVICIO_POOL);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int sid = rs.getInt("id_servicio");
                    Integer idActual = rs.wasNull() ? null : sid;
                    String nombre = rs.getString("apellidos") + " " + rs.getString("nombres");
                    String[] ev = evaluarElegibilidad(idActual, rs.getString("servicio"), rs.getString("cargo"), nombre, idServicio);
                    Map<String, Object> m = new LinkedHashMap<>();
                    m.put("id", rs.getInt("id_personal"));
                    m.put("dni", rs.getString("dni"));
                    m.put("nombre", nombre);
                    m.put("regimen", rs.getString("regimen"));
                    m.put("cargo", rs.getString("cargo"));
                    m.put("servicio", idActual == null || idActual == SERVICIO_POOL ? "" : rs.getString("servicio"));
                    m.put("estado", ev[0]);
                    m.put("mensaje", ev[1]);
                    lista.add(m);
                }
            }
        } catch (Exception e) {
            System.err.println("Error en TurnoDAO.buscarPersonalParaServicio: " + e.getMessage());
        }
        return lista;
    }

    /** Agrega a una persona al servicio. Devuelve null si se agrego o el motivo por el que no se permitio. */
    public String agregarPersonal(int idPersonal, int idServicio) {
        String sql = "SELECT p.nombres, p.apellidos, p.cargo, p.regimen, p.estado_registro, p.id_servicio, s.nombre AS servicio "
                   + "FROM personal p LEFT JOIN servicio s ON s.id_servicio = p.id_servicio WHERE p.id_personal = ?";
        try (Connection con = abrir()) {
            String cargo;
            String nombre;
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, idPersonal);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        return "El personal seleccionado no existe.";
                    }
                    if (!"APROBADO".equalsIgnoreCase(rs.getString("estado_registro")) || "FALTANTE".equalsIgnoreCase(rs.getString("regimen"))) {
                        return "Solo se puede agregar personal con registro APROBADO.";
                    }
                    int sid = rs.getInt("id_servicio");
                    Integer idActual = rs.wasNull() ? null : sid;
                    cargo = rs.getString("cargo");
                    nombre = rs.getString("apellidos") + " " + rs.getString("nombres");
                    String[] ev = evaluarElegibilidad(idActual, rs.getString("servicio"), cargo, nombre, idServicio);
                    if (!"DISPONIBLE".equals(ev[0])) {
                        return ev[1];
                    }
                }
            }

            if (cargo != null && cargo.toUpperCase().trim().equals("SUPERVISORA I")) {
                try (PreparedStatement ps = con.prepareStatement(
                        "SELECT 1 FROM personal WHERE id_servicio = ? AND cargo = 'SUPERVISORA I' AND estado_registro = 'APROBADO'")) {
                    ps.setInt(1, idServicio);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            return "Este servicio ya tiene una Supervisora I asignada.";
                        }
                    }
                }
            }

            // La condicion del WHERE evita que dos usuarios asignen a la misma persona a la vez
            try (PreparedStatement ps = con.prepareStatement(
                    "UPDATE personal SET id_servicio = ? WHERE id_personal = ? AND (id_servicio IS NULL OR id_servicio = ?)")) {
                ps.setInt(1, idServicio);
                ps.setInt(2, idPersonal);
                ps.setInt(3, SERVICIO_POOL);
                if (ps.executeUpdate() == 0) {
                    return nombre + " fue asignado(a) a otro servicio mientras tanto. Actualice la busqueda.";
                }
            }
            return null;
        } catch (Exception e) {
            System.err.println("Error en TurnoDAO.agregarPersonal: " + e.getMessage());
            return "No se pudo agregar al personal. Intente nuevamente.";
        }
    }

    /**
     * Quita a una persona del servicio (vuelve al pool) y elimina sus turnos del mes mostrado.
     * Si es un faltante, la plaza se elimina por completo.
     */
    public String quitarPersonal(int idPersonal, int idServicio, int anio, int mes) {
        try (Connection con = abrir()) {
            String regimen;
            try (PreparedStatement ps = con.prepareStatement("SELECT regimen, id_servicio FROM personal WHERE id_personal = ?")) {
                ps.setInt(1, idPersonal);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        return "El personal no existe.";
                    }
                    if (rs.getInt("id_servicio") != idServicio) {
                        return "El personal no pertenece a este servicio.";
                    }
                    regimen = rs.getString("regimen");
                }
            }

            con.setAutoCommit(false);
            try {
                if ("FALTANTE".equalsIgnoreCase(regimen)) {
                    // Sus turnos se eliminan en cascada (FK ON DELETE CASCADE)
                    try (PreparedStatement ps = con.prepareStatement("DELETE FROM personal WHERE id_personal = ? AND regimen = 'FALTANTE'")) {
                        ps.setInt(1, idPersonal);
                        ps.executeUpdate();
                    }
                } else {
                    try (PreparedStatement ps = con.prepareStatement(
                            "DELETE FROM programacion_turno WHERE id_personal = ? AND id_servicio = ? AND YEAR(fecha) = ? AND MONTH(fecha) = ?")) {
                        ps.setInt(1, idPersonal);
                        ps.setInt(2, idServicio);
                        ps.setInt(3, anio);
                        ps.setInt(4, mes);
                        ps.executeUpdate();
                    }
                    try (PreparedStatement ps = con.prepareStatement("UPDATE personal SET id_servicio = ? WHERE id_personal = ? AND id_servicio = ?")) {
                        ps.setInt(1, SERVICIO_POOL);
                        ps.setInt(2, idPersonal);
                        ps.setInt(3, idServicio);
                        ps.executeUpdate();
                    }
                }
                con.commit();
            } catch (Exception ex) {
                con.rollback();
                throw ex;
            }
            return null;
        } catch (Exception e) {
            System.err.println("Error en TurnoDAO.quitarPersonal: " + e.getMessage());
            return "No se pudo quitar al personal. Intente nuevamente.";
        }
    }

    /** Crea una plaza faltante numerada (p. ej. "TECNICA/O EN ENFERMERIA 03"). tipo = TECNICO | LICENCIADO. */
    public String agregarFaltante(int idServicio, String tipo) {
        boolean tecnico = "TECNICO".equalsIgnoreCase(tipo);
        String cargo = tecnico ? "TECNICA/O EN ENFERMERIA" : "ENFERMERA/O";
        String letra = tecnico ? "T" : "L";
        try (Connection con = abrir()) {
            int max = 0;
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT nombres FROM personal WHERE id_servicio = ? AND regimen = 'FALTANTE' AND cargo = ?")) {
                ps.setInt(1, idServicio);
                ps.setString(2, cargo);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        try {
                            max = Math.max(max, Integer.parseInt(rs.getString("nombres").trim()));
                        } catch (NumberFormatException ignored) {
                            // se ignora un nombre no numerico
                        }
                    }
                }
            }

            int siguiente = max + 1;
            String dni;
            while (true) {
                dni = String.format("F%d%s%02d", idServicio, letra, siguiente);
                try (PreparedStatement ps = con.prepareStatement("SELECT 1 FROM personal WHERE dni = ?")) {
                    ps.setString(1, dni);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            break;
                        }
                    }
                }
                siguiente++;
            }

            String insert = "INSERT INTO personal (dni, nombres, apellidos, grupo_ocupacional, regimen, id_servicio, estado_registro, cargo) "
                          + "VALUES (?, ?, ?, ?, 'FALTANTE', ?, 'APROBADO', ?)";
            try (PreparedStatement ps = con.prepareStatement(insert)) {
                ps.setString(1, dni);
                ps.setString(2, String.format("%02d", siguiente));
                ps.setString(3, cargo);
                ps.setString(4, tecnico ? "TECNICO" : "LICENCIADO");
                ps.setInt(5, idServicio);
                ps.setString(6, cargo);
                ps.executeUpdate();
            }
            return null;
        } catch (Exception e) {
            System.err.println("Error en TurnoDAO.agregarFaltante: " + e.getMessage());
            return "No se pudo agregar el faltante. Intente nuevamente.";
        }
    }

    // ------------------------------------------------------------------ Ficha de Control Personal

    public String obtenerSupervisoraDeServicio(int idServicio) {
        String sql = "SELECT CONCAT(apellidos, ', ', nombres) AS sup "
                   + "FROM personal "
                   + "WHERE id_servicio = ? AND estado_registro = 'APROBADO' "
                   + "  AND (cargo = 'SUPERVISORA I' OR nivel_rol = 'SUPERVISORA I') "
                   + "LIMIT 1";
        try (Connection con = abrir(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idServicio);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next() && rs.getString("sup") != null) {
                    return rs.getString("sup").toUpperCase();
                }
            }
        } catch (Exception e) {
            System.err.println("Error en TurnoDAO.obtenerSupervisoraDeServicio: " + e.getMessage());
        }
        return "POR ASIGNAR";
    }

    /**
     * Obtiene los turnos programados de un colaborador especifico para un mes y a\u00f1o,
     * con fecha programada, servicio, codigo de turno, hora de ingreso y hora de salida.
     */
    public List<Map<String, Object>> obtenerTurnosFichaControlPersonal(int idPersonal, int anio, int mes) {
        List<Map<String, Object>> lista = new ArrayList<>();
        String sql = "SELECT pt.fecha, DAY(pt.fecha) AS dia_mes, "
                   + "       DATE_FORMAT(pt.fecha, '%d/%m/%Y') AS fecha_fmt, "
                   + "       pt.codigo_turno, pt.tipo_guardia, pt.horas, "
                   + "       COALESCE(s.nombre, 'ENFERMERIA') AS nombre_servicio, "
                   + "       COALESCE(mt.descripcion, CONCAT('Turno ', pt.codigo_turno)) AS descripcion_turno, "
                   + "       COALESCE(TIME_FORMAT(mt.hora_inicio, '%H:%i'), 'NO APLICA') AS hora_ingreso, "
                   + "       COALESCE(TIME_FORMAT(mt.hora_fin, '%H:%i'), 'NO APLICA') AS hora_salida, "
                   + "       COALESCE(mt.color_badge, '#0284c7') AS color_badge "
                   + "FROM programacion_turno pt "
                   + "LEFT JOIN servicio s ON s.id_servicio = pt.id_servicio "
                   + "LEFT JOIN matriz_turno mt ON mt.codigo = pt.codigo_turno "
                   + "WHERE pt.id_personal = ? AND YEAR(pt.fecha) = ? AND MONTH(pt.fecha) = ? "
                   + "ORDER BY pt.fecha ASC";
        String[] diasSemana = {"", "LUNES", "MARTES", "MIERCOLES", "JUEVES", "VIERNES", "SABADO", "DOMINGO"};
        try (Connection con = abrir(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPersonal);
            ps.setInt(2, anio);
            ps.setInt(3, mes);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> m = new LinkedHashMap<>();
                    String fechaIso = rs.getString("fecha");
                    int diaMes = rs.getInt("dia_mes");
                    String nomDia = "";
                    try {
                        int dow = java.time.LocalDate.parse(fechaIso).getDayOfWeek().getValue();
                        nomDia = diasSemana[dow];
                    } catch (Exception ignored) {}
                    m.put("fecha", fechaIso);
                    m.put("diaMes", diaMes);
                    m.put("nombreDia", nomDia);
                    m.put("fechaFormateada", rs.getString("fecha_fmt"));
                    m.put("codigoTurno", rs.getString("codigo_turno"));
                    m.put("descripcionTurno", rs.getString("descripcion_turno"));
                    m.put("horaIngreso", rs.getString("hora_ingreso"));
                    m.put("horaSalida", rs.getString("hora_salida"));
                    m.put("tipoGuardia", rs.getString("tipo_guardia"));
                    m.put("horas", rs.getDouble("horas"));
                    m.put("nombreServicio", rs.getString("nombre_servicio"));
                    m.put("colorBadge", rs.getString("color_badge"));
                    lista.add(m);
                }
            }
        } catch (Exception e) {
            System.err.println("Error en TurnoDAO.obtenerTurnosFichaControlPersonal: " + e.getMessage());
        }
        return lista;
    }
}
