package Config;

import java.io.InputStream;
import java.util.Properties;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * Carga la configuracion externa del sistema desde config.properties o variables de entorno.
 * Evita credenciales hardcodeadas en el codigo fuente (Semana 14 - Seguridad y Semana 15 - Despliegue).
 */
public final class AppConfig {

    private static final Logger LOG = LoggerFactory.getLogger(AppConfig.class);
    private static final Properties PROPS = new Properties();

    static {
        try (InputStream in = AppConfig.class.getClassLoader().getResourceAsStream("config.properties")) {
            if (in != null) {
                PROPS.load(in);
                LOG.info("Configuracion cargada desde config.properties (entorno={})",
                        PROPS.getProperty("app.entorno", "desarrollo"));
            } else {
                LOG.warn("No se encontro config.properties en el classpath; se usaran valores por defecto.");
            }
        } catch (Exception e) {
            LOG.error("Error leyendo config.properties: {}", e.getMessage());
        }
    }

    private AppConfig() {
    }

    /**
     * Obtiene un parametro priorizando la variable de entorno del sistema operativo
     * y luego el archivo config.properties.
     *
     * @param envName nombre de variable de entorno (ej. SIGPE_DB_URL)
     * @param propName clave en config.properties (ej. db.url)
     * @param valorDefecto valor de respaldo si ninguno esta definido
     * @return valor configurado
     */
    public static String get(String envName, String propName, String valorDefecto) {
        if (envName != null && !envName.isEmpty()) {
            String envVal = System.getenv(envName);
            if (envVal != null && !envVal.isEmpty()) {
                return envVal.trim();
            }
        }
        String propVal = PROPS.getProperty(propName);
        if (propVal != null && !propVal.startsWith("${")) {
            return propVal.trim();
        }
        return valorDefecto;
    }

    public static int getInt(String envName, String propName, int valorDefecto) {
        String raw = get(envName, propName, String.valueOf(valorDefecto));
        try {
            return Integer.parseInt(raw);
        } catch (NumberFormatException e) {
            return valorDefecto;
        }
    }
}
