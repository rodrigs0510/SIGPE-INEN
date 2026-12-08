package util;

import Modelo.Personal;
import com.google.common.collect.Multimap;
import java.time.LocalDate;
import java.util.Arrays;
import java.util.List;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

/**
 * Pruebas unitarias JUnit 5 sobre reglas de negocio y catalogos INEN (Semana 13 - Testing).
 * Incluye pruebas funcionales, de valores limite y negativas.
 */
@DisplayName("Suite de Pruebas Unitarias - CatalogoInenUtil")
public class CatalogoInenUtilTest {

    @Test
    @DisplayName("CP-01: Clasifica correctamente los 3 grupos ocupacionales del INEN")
    void testDeterminarGrupoOcupacional() {
        assertEquals("LICENCIADO", CatalogoInenUtil.determinarGrupoOcupacional("ENFERMERA/O"));
        assertEquals("LICENCIADO", CatalogoInenUtil.determinarGrupoOcupacional("ENFERMERA/O ESPECIALISTA"));
        assertEquals("TECNICO", CatalogoInenUtil.determinarGrupoOcupacional("TECNICA/O EN ENFERMERIA"));
        assertEquals("ADMINISTRATIVO", CatalogoInenUtil.determinarGrupoOcupacional("ASISTENTE ADMINISTRATIVA/O"));
    }

    @Test
    @DisplayName("CP-02: Restringe regimen TERCERO para personal ADMINISTRATIVO")
    void testRestriccionRegimenTerceroParaAdministrativo() {
        assertTrue(CatalogoInenUtil.esRegimenValidoParaGrupo("TERCERO", "LICENCIADO"));
        assertTrue(CatalogoInenUtil.esRegimenValidoParaGrupo("TERCERO", "TECNICO"));
        assertFalse(CatalogoInenUtil.esRegimenValidoParaGrupo("TERCERO", "ADMINISTRATIVO"));
        assertTrue(CatalogoInenUtil.esRegimenValidoParaGrupo("CAS REGULAR", "ADMINISTRATIVO"));
    }

    @Test
    @DisplayName("CP-03 (Negativa): Lanza excepcion si regimen o grupo son nulos (Guava Preconditions)")
    void testRegimenNuloLanzaExcepcion() {
        assertThrows(NullPointerException.class,
                () -> CatalogoInenUtil.esRegimenValidoParaGrupo(null, "LICENCIADO"));
        assertThrows(NullPointerException.class,
                () -> CatalogoInenUtil.esRegimenValidoParaGrupo("CAS REGULAR", null));
    }

    @Test
    @DisplayName("CP-04: Normaliza codigo de marcaje (0000 para TERCERO, 4 digitos para CAS/NOMBRADO)")
    void testNormalizarCodigoMarcaje() {
        assertEquals("0000", CatalogoInenUtil.normalizarCodigoMarcaje("TERCERO", "9999"));
        assertEquals("4512", CatalogoInenUtil.normalizarCodigoMarcaje("CAS INDETERMINADO", "4512"));
        assertEquals("0075", CatalogoInenUtil.normalizarCodigoMarcaje("NOMBRADO (A)", "75"));
        assertEquals("0000", CatalogoInenUtil.normalizarCodigoMarcaje("CAS REGULAR", ""));
    }

    @Test
    @DisplayName("CP-05: Normaliza colegiatura CEP a 6 digitos solo para LICENCIADO")
    void testNormalizarColegiaturaCep() {
        assertEquals("023456", CatalogoInenUtil.normalizarColegiaturaCep("LICENCIADO", "23456"));
        assertEquals("108452", CatalogoInenUtil.normalizarColegiaturaCep("LICENCIADO", "108452"));
        assertEquals("0000", CatalogoInenUtil.normalizarColegiaturaCep("TECNICO", "108452"));
        assertEquals("0000", CatalogoInenUtil.normalizarColegiaturaCep("ADMINISTRATIVO", ""));
    }

    @Test
    @DisplayName("CP-06 (Valores limite): Evalua vigencia CEP en frontera de -1, 0, 30 y 31 dias")
    void testValoresLimiteVigenciaCep() {
        String vencidaAyer = LocalDate.now().minusDays(1).toString();
        String venceHoy = LocalDate.now().toString();
        String limite30Dias = LocalDate.now().plusDays(30).toString();
        String dia31 = LocalDate.now().plusDays(31).toString();

        assertEquals("NO HABIL", CatalogoInenUtil.calcularEstadoHabilitacionCep("LICENCIADO", vencidaAyer));
        assertEquals("POR VENCER", CatalogoInenUtil.calcularEstadoHabilitacionCep("LICENCIADO", venceHoy));
        assertEquals("POR VENCER", CatalogoInenUtil.calcularEstadoHabilitacionCep("LICENCIADO", limite30Dias));
        assertEquals("HABIL", CatalogoInenUtil.calcularEstadoHabilitacionCep("LICENCIADO", dia31));
        assertEquals("NO APLICA", CatalogoInenUtil.calcularEstadoHabilitacionCep("TECNICO", dia31));
    }

    @Test
    @DisplayName("CP-07 (Negativa): Fecha CEP malformada o vacia devuelve NO HABIL sin caer el sistema")
    void testFechaCepInvalida() {
        assertEquals("NO HABIL", CatalogoInenUtil.calcularEstadoHabilitacionCep("LICENCIADO", "fecha-invalida"));
        assertEquals("NO HABIL", CatalogoInenUtil.calcularEstadoHabilitacionCep("LICENCIADO", ""));
    }

    @Test
    @DisplayName("CP-08: Calcula remuneracion mensual oficial INEN por plaza")
    void testCalcularRemuneracionPorCargo() {
        assertEquals(4500.00, CatalogoInenUtil.calcularRemuneracionPorCargo("ENFERMERA/O ESPECIALISTA", 0));
        assertEquals(3500.00, CatalogoInenUtil.calcularRemuneracionPorCargo("ENFERMERA/O", 0));
        assertEquals(2300.00, CatalogoInenUtil.calcularRemuneracionPorCargo("TECNICA/O EN ENFERMERIA", 0));
        assertEquals(2850.50, CatalogoInenUtil.calcularRemuneracionPorCargo("ASISTENTE ADMINISTRATIVA/O", 2850.50));
    }

    @Test
    @DisplayName("CP-09: Sanitiza etiquetas XSS y normaliza a MAYUSCULAS")
    void testSanitizacionMayusculasSegura() {
        String entrada = "  rodrigo <script>alert('xss')</script> rubio  ";
        String limpio = CatalogoInenUtil.sanitizarMayusculas(entrada, "DEFECTO");
        assertFalse(limpio.contains("<"));
        assertFalse(limpio.contains(">"));
        assertFalse(limpio.contains("'"));
        assertEquals(limpio.toUpperCase(), limpio);
        assertEquals("DEFECTO", CatalogoInenUtil.sanitizarMayusculas("   ", "DEFECTO"));
    }

    @Test
    @DisplayName("CP-10: Agrupa colaboradores con Google Guava Multimap")
    void testAgrupacionGuavaMultimap() {
        Personal p1 = new Personal();
        p1.setGrupoOcupacional("LICENCIADO");
        Personal p2 = new Personal();
        p2.setGrupoOcupacional("TECNICO");
        Personal p3 = new Personal();
        p3.setGrupoOcupacional("ADMINISTRATIVO");

        List<Personal> muestra = Arrays.asList(p1, p2, p3);
        Multimap<String, Personal> mapa = CatalogoInenUtil.agruparPorGrupoOcupacionalGuava(muestra);

        assertEquals(1, mapa.get("LICENCIADO").size());
        assertEquals(1, mapa.get("TECNICO").size());
        assertEquals(1, mapa.get("ADMINISTRATIVO").size());
    }
}
