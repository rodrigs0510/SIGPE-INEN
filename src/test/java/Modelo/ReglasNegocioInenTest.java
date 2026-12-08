package Modelo;

import java.time.LocalDate;
import java.util.Collections;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import util.ReporteExcelPoiUtil;
import static org.junit.jupiter.api.Assertions.*;

/**
 * Pruebas unitarias JUnit 5 de las reglas de negocio de Turnos, Vacaciones, Marcaje, Roles y Excel (Semana 13).
 */
@DisplayName("Suite de Pruebas Unitarias - Modelos y Reglas de Negocio INEN")
public class ReglasNegocioInenTest {

    @Test
    @DisplayName("CP-11: FilaVacacion habilita 30 dias tras cumplir 1 ano de antiguedad")
    void testVacacionesReglaUnAnoYSaldo() {
        FilaVacacion fv = new FilaVacacion();
        fv.setAnioConsulta(2026);
        fv.setFechaIngresoStr("2024-03-01");

        assertTrue(fv.isHabilitadoEnAnio());
        assertEquals(30, fv.getSaldoDisponible());

        VacacionRegistro tramo = new VacacionRegistro();
        tramo.setPeriodoAnio(2026);
        tramo.setFechaInicio(LocalDate.of(2026, 7, 1));
        tramo.setFechaFin(LocalDate.of(2026, 7, 15));
        tramo.setDias(15);
        tramo.setTipoVacacion("PROGRAMADA");
        fv.agregarTramo(tramo);

        assertEquals(15, fv.getSaldoDisponible());
        assertTrue(tramo.cubreMes(2026, 7));
        assertFalse(tramo.cubreMes(2026, 8));
    }

    @Test
    @DisplayName("CP-12 (Valores limite): Personal nuevo sin 1 ano de servicio tiene saldo 0 en ese anio")
    void testVacacionesSinAntiguedad() {
        FilaVacacion fv = new FilaVacacion();
        fv.setAnioConsulta(2026);
        fv.setFechaIngresoStr("2026-02-10");

        assertFalse(fv.isHabilitadoEnAnio());
        assertEquals(0, fv.getSaldoDisponible());
    }

    @Test
    @DisplayName("CP-13 (Valores limite): Marcaje puntual hasta 10 min de tolerancia, tardanza al minuto 11")
    void testMarcajeToleranciaDiezMinutos() {
        LocalDate hoy = LocalDate.of(2026, 12, 8);
        LocalDate ayer = hoy.minusDays(1);

        // Limite superior puntual: 07:10 para turno 07:00
        FilaMarcaje puntual = new FilaMarcaje();
        puntual.setCodigoTurno("86");
        puntual.setTipoGuardia("DIURNA");
        puntual.setEntradaProgramada("07:00");
        puntual.setEntradaRegistrada("07:10");
        puntual.evaluarEstadoAsistencia(ayer, hoy);
        assertEquals("", puntual.getFalta());

        // Minuto 11: 07:11 -> TARDANZA
        FilaMarcaje tarde = new FilaMarcaje();
        tarde.setCodigoTurno("86");
        tarde.setTipoGuardia("DIURNA");
        tarde.setEntradaProgramada("07:00");
        tarde.setEntradaRegistrada("07:11");
        tarde.evaluarEstadoAsistencia(ayer, hoy);
        assertEquals("TARDANZA", tarde.getFalta());
    }

    @Test
    @DisplayName("CP-14: Dia pasado con turno programado y sin marcacion se marca como FALTA")
    void testMarcajeFaltaInjustificada() {
        LocalDate hoy = LocalDate.of(2026, 12, 8);
        LocalDate ayer = hoy.minusDays(1);

        FilaMarcaje fm = new FilaMarcaje();
        fm.setCodigoTurno("86");
        fm.setTipoGuardia("DIURNA");
        fm.setEntradaProgramada("07:00");
        fm.setEntradaRegistrada("");
        fm.evaluarEstadoAsistencia(ayer, hoy);

        assertEquals("FALTA", fm.getFalta());
    }

    @Test
    @DisplayName("CP-15: Turno de AUSENTISMO (VC) conserva codigo de licencia y no marca FALTA")
    void testMarcajeAusentismoVacaciones() {
        LocalDate hoy = LocalDate.of(2026, 12, 8);
        FilaMarcaje fm = new FilaMarcaje();
        fm.setCodigoTurno("VC");
        fm.setTipoGuardia("AUSENTISMO");
        fm.evaluarEstadoAsistencia(hoy.minusDays(1), hoy);

        assertEquals("VC", fm.getFalta());
    }

    @Test
    @DisplayName("CP-16: RolPerfil evalua correctamente interruptores ON/OFF y alcance global")
    void testRolPerfilInterruptores() {
        RolPerfil admin = new RolPerfil();
        admin.setNombreRol("ADMINISTRATIVO");
        admin.setTipoAlcance("TODOS");
        admin.setPermDirectorio(true);
        admin.setPermSolicitudes(true);
        admin.setPermRoles(true);
        admin.setPermTurnos(true);

        assertTrue(admin.esGestionGlobal());
        assertTrue(admin.tienePermiso("directorio"));
        assertTrue(admin.tienePermiso("solicitudes"));
        assertFalse(admin.tienePermiso("vacaciones"));
        assertEquals(5, admin.getTotalPermisosActivos()); // 4 activos + permMiCuenta por defecto
    }

    @Test
    @DisplayName("CP-17 (Negativa): RolPerfil rechaza modulos nulos o inexistentes")
    void testRolPerfilModuloDesconocido() {
        RolPerfil rol = new RolPerfil();
        assertFalse(rol.tienePermiso(null));
        assertFalse(rol.tienePermiso(""));
        assertFalse(rol.tienePermiso("modulo_inexistente"));
    }

    @Test
    @DisplayName("CP-18: FilaRolTurno asigna letras de regimen N, C, T y F (faltante)")
    void testFilaRolTurnoLetrasRegimen() {
        FilaRolTurno f1 = new FilaRolTurno();
        f1.setRegimen("NOMBRADO (A)");
        assertEquals("N", f1.getTipoLetra());

        FilaRolTurno f2 = new FilaRolTurno();
        f2.setRegimen("CAS REGULAR");
        assertEquals("C", f2.getTipoLetra());

        FilaRolTurno f3 = new FilaRolTurno();
        f3.setRegimen("TERCERO");
        assertEquals("T", f3.getTipoLetra());

        FilaRolTurno f4 = new FilaRolTurno();
        f4.setRegimen("FALTANTE");
        assertEquals("F", f4.getTipoLetra());
        assertTrue(f4.isFaltante());
    }

    @Test
    @DisplayName("CP-19: Exportacion Excel con Apache POI 5.3 genera archivo binario valido (.xls)")
    void testGeneracionExcelApachePoi() throws Exception {
        Personal p = new Personal();
        p.setDni("72704535");
        p.setApellidos("RUBIO PILLACA");
        p.setNombres("RODRIGO ANDRES");
        p.setGrupoOcupacional("ADMINISTRATIVO");
        p.setCargo("ASISTENTE ADMINISTRATIVA/O");
        p.setRegimen("CAS REGULAR");

        byte[] bytes = ReporteExcelPoiUtil.generarExcelDirectorioPersonal(Collections.singletonList(p));
        assertNotNull(bytes);
        assertTrue(bytes.length > 512, "El archivo Excel generado debe contener datos binarios validos");
        // Cabecera magica de archivo OLE2 (.xls): D0 CF 11 E0
        assertEquals((byte) 0xD0, bytes[0]);
        assertEquals((byte) 0xCF, bytes[1]);
    }
}
