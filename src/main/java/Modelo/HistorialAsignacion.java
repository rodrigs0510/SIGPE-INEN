package Modelo;

/**
 * Modelo POO que representa un registro en el historial de asignacion de servicio
 * de un colaborador en SIGPE-INEN (regla de 1 solo servicio activo a la vez).
 */
public class HistorialAsignacion {

    private int idHistorial;
    private int idPersonal;
    private int idServicio;
    private String nombreServicio;
    private String fechaInicio;
    private String fechaFin;
    private boolean activo;
    private String motivo;
    private String asignadoPor;

    public int getIdHistorial() {
        return idHistorial;
    }

    public void setIdHistorial(int idHistorial) {
        this.idHistorial = idHistorial;
    }

    public int getIdPersonal() {
        return idPersonal;
    }

    public void setIdPersonal(int idPersonal) {
        this.idPersonal = idPersonal;
    }

    public int getIdServicio() {
        return idServicio;
    }

    public void setIdServicio(int idServicio) {
        this.idServicio = idServicio;
    }

    public String getNombreServicio() {
        return nombreServicio;
    }

    public void setNombreServicio(String nombreServicio) {
        this.nombreServicio = nombreServicio;
    }

    public String getFechaInicio() {
        return fechaInicio;
    }

    public void setFechaInicio(String fechaInicio) {
        this.fechaInicio = fechaInicio;
    }

    public String getFechaFin() {
        return fechaFin;
    }

    public void setFechaFin(String fechaFin) {
        this.fechaFin = fechaFin;
    }

    public boolean isActivo() {
        return activo;
    }

    public void setActivo(boolean activo) {
        this.activo = activo;
    }

    public String getMotivo() {
        return motivo;
    }

    public void setMotivo(String motivo) {
        this.motivo = motivo;
    }

    public String getAsignadoPor() {
        return asignadoPor;
    }

    public void setAsignadoPor(String asignadoPor) {
        this.asignadoPor = asignadoPor;
    }

    /**
     * Metodo POO que formatea el periodo de permanencia en el servicio.
     */
    public String getPeriodoLegible() {
        String ini = (fechaInicio != null && !fechaInicio.isEmpty()) ? fechaInicio : "--";
        if (activo || fechaFin == null || fechaFin.isEmpty()) {
            return ini + " — Actualidad";
        }
        return ini + " — " + fechaFin;
    }
}
