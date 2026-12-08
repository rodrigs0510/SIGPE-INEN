package Modelo;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

// Clase modelo (POO) con los datos del personal de enfermeria
public class Personal {
    private int idPersonal;
    private String tipoDocumento;
    private String dni;
    private String nombres;
    private String apellidos;
    private String sexo;
    private String fechaNacimiento;

    // Contacto y Direccion
    private String celularPersonal;
    private String celularEmergencia;
    private String celularInstitucional;
    private String correo;
    private String direccion;
    private String distrito;

    // Datos Laborales e Historial en el INEN
    private String codigoMarcaje;
    private String grupoOcupacional; // LICENCIADO, TECNICO, ADMINISTRATIVO
    private String cargo;            // Plaza ocupada en el INEN
    private String regimen;          // CAS REGULAR, CAS INDETERMINADO, NOMBRADO (A), TERCERO, DESTACADO (A), CAS COVID 19
    private String fechaInicioLaboral;
    private int idServicio;
    private String nombreServicio;
    private String laboroAnteriormente;
    private String servicioAnterior;

    // Formacion Academica, Especialidades, Posgrado e Idiomas
    private String gradoAcademico;
    private String carrera;
    private String universidadInstituto;
    private String tieneEspecialidad;
    private String especialidad1;
    private String estadoEspecialidad1;
    private String cicloEspecialidad1;
    private String rneEspecialidad1;
    private String tramiteCepEsp1;
    private String tieneEspecialidad2;
    private String especialidad2;
    private String estadoEspecialidad2;
    private String cicloEspecialidad2;
    private String rneEspecialidad2;
    private String tramiteCepEsp2;
    private String tieneMaestria;
    private String mencionMaestria;
    private String estadoMaestria;
    private String tieneDoctorado;
    private String mencionDoctorado;
    private String estadoDoctorado;
    private String idiomas;

    // Colegiatura y Habilitacion CEP (Exclusivo Licenciados en Enfermeria)
    private String colegiaturaCep;
    private String estadoHabilitacion; // HABIL, POR VENCER, NO HABIL, NO APLICA
    private String vigenciaHabilitacion;

    // Archivos Sustentatorios y Fotografia
    private String fotoPerfil;
    private String archivoSunedu;
    private String archivoHabilitacion;
    private String archivoDni;

    // Estado de Validacion del Registro y Nivel/Rol de Acceso
    private String estadoValidacion; // PENDIENTE, APROBADO, OBSERVADO, RECHAZADO
    private String rolSistema;       // TECNICO, LICENCIADO, SUPERVISORA I, SUPERVISORA II, DIRECTORA, ADMINISTRATIVO
    private String nombreUsuario;

    // Ficha Complementaria (Mi Cuenta / Mi Ficha: Bienestar, Salud Ocupacional INEN y Locker)
    private String estadoCivil;
    private int numeroHijos;
    private String tallaChaqueta;
    private String tallaPantalon;
    private String esPersonalRiesgo;
    private String diagnosticoComorbilidad;
    private String tieneLocker;
    private String numeroLocker;
    private String condicionLocker;
    private String ubicacionLocker;
    private String comentariosEntrevista;
    private int datosAdicionalesCompletos;
    private String numeroConvocatoria;
    private double remuneracionMensual;

    public Personal() {
        this.tipoDocumento = "DNI";
        this.grupoOcupacional = "LICENCIADO";
        this.cargo = "ENFERMERA/O";
        this.regimen = "CAS REGULAR";
        this.celularInstitucional = "NO TIENE";
        this.codigoMarcaje = "0000";
        this.universidadInstituto = "NO APLICA";
        this.tieneEspecialidad = "NO";
        this.tramiteCepEsp1 = "NO APLICA";
        this.tieneEspecialidad2 = "NO";
        this.tramiteCepEsp2 = "NO APLICA";
        this.tieneMaestria = "NO";
        this.mencionMaestria = "NINGUNA";
        this.estadoMaestria = "NINGUNO";
        this.tieneDoctorado = "NO";
        this.mencionDoctorado = "NINGUNA";
        this.estadoDoctorado = "NINGUNO";
        this.idiomas = "NINGUNO";
        this.datosAdicionalesCompletos = 0;
        this.colegiaturaCep = "0000";
        this.estadoHabilitacion = "HABIL";
        this.fotoPerfil = "default_nurse.png";
        this.archivoSunedu = "constancia_sunedu.pdf";
        this.archivoHabilitacion = "constancia_cep.pdf";
        this.archivoDni = "documento_identidad.pdf";
        this.estadoValidacion = "PENDIENTE";
        this.rolSistema = "LICENCIADO";
        this.nombreUsuario = "";
        this.estadoCivil = "POR COMPLETAR";
        this.numeroHijos = 0;
        this.tallaChaqueta = "POR COMPLETAR";
        this.tallaPantalon = "POR COMPLETAR";
        this.esPersonalRiesgo = "NO";
        this.diagnosticoComorbilidad = "NINGUNO";
        this.tieneLocker = "NO";
        this.numeroLocker = "NINGUNO";
        this.condicionLocker = "NO APLICA";
        this.ubicacionLocker = "NO APLICA";
        this.numeroConvocatoria = "SIN ESPECIFICAR";
        this.remuneracionMensual = 3500.00;
    }

    /**
     * Metodo de negocio de la entidad Personal: calcula y asigna automaticamente
     * su remuneracion mensual segun su cargo (4500 Especialista, 3500 General, 2300 Tecnico, o monto Admin).
     */
    public double calcularYAsignarRemuneracion(double montoManualAdmin) {
        this.remuneracionMensual = util.CatalogoInenUtil.calcularRemuneracionPorCargo(this.cargo, montoManualAdmin);
        return this.remuneracionMensual;
    }

    /**
     * Calcula cuantos dias faltan para el vencimiento de la habilitacion CEP.
     * Retorna Long.MAX_VALUE si no aplica o no tiene fecha.
     */
    public long getDiasParaVencimientoCep() {
        if (!"LICENCIADO".equalsIgnoreCase(this.grupoOcupacional)
                || this.vigenciaHabilitacion == null
                || this.vigenciaHabilitacion.trim().isEmpty()) {
            return Long.MAX_VALUE;
        }
        try {
            LocalDate vig = LocalDate.parse(this.vigenciaHabilitacion.trim());
            return ChronoUnit.DAYS.between(LocalDate.now(), vig);
        } catch (Exception e) {
            return Long.MAX_VALUE;
        }
    }

    public String getNombreCompletoApellidosNombres() {
        String ape = (apellidos != null) ? apellidos.trim() : "";
        String nom = (nombres != null) ? nombres.trim() : "";
        if (ape.isEmpty() && nom.isEmpty()) return "";
        return (ape + ", " + nom).trim();
    }

    public int getIdPersonal() { return idPersonal; }
    public void setIdPersonal(int idPersonal) { this.idPersonal = idPersonal; }

    public String getTipoDocumento() { return tipoDocumento; }
    public void setTipoDocumento(String tipoDocumento) { this.tipoDocumento = tipoDocumento; }

    public String getDni() { return dni; }
    public void setDni(String dni) { this.dni = dni; }

    public String getNombres() { return nombres; }
    public void setNombres(String nombres) { this.nombres = nombres; }

    public String getApellidos() { return apellidos; }
    public void setApellidos(String apellidos) { this.apellidos = apellidos; }

    public String getSexo() { return sexo; }
    public void setSexo(String sexo) { this.sexo = sexo; }

    public String getFechaNacimiento() { return fechaNacimiento; }
    public void setFechaNacimiento(String fechaNacimiento) { this.fechaNacimiento = fechaNacimiento; }

    public String getCelularPersonal() { return celularPersonal; }
    public void setCelularPersonal(String celularPersonal) { this.celularPersonal = celularPersonal; }

    public String getCelularEmergencia() { return celularEmergencia; }
    public void setCelularEmergencia(String celularEmergencia) { this.celularEmergencia = celularEmergencia; }

    public String getCelularInstitucional() { return celularInstitucional; }
    public void setCelularInstitucional(String celularInstitucional) { this.celularInstitucional = celularInstitucional; }

    public String getCorreo() { return correo; }
    public void setCorreo(String correo) { this.correo = correo; }

    public String getDireccion() { return direccion; }
    public void setDireccion(String direccion) { this.direccion = direccion; }

    public String getDistrito() { return distrito; }
    public void setDistrito(String distrito) { this.distrito = distrito; }

    public String getCodigoMarcaje() { return codigoMarcaje; }
    public void setCodigoMarcaje(String codigoMarcaje) { this.codigoMarcaje = codigoMarcaje; }

    public String getGrupoOcupacional() { return grupoOcupacional; }
    public void setGrupoOcupacional(String grupoOcupacional) { this.grupoOcupacional = grupoOcupacional; }

    public String getCargo() { return cargo; }
    public void setCargo(String cargo) { this.cargo = cargo; }

    public String getRegimen() { return regimen; }
    public void setRegimen(String regimen) { this.regimen = regimen; }

    public String getFechaInicioLaboral() { return fechaInicioLaboral; }
    public void setFechaInicioLaboral(String fechaInicioLaboral) { this.fechaInicioLaboral = fechaInicioLaboral; }
    public String getFechaRegistro() { return fechaInicioLaboral; }
    public void setFechaRegistro(String fechaRegistro) { this.fechaInicioLaboral = fechaRegistro; }

    public int getIdServicio() { return idServicio; }
    public void setIdServicio(int idServicio) { this.idServicio = idServicio; }

    public String getNombreServicio() { return nombreServicio; }
    public void setNombreServicio(String nombreServicio) { this.nombreServicio = nombreServicio; }

    public String getLaboroAnteriormente() { return laboroAnteriormente; }
    public void setLaboroAnteriormente(String laboroAnteriormente) { this.laboroAnteriormente = laboroAnteriormente; }

    public String getServicioAnterior() { return servicioAnterior; }
    public void setServicioAnterior(String servicioAnterior) { this.servicioAnterior = servicioAnterior; }

    public String getGradoAcademico() { return gradoAcademico; }
    public void setGradoAcademico(String gradoAcademico) { this.gradoAcademico = gradoAcademico; }

    public String getCarrera() { return carrera; }
    public void setCarrera(String carrera) { this.carrera = carrera; }

    public String getUniversidadInstituto() { return universidadInstituto; }
    public void setUniversidadInstituto(String universidadInstituto) { this.universidadInstituto = universidadInstituto; }

    public String getTieneEspecialidad() { return tieneEspecialidad; }
    public void setTieneEspecialidad(String tieneEspecialidad) { this.tieneEspecialidad = tieneEspecialidad; }

    public String getEspecialidad1() { return especialidad1; }
    public void setEspecialidad1(String especialidad1) { this.especialidad1 = especialidad1; }

    public String getEstadoEspecialidad1() { return estadoEspecialidad1; }
    public void setEstadoEspecialidad1(String estadoEspecialidad1) { this.estadoEspecialidad1 = estadoEspecialidad1; }

    public String getCicloEspecialidad1() { return cicloEspecialidad1; }
    public void setCicloEspecialidad1(String cicloEspecialidad1) { this.cicloEspecialidad1 = cicloEspecialidad1; }

    public String getRneEspecialidad1() { return rneEspecialidad1; }
    public void setRneEspecialidad1(String rneEspecialidad1) { this.rneEspecialidad1 = rneEspecialidad1; }

    public String getTramiteCepEsp1() { return tramiteCepEsp1; }
    public void setTramiteCepEsp1(String tramiteCepEsp1) { this.tramiteCepEsp1 = tramiteCepEsp1; }

    public String getTieneEspecialidad2() { return tieneEspecialidad2; }
    public void setTieneEspecialidad2(String tieneEspecialidad2) { this.tieneEspecialidad2 = tieneEspecialidad2; }

    public String getEspecialidad2() { return especialidad2; }
    public void setEspecialidad2(String especialidad2) { this.especialidad2 = especialidad2; }

    public String getEstadoEspecialidad2() { return estadoEspecialidad2; }
    public void setEstadoEspecialidad2(String estadoEspecialidad2) { this.estadoEspecialidad2 = estadoEspecialidad2; }

    public String getCicloEspecialidad2() { return cicloEspecialidad2; }
    public void setCicloEspecialidad2(String cicloEspecialidad2) { this.cicloEspecialidad2 = cicloEspecialidad2; }

    public String getRneEspecialidad2() { return rneEspecialidad2; }
    public void setRneEspecialidad2(String rneEspecialidad2) { this.rneEspecialidad2 = rneEspecialidad2; }

    public String getTramiteCepEsp2() { return tramiteCepEsp2; }
    public void setTramiteCepEsp2(String tramiteCepEsp2) { this.tramiteCepEsp2 = tramiteCepEsp2; }

    public String getTieneMaestria() { return tieneMaestria; }
    public void setTieneMaestria(String tieneMaestria) { this.tieneMaestria = tieneMaestria; }

    public String getMencionMaestria() { return mencionMaestria; }
    public void setMencionMaestria(String mencionMaestria) { this.mencionMaestria = mencionMaestria; }

    public String getEstadoMaestria() { return estadoMaestria; }
    public void setEstadoMaestria(String estadoMaestria) { this.estadoMaestria = estadoMaestria; }

    public String getTieneDoctorado() { return tieneDoctorado; }
    public void setTieneDoctorado(String tieneDoctorado) { this.tieneDoctorado = tieneDoctorado; }

    public String getMencionDoctorado() { return mencionDoctorado; }
    public void setMencionDoctorado(String mencionDoctorado) { this.mencionDoctorado = mencionDoctorado; }

    public String getEstadoDoctorado() { return estadoDoctorado; }
    public void setEstadoDoctorado(String estadoDoctorado) { this.estadoDoctorado = estadoDoctorado; }

    public String getIdiomas() { return idiomas; }
    public void setIdiomas(String idiomas) { this.idiomas = idiomas; }

    public String getColegiaturaCep() { return colegiaturaCep; }
    public void setColegiaturaCep(String colegiaturaCep) { this.colegiaturaCep = colegiaturaCep; }

    public String getEstadoHabilitacion() { return estadoHabilitacion; }
    public void setEstadoHabilitacion(String estadoHabilitacion) { this.estadoHabilitacion = estadoHabilitacion; }

    public String getVigenciaHabilitacion() { return vigenciaHabilitacion; }
    public void setVigenciaHabilitacion(String vigenciaHabilitacion) { this.vigenciaHabilitacion = vigenciaHabilitacion; }

    public String getFotoPerfil() { return fotoPerfil; }
    public void setFotoPerfil(String fotoPerfil) { this.fotoPerfil = fotoPerfil; }

    public String getArchivoSunedu() { return archivoSunedu; }
    public void setArchivoSunedu(String archivoSunedu) { this.archivoSunedu = archivoSunedu; }

    public String getArchivoHabilitacion() { return archivoHabilitacion; }
    public void setArchivoHabilitacion(String archivoHabilitacion) { this.archivoHabilitacion = archivoHabilitacion; }

    public String getArchivoDni() { return archivoDni; }
    public void setArchivoDni(String archivoDni) { this.archivoDni = archivoDni; }

    public String getEstadoValidacion() { return estadoValidacion; }
    public void setEstadoValidacion(String estadoValidacion) { this.estadoValidacion = estadoValidacion; }

    public String getEstadoRegistro() { return estadoValidacion; }
    public void setEstadoRegistro(String estadoRegistro) { this.estadoValidacion = estadoRegistro; }

    public String getRolSistema() { return rolSistema; }
    public void setRolSistema(String rolSistema) { this.rolSistema = rolSistema; }

    public String getNombreUsuario() { return nombreUsuario; }
    public void setNombreUsuario(String nombreUsuario) { this.nombreUsuario = nombreUsuario; }

    public String getEstadoCivil() { return estadoCivil; }
    public void setEstadoCivil(String estadoCivil) { this.estadoCivil = estadoCivil; }

    public int getNumeroHijos() { return numeroHijos; }
    public void setNumeroHijos(int numeroHijos) { this.numeroHijos = numeroHijos; }

    public String getTallaChaqueta() { return tallaChaqueta; }
    public void setTallaChaqueta(String tallaChaqueta) { this.tallaChaqueta = tallaChaqueta; }

    public String getTallaPantalon() { return tallaPantalon; }
    public void setTallaPantalon(String tallaPantalon) { this.tallaPantalon = tallaPantalon; }

    public String getEsPersonalRiesgo() { return esPersonalRiesgo; }
    public void setEsPersonalRiesgo(String esPersonalRiesgo) { this.esPersonalRiesgo = esPersonalRiesgo; }

    public String getDiagnosticoComorbilidad() { return diagnosticoComorbilidad; }
    public void setDiagnosticoComorbilidad(String diagnosticoComorbilidad) { this.diagnosticoComorbilidad = diagnosticoComorbilidad; }

    public String getTieneLocker() { return tieneLocker; }
    public void setTieneLocker(String tieneLocker) { this.tieneLocker = tieneLocker; }

    public String getNumeroLocker() { return numeroLocker; }
    public void setNumeroLocker(String numeroLocker) { this.numeroLocker = numeroLocker; }

    public String getCondicionLocker() { return condicionLocker; }
    public void setCondicionLocker(String condicionLocker) { this.condicionLocker = condicionLocker; }

    public String getUbicacionLocker() { return ubicacionLocker; }
    public void setUbicacionLocker(String ubicacionLocker) { this.ubicacionLocker = ubicacionLocker; }

    public String getComentariosEntrevista() { return comentariosEntrevista; }
    public void setComentariosEntrevista(String comentariosEntrevista) { this.comentariosEntrevista = comentariosEntrevista; }

    public int getDatosAdicionalesCompletos() { return datosAdicionalesCompletos; }
    public void setDatosAdicionalesCompletos(int datosAdicionalesCompletos) { this.datosAdicionalesCompletos = datosAdicionalesCompletos; }
    public boolean isDatosAdicionalesCompletos() { return datosAdicionalesCompletos == 1; }

    public String getNumeroConvocatoria() { return numeroConvocatoria; }
    public void setNumeroConvocatoria(String numeroConvocatoria) { this.numeroConvocatoria = numeroConvocatoria; }

    public double getRemuneracionMensual() { return remuneracionMensual; }
    public void setRemuneracionMensual(double remuneracionMensual) { this.remuneracionMensual = remuneracionMensual; }
}
