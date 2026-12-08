package Modelo;

import java.util.Locale;

/**
 * Una fila del rol mensual: un colaborador (o una plaza faltante) con sus turnos del 1 al 31.
 */
public class FilaRolTurno {

    public static final int GRUPO_SUPERVISORA = 0;
    public static final int GRUPO_LICENCIADO = 1;
    public static final int GRUPO_TECNICO = 2;

    private int numeroFila;
    private int idPersonal;
    private int idServicio;
    private String nombreServicio;
    private String dni;
    private String apellidosNombres;
    private String regimen;
    private String tipoLetra = "T";   // N, C, T, F (faltante)
    private String cargo;
    private int grupo = GRUPO_LICENCIADO;
    private boolean faltante;
    private boolean esSupervisora;
    private String fechaNacimiento;
    private String fechaIngreso;
    private int metaHoras = 150;      // 150 normal, 144 en el mes de cumplea\u00f1os

    private final String[] codigosPorDia = new String[32];
    private final String[] tiposGuardiaPorDia = new String[32];
    private final double[] horasPorDia = new double[32];

    private int totalDiurnos;
    private int totalNocturnos;
    private double totalHoras;

    public FilaRolTurno() {
        for (int i = 0; i <= 31; i++) {
            codigosPorDia[i] = "";
            tiposGuardiaPorDia[i] = "";
        }
    }

    public int getNumeroFila() {
        return numeroFila;
    }

    public void setNumeroFila(int numeroFila) {
        this.numeroFila = numeroFila;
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

    public String getDni() {
        return dni;
    }

    public void setDni(String dni) {
        this.dni = dni;
    }

    public String getApellidosNombres() {
        return apellidosNombres;
    }

    public void setApellidosNombres(String apellidosNombres) {
        this.apellidosNombres = apellidosNombres;
    }

    public String getRegimen() {
        return regimen;
    }

    public void setRegimen(String regimen) {
        this.regimen = regimen;
        String r = regimen == null ? "" : regimen.toUpperCase();
        if (r.contains("FALTANTE")) {
            tipoLetra = "F";
            faltante = true;
        } else if (r.contains("NOMBR")) {
            tipoLetra = "N";
        } else if (r.contains("CAS")) {
            tipoLetra = "C";
        } else {
            tipoLetra = "T";
        }
    }

    public String getTipoLetra() {
        return tipoLetra;
    }

    public String getCargo() {
        return cargo;
    }

    public void setCargo(String cargo) {
        this.cargo = cargo;
        String c = cargo == null ? "" : cargo.toUpperCase();
        if (c.contains("SUPERVISOR")) {
            grupo = GRUPO_SUPERVISORA;
            esSupervisora = true;
        } else if (c.contains("TECNIC")) {
            grupo = GRUPO_TECNICO;
        } else {
            grupo = GRUPO_LICENCIADO;
        }
    }

    public int getGrupo() {
        return grupo;
    }

    public boolean isFaltante() {
        return faltante;
    }

    public boolean isEsSupervisora() {
        return esSupervisora;
    }

    public String getFechaNacimiento() {
        return fechaNacimiento;
    }

    public void setFechaNacimiento(String fechaNacimiento) {
        this.fechaNacimiento = fechaNacimiento;
    }

    /** Fecha de nacimiento en formato corto DD-MM (ej. 16-02). */
    public String getFechaNacCorta() {
        if (fechaNacimiento != null && fechaNacimiento.length() >= 10) {
            String[] p = fechaNacimiento.split("-");
            if (p.length == 3) {
                return p[2] + "-" + p[1];
            }
        }
        return "--";
    }

    public String getFechaIngreso() {
        return fechaIngreso;
    }

    public void setFechaIngreso(String fechaIngreso) {
        this.fechaIngreso = fechaIngreso;
    }

    /** Fecha de ingreso laboral en formato DD/MM/YYYY (ej. 15/06/2010). */
    public String getFechaIngresoCorta() {
        if (fechaIngreso != null && fechaIngreso.length() >= 10) {
            String[] p = fechaIngreso.substring(0, 10).split("-");
            if (p.length == 3) {
                return p[2] + "/" + p[1] + "/" + p[0];
            }
        }
        return "--";
    }

    public int getMetaHoras() {
        return metaHoras;
    }

    /** Regla INEN: en el mes de su cumplea\u00f1os la meta es 144 h; el resto del a\u00f1o, 150 h. */
    public void calcularMetaHoras(int mesActual) {
        metaHoras = 150;
        if (fechaNacimiento != null && fechaNacimiento.length() >= 10) {
            String[] p = fechaNacimiento.split("-");
            if (p.length == 3) {
                try {
                    if (Integer.parseInt(p[1]) == mesActual) {
                        metaHoras = 144;
                    }
                } catch (NumberFormatException ignored) {
                    // se mantiene 150
                }
            }
        }
    }

    public String[] getCodigosPorDia() {
        return codigosPorDia;
    }

    public String[] getTiposGuardiaPorDia() {
        return tiposGuardiaPorDia;
    }

    public double[] getHorasPorDia() {
        return horasPorDia;
    }

    public void asignarTurnoDia(int dia, String codigo, String tipo, double horas) {
        if (dia >= 1 && dia <= 31) {
            codigosPorDia[dia] = codigo == null ? "" : codigo;
            tiposGuardiaPorDia[dia] = tipo == null ? "" : tipo;
            horasPorDia[dia] = horas;
        }
    }

    public int getTotalDiurnos() {
        return totalDiurnos;
    }

    public int getTotalNocturnos() {
        return totalNocturnos;
    }

    public double getTotalHoras() {
        return totalHoras;
    }

    public void calcularTotales() {
        totalDiurnos = 0;
        totalNocturnos = 0;
        totalHoras = 0.0;
        for (int d = 1; d <= 31; d++) {
            if (codigosPorDia[d] == null || codigosPorDia[d].trim().isEmpty()) {
                continue;
            }
            if (!esSupervisora) {
                if ("DIURNA".equalsIgnoreCase(tiposGuardiaPorDia[d])) {
                    totalDiurnos++;
                } else if ("NOCTURNA".equalsIgnoreCase(tiposGuardiaPorDia[d])) {
                    totalNocturnos++;
                }
            }
            totalHoras += horasPorDia[d];
        }
    }

    public static String formatearHoras(double h) {
        if (Math.abs(h - Math.rint(h)) < 0.005) {
            return String.valueOf((long) Math.rint(h));
        }
        String s = String.format(Locale.US, "%.2f", h);
        return s.endsWith("0") ? s.substring(0, s.length() - 1) : s;
    }

    public String getTotalHorasTexto() {
        return formatearHoras(totalHoras);
    }

    /** vacio | falta | ok | exceso (compara las horas programadas con la meta). */
    public String getEstadoHoras() {
        if (totalHoras < 0.005) {
            return "vacio";
        }
        double dif = totalHoras - metaHoras;
        if (Math.abs(dif) < 0.005) {
            return "ok";
        }
        return dif < 0 ? "falta" : "exceso";
    }

    public String getTituloHoras() {
        double dif = totalHoras - metaHoras;
        String base = "Meta " + metaHoras + " h - Programadas " + getTotalHorasTexto() + " h";
        if (Math.abs(dif) < 0.005) {
            return base + " - Meta cumplida";
        }
        return base + (dif < 0 ? " - Faltan " : " - Exceso de ") + formatearHoras(Math.abs(dif)) + " h";
    }
}
