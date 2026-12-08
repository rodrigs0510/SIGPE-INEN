package Modelo;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

/**
 * Representa un tramo de vacaciones programadas (ordinarias, adelanto o pendientes)
 * para un colaborador del Departamento de Enfermeria INEN.
 */
public class VacacionRegistro {

    private static final DateTimeFormatter FMT_CORTO = DateTimeFormatter.ofPattern("dd/MM");
    private static final DateTimeFormatter FMT_COMPLETO = DateTimeFormatter.ofPattern("dd/MM/yyyy");

    private int idVacacion;
    private int idPersonal;
    private int idServicio;
    private int periodoAnio;
    private LocalDate fechaInicio;
    private LocalDate fechaFin;
    private int dias;
    private String tipoVacacion = "PROGRAMADA"; // PROGRAMADA | ADELANTO | PENDIENTE
    private boolean esExcepcional;
    private String motivoExcepcional = "";
    private String registradoPor = "";

    public int getIdVacacion() {
        return idVacacion;
    }

    public void setIdVacacion(int idVacacion) {
        this.idVacacion = idVacacion;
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

    public int getPeriodoAnio() {
        return periodoAnio;
    }

    public void setPeriodoAnio(int periodoAnio) {
        this.periodoAnio = periodoAnio;
    }

    public LocalDate getFechaInicio() {
        return fechaInicio;
    }

    public void setFechaInicio(LocalDate fechaInicio) {
        this.fechaInicio = fechaInicio;
    }

    public LocalDate getFechaFin() {
        return fechaFin;
    }

    public void setFechaFin(LocalDate fechaFin) {
        this.fechaFin = fechaFin;
    }

    public int getDias() {
        return dias;
    }

    public void setDias(int dias) {
        this.dias = dias;
    }

    public String getTipoVacacion() {
        return tipoVacacion;
    }

    public void setTipoVacacion(String tipoVacacion) {
        this.tipoVacacion = tipoVacacion != null ? tipoVacacion : "PROGRAMADA";
    }

    public boolean isEsExcepcional() {
        return esExcepcional;
    }

    public void setEsExcepcional(boolean esExcepcional) {
        this.esExcepcional = esExcepcional;
    }

    public String getMotivoExcepcional() {
        return motivoExcepcional;
    }

    public void setMotivoExcepcional(String motivoExcepcional) {
        this.motivoExcepcional = motivoExcepcional != null ? motivoExcepcional : "";
    }

    public String getRegistradoPor() {
        return registradoPor;
    }

    public void setRegistradoPor(String registradoPor) {
        this.registradoPor = registradoPor != null ? registradoPor : "";
    }

    public String getFechaInicioIso() {
        return fechaInicio != null ? fechaInicio.toString() : "";
    }

    public String getFechaFinIso() {
        return fechaFin != null ? fechaFin.toString() : "";
    }

    public String getRangoCorto() {
        if (fechaInicio == null || fechaFin == null) return "";
        if (fechaInicio.getMonthValue() == fechaFin.getMonthValue()
                && fechaInicio.getYear() == fechaFin.getYear()) {
            return String.format("%02d-%02d", fechaInicio.getDayOfMonth(), fechaFin.getDayOfMonth());
        }
        return fechaInicio.format(FMT_CORTO) + "-" + fechaFin.format(FMT_CORTO);
    }

    public String getRangoCompleto() {
        if (fechaInicio == null || fechaFin == null) return "";
        return fechaInicio.format(FMT_COMPLETO) + " al " + fechaFin.format(FMT_COMPLETO);
    }

    public String getEtiquetaTipoCorta() {
        if ("ADELANTO".equalsIgnoreCase(tipoVacacion)) return "ADEL.";
        if ("PENDIENTE".equalsIgnoreCase(tipoVacacion)) return "PEND.";
        return "";
    }

    public int getMesInicio() {
        return fechaInicio != null ? fechaInicio.getMonthValue() : 0;
    }

    public int getMesFin() {
        return fechaFin != null ? fechaFin.getMonthValue() : 0;
    }

    /** Verifica si este tramo cubre al menos un dia del mes/anio indicado. */
    public boolean cubreMes(int anio, int mes) {
        if (fechaInicio == null || fechaFin == null) return false;
        LocalDate inicioMes = LocalDate.of(anio, mes, 1);
        LocalDate finMes = inicioMes.withDayOfMonth(inicioMes.lengthOfMonth());
        return !fechaFin.isBefore(inicioMes) && !fechaInicio.isAfter(finMes);
    }

    /** Devuelve el texto compacto para una celda mensual especifica (ej. "01-15 (15d)"). */
    public String getTextoEnMes(int anio, int mes) {
        if (fechaInicio == null || fechaFin == null) return "";
        LocalDate inicioMes = LocalDate.of(anio, mes, 1);
        LocalDate finMes = inicioMes.withDayOfMonth(inicioMes.lengthOfMonth());
        LocalDate d1 = fechaInicio.isBefore(inicioMes) ? inicioMes : fechaInicio;
        LocalDate d2 = fechaFin.isAfter(finMes) ? finMes : fechaFin;
        if (d2.isBefore(d1)) return "";
        int diasMes = (int) (d2.toEpochDay() - d1.toEpochDay()) + 1;
        return String.format("%02d-%02d (%dd)", d1.getDayOfMonth(), d2.getDayOfMonth(), diasMes);
    }
}
