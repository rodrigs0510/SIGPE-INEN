package util;

import Modelo.Personal;
import com.google.common.base.Preconditions;
import com.google.common.collect.Multimap;
import java.time.LocalDate;
import java.util.Arrays;
import java.util.List;

/**
 * Suite de Pruebas Unitarias TDD (Test-Driven Development) para SIGPE-INEN (APF3).
 * Verifica las reglas de negocio del Departamento de Enfermería del INEN:
 *  1. Clasificación en los 3 Grupos Ocupacionales (LICENCIADO, TECNICO, ADMINISTRATIVO).
 *  2. Restricción de régimen TERCERO (Locador de Servicios) para Personal Administrativo.
 *  3. Normalización del Código de Marcaje ('0000' para Terceros).
 *  4. Normalización de N° de Colegiatura CEP a 6 dígitos con cero a la izquierda ('23456' -> '023456').
 *  5. Cálculo dinámico de vigencia CEP (HABIL, POR VENCER, NO HABIL, NO APLICA).
 *  6. Sanitización XSS/SQLi y conversión obligatoria a MAYÚSCULAS.
 *  7. Agrupación en memoria con Google Guava Multimap.
 */
public class CatalogoInenUtilTest {

    public void testDeterminarGrupoOcupacional() {
        Preconditions.checkState("LICENCIADO".equals(CatalogoInenUtil.determinarGrupoOcupacional("ENFERMERA/O")),
                "Fallo TDD: ENFERMERA/O debe pertenecer al grupo LICENCIADO");
        Preconditions.checkState("LICENCIADO".equals(CatalogoInenUtil.determinarGrupoOcupacional("ENFERMERA/O ESPECIALISTA")),
                "Fallo TDD: ENFERMERA/O ESPECIALISTA debe pertenecer al grupo LICENCIADO");
        Preconditions.checkState("TECNICO".equals(CatalogoInenUtil.determinarGrupoOcupacional("TECNICA/O EN ENFERMERIA")),
                "Fallo TDD: TECNICA/O EN ENFERMERIA debe pertenecer al grupo TECNICO");
        Preconditions.checkState("ADMINISTRATIVO".equals(CatalogoInenUtil.determinarGrupoOcupacional("ASISTENTE ADMINISTRATIVA/O")),
                "Fallo TDD: ASISTENTE ADMINISTRATIVA/O debe pertenecer al grupo ADMINISTRATIVO");
    }

    public void testRestriccionRegimenTerceroParaAdministrativo() {
        Preconditions.checkState(CatalogoInenUtil.esRegimenValidoParaGrupo("LICENCIADO", "TERCERO"),
                "Fallo TDD: Licenciado sí puede ser TERCERO");
        Preconditions.checkState(CatalogoInenUtil.esRegimenValidoParaGrupo("TECNICO", "TERCERO"),
                "Fallo TDD: Técnico sí puede ser TERCERO");
        Preconditions.checkState(!CatalogoInenUtil.esRegimenValidoParaGrupo("ADMINISTRATIVO", "TERCERO"),
                "Fallo TDD: Personal Administrativo NO puede ser TERCERO (solo CAS o Nombrado)");
        Preconditions.checkState(CatalogoInenUtil.esRegimenValidoParaGrupo("ADMINISTRATIVO", "CAS REGULAR"),
                "Fallo TDD: Personal Administrativo sí puede ser CAS REGULAR");
    }

    public void testNormalizarCodigoMarcajeTerceros() {
        Preconditions.checkState("0000".equals(CatalogoInenUtil.normalizarCodigoMarcaje("TERCERO", "9999")),
                "Fallo TDD: El personal TERCERO debe quedar registrado con código de marcaje 0000");
        Preconditions.checkState("4512".equals(CatalogoInenUtil.normalizarCodigoMarcaje("CAS INDETERMINADO", "4512")),
                "Fallo TDD: El personal CAS debe conservar su código de marcaje biométrico");
    }

    public void testNormalizarColegiaturaCepSeisDigitos() {
        Preconditions.checkState("023456".equals(CatalogoInenUtil.normalizarColegiaturaCep("LICENCIADO", "23456")),
                "Fallo TDD: Un CEP de 5 dígitos debe rellenarse con 0 a la izquierda a 6 dígitos (023456)");
        Preconditions.checkState("108452".equals(CatalogoInenUtil.normalizarColegiaturaCep("LICENCIADO", "108452")),
                "Fallo TDD: Un CEP de 6 dígitos debe mantenerse intacto");
        Preconditions.checkState("0000".equals(CatalogoInenUtil.normalizarColegiaturaCep("TECNICO", "108452")),
                "Fallo TDD: El grupo TECNICO no aplica colegiatura CEP y debe normalizarse a 0000");
        Preconditions.checkState("0000".equals(CatalogoInenUtil.normalizarColegiaturaCep("ADMINISTRATIVO", "")),
                "Fallo TDD: El grupo ADMINISTRATIVO no aplica colegiatura CEP y debe normalizarse a 0000");
    }

    public void testCalculoVigenciaHabilitacionCep() {
        String fechaVigenteLejana = LocalDate.now().plusDays(90).toString();
        String fechaPorVencer = LocalDate.now().plusDays(15).toString();
        String fechaVencida = LocalDate.now().minusDays(5).toString();

        Preconditions.checkState("HABIL".equals(CatalogoInenUtil.calcularEstadoHabilitacionCep("LICENCIADO", fechaVigenteLejana)),
                "Fallo TDD: Vigencia a 90 días debe ser HABIL");
        Preconditions.checkState("POR VENCER".equals(CatalogoInenUtil.calcularEstadoHabilitacionCep("LICENCIADO", fechaPorVencer)),
                "Fallo TDD: Vigencia a 15 días debe alertar POR VENCER");
        Preconditions.checkState("NO HABIL".equals(CatalogoInenUtil.calcularEstadoHabilitacionCep("LICENCIADO", fechaVencida)),
                "Fallo TDD: Vigencia pasada debe marcarse automáticamente como NO HABIL");
        Preconditions.checkState("NO APLICA".equals(CatalogoInenUtil.calcularEstadoHabilitacionCep("TECNICO", fechaVigenteLejana)),
                "Fallo TDD: Técnico debe tener estado NO APLICA");
    }

    public void testSanitizacionSeguridadMayusculas() {
        String entradaConXss = "  rodrigo <script>alert(1)</script> rubio  ";
        String resultado = CatalogoInenUtil.sanitizarMayusculas(entradaConXss, "");
        Preconditions.checkState(!resultado.contains("<") && !resultado.contains(">"),
                "Fallo TDD Seguridad: La sanitización debe eliminar etiquetas peligrosas XSS");
        Preconditions.checkState(resultado.equals(resultado.toUpperCase()),
                "Fallo TDD: El texto sanitizado debe estar íntegramente en MAYÚSCULAS");
    }

    public void testAgrupacionGuavaMultimap() {
        Personal p1 = new Personal();
        p1.setCargo("ENFERMERA/O ESPECIALISTA");
        p1.setGrupoOcupacional("LICENCIADO");

        Personal p2 = new Personal();
        p2.setCargo("TECNICA/O EN ENFERMERIA");
        p2.setGrupoOcupacional("TECNICO");

        Personal p3 = new Personal();
        p3.setCargo("ASISTENTE ADMINISTRATIVA/O");
        p3.setGrupoOcupacional("ADMINISTRATIVO");

        List<Personal> muestra = Arrays.asList(p1, p2, p3);
        Multimap<String, Personal> mapa = CatalogoInenUtil.agruparPorGrupoOcupacional(muestra);

        Preconditions.checkState(mapa.get("LICENCIADO").size() == 1, "Fallo TDD Guava Multimap: 1 Licenciado esperado");
        Preconditions.checkState(mapa.get("TECNICO").size() == 1, "Fallo TDD Guava Multimap: 1 Técnico esperado");
        Preconditions.checkState(mapa.get("ADMINISTRATIVO").size() == 1, "Fallo TDD Guava Multimap: 1 Administrativo esperado");
    }

    public static void main(String[] args) {
        CatalogoInenUtilTest suite = new CatalogoInenUtilTest();
        suite.testDeterminarGrupoOcupacional();
        suite.testRestriccionRegimenTerceroParaAdministrativo();
        suite.testNormalizarCodigoMarcajeTerceros();
        suite.testNormalizarColegiaturaCepSeisDigitos();
        suite.testCalculoVigenciaHabilitacionCep();
        suite.testSanitizacionSeguridadMayusculas();
        suite.testAgrupacionGuavaMultimap();
        System.out.println("=================================================================");
        System.out.println(" [TDD SIGPE-INEN APF3] 7/7 PRUEBAS UNITARIAS APROBADAS CON EXITO ");
        System.out.println("=================================================================");
    }
}
