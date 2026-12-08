package util;

import Modelo.Personal;
import com.google.common.base.Preconditions;
import com.google.common.collect.ArrayListMultimap;
import com.google.common.collect.ImmutableList;
import com.google.common.collect.ImmutableSet;
import com.google.common.collect.Multimap;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.apache.commons.lang3.StringUtils;

/**
 * Utilidad de catalogos institucionales, reglas de negocio y sanitizacion segura del INEN.
 * Aplica principios SOLID (SRP) e integra Google Guava y Apache Commons Lang3 (Semana 10).
 */
public final class CatalogoInenUtil {

    private CatalogoInenUtil() {
    }

    // Catalogos inmutables con Google Guava (Semana 10)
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
            "ENFERMERIA ONCOLOGICA",
            "ENFERMERIA EN CUIDADOS INTENSIVOS (UCI)",
            "ENFERMERIA EN EMERGENCIAS Y DESASTRES",
            "ENFERMERIA EN CENTRO QUIRURGICO",
            "ENFERMERIA EN PEDIATRIA",
            "ENFERMERIA EN NEONATOLOGIA",
            "ENFERMERIA EN CUIDADOS INTENSIVOS PEDIATRICOS",
            "ENFERMERIA EN CARDIOLOGIA Y CARDIOVASCULAR",
            "ENFERMERIA EN NEFROLOGIA Y UROLOGIA",
            "ENFERMERIA EN GERIATRIA Y GERONTOLOGIA",
            "ENFERMERIA EN SALUD MENTAL Y PSIQUIATRIA",
            "ENFERMERIA EN SALUD PUBLICA Y COMUNITARIA",
            "ENFERMERIA EN ADMINISTRACION Y GESTION EN ENFERMERIA",
            "ENFERMERIA EN CENTRAL DE ESTERILIZACION",
            "ENFERMERIA EN GASTROENTEROLOGIA Y ENDOSCOPIA",
            "ENFERMERIA EN CUIDADOS PALIATIVOS Y MANEJO DEL DOLOR",
            "OTRA ESPECIALIDAD"
    );

    public static final ImmutableList<String> PATOLOGIAS_COMORBILIDAD_INEN = ImmutableList.of(
            "ANTECEDENTE DE CANCER",
            "ANTECEDENTE DE CARDIOPATIA",
            "ANTECEDENTE DE TUBERCULOSIS",
            "ARTRITIS REUMATOIDEA",
            "ASMA BRONQUIAL",
            "CANCER DE COLON Y RECTO",
            "CANCER DE PANCREAS",
            "CANCER DE PROSTATA",
            "CANCER DE PULMON",
            "CANCER DE RI\u00d1ON",
            "CANCER DE SENO (MAMA)",
            "CANCER DE TIROIDES",
            "DIABETES",
            "ENCEFALITIS POR HERPES ZOSTER",
            "ESCLERODERMIA",
            "ESCLEROSIS MULTIPLE",
            "GESTANTE I TRIM",
            "GESTANTE II TRIM",
            "GESTANTE III TRIM",
            "HIPERTENSION ARTERIAL",
            "HIPERTIROIDISMO",
            "HIPOTIROIDISMO",
            "INSUFICIENCIA CARDIACA",
            "INSUFICIENCIA RENAL",
            "LACTANTE",
            "LINFOMA DE HODGKIN",
            "LINFOMA NO HODGKIN",
            "MAYOR DE 65 A\u00d1OS",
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

    // Utilidades de cadena respaldadas por Apache Commons Lang3 (Semana 10)
    public static boolean esVacio(String s) {
        return StringUtils.isBlank(s);
    }

    public static boolean noVacio(String s) {
        return StringUtils.isNotBlank(s);
    }

    public static String limpiar(String s) {
        return StringUtils.trimToEmpty(s);
    }

    public static String valorPorDefecto(String s, String porDefecto) {
        return StringUtils.isBlank(s) ? porDefecto : s.trim();
    }

    public static String cadenaSegura(String s) {
        return StringUtils.defaultString(s);
    }

    public static String cadenaSegura(String s, String porDefecto) {
        return StringUtils.defaultString(s, porDefecto);
    }

    public static String soloDigitos(String s) {
        return StringUtils.getDigits(s);
    }

    public static String rellenarIzquierda(String s, int longitud, char relleno) {
        return StringUtils.leftPad(StringUtils.defaultString(s), longitud, relleno);
    }

    /**
     * Sanitiza cadenas de entrada previniendo XSS e inyeccion de caracteres peligrosos,
     * normalizando espacios y convirtiendo a MAYUSCULAS.
     */
    public static String sanitizarMayusculas(String valor, String porDefecto) {
        String limpio = StringUtils.trimToEmpty(valor);
        if (StringUtils.isBlank(limpio)) {
            return porDefecto;
        }
        // Elimina etiquetas HTML y comillas peligrosas (Seguridad XSS / Inyeccion)
        limpio = StringUtils.replaceChars(limpio, "<>\"';`", "");
        limpio = StringUtils.normalizeSpace(limpio);
        limpio = StringUtils.upperCase(limpio);
        return limpiarCaracteresCorruptos(limpio);
    }

    public static String limpiarCaracteresCorruptos(String texto) {
        if (StringUtils.isEmpty(texto)) {
            return texto;
        }
        String s = texto;
        s = s.replace("\u00c1", "A").replace("\u00c9", "E").replace("\u00cd", "I").replace("\u00d3", "O").replace("\u00da", "U")
             .replace("\u00e1", "a").replace("\u00e9", "e").replace("\u00ed", "i").replace("\u00f3", "o").replace("\u00fa", "u");
        if (s.contains("?") || s.contains("\uFFFD")) {
            s = s.replace("\uFFFD", "?").replaceAll("\\?+", "?");
            s = s.replace("INGENIER?A", "INGENIERIA")
                 .replace("INFORM?TICA", "INFORMATICA")
                 .replace("ENFERMER?A", "ENFERMERIA")
                 .replace("ADMINISTRACI?N", "ADMINISTRACION")
                 .replace("T?CNICA", "TECNICA")
                 .replace("T?CNICO", "TECNICO")
                 .replace("ONCOL?GICA", "ONCOLOGICA")
                 .replace("PEDI?TRICOS", "PEDIATRICOS")
                 .replace("PEDIATR?A", "PEDIATRIA")
                 .replace("QUIR?RGICO", "QUIRURGICO")
                 .replace("NEONATOLOG?A", "NEONATOLOGIA")
                 .replace("CARDIOLOG?A", "CARDIOLOGIA")
                 .replace("NEFROLOG?A", "NEFROLOGIA")
                 .replace("UROLOG?A", "UROLOGIA")
                 .replace("GERIATR?A", "GERIATRIA")
                 .replace("GERONTOLOG?A", "GERONTOLOGIA")
                 .replace("PSIQUIATR?A", "PSIQUIATRIA")
                 .replace("P?BLICA", "PUBLICA")
                 .replace("GESTI?N", "GESTION")
                 .replace("ESTERILIZACI?N", "ESTERILIZACION")
                 .replace("GASTROENTEROLOG?A", "GASTROENTEROLOGIA")
                 .replace("ENDOSCOP?A", "ENDOSCOPIA")
                 .replace("ECONOM?A", "ECONOMIA")
                 .replace("COMPUTACI?N", "COMPUTACION")
                 .replace("ARCHIV?STICA", "ARCHIVISTICA")
                 .replace("COMUNICACI?N", "COMUNICACION")
                 .replace("CIRUG?A", "CIRUGIA")
                 .replace("RECUPERACI?N", "RECUPERACION")
                 .replace("HOSPITALIZACI?N", "HOSPITALIZACION")
                 .replace("QUIMIOTERAP?A", "QUIMIOTERAPIA")
                 .replace("RADIOTERAP?A", "RADIOTERAPIA")
                 .replace("INGL?S", "INGLES")
                 .replace("PORTUGU?S", "PORTUGUES")
                 .replace("FRANC?S", "FRANCES")
                 .replace("ALEM?N", "ALEMAN")
                 .replace("JAPON?S", "JAPONES")
                 .replace("MANDAR?N", "MANDARIN")
                 .replace("B?SICO", "BASICO")
                 .replace("MAG?STER", "MAGISTER")
                 .replace("ACU?A", "ACU\u00d1A")
                 .replace("MU?OZ", "MU\u00d1OZ")
                 .replace("PE?A", "PE\u00d1A")
                 .replace("NU?EZ", "NU\u00d1EZ")
                 .replace("ZU?IGA", "ZU\u00d1IGA")
                 .replace("CASTA?EDA", "CASTA\u00d1EDA")
                 .replace("SALDA?A", "SALDA\u00d1A")
                 .replace("IBA?EZ", "IBA\u00d1EZ")
                 .replace("ORDO?EZ", "ORDO\u00d1EZ")
                 .replace("DUE?AS", "DUE\u00d1AS")
                 .replace("BOLA?OS", "BOLA\u00d1OS")
                 .replace("C?CERES", "CACERES")
                 .replace("GUTI?RREZ", "GUTIERREZ")
                 .replace("RAM?REZ", "RAMIREZ")
                 .replace("MAR?A", "MARIA")
                 .replace("JOS?", "JOSE")
                 .replace("JES?S", "JESUS")
                 .replace("MART?N", "MARTIN")
                 .replace("S?NCHEZ", "SANCHEZ")
                 .replace("G?MEZ", "GOMEZ")
                 .replace("P?REZ", "PEREZ")
                 .replace("L?PEZ", "LOPEZ")
                 .replace("RODR?GUEZ", "RODRIGUEZ")
                 .replace("GARC?A", "GARCIA")
                 .replace("FERN?NDEZ", "FERNANDEZ")
                 .replace("GONZ?LEZ", "GONZALEZ")
                 .replace("D?AZ", "DIAZ")
                 .replace("V?SQUEZ", "VASQUEZ")
                 .replace("CH?VEZ", "CHAVEZ")
                 .replace("SU?REZ", "SUAREZ")
                 .replace("R?OS", "RIOS")
                 .replace("LE?N", "LEON");
        }
        return s;
    }

    /**
     * Determina el Grupo Ocupacional (LICENCIADO, TECNICO, ADMINISTRATIVO) segun la plaza o cargo.
     */
    public static String determinarGrupoOcupacional(String cargo) {
        String c = sanitizarMayusculas(cargo, "ENFERMERA/O");
        if (CARGOS_TECNICO.contains(c) || (c.contains("TECNIC") && c.contains("ENFERMER"))
                || c.contains("AUXILIAR ENFERMER") || c.contains("AUXILIAR ASISTENCIAL")) {
            return "TECNICO";
        }
        if (CARGOS_ADMINISTRATIVO.contains(c) || c.contains("ADMINISTR") || c.contains("SECRETAR") || c.contains("DIGITADOR")) {
            return "ADMINISTRATIVO";
        }
        return "LICENCIADO";
    }

    /**
     * Regla de negocio institucional INEN: calcula la remuneracion mensual segun plaza/cargo.
     * - Enfermera/o Especialista: S/ 4,500.00
     * - Enfermera/o General:      S/ 3,500.00
     * - Tecnica/o o Auxiliar Enf: S/ 2,300.00
     * - Personal Administrativo:  Monto especifico ingresado segun puesto administrativo.
     */
    public static double calcularRemuneracionPorCargo(String cargo, double montoAdministrativoManual) {
        String c = sanitizarMayusculas(cargo, "ENFERMERA/O");
        String grupo = determinarGrupoOcupacional(c);
        if ("ADMINISTRATIVO".equals(grupo)) {
            return montoAdministrativoManual > 0 ? Math.round(montoAdministrativoManual * 100.0) / 100.0 : 0.0;
        }
        if ("TECNICO".equals(grupo)) {
            return 2300.00;
        }
        if (c.contains("ESPECIALISTA")) {
            return 4500.00;
        }
        return 3500.00;
    }

    /**
     * Determina automaticamente el rol base inicial segun el cargo.
     */
    public static String determinarRolBasePorCargo(String cargo) {
        String grupo = determinarGrupoOcupacional(cargo);
        if ("ADMINISTRATIVO".equals(grupo)) {
            return "ADMINISTRATIVO";
        }
        if ("TECNICO".equals(grupo)) {
            return "TECNICO EN ENFERMERIA";
        }
        return "LICENCIADO EN ENFERMERIA";
    }

    /**
     * Regla de Negocio INEN: El regimen TERCERO aplica a Licenciados y Tecnicos, nunca a Administrativos.
     * Valida parametros con Google Guava Preconditions.
     */
    public static boolean esRegimenValidoParaGrupo(String regimen, String grupoOcupacional) {
        Preconditions.checkNotNull(regimen, "El regimen laboral no puede ser nulo");
        Preconditions.checkNotNull(grupoOcupacional, "El grupo ocupacional no puede ser nulo");
        String p1 = regimen.trim().toUpperCase();
        String p2 = grupoOcupacional.trim().toUpperCase();
        return !(("TERCERO".equals(p1) && "ADMINISTRATIVO".equals(p2))
                || ("ADMINISTRATIVO".equals(p1) && "TERCERO".equals(p2)));
    }

    /**
     * Regla de Negocio INEN: El personal TERCERO no cuenta con codigo de marcaje biometrico ("0000").
     */
    public static String normalizarCodigoMarcaje(String regimen, String codigoMarcaje) {
        if ("TERCERO".equalsIgnoreCase(limpiar(regimen))) {
            return "0000";
        }
        String digitos = soloDigitos(codigoMarcaje);
        if (esVacio(digitos)) {
            return "0000";
        }
        if (digitos.length() > 4) {
            digitos = digitos.substring(0, 4);
        }
        return rellenarIzquierda(digitos, 4, '0');
    }

    /**
     * Regla de Negocio INEN: La colegiatura CEP (6 digitos) aplica exclusivamente a LICENCIADO.
     */
    public static String normalizarColegiaturaCep(String grupoOcupacional, String colegiaturaRaw) {
        if (!"LICENCIADO".equalsIgnoreCase(limpiar(grupoOcupacional))) {
            return "0000";
        }
        String digitos = soloDigitos(colegiaturaRaw);
        if (esVacio(digitos) || "0000".equals(digitos)) {
            return "0000";
        }
        if (digitos.length() < 6) {
            return rellenarIzquierda(digitos, 6, '0');
        }
        return StringUtils.substring(digitos, 0, 10);
    }

    /**
     * Calcula automaticamente el estado de habilitacion profesional CEP:
     * NO APLICA, NO HABIL, POR VENCER (hasta 30 dias) o HABIL (mas de 30 dias).
     */
    public static String calcularEstadoHabilitacionCep(String grupoOcupacional, String fechaVigenciaIso) {
        if (!"LICENCIADO".equalsIgnoreCase(limpiar(grupoOcupacional))) {
            return "NO APLICA";
        }
        if (esVacio(fechaVigenciaIso)) {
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
     * Agrupa personal por Grupo Ocupacional utilizando ArrayListMultimap de Google Guava (Semana 10).
     */
    public static Multimap<String, Personal> agruparPorGrupoOcupacionalGuava(List<Personal> listaPersonal) {
        Multimap<String, Personal> mapa = ArrayListMultimap.create();
        if (listaPersonal != null) {
            for (Personal p : listaPersonal) {
                String grupo = valorPorDefecto(p.getGrupoOcupacional(), "LICENCIADO").toUpperCase();
                mapa.put(grupo, p);
            }
        }
        return mapa;
    }

    /**
     * Agrupa personal por Grupo Ocupacional en un Map estandar apoyado en Google Guava Multimap.
     */
    public static Map<String, List<Personal>> agruparPorGrupoOcupacional(List<Personal> listaPersonal) {
        Multimap<String, Personal> multi = agruparPorGrupoOcupacionalGuava(listaPersonal);
        Map<String, List<Personal>> mapa = new HashMap<>();
        for (String key : multi.keySet()) {
            mapa.put(key, new ArrayList<>(multi.get(key)));
        }
        return mapa;
    }
}
