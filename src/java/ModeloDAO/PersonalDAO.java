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
 * DAO de Gestión de Personal del Departamento de Enfermería - INEN.
 * Aplica patrones DAO, SOLID (SRP, DIP vía interfaz CRUD), PreparedStatement (Anti SQL Injection)
 * y trazabilidad con Logback (SLF4J) + Apache Commons Lang3 + Google Guava.
 */
public class PersonalDAO implements CRUD {

    private static final Logger LOG = LoggerFactory.getLogger(PersonalDAO.class);
    private final Conexion cn = new Conexion();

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
            "ALTER TABLE usuario MODIFY COLUMN rol VARCHAR(50) NOT NULL DEFAULT 'TECNICO'",
            "ALTER TABLE usuario MODIFY COLUMN estado_cuenta VARCHAR(30) NOT NULL DEFAULT 'PENDIENTE'"
        };
        for (String sql : alters) {
            try (Statement st = con.createStatement()) {
                st.executeUpdate(sql);
            } catch (SQLException ignored) {
                // La columna ya existe
            }
        }
    }

    public void registrarAuditoria(String usuarioActor, String modulo, String accion, String detalle, String nivel) {
        LOG.info("AUDITORIA [{}] Usuario={} | Modulo={} | Accion={} | Detalle={}",
                nivel, usuarioActor, modulo, accion, detalle);
        String sql = "INSERT INTO auditoria_seguridad (usuario_actor, modulo, accion, detalle, nivel_seguridad) VALUES (?, ?, ?, ?, ?)";
        try (Connection con = cn.getConnection();
             PreparedStatement ps = (con != null) ? con.prepareStatement(sql) : null) {
            if (ps != null) {
                ps.setString(1, StringUtils.defaultIfBlank(usuarioActor, "ANONIMO"));
                ps.setString(2, StringUtils.defaultIfBlank(modulo, "PERSONAL"));
                ps.setString(3, StringUtils.defaultIfBlank(accion, "OPERACION"));
                ps.setString(4, StringUtils.abbreviate(StringUtils.defaultIfBlank(detalle, "-"), 490));
                ps.setString(5, StringUtils.defaultIfBlank(nivel, "INFO"));
                ps.executeUpdate();
            }
        } catch (Exception e) {
            LOG.warn("No se pudo persistir evento en tabla auditoria_seguridad: {}", e.getMessage());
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
        p.setCarrera(getColString(rs, "carrera", "ENFERMERÍA"));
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

        // Cálculo dinámico en tiempo real del estado de habilitación CEP (HABIL / POR VENCER / NO HABIL / NO APLICA)
        if ("LICENCIADO".equalsIgnoreCase(grupoDb)) {
            if (StringUtils.isNotBlank(vigenciaIso)) {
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

        return p;
    }

    private String getColString(ResultSet rs, String col, String def) {
        try {
            String val = rs.getString(col);
            return (val != null && !val.trim().isEmpty()) ? val.trim() : def;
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
        if (StringUtils.isNotBlank(fechaStr)) {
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

        boolean tieneFiltro = StringUtils.isNotBlank(filtroBusqueda);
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
            LOG.error("Error al listar personal aprobado: {}", e.getMessage());
        }
        return lista;
    }

    public List<Personal> listarPendientes() {
        List<Personal> lista = new ArrayList<>();
        String sql = "SELECT p.*, s.nombre AS nombre_servicio, u.rol AS rol_usuario, u.nombre_usuario FROM personal p " +
                     "LEFT JOIN servicio s ON p.id_servicio = s.id_servicio " +
                     "LEFT JOIN usuario u ON u.id_personal = p.id_personal " +
                     "WHERE p.estado_registro IN ('PENDIENTE', 'OBSERVADO') " +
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
            LOG.error("Error al listar personal pendiente: {}", e.getMessage());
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
            LOG.error("Error al buscar personal por ID {}: {}", id, e.getMessage());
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
                "foto_perfil, archivo_sunedu, archivo_habilitacion, archivo_dni, nivel_rol" +
                ") VALUES (?, ?, ?, ?, ?, ?, 'PENDIENTE', ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        String sqlUsuario = "INSERT INTO usuario (id_personal, nombre_usuario, password_hash, rol, estado_cuenta) " +
                            "VALUES (?, ?, ?, ?, 'PENDIENTE')";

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

            int filas = psPersonal.executeUpdate();
            if (filas == 0) {
                con.rollback();
                return false;
            }

            rsKeys = psPersonal.getGeneratedKeys();
            int idGenerado = 0;
            if (rsKeys.next()) {
                idGenerado = rsKeys.getInt(1);
                p.setIdPersonal(idGenerado);
            }

            String usuarioUnico = asegurarUsuarioUnico(con, nombreUsuario);
            psUsuario = con.prepareStatement(sqlUsuario);
            psUsuario.setInt(1, idGenerado);
            psUsuario.setString(2, usuarioUnico);
            psUsuario.setString(3, sha256(passwordPlano));
            psUsuario.setString(4, rolInicial);
            psUsuario.executeUpdate();

            con.commit();
            registrarAuditoria(usuarioUnico, "REGISTRO_PERSONAL", "NUEVO_EXPEDIENTE",
                    "Registro de ficha DNI=" + p.getDni() + " | Cargo=" + p.getCargo() + " | Grupo=" + p.getGrupoOcupacional(), "INFO");
            return true;
        } catch (Exception e) {
            if (con != null) {
                try { con.rollback(); } catch (SQLException ignored) {}
            }
            LOG.error("Error transaccional en registrarPersonalYUsuario (DNI={}): {}", p.getDni(), e.getMessage());
            return false;
        } finally {
            try { if (rsKeys != null) rsKeys.close(); } catch (SQLException ignored) {}
            try { if (psUsuario != null) psUsuario.close(); } catch (SQLException ignored) {}
            try { if (psPersonal != null) psPersonal.close(); } catch (SQLException ignored) {}
            try { if (con != null) { con.setAutoCommit(true); con.close(); } } catch (SQLException ignored) {}
        }
    }

    /**
     * Autogestión de Habilitación Profesional CEP (Mi Ficha / Mi Cuenta).
     * Permite al Licenciado en Enfermería actualizar su fecha de vigencia y subir su nueva constancia PDF.
     */
    public boolean actualizarHabilitacionCep(int idPersonal, String colegiaturaCep, String vigenciaIso, String archivoPdf, String usuarioActor) {
        String cepLimpio = CatalogoInenUtil.normalizarColegiaturaCep("LICENCIADO", colegiaturaCep);
        String nuevoEstado = CatalogoInenUtil.calcularEstadoHabilitacionCep("LICENCIADO", vigenciaIso);

        StringBuilder sql = new StringBuilder(
            "UPDATE personal SET colegiatura_cep = ?, vigencia_habilitacion = ?, estado_habilitacion = ?"
        );
        boolean actualizaPdf = StringUtils.isNotBlank(archivoPdf) && !"constancia_cep.pdf".equalsIgnoreCase(archivoPdf);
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
                    registrarAuditoria(usuarioActor, "MI_FICHA_CEP", "RENOVAR_HABILITACION_CEP",
                            "ID=" + idPersonal + " | CEP=" + cepLimpio + " | Vigencia=" + vigenciaIso + " | Estado=" + nuevoEstado, "INFO");
                }
                return ok;
            }
        } catch (Exception e) {
            LOG.error("Error al actualizar habilitación CEP para ID {}: {}", idPersonal, e.getMessage());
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
                "tiene_locker=?, numero_locker=?, condicion_locker=?, ubicacion_locker=? " +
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
                    registrarAuditoria(usuarioActor, "MI_FICHA_COMPLEMENTARIA", "ACTUALIZAR_PERFIL",
                            "Actualización complementaria ID=" + p.getIdPersonal() + " | Riesgo=" + p.getEsPersonalRiesgo() + " | Locker=" + p.getTieneLocker(), "INFO");
                }
                return ok;
            }
        } catch (Exception e) {
            LOG.error("Error al actualizar ficha complementaria ID {}: {}", p.getIdPersonal(), e.getMessage());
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
            LOG.error("Error al actualizar personal ID {}: {}", p.getIdPersonal(), e.getMessage());
            return false;
        }
    }

    public boolean actualizarEstadoValidacion(int idPersonal, String nuevoEstado) {
        return actualizarEstadoValidacion(idPersonal, nuevoEstado, null, null);
    }

    public boolean actualizarEstadoValidacion(int idPersonal, String nuevoEstado, Integer idServicioAsignado, String rolAsignado) {
        Connection con = null;
        PreparedStatement psPer = null;
        PreparedStatement psUsu = null;

        String estadoCuentaUsu = "APROBADO".equalsIgnoreCase(nuevoEstado) ? "ACTIVA" : "PENDIENTE";

        try {
            con = cn.getConnection();
            if (con == null) return false;
            verificarColumnasCompletas(con);
            con.setAutoCommit(false);

            String rolFinal = rolAsignado;
            if (StringUtils.isBlank(rolFinal)) {
                try (PreparedStatement psGet = con.prepareStatement("SELECT grupo_ocupacional, nivel_rol FROM personal WHERE id_personal = ?")) {
                    psGet.setInt(1, idPersonal);
                    try (ResultSet rsG = psGet.executeQuery()) {
                        if (rsG.next()) {
                            String niv = rsG.getString("nivel_rol");
                            String grp = rsG.getString("grupo_ocupacional");
                            rolFinal = StringUtils.defaultIfBlank(niv, StringUtils.defaultIfBlank(grp, "LICENCIADO"));
                        }
                    }
                }
            }
            if (StringUtils.isBlank(rolFinal) || "PERSONAL".equalsIgnoreCase(rolFinal)) {
                rolFinal = "LICENCIADO";
            }
            rolFinal = rolFinal.trim().toUpperCase();

            if (idServicioAsignado != null && idServicioAsignado > 0) {
                psPer = con.prepareStatement("UPDATE personal SET estado_registro = ?, id_servicio = ?, nivel_rol = ? WHERE id_personal = ?");
                psPer.setString(1, nuevoEstado);
                psPer.setInt(2, idServicioAsignado);
                psPer.setString(3, rolFinal);
                psPer.setInt(4, idPersonal);
            } else {
                psPer = con.prepareStatement("UPDATE personal SET estado_registro = ?, nivel_rol = ? WHERE id_personal = ?");
                psPer.setString(1, nuevoEstado);
                psPer.setString(2, rolFinal);
                psPer.setInt(3, idPersonal);
            }
            psPer.executeUpdate();

            psUsu = con.prepareStatement("UPDATE usuario SET estado_cuenta = ?, rol = ? WHERE id_personal = ?");
            psUsu.setString(1, estadoCuentaUsu);
            psUsu.setString(2, rolFinal);
            psUsu.setInt(3, idPersonal);
            psUsu.executeUpdate();

            con.commit();
            registrarAuditoria("ADMIN", "VALIDACION_REGISTROS", "CAMBIO_ESTADO_" + nuevoEstado,
                    "Expediente ID=" + idPersonal + " actualizado a " + nuevoEstado + " | Rol=" + rolFinal, "SECURITY");
            return true;
        } catch (Exception e) {
            if (con != null) {
                try { con.rollback(); } catch (SQLException ignored) {}
            }
            LOG.error("Error al cambiar estado de validación ID {}: {}", idPersonal, e.getMessage());
            return false;
        } finally {
            try { if (psUsu != null) psUsu.close(); } catch (SQLException ignored) {}
            try { if (psPer != null) psPer.close(); } catch (SQLException ignored) {}
            try { if (con != null) { con.setAutoCommit(true); con.close(); } } catch (SQLException ignored) {}
        }
    }

    /**
     * Permite al Personal Administrativo o Directora ascender/cambiar el nivel jerárquico (rol)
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
                if (StringUtils.isNotBlank(nuevoCargo)) {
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
                registrarAuditoria(usuarioActor, "ESCALAFON_ROLES", "ACTUALIZAR_NIVEL_ROL",
                        "ID=" + idPersonal + " | Nuevo Nivel/Rol=" + rolNormalizado + " | Servicio=" + nuevoIdServicio, "SECURITY");
                return true;
            } catch (Exception ex) {
                con.rollback();
                throw ex;
            } finally {
                con.setAutoCommit(true);
            }
        } catch (Exception e) {
            LOG.error("Error en actualizarRolYServicioPersonal ID {}: {}", idPersonal, e.getMessage());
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
            LOG.error("Error al consultar usuario asignado: {}", e.getMessage());
        }
        return "";
    }

    public String generarUsuarioInstitucional(String nombres, String apellidos, String dni) {
        String n = (nombres != null && !nombres.trim().isEmpty()) ? nombres.trim().toUpperCase() : "U";
        String a = (apellidos != null && !apellidos.trim().isEmpty()) ? apellidos.trim().split("\\s+")[0].toUpperCase() : dni;
        a = a.replaceAll("[^A-Z0-9]", "");
        return n.charAt(0) + a;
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
