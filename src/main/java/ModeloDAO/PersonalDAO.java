package ModeloDAO;

import Config.Conexion;
import Interfaces.CRUD;
import Modelo.Personal;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import org.apache.commons.lang3.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import util.CatalogoInenUtil;

/**
 * DAO de Gestion de Personal del Departamento de Enfermeria - INEN.
 * Aplica patrones DAO, interfaz CRUD, PreparedStatement (JDBC) y auditoria con Logback.
 */
public class PersonalDAO implements CRUD {

    private static final Logger LOG = LoggerFactory.getLogger(PersonalDAO.class);
    private final Conexion cn = new Conexion();

    /**
     * Registra un evento de auditoria en Logback (SLF4J) y en la tabla auditoria_seguridad.
     */
    public void registrarAuditoria(String usuarioActor, String modulo, String accion, String detalle, String nivel) {
        String lvl = StringUtils.defaultIfBlank(nivel, "INFO").toUpperCase();
        if ("ERROR".equals(lvl)) {
            LOG.error("AUDITORIA usuario={} modulo={} accion={} detalle={}", usuarioActor, modulo, accion, detalle);
        } else if ("WARN".equals(lvl)) {
            LOG.warn("AUDITORIA usuario={} modulo={} accion={} detalle={}", usuarioActor, modulo, accion, detalle);
        } else {
            LOG.info("AUDITORIA usuario={} modulo={} accion={} detalle={}", usuarioActor, modulo, accion, detalle);
        }

        String sql = "INSERT INTO auditoria_seguridad (usuario_actor, modulo, accion, detalle, nivel_seguridad) VALUES (?, ?, ?, ?, ?)";
        try (Connection con = cn.getConnection();
             PreparedStatement ps = (con != null) ? con.prepareStatement(sql) : null) {
            if (ps != null) {
                ps.setString(1, StringUtils.defaultIfBlank(usuarioActor, "ANONIMO"));
                ps.setString(2, StringUtils.defaultIfBlank(modulo, "PERSONAL"));
                ps.setString(3, StringUtils.defaultIfBlank(accion, "OPERACION"));
                ps.setString(4, StringUtils.abbreviate(StringUtils.defaultIfBlank(detalle, "-"), 490));
                ps.setString(5, lvl);
                ps.executeUpdate();
            }
        } catch (Exception e) {
            LOG.warn("No se pudo guardar auditoria en tabla auditoria_seguridad: {}", e.getMessage());
        }
    }

    private void verificarColumnasCompletas(Connection con) {
        String[] alters = {
            "ALTER TABLE personal ADD COLUMN universidad_instituto VARCHAR(180) DEFAULT 'NO APLICA'",
            "ALTER TABLE personal ADD COLUMN tramite_cep_esp1 VARCHAR(120) DEFAULT 'NO APLICA'",
            "ALTER TABLE personal ADD COLUMN ciclo_especialidad2 VARCHAR(20) DEFAULT NULL",
            "ALTER TABLE personal ADD COLUMN tramite_cep_esp2 VARCHAR(120) DEFAULT 'NO APLICA'",
            "ALTER TABLE personal ADD COLUMN idiomas VARCHAR(255) DEFAULT 'NINGUNO'",
            "ALTER TABLE personal ADD COLUMN estado_civil VARCHAR(40) DEFAULT 'POR COMPLETAR'",
            "ALTER TABLE personal ADD COLUMN numero_hijos INT DEFAULT 0",
            "ALTER TABLE personal ADD COLUMN talla_chaqueta VARCHAR(15) DEFAULT 'POR COMPLETAR'",
            "ALTER TABLE personal ADD COLUMN talla_pantalon VARCHAR(15) DEFAULT 'POR COMPLETAR'",
            "ALTER TABLE personal ADD COLUMN es_personal_riesgo VARCHAR(5) DEFAULT 'NO'",
            "ALTER TABLE personal ADD COLUMN diagnostico_comorbilidad VARCHAR(255) DEFAULT 'NINGUNO'",
            "ALTER TABLE personal ADD COLUMN tiene_locker VARCHAR(5) DEFAULT 'NO'",
            "ALTER TABLE personal ADD COLUMN numero_locker VARCHAR(30) DEFAULT 'NINGUNO'",
            "ALTER TABLE personal ADD COLUMN condicion_locker VARCHAR(40) DEFAULT 'NO APLICA'",
            "ALTER TABLE personal ADD COLUMN ubicacion_locker VARCHAR(150) DEFAULT 'NO APLICA'",
            "ALTER TABLE personal ADD COLUMN nivel_rol VARCHAR(50) DEFAULT 'LICENCIADO'",
            "ALTER TABLE personal ADD COLUMN comentarios_entrevista TEXT DEFAULT NULL",
            "ALTER TABLE personal ADD COLUMN datos_adicionales_completos TINYINT(1) DEFAULT 0",
            "ALTER TABLE personal ADD COLUMN numero_convocatoria VARCHAR(100) DEFAULT 'SIN ESPECIFICAR'",
            "ALTER TABLE personal ADD COLUMN remuneracion_mensual DECIMAL(10,2) DEFAULT 0.00",
            "ALTER TABLE personal MODIFY COLUMN estado_registro ENUM('PENDIENTE','REVISADO','APROBADO','OBSERVADO','RECHAZADO') NOT NULL DEFAULT 'PENDIENTE'",
            "ALTER TABLE usuario ADD COLUMN password_inicial_ref VARCHAR(60) DEFAULT NULL",
            "ALTER TABLE usuario MODIFY COLUMN rol VARCHAR(50) NOT NULL DEFAULT 'TECNICO'",
            "ALTER TABLE usuario MODIFY COLUMN estado_cuenta VARCHAR(30) NOT NULL DEFAULT 'PENDIENTE'",
            "UPDATE personal SET estado_registro = 'PENDIENTE' WHERE estado_registro = 'OBSERVADO'",
            "UPDATE personal SET carrera = REPLACE(carrera, '??', '?') WHERE carrera LIKE '%??%'",
            "UPDATE personal SET carrera = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(carrera, 'INGENIER?A', 'INGENIERIA'), 'INFORM?TICA', 'INFORMATICA'), 'ENFERMER?A', 'ENFERMERIA'), 'ADMINISTRACI?N', 'ADMINISTRACION'), 'T?CNICA', 'TECNICA'), 'T?CNICO', 'TECNICO') WHERE carrera LIKE '%?%'",
            "UPDATE personal SET grado_academico = REPLACE(grado_academico, '??', '?') WHERE grado_academico LIKE '%??%'",
            "UPDATE personal SET grado_academico = REPLACE(REPLACE(REPLACE(grado_academico, 'ENFERMER?A', 'ENFERMERIA'), 'T?CNICA', 'TECNICA'), 'T?CNICO', 'TECNICO') WHERE grado_academico LIKE '%?%'"
        };
        for (String sql : alters) {
            try (Statement st = con.createStatement()) {
                st.executeUpdate(sql);
            } catch (SQLException ignored) {
                // La columna ya existe
            }
        }
    }

    private Personal mapearPersonal(ResultSet rs) throws SQLException {
        Personal p = new Personal();
        p.setIdPersonal(rs.getInt("id_personal"));
        p.setDni(rs.getString("dni"));
        p.setNombres(CatalogoInenUtil.sanitizarMayusculas(rs.getString("nombres"), ""));
        p.setApellidos(CatalogoInenUtil.sanitizarMayusculas(rs.getString("apellidos"), ""));

        String cargoDb = CatalogoInenUtil.sanitizarMayusculas(getColString(rs, "cargo", "ENFERMERA/O"), "ENFERMERA/O");
        p.setCargo(cargoDb);

        String grupoDb = CatalogoInenUtil.determinarGrupoOcupacional(cargoDb);
        p.setGrupoOcupacional(grupoDb);

        p.setRegimen(getColString(rs, "regimen", "CAS REGULAR"));
        p.setIdServicio(rs.getInt("id_servicio"));
        p.setNombreServicio(getColString(rs, "nombre_servicio", "ENFERMERIA"));
        p.setEstadoValidacion(getColString(rs, "estado_registro", "PENDIENTE"));

        String rolLeido = getColString(rs, "rol_usuario", getColString(rs, "nivel_rol", grupoDb));
        if ("PERSONAL".equalsIgnoreCase(rolLeido) || rolLeido.isEmpty()) {
            rolLeido = grupoDb;
        }
        p.setRolSistema(rolLeido.toUpperCase());
        p.setNombreUsuario(getColString(rs, "nombre_usuario", ""));

        p.setTipoDocumento(getColString(rs, "tipo_documento", "DNI"));
        p.setSexo(getColString(rs, "sexo", "FEMENINO"));
        p.setFechaNacimiento(getColString(rs, "fecha_nacimiento", ""));
        p.setCelularPersonal(getColString(rs, "celular_personal", ""));
        p.setCelularEmergencia(getColString(rs, "celular_emergencia", ""));
        p.setCelularInstitucional(getColString(rs, "celular_institucional", "NO TIENE"));
        p.setCorreo(getColString(rs, "correo", ""));
        p.setDireccion(getColString(rs, "direccion", ""));
        p.setDistrito(getColString(rs, "distrito", "SURQUILLO"));
        p.setCodigoMarcaje(getColString(rs, "codigo_marcaje", "0000"));
        p.setFechaInicioLaboral(getColString(rs, "fecha_inicio_laboral", ""));
        p.setLaboroAnteriormente(getColString(rs, "laboro_anteriormente", "NO"));
        p.setServicioAnterior(getColString(rs, "servicio_anterior", "PERSONAL NUEVO"));

        p.setGradoAcademico(getColString(rs, "grado_academico", "LICENCIADO"));
        p.setCarrera(getColString(rs, "carrera", "ENFERMERIA"));
        p.setUniversidadInstituto(getColString(rs, "universidad_instituto", "NO APLICA"));

        p.setTieneEspecialidad(getColString(rs, "tiene_especialidad", "NO"));
        p.setEspecialidad1(getColString(rs, "especialidad1", ""));
        p.setEstadoEspecialidad1(getColString(rs, "estado_especialidad1", "NINGUNO"));
        p.setCicloEspecialidad1(getColString(rs, "ciclo_especialidad1", ""));
        p.setRneEspecialidad1(getColString(rs, "rne_especialidad1", ""));
        p.setTramiteCepEsp1(getColString(rs, "tramite_cep_esp1", "NO APLICA"));

        p.setTieneEspecialidad2(getColString(rs, "tiene_especialidad2", "NO"));
        p.setEspecialidad2(getColString(rs, "especialidad2", ""));
        p.setEstadoEspecialidad2(getColString(rs, "estado_especialidad2", "NINGUNO"));
        p.setCicloEspecialidad2(getColString(rs, "ciclo_especialidad2", ""));
        p.setRneEspecialidad2(getColString(rs, "rne_especialidad2", ""));
        p.setTramiteCepEsp2(getColString(rs, "tramite_cep_esp2", "NO APLICA"));

        p.setTieneMaestria(getColString(rs, "tiene_maestria", "NO"));
        p.setMencionMaestria(getColString(rs, "mencion_maestria", "NINGUNA"));
        p.setEstadoMaestria(getColString(rs, "estado_maestria", "NINGUNO"));
        p.setTieneDoctorado(getColString(rs, "tiene_doctorado", "NO"));
        p.setMencionDoctorado(getColString(rs, "mencion_doctorado", "NINGUNA"));
        p.setEstadoDoctorado(getColString(rs, "estado_doctorado", "NINGUNO"));
        p.setIdiomas(getColString(rs, "idiomas", "NINGUNO"));

        String cepNormalizado = CatalogoInenUtil.normalizarColegiaturaCep(grupoDb, getColString(rs, "colegiatura_cep", "0000"));
        p.setColegiaturaCep(cepNormalizado);
        String vigenciaIso = getColString(rs, "vigencia_habilitacion", "");
        p.setVigenciaHabilitacion(vigenciaIso);

        // Calculo dinamico en tiempo real del estado de habilitacion CEP (HABIL / POR VENCER / NO HABIL / NO APLICA)
        if ("LICENCIADO".equalsIgnoreCase(grupoDb)) {
            if (CatalogoInenUtil.noVacio(vigenciaIso)) {
                p.setEstadoHabilitacion(CatalogoInenUtil.calcularEstadoHabilitacionCep(grupoDb, vigenciaIso));
            } else {
                p.setEstadoHabilitacion(getColString(rs, "estado_habilitacion", "HABIL"));
            }
        } else {
            p.setEstadoHabilitacion("NO APLICA");
        }

        p.setFotoPerfil(getColString(rs, "foto_perfil", "default_nurse.png"));
        p.setArchivoSunedu(getColString(rs, "archivo_sunedu", "constancia_sunedu.pdf"));
        p.setArchivoHabilitacion(getColString(rs, "archivo_habilitacion", "constancia_cep.pdf"));
        p.setArchivoDni(getColString(rs, "archivo_dni", "documento_identidad.pdf"));

        // Campos complementarios de Mi Ficha (Bienestar, Salud Ocupacional INEN y Locker)
        p.setEstadoCivil(getColString(rs, "estado_civil", "POR COMPLETAR"));
        p.setNumeroHijos(getColInt(rs, "numero_hijos", 0));
        p.setTallaChaqueta(getColString(rs, "talla_chaqueta", "POR COMPLETAR"));
        p.setTallaPantalon(getColString(rs, "talla_pantalon", "POR COMPLETAR"));
        p.setEsPersonalRiesgo(getColString(rs, "es_personal_riesgo", "NO"));
        p.setDiagnosticoComorbilidad(getColString(rs, "diagnostico_comorbilidad", "NINGUNO"));
        p.setTieneLocker(getColString(rs, "tiene_locker", "NO"));
        p.setNumeroLocker(getColString(rs, "numero_locker", "NINGUNO"));
        p.setCondicionLocker(getColString(rs, "condicion_locker", "NO APLICA"));
        p.setUbicacionLocker(getColString(rs, "ubicacion_locker", "NO APLICA"));
        p.setComentariosEntrevista(getColString(rs, "comentarios_entrevista", ""));
        p.setDatosAdicionalesCompletos(getColInt(rs, "datos_adicionales_completos", 0));
        p.setNumeroConvocatoria(getColString(rs, "numero_convocatoria", "SIN ESPECIFICAR"));
        double sueldoBd = getColDouble(rs, "remuneracion_mensual", 0.0);
        p.calcularYAsignarRemuneracion(sueldoBd);

        return p;
    }

    private double getColDouble(ResultSet rs, String col, double def) {
        try {
            double v = rs.getDouble(col);
            return rs.wasNull() ? def : v;
        } catch (SQLException e) {
            return def;
        }
    }

    private String getColString(ResultSet rs, String col, String def) {
        try {
            String val = rs.getString(col);
            if (val != null && !val.trim().isEmpty()) {
                return CatalogoInenUtil.limpiarCaracteresCorruptos(val.trim());
            }
            return def;
        } catch (SQLException e) {
            return def;
        }
    }

    private int getColInt(ResultSet rs, String col, int def) {
        try {
            return rs.getInt(col);
        } catch (SQLException e) {
            return def;
        }
    }

    private void setFechaSegura(PreparedStatement ps, int idx, String fechaStr) throws SQLException {
        if (CatalogoInenUtil.noVacio(fechaStr)) {
            try {
                ps.setDate(idx, Date.valueOf(fechaStr.trim()));
                return;
            } catch (IllegalArgumentException ignored) {
            }
        }
        ps.setNull(idx, Types.DATE);
    }

    @Override
    public List<Personal> listar() {
        return listarAprobados(null);
    }

    public List<Personal> listarAprobados(String filtroBusqueda) {
        List<Personal> lista = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
            "SELECT p.*, s.nombre AS nombre_servicio, u.rol AS rol_usuario, u.nombre_usuario FROM personal p " +
            "LEFT JOIN servicio s ON p.id_servicio = s.id_servicio " +
            "LEFT JOIN usuario u ON u.id_personal = p.id_personal " +
            "WHERE p.estado_registro = 'APROBADO' " +
            "AND p.regimen <> 'FALTANTE' "
        );

        boolean tieneFiltro = CatalogoInenUtil.noVacio(filtroBusqueda);
        if (tieneFiltro) {
            sql.append("AND (p.dni LIKE ? OR p.nombres LIKE ? OR p.apellidos LIKE ? ")
               .append("OR CONCAT(p.apellidos, ' ', p.nombres) LIKE ? ")
               .append("OR p.cargo LIKE ? OR p.grupo_ocupacional LIKE ? OR p.regimen LIKE ? ")
               .append("OR p.colegiatura_cep LIKE ? OR p.especialidad1 LIKE ? OR p.idiomas LIKE ? ")
               .append("OR u.rol LIKE ? OR s.nombre LIKE ?) ");
        }
        sql.append("ORDER BY p.apellidos ASC, p.nombres ASC");

        try (Connection con = cn.getConnection()) {
            if (con == null) return lista;
            verificarColumnasCompletas(con);
            try (PreparedStatement ps = con.prepareStatement(sql.toString())) {
                if (tieneFiltro) {
                    String patron = "%" + filtroBusqueda.trim() + "%";
                    for (int i = 1; i <= 12; i++) {
                        ps.setString(i, patron);
                    }
                }
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        lista.add(mapearPersonal(rs));
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("Error al listar personal aprobado:  " + e.getMessage());
        }
        return lista;
    }

    public List<Personal> listarPendientes() {
        List<Personal> lista = new ArrayList<>();
        String sql = "SELECT p.*, s.nombre AS nombre_servicio, u.rol AS rol_usuario, u.nombre_usuario FROM personal p " +
                     "LEFT JOIN servicio s ON p.id_servicio = s.id_servicio " +
                     "LEFT JOIN usuario u ON u.id_personal = p.id_personal " +
                     "WHERE p.estado_registro IN ('PENDIENTE', 'REVISADO', 'OBSERVADO') " +
                     "ORDER BY p.id_personal DESC";
        try (Connection con = cn.getConnection()) {
            if (con == null) return lista;
            verificarColumnasCompletas(con);
            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapearPersonal(rs));
                }
            }
        } catch (Exception e) {
            System.err.println("Error al listar personal pendiente:  " + e.getMessage());
        }
        return lista;
    }

    @Override
    public Personal list(int id) {
        String sql = "SELECT p.*, s.nombre AS nombre_servicio, u.rol AS rol_usuario, u.nombre_usuario FROM personal p " +
                     "LEFT JOIN servicio s ON p.id_servicio = s.id_servicio " +
                     "LEFT JOIN usuario u ON u.id_personal = p.id_personal " +
                     "WHERE p.id_personal = ?";
        try (Connection con = cn.getConnection()) {
            if (con == null) return null;
            verificarColumnasCompletas(con);
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, id);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        return mapearPersonal(rs);
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("Error al buscar personal por ID :  " + id + " - " + e.getMessage());
        }
        return null;
    }

    public Personal buscarPorDni(String dni) {
        if (dni == null || dni.trim().isEmpty()) return null;
        String sql = "SELECT p.*, s.nombre AS nombre_servicio, u.rol AS rol_usuario, u.nombre_usuario FROM personal p " +
                     "LEFT JOIN servicio s ON p.id_servicio = s.id_servicio " +
                     "LEFT JOIN usuario u ON u.id_personal = p.id_personal " +
                     "WHERE p.dni = ?";
        try (Connection con = cn.getConnection()) {
            if (con == null) return null;
            verificarColumnasCompletas(con);
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, dni.trim());
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        return mapearPersonal(rs);
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("Error al buscar personal por DNI :  " + dni + " - " + e.getMessage());
        }
        return null;
    }

    @Override
    public boolean add(Personal per) {
        String userProv = generarUsuarioInstitucional(per.getNombres(), per.getApellidos(), per.getDni());
        return registrarPersonalYUsuario(per, userProv, per.getDni());
    }

    public boolean registrarPersonalYUsuario(Personal p, String nombreUsuario, String passwordPlano) {
        Connection con = null;
        PreparedStatement psPersonal = null;
        PreparedStatement psUsuario = null;
        ResultSet rsKeys = null;

        String sqlPersonal = "INSERT INTO personal (" +
                "dni, nombres, apellidos, grupo_ocupacional, regimen, id_servicio, estado_registro, " +
                "tipo_documento, sexo, fecha_nacimiento, celular_personal, celular_emergencia, celular_institucional, " +
                "correo, direccion, distrito, codigo_marcaje, cargo, fecha_inicio_laboral, laboro_anteriormente, servicio_anterior, " +
                "grado_academico, carrera, universidad_instituto, colegiatura_cep, estado_habilitacion, vigencia_habilitacion, " +
                "tiene_especialidad, especialidad1, estado_especialidad1, ciclo_especialidad1, rne_especialidad1, tramite_cep_esp1, " +
                "tiene_especialidad2, especialidad2, estado_especialidad2, ciclo_especialidad2, rne_especialidad2, tramite_cep_esp2, " +
                "tiene_maestria, mencion_maestria, estado_maestria, tiene_doctorado, mencion_doctorado, estado_doctorado, idiomas, " +
                "foto_perfil, archivo_sunedu, archivo_habilitacion, archivo_dni, nivel_rol, " +
                "estado_civil, numero_hijos, talla_chaqueta, talla_pantalon, es_personal_riesgo, diagnostico_comorbilidad, " +
                "tiene_locker, numero_locker, condicion_locker, ubicacion_locker, datos_adicionales_completos, " +
                "numero_convocatoria, remuneracion_mensual" +
                ") VALUES (?, ?, ?, ?, ?, ?, 'PENDIENTE', ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        String sqlUpdatePersonal = "UPDATE personal SET " +
                "nombres = ?, apellidos = ?, grupo_ocupacional = ?, regimen = ?, id_servicio = ?, estado_registro = 'PENDIENTE', " +
                "tipo_documento = ?, sexo = ?, fecha_nacimiento = ?, celular_personal = ?, celular_emergencia = ?, celular_institucional = ?, " +
                "correo = ?, direccion = ?, distrito = ?, codigo_marcaje = ?, cargo = ?, fecha_inicio_laboral = ?, laboro_anteriormente = ?, servicio_anterior = ?, " +
                "grado_academico = ?, carrera = ?, universidad_instituto = ?, colegiatura_cep = ?, estado_habilitacion = ?, vigencia_habilitacion = ?, " +
                "tiene_especialidad = ?, especialidad1 = ?, estado_especialidad1 = ?, ciclo_especialidad1 = ?, rne_especialidad1 = ?, tramite_cep_esp1 = ?, " +
                "tiene_especialidad2 = ?, especialidad2 = ?, estado_especialidad2 = ?, ciclo_especialidad2 = ?, rne_especialidad2 = ?, tramite_cep_esp2 = ?, " +
                "tiene_maestria = ?, mencion_maestria = ?, estado_maestria = ?, tiene_doctorado = ?, mencion_doctorado = ?, estado_doctorado = ?, idiomas = ?, " +
                "foto_perfil = ?, archivo_sunedu = ?, archivo_habilitacion = ?, archivo_dni = ?, nivel_rol = ?, " +
                "estado_civil = ?, numero_hijos = ?, talla_chaqueta = ?, talla_pantalon = ?, es_personal_riesgo = ?, diagnostico_comorbilidad = ?, " +
                "tiene_locker = ?, numero_locker = ?, condicion_locker = ?, ubicacion_locker = ?, datos_adicionales_completos = ?, " +
                "numero_convocatoria = ?, remuneracion_mensual = ? " +
                "WHERE id_personal = ?";

        String sqlUsuario = "INSERT INTO usuario (id_personal, nombre_usuario, password_hash, password_inicial_ref, rol, estado_cuenta) " +
                            "VALUES (?, ?, ?, ?, ?, 'PENDIENTE')";

        String rolInicial = "LICENCIADO";
        if ("ADMINISTRATIVO".equalsIgnoreCase(p.getGrupoOcupacional())) {
            rolInicial = "ADMINISTRATIVO";
        } else if ("TECNICO".equalsIgnoreCase(p.getGrupoOcupacional())) {
            rolInicial = "TECNICO";
        }

        try {
            con = cn.getConnection();
            if (con == null) return false;
            verificarColumnasCompletas(con);
            con.setAutoCommit(false);

            int idGenerado = 0;
            boolean yaExiste = false;

            // Verificar si el DNI ya esta registrado en el sistema para actualizar su expediente
            try (PreparedStatement psCheck = con.prepareStatement(
                    "SELECT id_personal, foto_perfil, archivo_sunedu, archivo_habilitacion FROM personal WHERE dni = ?")) {
                psCheck.setString(1, p.getDni());
                try (ResultSet rsCheck = psCheck.executeQuery()) {
                    if (rsCheck.next()) {
                        yaExiste = true;
                        idGenerado = rsCheck.getInt("id_personal");

                        // Si no vino archivo nuevo en esta solicitud, conservar el existente previo
                        String fotoPrev = rsCheck.getString("foto_perfil");
                        if ((p.getFotoPerfil() == null || "default_nurse.png".equalsIgnoreCase(p.getFotoPerfil()))
                                && fotoPrev != null && !"default_nurse.png".equalsIgnoreCase(fotoPrev)) {
                            p.setFotoPerfil(fotoPrev);
                        }
                        String sunPrev = rsCheck.getString("archivo_sunedu");
                        if ((p.getArchivoSunedu() == null || "constancia_sunedu.pdf".equalsIgnoreCase(p.getArchivoSunedu()))
                                && sunPrev != null && !"constancia_sunedu.pdf".equalsIgnoreCase(sunPrev)) {
                            p.setArchivoSunedu(sunPrev);
                        }
                        String habPrev = rsCheck.getString("archivo_habilitacion");
                        if ((p.getArchivoHabilitacion() == null || "constancia_cep.pdf".equalsIgnoreCase(p.getArchivoHabilitacion()))
                                && habPrev != null && !"constancia_cep.pdf".equalsIgnoreCase(habPrev)) {
                            p.setArchivoHabilitacion(habPrev);
                        }
                    }
                }
            }

            if (yaExiste) {
                // Actualizacion del expediente existente para que pase inmediatamente a PENDIENTE
                psPersonal = con.prepareStatement(sqlUpdatePersonal);
                psPersonal.setString(1, p.getNombres());
                psPersonal.setString(2, p.getApellidos());
                psPersonal.setString(3, p.getGrupoOcupacional());
                psPersonal.setString(4, p.getRegimen());
                psPersonal.setInt(5, p.getIdServicio() > 0 ? p.getIdServicio() : 1);
                psPersonal.setString(6, p.getTipoDocumento());
                psPersonal.setString(7, p.getSexo());
                setFechaSegura(psPersonal, 8, p.getFechaNacimiento());
                psPersonal.setString(9, p.getCelularPersonal());
                psPersonal.setString(10, p.getCelularEmergencia());
                psPersonal.setString(11, p.getCelularInstitucional());
                psPersonal.setString(12, p.getCorreo());
                psPersonal.setString(13, p.getDireccion());
                psPersonal.setString(14, p.getDistrito());
                psPersonal.setString(15, p.getCodigoMarcaje());
                psPersonal.setString(16, p.getCargo());
                setFechaSegura(psPersonal, 17, p.getFechaInicioLaboral());
                psPersonal.setString(18, p.getLaboroAnteriormente());
                psPersonal.setString(19, p.getServicioAnterior());
                psPersonal.setString(20, p.getGradoAcademico());
                psPersonal.setString(21, p.getCarrera());
                psPersonal.setString(22, p.getUniversidadInstituto());
                psPersonal.setString(23, p.getColegiaturaCep());
                psPersonal.setString(24, p.getEstadoHabilitacion());
                setFechaSegura(psPersonal, 25, p.getVigenciaHabilitacion());
                psPersonal.setString(26, p.getTieneEspecialidad());
                psPersonal.setString(27, p.getEspecialidad1());
                psPersonal.setString(28, p.getEstadoEspecialidad1());
                psPersonal.setString(29, p.getCicloEspecialidad1());
                psPersonal.setString(30, p.getRneEspecialidad1());
                psPersonal.setString(31, p.getTramiteCepEsp1());
                psPersonal.setString(32, p.getTieneEspecialidad2());
                psPersonal.setString(33, p.getEspecialidad2());
                psPersonal.setString(34, p.getEstadoEspecialidad2());
                psPersonal.setString(35, p.getCicloEspecialidad2());
                psPersonal.setString(36, p.getRneEspecialidad2());
                psPersonal.setString(37, p.getTramiteCepEsp2());
                psPersonal.setString(38, p.getTieneMaestria());
                psPersonal.setString(39, p.getMencionMaestria());
                psPersonal.setString(40, p.getEstadoMaestria());
                psPersonal.setString(41, p.getTieneDoctorado());
                psPersonal.setString(42, p.getMencionDoctorado());
                psPersonal.setString(43, p.getEstadoDoctorado());
                psPersonal.setString(44, p.getIdiomas());
                psPersonal.setString(45, p.getFotoPerfil());
                psPersonal.setString(46, p.getArchivoSunedu());
                psPersonal.setString(47, p.getArchivoHabilitacion());
                psPersonal.setString(48, p.getArchivoDni());
                psPersonal.setString(49, rolInicial);
                psPersonal.setString(50, p.getEstadoCivil() != null ? p.getEstadoCivil() : "SOLTERO(A)");
                psPersonal.setInt(51, p.getNumeroHijos());
                psPersonal.setString(52, p.getTallaChaqueta() != null ? p.getTallaChaqueta() : "M");
                psPersonal.setString(53, p.getTallaPantalon() != null ? p.getTallaPantalon() : "30");
                psPersonal.setString(54, p.getEsPersonalRiesgo() != null ? p.getEsPersonalRiesgo() : "NO");
                psPersonal.setString(55, p.getDiagnosticoComorbilidad() != null ? p.getDiagnosticoComorbilidad() : "NINGUNO");
                psPersonal.setString(56, p.getTieneLocker() != null ? p.getTieneLocker() : "NO");
                psPersonal.setString(57, p.getNumeroLocker() != null ? p.getNumeroLocker() : "NINGUNO");
                psPersonal.setString(58, p.getCondicionLocker() != null ? p.getCondicionLocker() : "NO APLICA");
                psPersonal.setString(59, p.getUbicacionLocker() != null ? p.getUbicacionLocker() : "NO APLICA");
                psPersonal.setInt(60, 1); // datos_adicionales_completos = 1
                psPersonal.setString(61, CatalogoInenUtil.valorPorDefecto(p.getNumeroConvocatoria(), "SIN ESPECIFICAR"));
                psPersonal.setDouble(62, p.calcularYAsignarRemuneracion(p.getRemuneracionMensual()));
                psPersonal.setInt(63, idGenerado);
                psPersonal.executeUpdate();
                p.setIdPersonal(idGenerado);
            } else {
                psPersonal = con.prepareStatement(sqlPersonal, Statement.RETURN_GENERATED_KEYS);
                psPersonal.setString(1, p.getDni());
                psPersonal.setString(2, p.getNombres());
                psPersonal.setString(3, p.getApellidos());
                psPersonal.setString(4, p.getGrupoOcupacional());
                psPersonal.setString(5, p.getRegimen());
                psPersonal.setInt(6, p.getIdServicio() > 0 ? p.getIdServicio() : 1);
                psPersonal.setString(7, p.getTipoDocumento());
                psPersonal.setString(8, p.getSexo());
                setFechaSegura(psPersonal, 9, p.getFechaNacimiento());
                psPersonal.setString(10, p.getCelularPersonal());
                psPersonal.setString(11, p.getCelularEmergencia());
                psPersonal.setString(12, p.getCelularInstitucional());
                psPersonal.setString(13, p.getCorreo());
                psPersonal.setString(14, p.getDireccion());
                psPersonal.setString(15, p.getDistrito());
                psPersonal.setString(16, p.getCodigoMarcaje());
                psPersonal.setString(17, p.getCargo());
                setFechaSegura(psPersonal, 18, p.getFechaInicioLaboral());
                psPersonal.setString(19, p.getLaboroAnteriormente());
                psPersonal.setString(20, p.getServicioAnterior());
                psPersonal.setString(21, p.getGradoAcademico());
                psPersonal.setString(22, p.getCarrera());
                psPersonal.setString(23, p.getUniversidadInstituto());
                psPersonal.setString(24, p.getColegiaturaCep());
                psPersonal.setString(25, p.getEstadoHabilitacion());
                setFechaSegura(psPersonal, 26, p.getVigenciaHabilitacion());
                psPersonal.setString(27, p.getTieneEspecialidad());
                psPersonal.setString(28, p.getEspecialidad1());
                psPersonal.setString(29, p.getEstadoEspecialidad1());
                psPersonal.setString(30, p.getCicloEspecialidad1());
                psPersonal.setString(31, p.getRneEspecialidad1());
                psPersonal.setString(32, p.getTramiteCepEsp1());
                psPersonal.setString(33, p.getTieneEspecialidad2());
                psPersonal.setString(34, p.getEspecialidad2());
                psPersonal.setString(35, p.getEstadoEspecialidad2());
                psPersonal.setString(36, p.getCicloEspecialidad2());
                psPersonal.setString(37, p.getRneEspecialidad2());
                psPersonal.setString(38, p.getTramiteCepEsp2());
                psPersonal.setString(39, p.getTieneMaestria());
                psPersonal.setString(40, p.getMencionMaestria());
                psPersonal.setString(41, p.getEstadoMaestria());
                psPersonal.setString(42, p.getTieneDoctorado());
                psPersonal.setString(43, p.getMencionDoctorado());
                psPersonal.setString(44, p.getEstadoDoctorado());
                psPersonal.setString(45, p.getIdiomas());
                psPersonal.setString(46, p.getFotoPerfil());
                psPersonal.setString(47, p.getArchivoSunedu());
                psPersonal.setString(48, p.getArchivoHabilitacion());
                psPersonal.setString(49, p.getArchivoDni());
                psPersonal.setString(50, rolInicial);
                psPersonal.setString(51, p.getEstadoCivil() != null ? p.getEstadoCivil() : "SOLTERO(A)");
                psPersonal.setInt(52, p.getNumeroHijos());
                psPersonal.setString(53, p.getTallaChaqueta() != null ? p.getTallaChaqueta() : "M");
                psPersonal.setString(54, p.getTallaPantalon() != null ? p.getTallaPantalon() : "30");
                psPersonal.setString(55, p.getEsPersonalRiesgo() != null ? p.getEsPersonalRiesgo() : "NO");
                psPersonal.setString(56, p.getDiagnosticoComorbilidad() != null ? p.getDiagnosticoComorbilidad() : "NINGUNO");
                psPersonal.setString(57, p.getTieneLocker() != null ? p.getTieneLocker() : "NO");
                psPersonal.setString(58, p.getNumeroLocker() != null ? p.getNumeroLocker() : "NINGUNO");
                psPersonal.setString(59, p.getCondicionLocker() != null ? p.getCondicionLocker() : "NO APLICA");
                psPersonal.setString(60, p.getUbicacionLocker() != null ? p.getUbicacionLocker() : "NO APLICA");
                psPersonal.setInt(61, 1); // datos_adicionales_completos = 1
                psPersonal.setString(62, CatalogoInenUtil.valorPorDefecto(p.getNumeroConvocatoria(), "SIN ESPECIFICAR"));
                psPersonal.setDouble(63, p.calcularYAsignarRemuneracion(p.getRemuneracionMensual()));

                int filas = psPersonal.executeUpdate();
                if (filas == 0) {
                    con.rollback();
                    return false;
                }

                rsKeys = psPersonal.getGeneratedKeys();
                if (rsKeys.next()) {
                    idGenerado = rsKeys.getInt(1);
                    p.setIdPersonal(idGenerado);
                }
            }

            // Gestionar usuario institucional
            boolean tieneUsuario = false;
            try (PreparedStatement psUCheck = con.prepareStatement("SELECT id_usuario FROM usuario WHERE id_personal = ?")) {
                psUCheck.setInt(1, idGenerado);
                try (ResultSet rsU = psUCheck.executeQuery()) {
                    tieneUsuario = rsU.next();
                }
            }

            if (!tieneUsuario) {
                String usuarioUnico = asegurarUsuarioUnico(con, nombreUsuario);
                psUsuario = con.prepareStatement(sqlUsuario);
                psUsuario.setInt(1, idGenerado);
                psUsuario.setString(2, usuarioUnico);
                psUsuario.setString(3, sha256(passwordPlano));
                psUsuario.setString(4, passwordPlano);
                psUsuario.setString(5, rolInicial);
                psUsuario.executeUpdate();
            }

            con.commit();
            return true;
        } catch (Exception e) {
            if (con != null) {
                try { con.rollback(); } catch (SQLException ignored) {}
            }
            System.err.println("Error transaccional en registrarPersonalYUsuario (DNI=):  " + p.getDni() + " - " + e.getMessage());
            return false;
        } finally {
            try { if (rsKeys != null) rsKeys.close(); } catch (SQLException ignored) {}
            try { if (psUsuario != null) psUsuario.close(); } catch (SQLException ignored) {}
            try { if (psPersonal != null) psPersonal.close(); } catch (SQLException ignored) {}
            try { if (con != null) { con.setAutoCommit(true); con.close(); } } catch (SQLException ignored) {}
        }
    }

    /**
     * Autogestion de Habilitacion Profesional CEP (Mi Ficha / Mi Cuenta).
     * Permite al Licenciado en Enfermeria actualizar su fecha de vigencia y subir su nueva constancia PDF.
     */
    public boolean actualizarHabilitacionCep(int idPersonal, String colegiaturaCep, String vigenciaIso, String archivoPdf, String usuarioActor) {
        String cepLimpio = CatalogoInenUtil.normalizarColegiaturaCep("LICENCIADO", colegiaturaCep);
        String nuevoEstado = CatalogoInenUtil.calcularEstadoHabilitacionCep("LICENCIADO", vigenciaIso);

        StringBuilder sql = new StringBuilder(
            "UPDATE personal SET colegiatura_cep = ?, vigencia_habilitacion = ?, estado_habilitacion = ?"
        );
        boolean actualizaPdf = CatalogoInenUtil.noVacio(archivoPdf) && !"constancia_cep.pdf".equalsIgnoreCase(archivoPdf);
        if (actualizaPdf) {
            sql.append(", archivo_habilitacion = ?");
        }
        sql.append(" WHERE id_personal = ?");

        try (Connection con = cn.getConnection()) {
            if (con == null) return false;
            try (PreparedStatement ps = con.prepareStatement(sql.toString())) {
                ps.setString(1, cepLimpio);
                setFechaSegura(ps, 2, vigenciaIso);
                ps.setString(3, nuevoEstado);
                if (actualizaPdf) {
                    ps.setString(4, archivoPdf.trim());
                    ps.setInt(5, idPersonal);
                } else {
                    ps.setInt(4, idPersonal);
                }
                boolean ok = ps.executeUpdate() > 0;
                if (ok) {
                }
                return ok;
            }
        } catch (Exception e) {
            System.err.println("Error al actualizar habilitacion CEP para ID :  " + idPersonal + " - " + e.getMessage());
            return false;
        }
    }

    /**
     * Actualiza la Ficha Complementaria en "Mi Cuenta / Mi Ficha":
     * Datos Familiares, Tallas de Uniforme, Salud Ocupacional INEN (Riesgo/Comorbilidad), Locker y Contacto.
     */
    public boolean actualizarFichaComplementaria(Personal p, String usuarioActor) {
        String sql = "UPDATE personal SET " +
                "celular_personal=?, celular_emergencia=?, celular_institucional=?, correo=?, direccion=?, distrito=?, " +
                "idiomas=?, estado_civil=?, numero_hijos=?, talla_chaqueta=?, talla_pantalon=?, " +
                "es_personal_riesgo=?, diagnostico_comorbilidad=?, " +
                "tiene_locker=?, numero_locker=?, condicion_locker=?, ubicacion_locker=?, datos_adicionales_completos=1 " +
                "WHERE id_personal=?";
        try (Connection con = cn.getConnection()) {
            if (con == null) return false;
            verificarColumnasCompletas(con);
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, p.getCelularPersonal());
                ps.setString(2, p.getCelularEmergencia());
                ps.setString(3, p.getCelularInstitucional());
                ps.setString(4, p.getCorreo());
                ps.setString(5, p.getDireccion());
                ps.setString(6, p.getDistrito());
                ps.setString(7, p.getIdiomas());
                ps.setString(8, p.getEstadoCivil());
                ps.setInt(9, Math.max(0, p.getNumeroHijos()));
                ps.setString(10, p.getTallaChaqueta());
                ps.setString(11, p.getTallaPantalon());
                ps.setString(12, p.getEsPersonalRiesgo());
                ps.setString(13, p.getDiagnosticoComorbilidad());
                ps.setString(14, p.getTieneLocker());
                ps.setString(15, p.getNumeroLocker());
                ps.setString(16, p.getCondicionLocker());
                ps.setString(17, p.getUbicacionLocker());
                ps.setInt(18, p.getIdPersonal());

                boolean ok = ps.executeUpdate() > 0;
                if (ok) {
                }
                return ok;
            }
        } catch (Exception e) {
            System.err.println("Error al actualizar ficha complementaria ID :  " + p.getIdPersonal() + " - " + e.getMessage());
            return false;
        }
    }

    public boolean guardarDatosAdicionales(int idPersonal, String idiomas, String estadoCivil, int numHijos,
                                          String tallaChaqueta, String tallaPantalon, String esRiesgo,
                                          String diagnostico, String tieneLocker, String numLocker,
                                          String condLocker, String ubicLocker, String usuarioActor) {
        String sql = "UPDATE personal SET idiomas=?, estado_civil=?, numero_hijos=?, talla_chaqueta=?, " +
                     "talla_pantalon=?, es_personal_riesgo=?, diagnostico_comorbilidad=?, tiene_locker=?, " +
                     "numero_locker=?, condicion_locker=?, ubicacion_locker=?, datos_adicionales_completos=1 " +
                     "WHERE id_personal=?";
        try (Connection con = cn.getConnection()) {
            if (con == null) return false;
            verificarColumnasCompletas(con);
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, (idiomas != null && !idiomas.trim().isEmpty()) ? idiomas.trim() : "NINGUNO");
                ps.setString(2, (estadoCivil != null && !estadoCivil.trim().isEmpty()) ? estadoCivil.trim() : "SOLTERO(A)");
                ps.setInt(3, Math.max(0, numHijos));
                ps.setString(4, (tallaChaqueta != null && !tallaChaqueta.trim().isEmpty()) ? tallaChaqueta.trim() : "M");
                ps.setString(5, (tallaPantalon != null && !tallaPantalon.trim().isEmpty()) ? tallaPantalon.trim() : "30");
                ps.setString(6, (esRiesgo != null && !esRiesgo.trim().isEmpty()) ? esRiesgo.trim() : "NO");
                ps.setString(7, (diagnostico != null && !diagnostico.trim().isEmpty()) ? diagnostico.trim() : "NINGUNO");
                ps.setString(8, (tieneLocker != null && !tieneLocker.trim().isEmpty()) ? tieneLocker.trim() : "NO");
                ps.setString(9, (numLocker != null && !numLocker.trim().isEmpty()) ? numLocker.trim() : "NINGUNO");
                ps.setString(10, (condLocker != null && !condLocker.trim().isEmpty()) ? condLocker.trim() : "NO APLICA");
                ps.setString(11, (ubicLocker != null && !ubicLocker.trim().isEmpty()) ? ubicLocker.trim() : "NO APLICA");
                ps.setInt(12, idPersonal);

                boolean ok = ps.executeUpdate() > 0;
                if (ok) {
                }
                return ok;
            }
        } catch (Exception e) {
            System.err.println("Error al guardar datos adicionales de personal ID :  " + idPersonal + " - " + e.getMessage());
            return false;
        }
    }

    @Override
    public boolean edit(Personal p) {
        String sql = "UPDATE personal SET " +
                "celular_personal=?, celular_emergencia=?, celular_institucional=?, correo=?, direccion=?, distrito=?, " +
                "regimen=?, cargo=?, grupo_ocupacional=?, codigo_marcaje=?, grado_academico=?, carrera=?, universidad_instituto=?, " +
                "colegiatura_cep=?, estado_habilitacion=?, vigencia_habilitacion=?, " +
                "tiene_especialidad=?, especialidad1=?, estado_especialidad1=?, ciclo_especialidad1=?, rne_especialidad1=?, tramite_cep_esp1=?, " +
                "tiene_especialidad2=?, especialidad2=?, estado_especialidad2=?, ciclo_especialidad2=?, rne_especialidad2=?, tramite_cep_esp2=?, " +
                "tiene_maestria=?, mencion_maestria=?, estado_maestria=?, " +
                "tiene_doctorado=?, mencion_doctorado=?, estado_doctorado=?, idiomas=?, " +
                "foto_perfil=?, archivo_sunedu=?, archivo_habilitacion=? " +
                "WHERE id_personal=?";
        try (Connection con = cn.getConnection()) {
            if (con == null) return false;
            verificarColumnasCompletas(con);
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, p.getCelularPersonal());
                ps.setString(2, p.getCelularEmergencia());
                ps.setString(3, p.getCelularInstitucional());
                ps.setString(4, p.getCorreo());
                ps.setString(5, p.getDireccion());
                ps.setString(6, p.getDistrito());
                ps.setString(7, p.getRegimen());
                ps.setString(8, p.getCargo());
                ps.setString(9, p.getGrupoOcupacional());
                ps.setString(10, p.getCodigoMarcaje());
                ps.setString(11, p.getGradoAcademico());
                ps.setString(12, p.getCarrera());
                ps.setString(13, p.getUniversidadInstituto());
                ps.setString(14, p.getColegiaturaCep());
                ps.setString(15, p.getEstadoHabilitacion());
                setFechaSegura(ps, 16, p.getVigenciaHabilitacion());
                ps.setString(17, p.getTieneEspecialidad());
                ps.setString(18, p.getEspecialidad1());
                ps.setString(19, p.getEstadoEspecialidad1());
                ps.setString(20, p.getCicloEspecialidad1());
                ps.setString(21, p.getRneEspecialidad1());
                ps.setString(22, p.getTramiteCepEsp1());
                ps.setString(23, p.getTieneEspecialidad2());
                ps.setString(24, p.getEspecialidad2());
                ps.setString(25, p.getEstadoEspecialidad2());
                ps.setString(26, p.getCicloEspecialidad2());
                ps.setString(27, p.getRneEspecialidad2());
                ps.setString(28, p.getTramiteCepEsp2());
                ps.setString(29, p.getTieneMaestria());
                ps.setString(30, p.getMencionMaestria());
                ps.setString(31, p.getEstadoMaestria());
                ps.setString(32, p.getTieneDoctorado());
                ps.setString(33, p.getMencionDoctorado());
                ps.setString(34, p.getEstadoDoctorado());
                ps.setString(35, p.getIdiomas());
                ps.setString(36, p.getFotoPerfil());
                ps.setString(37, p.getArchivoSunedu());
                ps.setString(38, p.getArchivoHabilitacion());
                ps.setInt(39, p.getIdPersonal());
                return ps.executeUpdate() > 0;
            }
        } catch (Exception e) {
            System.err.println("Error al actualizar personal ID :  " + p.getIdPersonal() + " - " + e.getMessage());
            return false;
        }
    }

    public boolean actualizarEstadoValidacion(int idPersonal, String nuevoEstado) {
        return actualizarEstadoValidacion(idPersonal, nuevoEstado, null, null, null, null, null);
    }

    public boolean actualizarEstadoValidacion(int idPersonal, String nuevoEstado, Integer idServicioAsignado, String rolAsignado) {
        return actualizarEstadoValidacion(idPersonal, nuevoEstado, idServicioAsignado, rolAsignado, null, null, null);
    }

    public boolean actualizarEstadoValidacion(int idPersonal, String nuevoEstado, Integer idServicioAsignado, String rolAsignado, String comentariosEntrevista, String codigoMarcaje, String regimen) {
        Connection con = null;
        PreparedStatement psPer = null;
        PreparedStatement psUsu = null;

        String estadoCuentaUsu = "APROBADO".equalsIgnoreCase(nuevoEstado) ? "ACTIVA" : "RECHAZADO";

        try {
            con = cn.getConnection();
            if (con == null) return false;
            verificarColumnasCompletas(con);
            con.setAutoCommit(false);

            String rolFinal = rolAsignado;
            if (CatalogoInenUtil.esVacio(rolFinal)) {
                try (PreparedStatement psGet = con.prepareStatement("SELECT grupo_ocupacional, nivel_rol, cargo FROM personal WHERE id_personal = ?")) {
                    psGet.setInt(1, idPersonal);
                    try (ResultSet rsG = psGet.executeQuery()) {
                        if (rsG.next()) {
                            String c = rsG.getString("cargo");
                            if (c != null && c.toUpperCase().contains("ADMINISTRATIV")) {
                                rolFinal = "ADMINISTRATIVO";
                            } else {
                                rolFinal = "PERSONAL";
                            }
                        }
                    }
                }
            }
            if (CatalogoInenUtil.esVacio(rolFinal)) {
                rolFinal = "PERSONAL";
            }
            rolFinal = rolFinal.trim().toUpperCase();

            StringBuilder sb = new StringBuilder("UPDATE personal SET estado_registro = ?");
            List<Object> params = new ArrayList<>();
            params.add(nuevoEstado);

            if (idServicioAsignado != null && idServicioAsignado > 0) {
                sb.append(", id_servicio = ?");
                params.add(idServicioAsignado);
            }
            if (CatalogoInenUtil.noVacio(rolFinal)) {
                sb.append(", nivel_rol = ?");
                params.add(rolFinal);
            }
            if (comentariosEntrevista != null) {
                sb.append(", comentarios_entrevista = ?");
                params.add(comentariosEntrevista.trim());
            }
            if (CatalogoInenUtil.noVacio(codigoMarcaje)) {
                sb.append(", codigo_marcaje = ?");
                params.add(codigoMarcaje.trim());
            }
            if (CatalogoInenUtil.noVacio(regimen)) {
                sb.append(", regimen = ?");
                params.add(regimen.trim().toUpperCase());
            }
            sb.append(" WHERE id_personal = ?");
            params.add(idPersonal);

            psPer = con.prepareStatement(sb.toString());
            for (int i = 0; i < params.size(); i++) {
                psPer.setObject(i + 1, params.get(i));
            }
            psPer.executeUpdate();

            // Sincronizar tabla usuario
            try (PreparedStatement psChk = con.prepareStatement("SELECT id_usuario FROM usuario WHERE id_personal = ?")) {
                psChk.setInt(1, idPersonal);
                try (ResultSet rsChk = psChk.executeQuery()) {
                    if (rsChk.next()) {
                        psUsu = con.prepareStatement("UPDATE usuario SET estado_cuenta = ?, rol = ? WHERE id_personal = ?");
                        psUsu.setString(1, estadoCuentaUsu);
                        psUsu.setString(2, rolFinal);
                        psUsu.setInt(3, idPersonal);
                        psUsu.executeUpdate();
                    } else if ("APROBADO".equalsIgnoreCase(nuevoEstado)) {
                        Personal per = list(idPersonal);
                        String userGen = (per != null) ? generarUsuarioInstitucional(per.getNombres(), per.getApellidos(), per.getDni()) : ("USER" + idPersonal);
                        String passGen = (per != null) ? per.getDni() : "12345678";
                        psUsu = con.prepareStatement("INSERT INTO usuario (id_personal, nombre_usuario, password_hash, rol, estado_cuenta) VALUES (?, ?, SHA2(?, 256), ?, 'ACTIVA')");
                        psUsu.setInt(1, idPersonal);
                        psUsu.setString(2, userGen);
                        psUsu.setString(3, passGen);
                        psUsu.setString(4, rolFinal);
                        psUsu.executeUpdate();
                    }
                }
            }

            con.commit();
            return true;
        } catch (Exception e) {
            if (con != null) {
                try { con.rollback(); } catch (SQLException ignored) {}
            }
            System.err.println("Error al cambiar estado de validacion ID :  " + idPersonal + " - " + e.getMessage());
            return false;
        } finally {
            try { if (psUsu != null) psUsu.close(); } catch (SQLException ignored) {}
            try { if (psPer != null) psPer.close(); } catch (SQLException ignored) {}
            try { if (con != null) { con.setAutoCommit(true); con.close(); } } catch (SQLException ignored) {}
        }
    }

    /**
     * Permite al Personal Administrativo actualizar toda la informacion editada de la ficha de registro
     * durante la entrevista, cambiar su estado (APROBADO/RECHAZADO), asignar su rol y guardar comentarios.
     */
    public boolean actualizarValidacionYExpediente(Personal p, String nuevoEstado, String rolAsignado, String comentariosEntrevista) {
        Connection con = null;
        PreparedStatement psPer = null;
        PreparedStatement psUsu = null;

        boolean esAprobado = "APROBADO".equalsIgnoreCase(nuevoEstado);
        String estadoFinalPersonal = esAprobado ? "APROBADO" : "REVISADO";
        String estadoCuentaUsu = esAprobado ? "ACTIVA" : "PENDIENTE";

        try {
            con = cn.getConnection();
            if (con == null) return false;
            verificarColumnasCompletas(con);
            con.setAutoCommit(false);

            String cargoLimpio = CatalogoInenUtil.sanitizarMayusculas(p.getCargo(), "ENFERMERA/O");
            p.setCargo(cargoLimpio);
            String grupoOcupacional = CatalogoInenUtil.determinarGrupoOcupacional(cargoLimpio);
            String rolFinal = CatalogoInenUtil.noVacio(rolAsignado)
                    ? rolAsignado.trim().toUpperCase()
                    : CatalogoInenUtil.determinarRolBasePorCargo(cargoLimpio);
            double sueldoFinal = p.calcularYAsignarRemuneracion(p.getRemuneracionMensual());

            String sql = "UPDATE personal SET " +
                    "dni = ?, nombres = ?, apellidos = ?, tipo_documento = ?, sexo = ?, fecha_nacimiento = ?, " +
                    "celular_personal = ?, celular_emergencia = ?, correo = ?, distrito = ?, direccion = ?, " +
                    "cargo = ?, regimen = ?, codigo_marcaje = ?, id_servicio = ?, fecha_inicio_laboral = ?, " +
                    "laboro_anteriormente = ?, servicio_anterior = ?, " +
                    "grado_academico = ?, carrera = ?, " +
                    "tiene_especialidad = ?, especialidad1 = ?, estado_especialidad1 = ?, rne_especialidad1 = ?, " +
                    "tiene_especialidad2 = ?, especialidad2 = ?, estado_especialidad2 = ?, rne_especialidad2 = ?, " +
                    "tiene_maestria = ?, mencion_maestria = ?, estado_maestria = ?, " +
                    "tiene_doctorado = ?, mencion_doctorado = ?, estado_doctorado = ?, " +
                    "colegiatura_cep = ?, estado_habilitacion = ?, vigencia_habilitacion = ?, " +
                    "grupo_ocupacional = ?, nivel_rol = ?, estado_registro = ?, comentarios_entrevista = ?, " +
                    "numero_convocatoria = ?, remuneracion_mensual = ? " +
                    "WHERE id_personal = ?";

            psPer = con.prepareStatement(sql);
            int idx = 1;
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getDni()).trim());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getNombres()).trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getApellidos()).trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getTipoDocumento(), "DNI").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getSexo(), "FEMENINO").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getFechaNacimiento(), "1990-01-01"));
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getCelularPersonal()).trim());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getCelularEmergencia()).trim());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getCorreo()).trim());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getDistrito(), "LIMA").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getDireccion()).trim().toUpperCase());
            psPer.setString(idx++, cargoLimpio);
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getRegimen(), "CAS REGULAR").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getCodigoMarcaje(), "NINGUNO").trim().toUpperCase());
            psPer.setInt(idx++, p.getIdServicio() > 0 ? p.getIdServicio() : 1);
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getFechaInicioLaboral(), java.time.LocalDate.now().toString()));
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getLaboroAnteriormente(), "NO").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getServicioAnterior(), "NINGUNO").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getGradoAcademico(), "LICENCIADO").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getCarrera(), "ENFERMERIA").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getTieneEspecialidad(), "NO").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getEspecialidad1(), "NINGUNA").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getEstadoEspecialidad1(), "TITULADO").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getRneEspecialidad1(), "NINGUNO").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getTieneEspecialidad2(), "NO").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getEspecialidad2(), "NINGUNA").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getEstadoEspecialidad2(), "TITULADO").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getRneEspecialidad2(), "NINGUNO").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getTieneMaestria(), "NO").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getMencionMaestria(), "NINGUNA").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getEstadoMaestria(), "NINGUNO").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getTieneDoctorado(), "NO").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getMencionDoctorado(), "NINGUNA").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getEstadoDoctorado(), "NINGUNO").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getColegiaturaCep(), "0000").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getEstadoHabilitacion(), "HABIL").trim().toUpperCase());
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(p.getVigenciaHabilitacion(), "2027-12-31"));
            psPer.setString(idx++, grupoOcupacional);
            psPer.setString(idx++, rolFinal);
            psPer.setString(idx++, estadoFinalPersonal);
            psPer.setString(idx++, CatalogoInenUtil.cadenaSegura(comentariosEntrevista).trim());
            psPer.setString(idx++, CatalogoInenUtil.valorPorDefecto(p.getNumeroConvocatoria(), "SIN ESPECIFICAR").toUpperCase());
            psPer.setDouble(idx++, sueldoFinal);
            psPer.setInt(idx++, p.getIdPersonal());

            psPer.executeUpdate();

            // Sincronizar y autogenerar credenciales institucionales usando los metodos de Modelo.Usuario
            String passAuto = Modelo.Usuario.generarPasswordAutomatico(p.getDni());
            try (PreparedStatement psChk = con.prepareStatement("SELECT id_usuario, password_inicial_ref FROM usuario WHERE id_personal = ?")) {
                psChk.setInt(1, p.getIdPersonal());
                try (ResultSet rsChk = psChk.executeQuery()) {
                    if (rsChk.next()) {
                        String refExistente = rsChk.getString("password_inicial_ref");
                        if (esAprobado && (refExistente == null || refExistente.trim().isEmpty())) {
                            psUsu = con.prepareStatement("UPDATE usuario SET estado_cuenta = ?, rol = ?, password_hash = SHA2(?, 256), password_inicial_ref = ? WHERE id_personal = ?");
                            psUsu.setString(1, estadoCuentaUsu);
                            psUsu.setString(2, rolFinal);
                            psUsu.setString(3, passAuto);
                            psUsu.setString(4, passAuto);
                            psUsu.setInt(5, p.getIdPersonal());
                        } else {
                            psUsu = con.prepareStatement("UPDATE usuario SET estado_cuenta = ?, rol = ? WHERE id_personal = ?");
                            psUsu.setString(1, estadoCuentaUsu);
                            psUsu.setString(2, rolFinal);
                            psUsu.setInt(3, p.getIdPersonal());
                        }
                        psUsu.executeUpdate();
                    } else if (esAprobado) {
                        String baseUser = Modelo.Usuario.generarUsernameAutomatico(p.getNombres(), p.getApellidos(), p.getDni());
                        String userGen = asegurarUsuarioUnico(con, baseUser);
                        psUsu = con.prepareStatement("INSERT INTO usuario (id_personal, nombre_usuario, password_hash, password_inicial_ref, rol, estado_cuenta) VALUES (?, ?, SHA2(?, 256), ?, ?, 'ACTIVA')");
                        psUsu.setInt(1, p.getIdPersonal());
                        psUsu.setString(2, userGen);
                        psUsu.setString(3, passAuto);
                        psUsu.setString(4, passAuto);
                        psUsu.setString(5, rolFinal);
                        psUsu.executeUpdate();
                    }
                }
            }

            con.commit();
            return true;
        } catch (Exception e) {
            if (con != null) {
                try { con.rollback(); } catch (SQLException ignored) {}
            }
            System.err.println("Error al actualizar validacion y expediente ID :  " + p.getIdPersonal() + " - " + e.getMessage());
            return false;
        } finally {
            try { if (psUsu != null) psUsu.close(); } catch (SQLException ignored) {}
            try { if (psPer != null) psPer.close(); } catch (SQLException ignored) {}
            try { if (con != null) { con.setAutoCommit(true); con.close(); } } catch (SQLException ignored) {}
        }
    }

    /**
     * Permite al Personal Administrativo o Directora ascender/cambiar el nivel jerarquico (rol)
     * de un colaborador (ej. LICENCIADO -> SUPERVISORA I -> SUPERVISORA II -> DIRECTORA),
     * cambiar su servicio asignado y actualizar su cargo base.
     */
    public boolean actualizarRolYServicioPersonal(int idPersonal, String nuevoRol, int nuevoIdServicio, String nuevoCargo, String usuarioActor) {
        String rolNormalizado = CatalogoInenUtil.sanitizarMayusculas(nuevoRol, "LICENCIADO");
        try (Connection con = cn.getConnection()) {
            if (con == null) return false;
            verificarColumnasCompletas(con);
            con.setAutoCommit(false);
            try {
                if (CatalogoInenUtil.noVacio(nuevoCargo)) {
                    String cargoNorm = CatalogoInenUtil.sanitizarMayusculas(nuevoCargo, "ENFERMERA/O");
                    String grupoNorm = CatalogoInenUtil.determinarGrupoOcupacional(cargoNorm);
                    try (PreparedStatement psP = con.prepareStatement(
                            "UPDATE personal SET nivel_rol = ?, id_servicio = ?, cargo = ?, grupo_ocupacional = ? WHERE id_personal = ?")) {
                        psP.setString(1, rolNormalizado);
                        psP.setInt(2, nuevoIdServicio > 0 ? nuevoIdServicio : 1);
                        psP.setString(3, cargoNorm);
                        psP.setString(4, grupoNorm);
                        psP.setInt(5, idPersonal);
                        psP.executeUpdate();
                    }
                } else {
                    try (PreparedStatement psP = con.prepareStatement(
                            "UPDATE personal SET nivel_rol = ?, id_servicio = ? WHERE id_personal = ?")) {
                        psP.setString(1, rolNormalizado);
                        psP.setInt(2, nuevoIdServicio > 0 ? nuevoIdServicio : 1);
                        psP.setInt(3, idPersonal);
                        psP.executeUpdate();
                    }
                }

                try (PreparedStatement psU = con.prepareStatement("UPDATE usuario SET rol = ? WHERE id_personal = ?")) {
                    psU.setString(1, rolNormalizado);
                    psU.setInt(2, idPersonal);
                    psU.executeUpdate();
                }

                con.commit();
                return true;
            } catch (Exception ex) {
                con.rollback();
                throw ex;
            } finally {
                con.setAutoCommit(true);
            }
        } catch (Exception e) {
            System.err.println("Error en actualizarRolYServicioPersonal ID :  " + idPersonal + " - " + e.getMessage());
            return false;
        }
    }

    @Override
    public boolean eliminar(int id) {
        return actualizarEstadoValidacion(id, "RECHAZADO");
    }

    public String obtenerNombreUsuarioPorPersonal(int idPersonal) {
        String sql = "SELECT nombre_usuario FROM usuario WHERE id_personal = ? LIMIT 1";
        try (Connection con = cn.getConnection()) {
            if (con == null) return "";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, idPersonal);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        return rs.getString("nombre_usuario");
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("Error al consultar usuario asignado:  " + e.getMessage());
        }
        return "";
    }

    public String obtenerClaveInicialPorPersonal(int idPersonal, String dniRespaldo) {
        String sql = "SELECT password_inicial_ref FROM usuario WHERE id_personal = ? LIMIT 1";
        try (Connection con = cn.getConnection()) {
            if (con != null) {
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, idPersonal);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            String ref = rs.getString("password_inicial_ref");
                            if (ref != null && !ref.trim().isEmpty()) {
                                return ref.trim();
                            }
                        }
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("Error al consultar clave inicial: " + e.getMessage());
        }
        return Modelo.Usuario.generarPasswordAutomatico(dniRespaldo);
    }

    public String generarUsuarioInstitucional(String nombres, String apellidos, String dni) {
        return Modelo.Usuario.generarUsernameAutomatico(nombres, apellidos, dni);
    }

    private String asegurarUsuarioUnico(Connection con, String baseUser) throws SQLException {
        String candidato = baseUser;
        int sufijo = 2;
        String sql = "SELECT COUNT(*) FROM usuario WHERE nombre_usuario = ?";
        while (true) {
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, candidato);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next() && rs.getInt(1) == 0) {
                        return candidato;
                    }
                }
            }
            candidato = baseUser + sufijo;
            sufijo++;
        }
    }

    private String sha256(String texto) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hash = md.digest(texto.getBytes(StandardCharsets.UTF_8));
            StringBuilder hex = new StringBuilder();
            for (byte b : hash) {
                String h = Integer.toHexString(0xff & b);
                if (h.length() == 1) hex.append('0');
                hex.append(h);
            }
            return hex.toString();
        } catch (Exception e) {
            return texto;
        }
    }
}
