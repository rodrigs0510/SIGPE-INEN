package util;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

/**
 * Pruebas unitarias sobre el modulo de metricas y monitoreo (Semana 13 y Semana 16).
 */
@DisplayName("Suite de Pruebas Unitarias - MonitoreoMetricas")
public class MonitoreoMetricasTest {

    @Test
    @DisplayName("MON-01: Registra peticiones HTTP, calcula latencia promedio y tasa de errores")
    void testRegistroMetricasPeticiones() {
        long antes = MonitoreoMetricas.getTotalPeticiones();
        MonitoreoMetricas.registrarPeticion(200, 45);
        MonitoreoMetricas.registrarPeticion(404, 15);
        MonitoreoMetricas.registrarPeticion(500, 120);

        assertEquals(antes + 3, MonitoreoMetricas.getTotalPeticiones());
        assertTrue(MonitoreoMetricas.getLatenciaPromedioMs() >= 0.0);
        assertTrue(MonitoreoMetricas.getTotalErrores() >= 2);
    }

    @Test
    @DisplayName("MON-02: Exporta metricas validas en formato Prometheus")
    void testExportacionPrometheus() {
        String prom = MonitoreoMetricas.exportarFormatoPrometheus();
        assertNotNull(prom);
        assertTrue(prom.contains("sigpe_up"));
        assertTrue(prom.contains("sigpe_cpu_usage_percent"));
        assertTrue(prom.contains("sigpe_jvm_memory_usage_percent"));
        assertTrue(prom.contains("sigpe_http_requests_total"));
    }

    @Test
    @DisplayName("MON-03: Disponibilidad retorna 0% si la base de datos esta caida")
    void testDisponibilidadSinBd() {
        assertEquals(0.0, MonitoreoMetricas.getDisponibilidadPct(false));
        assertTrue(MonitoreoMetricas.getDisponibilidadPct(true) >= 0.0);
    }
}
