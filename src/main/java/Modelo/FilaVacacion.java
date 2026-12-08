package Modelo;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;

/**
 * Fila del cuadro anual de Programacion de Vacaciones por servicio.
 * Encapsula la regla de 1 ano de antiguedad desde fecha_inicio_laboral
 * y el control del saldo anual de 30 dias.
 */
public class FilaVacacion {

    public static final int DIAS_ANUALES = 30;
    private static final DateTimeFormatter FMT_DMY = DateTimeFormatter.ofPattern("dd/MM/yyyy");

    private int numeroFila;
    private int idPersonal;
    private int idServicio;
    private String nombreServicio = "";
    private String dni = "";
    private String apellidosNombres = "";
    private String regimen = "";
    private String tipoLetra = "T";
    private String cargo = "";
    private int grupo = 1; // 0 = Supervisora I, 1 = Enfermera/o, 2 = Tecnica/o
    private boolean esSupervisora;
    private LocalDate fechaIngreso;
    private LocalDate fechaHabilitacion; // fechaIngreso + 1 ano
    private int anioConsulta;

    private int diasProgramadosPeriodo;  // dias consumidos del periodo anual consultado (programadas + adelantos)
    private int diasPendientesUsados;    // dias registrados como vacaciones pendientes de periodos previos
    private final List<VacacionRegistro> tramos = new ArrayList<>();

    @SuppressWarnings("unchecked")
    private final List<VacacionRegistro>[] tramosPorMes = new List[13];

    public FilaVacacion() {
        for (int m = 0; m <= 12; m++) {
            tramosPorMes[m] = new ArrayList<>();
        }
    }

    public void setRegimen(String regimen) {
        this.regimen = regimen != null ? regimen : "";
        String r = this.regimen.toUpperCase();
        if (r.contains("NOMBR")) {
            tipoLetra = "N";
        } else if (r.contains("CAS")) {
            tipoLetra = "C";
        } else {
            tipoLetra = "T";
        }
    }

    public void setCargo(String cargo) {
        this.cargo = cargo != null ? cargo : "";
        String c = this.cargo.toUpperCase();
        if (c.contains("SUPERVISOR")) {
            grupo = 0;
            esSupervisora = true;
        } else if (c.contains("TECNIC")) {
            grupo = 2;
        } else {
            grupo = 1;
        }
    }

    public void setFechaIngresoStr(String fechaIso) {
        if (fechaIso != null && fechaIso.trim().length() >= 10) {
            try {
                this.fechaIngreso = LocalDate.parse(fechaIso.trim().substring(0, 10));
                this.fechaHabilitacion = this.fechaIngreso.plusYears(1);
                return;
            } catch (Exception ignored) {
            }
        }
        this.fechaIngreso = null;
        this.fechaHabilitacion = null;
    }

    public void agregarTramo(VacacionRegistro v) {
        if (v == null) return;
        tramos.add(v);
        for (int m = 1; m <= 12; m++) {
            if (v.cubreMes(anioConsulta, m)) {
                tramosPorMes[m].add(v);
            }
        }
        if ("PENDIENTE".equalsIgnoreCase(v.getTipoVacacion()) && v.getPeriodoAnio() != anioConsulta) {
            diasPendientesUsados += v.getDias();
        } else {
            diasProgramadosPeriodo += v.getDias();
        }
    }

    /** True si cumple 1 ano de servicio en algun momento del anio consultado (o antes). */
    public boolean isHabilitadoEnAnio() {
        if (fechaHabilitacion == null) return true;
        LocalDate finAnio = LocalDate.of(anioConsulta, 12, 31);
        return !fechaHabilitacion.isAfter(finAnio);
    }

    /** True si ya cumplio 1 ano de servicio al inicio o durante el mes dado. */
    public boolean isHabilitadoEnMes(int mes) {
        if (fechaHabilitacion == null) return true;
        LocalDate finMes = LocalDate.of(anioConsulta, mes, 1);
        finMes = finMes.withDayOfMonth(finMes.lengthOfMonth());
        return !fechaHabilitacion.isAfter(finMes);
    }

    public int getSaldoDisponible() {
        if (!isHabilitadoEnAnio()) {
            return 0;
        }
        return Math.max(0, DIAS_ANUALES - diasProgramadosPeriodo);
    }

    public String getFechaIngresoCorta() {
        return fechaIngreso != null ? fechaIngreso.format(FMT_DMY) : "--";
    }

    public String getFechaHabilitacionCorta() {
        return fechaHabilitacion != null ? fechaHabilitacion.format(FMT_DMY) : "--";
    }

    public String getFechaHabilitacionIso() {
        return fechaHabilitacion != null ? fechaHabilitacion.toString() : "";
    }

    public int getNumeroFila() { return numeroFila; }
    public void setNumeroFila(int numeroFila) { this.numeroFila = numeroFila; }
    public int getIdPersonal() { return idPersonal; }
    public void setIdPersonal(int idPersonal) { this.idPersonal = idPersonal; }
    public int getIdServicio() { return idServicio; }
    public void setIdServicio(int idServicio) { this.idServicio = idServicio; }
    public String getNombreServicio() { return nombreServicio; }
    public void setNombreServicio(String nombreServicio) { this.nombreServicio = nombreServicio; }
    public String getDni() { return dni; }
    public void setDni(String dni) { this.dni = dni; }
    public String getApellidosNombres() { return apellidosNombres; }
    public void setApellidosNombres(String apellidosNombres) { this.apellidosNombres = apellidosNombres; }
    public String getRegimen() { return regimen; }
    public String getTipoLetra() { return tipoLetra; }
    public String getCargo() { return cargo; }
    public int getGrupo() { return grupo; }
    public boolean isEsSupervisora() { return esSupervisora; }
    public LocalDate getFechaIngreso() { return fechaIngreso; }
    public LocalDate getFechaHabilitacion() { return fechaHabilitacion; }
    public int getAnioConsulta() { return anioConsulta; }
    public void setAnioConsulta(int anioConsulta) { this.anioConsulta = anioConsulta; }
    public int getDiasProgramadosPeriodo() { return diasProgramadosPeriodo; }
    public int getDiasPendientesUsados() { return diasPendientesUsados; }
    public List<VacacionRegistro> getTramos() { return tramos; }
    public List<VacacionRegistro>[] getTramosPorMes() { return tramosPorMes; }
}
