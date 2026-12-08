package Modelo;

/**
 * Modelo POO que representa un Rol del Sistema SIGPE-INEN (estilo Discord)
 * con interruptores virtuales (ON/OFF) por modulo y alcance territorial de servicios.
 * Aplica encapsulamiento y metodos de negocio (Lab 04 - POO en Java Web).
 */
public class RolPerfil {

    private int idRol;
    private String nombreRol;
    private String descripcion;
    private String colorHex;
    private String tipoAlcance; // TODOS | MULTIPLES | PROPIO
    private boolean esProtegido;
    private int totalMiembros;

    // Interruptores ON/OFF de acceso a cada apartado del sistema
    private boolean permDirectorio;
    private boolean permSolicitudes;
    private boolean permRoles;
    private boolean permAsignacion;
    private boolean permTurnos;
    private boolean permVacaciones;
    private boolean permDescansos;
    private boolean permCambios;
    private boolean permMarcaje;
    private boolean permMiCuenta;

    public RolPerfil() {
        this.colorHex = "#0284c7";
        this.tipoAlcance = "PROPIO";
        this.permMiCuenta = true;
    }

    /**
     * Metodo POO que evalua dinamicamente si el rol tiene encendido (ON)
     * el interruptor correspondiente a un apartado del sistema.
     */
    public boolean tienePermiso(String modulo) {
        if (modulo == null || modulo.trim().isEmpty()) {
            return false;
        }
        switch (modulo.trim().toLowerCase()) {
            case "directorio":
                return permDirectorio;
            case "solicitudes":
            case "validar":
                return permSolicitudes;
            case "roles":
                return permRoles;
            case "asignacion":
                return permAsignacion;
            case "turnos":
                return permTurnos;
            case "vacaciones":
                return permVacaciones;
            case "descansos":
                return permDescansos;
            case "cambios":
                return permCambios;
            case "marcaje":
                return permMarcaje;
            case "micuenta":
            case "mificha":
                return permMiCuenta;
            default:
                return false;
        }
    }

    /**
     * Metodo POO que contabiliza cuantos interruptores ON tiene activos este rol.
     */
    public int getTotalPermisosActivos() {
        int c = 0;
        if (permDirectorio) c++;
        if (permSolicitudes) c++;
        if (permRoles) c++;
        if (permAsignacion) c++;
        if (permTurnos) c++;
        if (permVacaciones) c++;
        if (permDescansos) c++;
        if (permCambios) c++;
        if (permMarcaje) c++;
        if (permMiCuenta) c++;
        return c;
    }

    public String getEtiquetaAlcance() {
        if ("TODOS".equalsIgnoreCase(tipoAlcance)) {
            return "Todos los servicios (Global)";
        }
        if ("MULTIPLES".equalsIgnoreCase(tipoAlcance)) {
            return "Bloque de servicios asignados";
        }
        return "Solo su servicio actual";
    }

    public boolean esGestionGlobal() {
        return "TODOS".equalsIgnoreCase(tipoAlcance);
    }

    public int getIdRol() {
        return idRol;
    }

    public void setIdRol(int idRol) {
        this.idRol = idRol;
    }

    public String getNombreRol() {
        return nombreRol;
    }

    public void setNombreRol(String nombreRol) {
        this.nombreRol = nombreRol;
    }

    public String getDescripcion() {
        return descripcion;
    }

    public void setDescripcion(String descripcion) {
        this.descripcion = descripcion;
    }

    public String getColorHex() {
        return colorHex;
    }

    public void setColorHex(String colorHex) {
        this.colorHex = colorHex;
    }

    public String getTipoAlcance() {
        return tipoAlcance;
    }

    public void setTipoAlcance(String tipoAlcance) {
        this.tipoAlcance = tipoAlcance;
    }

    public boolean isEsProtegido() {
        return esProtegido;
    }

    public void setEsProtegido(boolean esProtegido) {
        this.esProtegido = esProtegido;
    }

    public int getTotalMiembros() {
        return totalMiembros;
    }

    public void setTotalMiembros(int totalMiembros) {
        this.totalMiembros = totalMiembros;
    }

    public boolean isPermDirectorio() {
        return permDirectorio;
    }

    public void setPermDirectorio(boolean permDirectorio) {
        this.permDirectorio = permDirectorio;
    }

    public boolean isPermSolicitudes() {
        return permSolicitudes;
    }

    public void setPermSolicitudes(boolean permSolicitudes) {
        this.permSolicitudes = permSolicitudes;
    }

    public boolean isPermRoles() {
        return permRoles;
    }

    public void setPermRoles(boolean permRoles) {
        this.permRoles = permRoles;
    }

    public boolean isPermAsignacion() {
        return permAsignacion;
    }

    public void setPermAsignacion(boolean permAsignacion) {
        this.permAsignacion = permAsignacion;
    }

    public boolean isPermTurnos() {
        return permTurnos;
    }

    public void setPermTurnos(boolean permTurnos) {
        this.permTurnos = permTurnos;
    }

    public boolean isPermVacaciones() {
        return permVacaciones;
    }

    public void setPermVacaciones(boolean permVacaciones) {
        this.permVacaciones = permVacaciones;
    }

    public boolean isPermDescansos() {
        return permDescansos;
    }

    public void setPermDescansos(boolean permDescansos) {
        this.permDescansos = permDescansos;
    }

    public boolean isPermCambios() {
        return permCambios;
    }

    public void setPermCambios(boolean permCambios) {
        this.permCambios = permCambios;
    }

    public boolean isPermMarcaje() {
        return permMarcaje;
    }

    public void setPermMarcaje(boolean permMarcaje) {
        this.permMarcaje = permMarcaje;
    }

    public boolean isPermMiCuenta() {
        return permMiCuenta;
    }

    public void setPermMiCuenta(boolean permMiCuenta) {
        this.permMiCuenta = permMiCuenta;
    }
}
