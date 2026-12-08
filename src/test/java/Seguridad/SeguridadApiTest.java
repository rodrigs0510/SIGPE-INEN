package Seguridad;

import Config.AppConfig;
import Controlador.ApiSigpeServlet;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import util.CatalogoInenUtil;
import static org.junit.jupiter.api.Assertions.*;

/**
 * Pruebas unitarias de seguridad sobre validacion de entradas, API y configuracion (Semana 14).
 */
@DisplayName("Suite de Pruebas de Seguridad - SIGPE-INEN")
public class SeguridadApiTest {

    @Test
    @DisplayName("SEC-01: Valida correctamente documentos numericos de 8 a 12 digitos")
    void testDocumentoValido() {
        assertTrue(ApiSigpeServlet.esDocumentoValido("72704535"));
        assertTrue(ApiSigpeServlet.esDocumentoValido("001234567890"));
    }

    @Test
    @DisplayName("SEC-02 (SQL Injection): Rechaza payloads de inyeccion SQL en parametro dni")
    void testRechazaSqlInjectionEnDni() {
        assertFalse(ApiSigpeServlet.esDocumentoValido("72704535' OR '1'='1"));
        assertFalse(ApiSigpeServlet.esDocumentoValido("1; DROP TABLE usuario;--"));
        assertFalse(ApiSigpeServlet.esDocumentoValido("72704535 UNION SELECT 1"));
    }

    @Test
    @DisplayName("SEC-03 (XSS): Rechaza etiquetas HTML/script en parametro dni y sanitiza texto libre")
    void testPrevencionXss() {
        assertFalse(ApiSigpeServlet.esDocumentoValido("<script>alert(1)</script>"));
        String sanitizado = CatalogoInenUtil.sanitizarMayusculas("<img src=x onerror=alert(1)>", "");
        assertFalse(sanitizado.contains("<"));
        assertFalse(sanitizado.contains(">"));
    }

    @Test
    @DisplayName("SEC-04: Bloquea acceso API cuando la peticion es nula o sin credenciales")
    void testApiRechazaPeticionSinAuth() {
        assertFalse(ApiSigpeServlet.estaAutorizado(null));
    }

    @Test
    @DisplayName("SEC-05: AppConfig carga parametros externos sin exponer valores nulos")
    void testAppConfigCargaPropiedades() {
        String apiKey = AppConfig.get("SIGPE_API_KEY", "api.key", "SIGPE-INEN-2026-KEY");
        assertNotNull(apiKey);
        assertFalse(apiKey.trim().isEmpty());
        assertTrue(AppConfig.getInt("SIGPE_CPU_MAX", "monitor.alerta.cpu", 85) > 0);
    }
}
