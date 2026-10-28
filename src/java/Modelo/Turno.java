package Modelo;

public class Turno {
    private int idTurno;
    private String codigo;
    private String descripcion;
    private String horaInicio;
    private String horaFin;
    private String tipoGuardia;
    private double totalHoras;
    private String colorBadge;

    public Turno() {
    }

    public Turno(int idTurno, String codigo, String descripcion, String horaInicio, String horaFin, String tipoGuardia, double totalHoras, String colorBadge) {
        this.idTurno = idTurno;
        this.codigo = codigo;
        this.descripcion = descripcion;
        this.horaInicio = horaInicio;
        this.horaFin = horaFin;
        this.tipoGuardia = tipoGuardia;
        this.totalHoras = totalHoras;
        this.colorBadge = colorBadge;
    }

    public int getIdTurno() {
        return idTurno;
    }

    public void setIdTurno(int idTurno) {
        this.idTurno = idTurno;
    }

    public String getCodigo() {
        return codigo;
    }

    public void setCodigo(String codigo) {
        this.codigo = codigo;
    }

    public String getDescripcion() {
        return descripcion;
    }

    public void setDescripcion(String descripcion) {
        this.descripcion = descripcion;
    }

    public String getHoraInicio() {
        return horaInicio;
    }

    public void setHoraInicio(String horaInicio) {
        this.horaInicio = horaInicio;
    }

    public String getHoraFin() {
        return horaFin;
    }

    public void setHoraFin(String horaFin) {
        this.horaFin = horaFin;
    }

    public String getTipoGuardia() {
        return tipoGuardia;
    }

    public void setTipoGuardia(String tipoGuardia) {
        this.tipoGuardia = tipoGuardia;
    }

    public double getTotalHoras() {
        return totalHoras;
    }

    public void setTotalHoras(double totalHoras) {
        this.totalHoras = totalHoras;
    }

    public String getColorBadge() {
        return colorBadge;
    }

    public void setColorBadge(String colorBadge) {
        this.colorBadge = colorBadge;
    }
}
