package Config;

import java.sql.Connection;
import java.sql.DriverManager;

public class Conexion {
    Connection con;

    public Conexion() {
        try {
            // Carga de controlador JDBC (MySQL 8 o 5)
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
            } catch (ClassNotFoundException e) {
                Class.forName("com.mysql.jdbc.Driver");
            }
            // Intentar puerto 3307 (MySQL 8.0 / MySQL Workbench de Rodrigo)
            try {
                con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3307/sigpe_inen?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true",
                    "root",
                    "root"
                );
            } catch (Exception ex3307) {
                // Si falla 3307, intentar puerto 3306 (XAMPP)
                con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/sigpe_inen?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true",
                    "root",
                    ""
                );
            }
        } catch (Exception e) {
            System.err.println("Error en conexion MySQL: " + e.getMessage());
        }
    }

    public Connection getConnection() {
        try {
            if (con == null || con.isClosed()) {
                try {
                    con = DriverManager.getConnection(
                        "jdbc:mysql://localhost:3307/sigpe_inen?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true",
                        "root",
                        "root"
                    );
                } catch (Exception ex3307) {
                    con = DriverManager.getConnection(
                        "jdbc:mysql://localhost:3306/sigpe_inen?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true",
                        "root",
                        ""
                    );
                }
            }
        } catch (Exception e) {
            System.err.println("Error reconectando MySQL: " + e.getMessage());
        }
        return con;
    }
}