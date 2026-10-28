package util;

import Modelo.Personal;
import com.google.common.base.Preconditions;
import com.google.common.collect.ArrayListMultimap;
import com.google.common.collect.ImmutableList;
import com.google.common.collect.ImmutableSet;
import com.google.common.collect.Multimap;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.List;
import org.apache.commons.lang3.StringUtils;

/**
 * Utilidad de Catálogos Institucionales, Reglas de Negocio y Sanitización Segura del INEN.
 * Aplica principios SOLID (SRP, OCP) e integra Google Guava y Apache Commons Lang3.
 */
public final class CatalogoInenUtil {

    private CatalogoInenUtil() {
    }

    // 1. Catálogos Inmutables con Google Guava (ImmutableList / ImmutableSet)
    public static final ImmutableList<String> GRUPOS_OCUPACIONALES = ImmutableList.of(
            "LICENCIADO", "TECNICO", "ADMINISTRATIVO"
    );

    public static final ImmutableSet<String> CARGOS_LICENCIADO = ImmutableSet.of(
            "ENFERMERA/O",
            "ENFERMERA/O ESPECIALISTA"
    );

    public static final ImmutableSet<String> CARGOS_TECNICO = ImmutableSet.of(
            "TECNICA/O EN ENFERMERIA",
            "AUXILIAR ENFERMERA/O"
    );

    public static final ImmutableSet<String> CARGOS_ADMINISTRATIVO = ImmutableSet.of(
            "ASISTENTE ADMINISTRATIVA/O",
            "AUXILIAR ADMINISTRATIVA/O",
            "DIGITADOR/A",
            "SECRETARIA/O",
            "TECNICA/O EN ADMINISTRACION"
    );

    public static final ImmutableList<String> REGIMENES_LABORALES = ImmutableList.of(
            "CAS REGULAR",
            "CAS INDETERMINADO",
            "NOMBRADO (A)",
            "TERCERO",
            "DESTACADO (A)",
            "CAS COVID 19"
    );

    public static final ImmutableList<String> ESPECIALIDADES_ENFERMERIA_PERU = ImmutableList.of(
            "ENFERMERÍA ONCOLÓGICA",
            "ENFERMERÍA EN CUIDADOS INTENSIVOS (UCI)",
            "ENFERMERÍA EN EMERGENCIAS Y DESASTRES",
            "ENFERMERÍA EN CENTRO QUIRÚRGICO",
            "ENFERMERÍA EN PEDIATRÍA",
            "ENFERMERÍA EN NEONATOLOGÍA",
            "ENFERMERÍA EN CUIDADOS INTENSIVOS PEDIÁTRICOS",
            "ENFERMERÍA EN CARDIOLOGÍA Y CARDIOVASCULAR",
            "ENFERMERÍA EN NEFROLOGÍA Y UROLOGÍA",
            "ENFERMERÍA EN GERIATRÍA Y GERONTOLOGÍA",
            "ENFERMERÍA EN SALUD MENTAL Y PSIQUIATRÍA",
            "ENFERMERÍA EN SALUD PÚBLICA Y COMUNITARIA",
            "ENFERMERÍA EN ADMINISTRACIÓN Y GESTIÓN EN ENFERMERÍA",
            "ENFERMERÍA EN CENTRAL DE ESTERILIZACIÓN",
            "ENFERMERÍA EN GASTROENTEROLOGÍA Y ENDOSCOPÍA",
            "ENFERMERÍA EN CUIDADOS PALIATIVOS Y MANEJO DEL DOLOR",
            "OTRA ESPECIALIDAD"
    );

    public static final ImmutableList<String> PATOLOGIAS_COMORBILIDAD_INEN = ImmutableList.of(
            "ANTECEDENTE DE CANCER",
            "ANTECEDENTE DE CARDIOPATIA",
            "ANTECEDENTE DE TUBERCULOSIS",
            "ARTRITIS REUMATOIDEA",
            "ASMA BRONQUIAL",
            "CÁNCER DE COLON Y RECTO",
            "CÁNCER DE PÁNCREAS",
            "CÁNCER DE PRÓSTATA",
            "CÁNCER DE PULMÓN",
            "CÁNCER DE RIÑÓN",
            "CÁNCER DE SENO (MAMA)",
            "CÁNCER DE TIROIDES",
            "DIABETES",
            "ENCEFALITIS POR HERPES ZOSTER",
            "ESCLERODERMIA",
            "ESCLEROSIS MÚLTIPLE",
            "GESTANTE I TRIM",
            "GESTANTE II TRIM",
            "GESTANTE III TRIM",
            "HIPERTENSION ARTERIAL",
            "HIPERTIROIDISMO",
            "HIPOTIROIDISMO",
            "INSUFICIENCIA CARDÍACA",
            "INSUFICIENCIA RENAL",
            "LACTANTE",
            "LINFOMA DE HODGKIN",
            "LINFOMA NO HODGKIN",
            "MAYOR DE 65 AÑOS",
            "MENINGIOMAS CEREBRALES",
            "MENINGITIS POR VIRUS HERPES 2",
            "OBESIDAD GRADO I",
            "OBESIDAD GRADO II",
            "OBESIDAD GRADO III",
            "OTRO"
    );

    public static final ImmutableList<String> IDIOMAS_CATALOGO = ImmutableList.of(
            "QUECHUA", "AYMARA", "INGLES", "PORTUGUES", "FRANCES",
            "ITALIANO", "CHINO MANDARIN", "ALEMAN", "JAPONES", "COREANO"
    );

    /**
     * Sanitiza cadenas de entrada previniendo XSS e inyección, y convierte a MAYÚSCULAS
     * empleando Apache Commons Lang3 (StringUtils).
     */
    public static String sanitizarMayusculas(String valor, String porDefecto) {
        String limpio = StringUtils.trimToEmpty(valor);
        if (StringUtils.isBlank(limpio)) {
            return porDefecto;
        }
        // Eliminación preventiva de caracteres de control o etiquetas HTML (Seguridad CIA)
        limpio = StringUtils.replaceChars(limpio, "<>\"';`", "");
        limpio = StringUtils.normalizeSpace(limpio);
        return StringUtils.upperCase(limpio);
    }

    /**
     * Determina el Grupo Ocupacional (LICENCIADO, TECNICO, ADMINISTRATIVO) según la plaza o cargo.
     */
    public static String determinarGrupoOcupacional(String cargo) {
        String c = sanitizarMayusculas(cargo, "ENFERMERA/O");
        if (CARGOS_TECNICO.contains(c) || (c.contains("TECNIC") && c.contains("ENFERMER")) || c.contains("AUXILIAR ENFERMER")) {
            return "TECNICO";
        }
        if (CARGOS_ADMINISTRATIVO.contains(c) || c.contains("ADMINISTR") || c.contains("SECRETAR") || c.contains("DIGITADOR")) {
            return "ADMINISTRATIVO";
        }
        return "LICENCIADO";
    }

    /**
     * Regla de Negocio INEN: El régimen TERCERO (Locador de Servicio) aplica únicamente a
     * Licenciados en Enfermería (Grupo 1) y Técnicos en Enfermería (Grupo 2), NUNCA a Administrativos (Grupo 3).
     */
    public static boolean esRegimenValidoParaGrupo(String regimen, String grupoOcupacional) {
        Preconditions.checkNotNull(regimen, "El régimen laboral no puede ser nulo");
        Preconditions.checkNotNull(grupoOcupacional, "El grupo ocupacional no puede ser nulo");
        String p1 = regimen.trim().toUpperCase();
        String p2 = grupoOcupacional.trim().toUpperCase();
        if (("TERCERO".equals(p1) && "ADMINISTRATIVO".equals(p2))
                || ("ADMINISTRATIVO".equals(p1) && "TERCERO".equals(p2))) {
            return false;
        }
        return true;
    }

    /**
     * Regla de Negocio INEN: El personal TERCERO no cuenta con código de marcaje biométrico,
     * por lo que en base de datos se registra estrictamente como "0000".
     */
    public static String normalizarCodigoMarcaje(String regimen, String codigoMarcaje) {
        if ("TERCERO".equalsIgnoreCase(StringUtils.trimToEmpty(regimen))) {
            return "0000";
        }
        String digitos = StringUtils.getDigits(codigoMarcaje);
        return StringUtils.isBlank(digitos) ? "0000" : digitos;
    }

    /**
     * Regla de Negocio INEN: La colegiatura CEP (6 dígitos) aplica exclusivamente a LICENCIADO.
     * Si tiene 5 dígitos, se antepone un 0 (ej. 23456 -> 023456) usando Apache Commons StringUtils.leftPad.
     * Para TECNICO y ADMINISTRATIVO retorna "0000".
     */
    public static String normalizarColegiaturaCep(String grupoOcupacional, String colegiaturaRaw) {
        if (!"LICENCIADO".equalsIgnoreCase(StringUtils.trimToEmpty(grupoOcupacional))) {
            return "0000";
        }
        String digitos = StringUtils.getDigits(colegiaturaRaw);
        if (StringUtils.isBlank(digitos) || "0000".equals(digitos)) {
            return "0000";
        }
        if (digitos.length() < 6) {
            return StringUtils.leftPad(digitos, 6, '0');
        }
        return StringUtils.substring(digitos, 0, 10);
    }

    /**
     * Calcula automáticamente el estado de habilitación profesional CEP:
     * - TECNICO / ADMINISTRATIVO -> "NO APLICA"
     * - LICENCIADO con fecha < hoy -> "NO HABIL"
     * - LICENCIADO con fecha entre hoy y +30 días -> "POR VENCER"
     * - LICENCIADO con fecha > +30 días -> "HABIL"
     */
    public static String calcularEstadoHabilitacionCep(String grupoOcupacional, String fechaVigenciaIso) {
        if (!"LICENCIADO".equalsIgnoreCase(StringUtils.trimToEmpty(grupoOcupacional))) {
            return "NO APLICA";
        }
        if (StringUtils.isBlank(fechaVigenciaIso)) {
            return "NO HABIL";
        }
        try {
            LocalDate hoy = LocalDate.now();
            LocalDate vigencia = LocalDate.parse(fechaVigenciaIso.trim());
            if (vigencia.isBefore(hoy)) {
                return "NO HABIL";
            }
            long diasRestantes = ChronoUnit.DAYS.between(hoy, vigencia);
            if (diasRestantes <= 30) {
                return "POR VENCER";
            }
            return "HABIL";
        } catch (Exception e) {
            return "NO HABIL";
        }
    }

    /**
     * Agrupa una lista de personal según su Grupo Ocupacional utilizando Multimap de Google Guava
     * (Semana 10 - Uso de recursos Java en Curso Integrador I).
     */
    public static Multimap<String, Personal> agruparPorGrupoOcupacional(List<Personal> listaPersonal) {
        Multimap<String, Personal> mapa = ArrayListMultimap.create();
        if (listaPersonal != null) {
            for (Personal p : listaPersonal) {
                String grupo = StringUtils.defaultIfBlank(p.getGrupoOcupacional(), "LICENCIADO").toUpperCase();
                mapa.put(grupo, p);
            }
        }
        return mapa;
    }
}
