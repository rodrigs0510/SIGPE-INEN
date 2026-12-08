package Modelo;

import java.time.LocalDate;
import java.time.LocalTime;

/**
 * Modelo POO que representa una fila diaria (dia 1..31) de la Tarjeta de Consulta de Marcaje INEN.
 * Cruza el turno programado en Rol de Turnos con las marcaciones reales registradas.
 */
public class FilaMarcaje {

    private String fechaIso;          // YYYY-MM-DD
    private String fechaFormateada;   // DD/MM/YYYY
    private String feriado;           // "" o "Feriado"
    private String codigoTurno;       // Ej. 86, 87, 26, VC, DM, ""
    private String tipoGuardia;       // DIURNA, NOCTURNA, ADMINISTRATIVO, AUSENTISMO
    private String entradaProgramada; // HH:mm
    private String entradaRegistrada; // HH:mm
    private String salidaProgramada;  // HH:mm
    private String salidaRegistrada;  // HH:mm
    private String falta;             // "", "FALTA", "TARDANZA", o codigo ausentismo (VC/DM/LC)
    private boolean finDeSemana;

    public FilaMarcaje() {
        this.feriado = "";
        this.codigoTurno = "";
        this.tipoGuardia = "";
        this.entradaProgramada = "";
        this.entradaRegistrada = "";
        this.salidaProgramada = "";
        this.salidaRegistrada = "";
        this.falta = "";
    }

    /**
     * Metodo POO de negocio que evalua automaticamente si corresponde FALTA,
     * licencia/vacacion o asistencia regular comparando programacion vs marcacion real.
     */
    public void evaluarEstadoAsistencia(LocalDate fechaDia, LocalDate hoy) {
        if (tipoGuardia != null && "AUSENTISMO".equalsIgnoreCase(tipoGuardia)) {
            this.falta = (codigoTurno != null && !codigoTurno.isEmpty()) ? codigoTurno : "LICENCIA";
            return;
        }
        boolean tieneProgramacion = (entradaProgramada != null && !entradaProgramada.trim().isEmpty());
        boolean marcoEntrada = (entradaRegistrada != null && !entradaRegistrada.trim().isEmpty());

        if (!tieneProgramacion) {
            this.falta = "";
            return;
        }
        if (!marcoEntrada) {
            if (fechaDia.isBefore(hoy)) {
                this.falta = "FALTA";
            } else {
                this.falta = "";
            }
            return;
        }
        // Si marco entrada, verificar tardanza (> 10 min de tolerancia institucional)
        try {
            LocalTime prog = LocalTime.parse(entradaProgramada.trim());
            LocalTime reg = LocalTime.parse(entradaRegistrada.trim());
            if (reg.isAfter(prog.plusMinutes(10))) {
                this.falta = "TARDANZA";
            } else {
                this.falta = "";
            }
        } catch (Exception ignored) {
            this.falta = "";
        }
    }

    public String getFechaIso() {
        return fechaIso;
    }

    public void setFechaIso(String fechaIso) {
        this.fechaIso = fechaIso;
    }

    public String getFechaFormateada() {
        return fechaFormateada;
    }

    public void setFechaFormateada(String fechaFormateada) {
        this.fechaFormateada = fechaFormateada;
    }

    public String getFeriado() {
        return feriado;
    }

    public void setFeriado(String feriado) {
        this.feriado = feriado;
    }

    public String getCodigoTurno() {
        return codigoTurno;
    }

    public void setCodigoTurno(String codigoTurno) {
        this.codigoTurno = codigoTurno;
    }

    public String getTipoGuardia() {
        return tipoGuardia;
    }

    public void setTipoGuardia(String tipoGuardia) {
        this.tipoGuardia = tipoGuardia;
    }

    public String getEntradaProgramada() {
        return entradaProgramada;
    }

    public void setEntradaProgramada(String entradaProgramada) {
        this.entradaProgramada = entradaProgramada;
    }

    public String getEntradaRegistrada() {
        return entradaRegistrada;
    }

    public void setEntradaRegistrada(String entradaRegistrada) {
        this.entradaRegistrada = entradaRegistrada;
    }

    public String getSalidaProgramada() {
        return salidaProgramada;
    }

    public void setSalidaProgramada(String salidaProgramada) {
        this.salidaProgramada = salidaProgramada;
    }

    public String getSalidaRegistrada() {
        return salidaRegistrada;
    }

    public void setSalidaRegistrada(String salidaRegistrada) {
        this.salidaRegistrada = salidaRegistrada;
    }

    public String getFalta() {
        return falta;
    }

    public void setFalta(String falta) {
        this.falta = falta;
    }

    public boolean isFinDeSemana() {
        return finDeSemana;
    }

    public void setFinDeSemana(boolean finDeSemana) {
        this.finDeSemana = finDeSemana;
    }
}
