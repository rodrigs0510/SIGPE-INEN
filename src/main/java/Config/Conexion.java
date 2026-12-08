package Config;

import java.sql.Connection;
import java.sql.DriverManager;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * Clase de conexion JDBC a la base de datos sigpe_inen en MySQL 8.
 * Lee las credenciales desde config.properties o variables de entorno (Semana 14 y 15).
 */
public class Conexion {

    private static final Logger LOG = LoggerFactory.getLogger(Conexion.class);
    private Connection con;

    public Conexion() {
        con = abrirConexion();
    }

    private Connection abrirConexion() {
        String urlPrincipal = AppConfig.get(
                "SIGPE_DB_URL",
                "db.url",
                "jdbc:mysql://localhost:3307/sigpe_inen?useSSL=false&serverTimezone=America/Lima&allowPublicKeyRetrieval=true&useUnicode=true&characterEncoding=UTF-8");
        String usuario = AppConfig.get("SIGPE_DB_USER", "db.user", "root");
        String password = AppConfig.get("SIGPE_DB_PASSWORD", "db.password", "root");

        try {
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
            } catch (ClassNotFoundException e) {
                Class.forName("com.mysql.jdbc.Driver");
            }

            try {
                Connection nueva = DriverManager.getConnection(urlPrincipal, usuario, password);
                LOG.debug("Conexion MySQL establecida correctamente en origen principal.");
                return nueva;
            } catch (Exception exPrincipal) {
                LOG.warn("No se pudo conectar al puerto principal MySQL ({}). Intentando puerto de respaldo 3306...",
                        exPrincipal.getMessage());
                String urlRespaldo = AppConfig.get(
                        "SIGPE_DB_FALLBACK_URL",
                        "db.fallback.url",
                        "jdbc:mysql://localhost:3306/sigpe_inen?useSSL=false&serverTimezone=America/Lima&allowPublicKeyRetrieval=true&useUnicode=true&characterEncoding=UTF-8");
                String passRespaldo = AppConfig.get("SIGPE_DB_FALLBACK_PASSWORD", "db.fallback.password", "");
                return DriverManager.getConnection(urlRespaldo, usuario, passRespaldo);
            }
        } catch (Exception e) {
            LOG.error("Error critico en conexion MySQL (sigpe_inen): {}", e.getMessage());
            return null;
        }
    }

    /**
     * Devuelve una conexion activa a MySQL para uso de los DAO.
     */
    public Connection getConnection() {
        try {
            if (con == null || con.isClosed()) {
                con = abrirConexion();
            }
        } catch (Exception e) {
            LOG.error("Error reconectando a MySQL: {}", e.getMessage());
        }
        return con;
    }

    /**
     * Verifica la disponibilidad real de MySQL ejecutando SELECT 1 y devuelve el tiempo en milisegundos.
     * Retorna -1 si la base de datos no responde.
     */
    public static long probarLatenciaBdMs() {
        long inicio = System.currentTimeMillis();
        try (Connection testCon = new Conexion().getConnection()) {
            if (testCon != null && testCon.isValid(3)) {
                return System.currentTimeMillis() - inicio;
            }
        } catch (Exception e) {
            LOG.error("Fallo verificacion de salud de MySQL: {}", e.getMessage());
        }
        return -1L;
    }
}
