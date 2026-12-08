package Modelo;

import java.util.Random;

public class Usuario {
    private int idUsuario;
    private int idPersonal;
    private String nombreUsuario;
    private String passwordHash;
    private String passwordInicialRef;
    private String rol;
    private String estadoCuenta;
    private String nombreCompleto;
    private String fotoPerfil;

    public Usuario() {
    }

    public Usuario(int idUsuario, int idPersonal, String nombreUsuario, String passwordHash, String rol, String estadoCuenta) {
        this.idUsuario = idUsuario;
        this.idPersonal = idPersonal;
        this.nombreUsuario = nombreUsuario;
        this.passwordHash = passwordHash;
        this.rol = rol;
        this.estadoCuenta = estadoCuenta;
    }

    /**
     * Metodo de clase para generar automaticamente el nombre de usuario institucional
     * a partir de la inicial del primer nombre + primer apellido limpio (ej. RRUBIO).
     */
    public static String generarUsernameAutomatico(String nombres, String apellidos, String dni) {
        String n = (nombres != null && !nombres.trim().isEmpty()) ? nombres.trim().toUpperCase() : "U";
        String a = (apellidos != null && !apellidos.trim().isEmpty())
                ? apellidos.trim().split("\\s+")[0].toUpperCase()
                : (dni != null ? dni.trim() : "USER");
        a = a.replace("\u00d1", "N").replaceAll("[^A-Z0-9]", "");
        char inicial = Character.isLetterOrDigit(n.charAt(0)) ? n.charAt(0) : 'U';
        return inicial + (a.isEmpty() ? "INEN" : a);
    }

    /**
     * Metodo de clase para generar automaticamente la contrasena institucional inicial
     * combinando prefijo institucional + ultimos 4 digitos del documento + 2 digitos verificadores.
     */
    public static String generarPasswordAutomatico(String dni) {
        String soloNums = (dni != null) ? dni.replaceAll("[^0-9]", "") : "";
        String ultimos4 = soloNums.length() >= 4
                ? soloNums.substring(soloNums.length() - 4)
                : String.format("%04d", new Random().nextInt(10000));
        int sufijo = 10 + (Math.abs((dni != null ? dni : "INEN").hashCode()) % 89);
        return "Inen" + ultimos4 + sufijo;
    }

    public int getIdUsuario() { return idUsuario; }
    public void setIdUsuario(int idUsuario) { this.idUsuario = idUsuario; }

    public int getIdPersonal() { return idPersonal; }
    public void setIdPersonal(int idPersonal) { this.idPersonal = idPersonal; }

    public String getNombreUsuario() { return nombreUsuario; }
    public void setNombreUsuario(String nombreUsuario) { this.nombreUsuario = nombreUsuario; }

    public String getPasswordHash() { return passwordHash; }
    public void setPasswordHash(String passwordHash) { this.passwordHash = passwordHash; }

    public String getPasswordInicialRef() { return passwordInicialRef; }
    public void setPasswordInicialRef(String passwordInicialRef) { this.passwordInicialRef = passwordInicialRef; }

    public String getRol() { return rol; }
    public void setRol(String rol) { this.rol = rol; }

    public String getEstadoCuenta() { return estadoCuenta; }
    public void setEstadoCuenta(String estadoCuenta) { this.estadoCuenta = estadoCuenta; }

    public String getNombreCompleto() { return nombreCompleto; }
    public void setNombreCompleto(String nombreCompleto) { this.nombreCompleto = nombreCompleto; }

    public String getFotoPerfil() { return fotoPerfil; }
    public void setFotoPerfil(String fotoPerfil) { this.fotoPerfil = fotoPerfil; }
}
