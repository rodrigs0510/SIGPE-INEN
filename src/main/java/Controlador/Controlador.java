package Controlador;

import Modelo.FilaMarcaje;
import Modelo.FilaRolTurno;
import Modelo.FilaVacacion;
import Modelo.HistorialAsignacion;
import Modelo.Personal;
import Modelo.RolPerfil;
import Modelo.Servicio;
import Modelo.Turno;
import Modelo.Usuario;
import ModeloDAO.AsignacionDAO;
import ModeloDAO.MarcajeDAO;
import ModeloDAO.PersonalDAO;
import ModeloDAO.RolPerfilDAO;
import ModeloDAO.TurnoDAO;
import ModeloDAO.UsuarioDAO;
import ModeloDAO.VacacionDAO;
import java.io.IOException;
import java.util.List;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.time.LocalDate;
import java.util.Base64;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.http.Part;
import java.util.Map;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import util.CatalogoInenUtil;
import util.MonitoreoMetricas;
import util.ReporteExcelPoiUtil;

// Servlet controlador principal (MVC): recibe las acciones, valida sesion y llama a los DAO
@WebServlet(name = "Controlador", urlPatterns = {"/Controlador"})
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,
    maxFileSize = 15 * 1024 * 1024,
    maxRequestSize = 40 * 1024 * 1024
)
public class Controlador extends HttpServlet {

    private static final Logger LOG = LoggerFactory.getLogger(Controlador.class);

    // Rutas de vistas JSP
    String loginPage = "login.jsp";
    String inicioPage = "vistas/listar.jsp";
    String listarPage = "vistas/listar.jsp";
    String addPage = "vistas/add.jsp";
    String miFichaPage = "vistas/mificha.jsp";
    String fichaControlPage = "vistas/mificha.jsp";
    String validarPage = "vistas/validar.jsp";
    String rolesPage = "vistas/roles.jsp";
    String asignacionPage = "vistas/asignacion.jsp";
    String rolConsolidadoPage = "vistas/rol_consolidado.jsp";
    String marcajePage = "vistas/marcaje.jsp";
    String turnosPage = "vistas/turnos.jsp";
    String vacacionesPage = "vistas/vacaciones.jsp";
    String seleccionServicioPage = "vistas/seleccion_servicio.jsp";
    String monitoreoPage = "vistas/monitoreo.jsp";

    // Instancias de los 7 DAO conectados a MySQL
    PersonalDAO personalDao = new PersonalDAO();
    UsuarioDAO usuarioDao = new UsuarioDAO();
    TurnoDAO turnoDao = new TurnoDAO();
    RolPerfilDAO rolPerfilDao = new RolPerfilDAO();
    AsignacionDAO asignacionDao = new AsignacionDAO();
    MarcajeDAO marcajeDao = new MarcajeDAO();
    VacacionDAO vacacionDao = new VacacionDAO();

    private void cargarDatosInicio(HttpServletRequest request) {
        List<Personal> listaAprobados = personalDao.listarAprobados(null);
        List<Personal> listaPendientes = personalDao.listarPendientes();
        List<Servicio> listaServicios = turnoDao.listarServicios();

        int totalActivos = (listaAprobados != null) ? listaAprobados.size() : 0;
        int totalPendientes = (listaPendientes != null) ? listaPendientes.size() : 0;
        int totalServicios = (listaServicios != null) ? listaServicios.size() : 0;

        int totalLicenciados = 0;
        int totalEspecialistas = 0;
        int totalTecnicos = 0;
        int totalAdmin = 0;
        int totalHabilitadosCep = 0;

        if (listaAprobados != null) {
            for (Personal p : listaAprobados) {
                String c = (p.getCargo() != null) ? p.getCargo().toUpperCase() : "";
                if (c.contains("ESPECIALISTA")) {
                    totalEspecialistas++;
                } else if (c.contains("ENFERMERA") || c.contains("LICENCIAD")) {
                    totalLicenciados++;
                } else if (c.contains("TECNIC") || c.contains("TECNIC")) {
                    totalTecnicos++;
                } else {
                    totalAdmin++;
                }

                if (p.getColegiaturaCep() != null && !p.getColegiaturaCep().trim().isEmpty()
                        && !"NO APLICA".equalsIgnoreCase(p.getColegiaturaCep())
                        && !"NINGUNO".equalsIgnoreCase(p.getColegiaturaCep())
                        && !"0000".equals(p.getColegiaturaCep())) {
                    totalHabilitadosCep++;
                }
            }
        }

        request.setAttribute("totalActivos", totalActivos);
        request.setAttribute("totalPendientes", totalPendientes);
        request.setAttribute("totalServicios", totalServicios);
        request.setAttribute("totalLicenciados", totalLicenciados);
        request.setAttribute("totalEspecialistas", totalEspecialistas);
        request.setAttribute("totalTecnicos", totalTecnicos);
        request.setAttribute("totalAdmin", totalAdmin);
        request.setAttribute("totalHabilitadosCep", totalHabilitadosCep);
        request.setAttribute("listaPendientes", listaPendientes);
        request.setAttribute("listaAprobados", listaAprobados);
        request.setAttribute("servicios", listaServicios);
        request.setAttribute("patologiasInen", CatalogoInenUtil.PATOLOGIAS_COMORBILIDAD_INEN);
    }

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("text/html;charset=UTF-8");
        request.setCharacterEncoding("UTF-8");
        String accion = request.getParameter("accion");
        if (accion == null || accion.isEmpty()) {
            accion = "loginForm";
        }

        String destino = loginPage;
        HttpSession session = request.getSession();
        if (haySesion(session)) {
            obtenerPermisosSesion(session);
        }

        switch (accion.toLowerCase()) {
            case "loginform":
                destino = loginPage;
                break;

            case "login":
                String user = request.getParameter("txtUsuario");
                String pass = request.getParameter("txtPassword");
                Usuario u = usuarioDao.validar(user != null ? user.trim() : "", pass != null ? pass.trim() : "");

                if (user == null || user.trim().isEmpty() || pass == null || pass.trim().isEmpty()) {
                    request.setAttribute("error", "Por favor ingrese su usuario y contrase\u00f1a.");
                    destino = loginPage;
                } else if (u == null) {
                    personalDao.registrarAuditoria(user.trim(), "AUTENTICACION", "LOGIN_FALLIDO",
                            "Intento fallido desde IP=" + request.getRemoteAddr(), "WARN");
                    request.setAttribute("error", "Usuario o contrase\u00f1a incorrectos.");
                    destino = loginPage;
                } else {
                    // Guardar datos en sesion y cargar perfil de interruptores del rol (estilo Discord)
                    RolPerfil perfilLogin = rolPerfilDao.obtenerPorNombre(u.getRol());
                    session = request.getSession(true);
                    session.setAttribute("usuario", u.getNombreUsuario());
                    session.setAttribute("rol", perfilLogin.getNombreRol());
                    personalDao.registrarAuditoria(u.getNombreUsuario(), "AUTENTICACION", "LOGIN_EXITOSO",
                            "Ingreso exitoso con rol " + perfilLogin.getNombreRol() + " desde IP=" + request.getRemoteAddr(), "INFO");
                    session.setAttribute("permisosRol", perfilLogin);
                    session.setAttribute("rolOriginal", perfilLogin.getNombreRol());
                    session.setAttribute("nombreCompleto", u.getNombreCompleto());
                    session.setAttribute("idPersonal", u.getIdPersonal());
                    session.setAttribute("idPersonalOriginal", u.getIdPersonal());
                    session.setAttribute("nombreOriginal", u.getNombreCompleto());
                    session.setAttribute("estadoCuenta", u.getEstadoCuenta());
                    session.setAttribute("fotoPerfil", u.getFotoPerfil());

                    // Verificar si completo informacion adicional de su cuenta
                    Personal pSesion = personalDao.list(u.getIdPersonal());
                    boolean faltanDatosAdicionales = (pSesion != null && !pSesion.isDatosAdicionalesCompletos());
                    session.setAttribute("datosAdicionalesCompletos", (pSesion != null && pSesion.isDatosAdicionalesCompletos()) ? 1 : 0);
                    if (faltanDatosAdicionales) {
                        request.setAttribute("mostrarModalDatosAdicionales", true);
                        request.setAttribute("personalSesion", pSesion);
                    } else {
                        request.setAttribute("mostrarModalDatosAdicionales", false);
                    }

                    // Redireccion segun rol y alcance territorial asignado (sin botones artificiales)
                    String rolLoginUp = perfilLogin.getNombreRol() != null ? perfilLogin.getNombreRol().toUpperCase() : "";
                    if (rolLoginUp.contains("SUPERVISOR") && !perfilLogin.esGestionGlobal() && perfilLogin.tienePermiso("turnos")) {
                        // Supervisora I / II entra directamente a la programacion de Rol de Turnos de su servicio
                        response.sendRedirect("Controlador?accion=turnos");
                    } else if (perfilLogin.tienePermiso("directorio")) {
                        response.sendRedirect("Controlador?accion=directorio");
                    } else if (perfilLogin.tienePermiso("turnos")) {
                        response.sendRedirect("Controlador?accion=turnos");
                    } else {
                        response.sendRedirect("Controlador?accion=mificha");
                    }
                    return;
                }
                break;

            case "cambiarvistarol":
                if (session == null || session.getAttribute("usuario") == null) {
                    response.sendRedirect("login.jsp");
                    return;
                }
                response.sendRedirect("Controlador?accion=directorio");
                return;

            case "inicio":
            case "home":
            case "dashboard":
                if (session == null || session.getAttribute("usuario") == null) {
                    response.sendRedirect("login.jsp");
                    return;
                }
                if (esSupervisorOMas(session)) {
                    response.sendRedirect("Controlador?accion=directorio");
                } else {
                    response.sendRedirect("Controlador?accion=mificha");
                }
                return;

            case "logout":
            case "salir":
                if (session != null) {
                    String usrSalir = (String) session.getAttribute("usuario");
                    if (usrSalir != null) {
                        personalDao.registrarAuditoria(usrSalir, "AUTENTICACION", "LOGOUT",
                                "Cierre de sesion desde IP=" + request.getRemoteAddr(), "INFO");
                    }
                    session.invalidate();
                }
                response.sendRedirect("login.jsp");
                return;

            case "exportarexcel":
                if (session == null || session.getAttribute("usuario") == null) {
                    response.sendRedirect("login.jsp");
                    return;
                }
                if (!tieneAccesoModulo(session, "directorio")) {
                    response.sendRedirect("Controlador?accion=mificha");
                    return;
                }
                try {
                    String filtroExcel = request.getParameter("filtro");
                    List<Personal> listaExportar = personalDao.listarAprobados(filtroExcel);
                    byte[] excelBytes = ReporteExcelPoiUtil.generarExcelDirectorioPersonal(listaExportar);
                    String actorExcel = (String) session.getAttribute("usuario");
                    personalDao.registrarAuditoria(actorExcel, "DIRECTORIO_EXCEL_POI", "EXPORTAR_XLS",
                            "Exportacion de padron Excel Apache POI (" + listaExportar.size() + " registros)", "INFO");
                    response.setContentType("application/vnd.ms-excel");
                    response.setHeader("Content-Disposition", "attachment; filename=\"Directorio_Personal_SIGPE_INEN.xls\"");
                    response.setContentLength(excelBytes.length);
                    response.getOutputStream().write(excelBytes);
                    response.getOutputStream().flush();
                    return;
                } catch (Exception exExcel) {
                    LOG.error("Error generando reporte Excel Apache POI: {}", exExcel.getMessage());
                    response.sendRedirect("Controlador?accion=directorio");
                    return;
                }

            case "monitoreo":
                if (session == null || session.getAttribute("usuario") == null) {
                    response.sendRedirect("login.jsp");
                    return;
                }
                if (!esAdminODirectora(session)) {
                    LOG.warn("Acceso denegado a panel de monitoreo para usuario={}", session.getAttribute("usuario"));
                    response.sendRedirect("Controlador?accion=mificha");
                    return;
                }
                request.setAttribute("metricas", MonitoreoMetricas.obtenerResumenCompleto());
                request.setAttribute("ultimosLogs", MonitoreoMetricas.leerUltimasLineasLog(25));
                destino = monitoreoPage;
                break;

            case "fichacontrol":
            case "mifichacontrol":
                response.sendRedirect("Controlador?accion=mificha");
                return;

            case "directorio":
            case "listar":
                if (session == null || session.getAttribute("usuario") == null) {
                    response.sendRedirect("login.jsp");
                    return;
                }
                if (!tieneAccesoModulo(session, "directorio")) {
                    response.sendRedirect("Controlador?accion=mificha");
                    return;
                }
                String filtro = request.getParameter("filtro");
                List<Personal> lista = personalDao.listarAprobados(filtro);
                Map<String, List<Personal>> mapaGrupos = CatalogoInenUtil.agruparPorGrupoOcupacional(lista);
                request.setAttribute("listaPersonal", lista);
                request.setAttribute("servicios", turnoDao.listarServicios());
                request.setAttribute("totalGrupoLicenciado", mapaGrupos.getOrDefault("LICENCIADO", java.util.Collections.emptyList()).size());
                request.setAttribute("totalGrupoTecnico", mapaGrupos.getOrDefault("TECNICO", java.util.Collections.emptyList()).size());
                request.setAttribute("totalGrupoAdministrativo", mapaGrupos.getOrDefault("ADMINISTRATIVO", java.util.Collections.emptyList()).size());
                request.setAttribute("filtroActual", filtro != null ? filtro : "");
                destino = listarPage;
                break;

            case "actualizarnivelrol":
                if (session == null || !esAdminODirectora(session)) {
                    response.sendRedirect("Controlador?accion=directorio");
                    return;
                }
                try {
                    int idPerRol = Integer.parseInt(request.getParameter("idPersonalRol"));
                    String nuevoNivelRol = request.getParameter("cboNivelRol");
                    int idSrvAsig = enteroParam(request, "cboServicioAsignado", 1);
                    String nuevoCargoBase = request.getParameter("cboCargoBase");
                    String actorRol = (String) session.getAttribute("usuario");

                    boolean okRol = personalDao.actualizarRolYServicioPersonal(idPerRol, nuevoNivelRol, idSrvAsig, nuevoCargoBase, actorRol);
                    if (okRol) {
                        Personal pUpd = personalDao.list(idPerRol);
                        request.setAttribute("mensajeExito", "Nivel jerarquico actualizado a " + nuevoNivelRol
                                + " y servicio asignado correctamente para " + (pUpd != null ? pUpd.getApellidos() + ", " + pUpd.getNombres() : ("#" + idPerRol)) + ".");
                    } else {
                        request.setAttribute("error", "No se pudo actualizar el nivel jerarquico del colaborador.");
                    }
                } catch (Exception exRol) {
                    request.setAttribute("error", "Error al actualizar el nivel: " + exRol.getMessage());
                }
                List<Personal> listaRecarga = personalDao.listarAprobados(null);
                Map<String, List<Personal>> mapaGruposRecarga = CatalogoInenUtil.agruparPorGrupoOcupacional(listaRecarga);
                request.setAttribute("listaPersonal", listaRecarga);
                request.setAttribute("servicios", turnoDao.listarServicios());
                request.setAttribute("totalGrupoLicenciado", mapaGruposRecarga.getOrDefault("LICENCIADO", java.util.Collections.emptyList()).size());
                request.setAttribute("totalGrupoTecnico", mapaGruposRecarga.getOrDefault("TECNICO", java.util.Collections.emptyList()).size());
                request.setAttribute("totalGrupoAdministrativo", mapaGruposRecarga.getOrDefault("ADMINISTRATIVO", java.util.Collections.emptyList()).size());
                request.setAttribute("filtroActual", "");
                destino = listarPage;
                break;

            case "registro":
            case "add":
                request.setAttribute("modo", "crear");
                request.setAttribute("servicios", turnoDao.listarServicios());
                request.setAttribute("especialidadesCatalogo", CatalogoInenUtil.ESPECIALIDADES_ENFERMERIA_PERU);
                destino = addPage;
                break;

            case "mificha":
            case "micuenta":
                if (session == null || session.getAttribute("idPersonal") == null) {
                    response.sendRedirect("login.jsp");
                    return;
                }
                int miId = (Integer) session.getAttribute("idPersonal");
                Personal pFicha = personalDao.list(miId);
                request.setAttribute("personal", pFicha);
                request.setAttribute("servicios", turnoDao.listarServicios());
                request.setAttribute("patologiasInen", CatalogoInenUtil.PATOLOGIAS_COMORBILIDAD_INEN);
                request.setAttribute("modo", "editar");
                destino = miFichaPage;
                break;

            case "renovarcolegiatura":
                if (session == null || session.getAttribute("idPersonal") == null) {
                    response.sendRedirect("login.jsp");
                    return;
                }
                try {
                    int idLic = (Integer) session.getAttribute("idPersonal");
                    Personal actualLic = personalDao.list(idLic);
                    String safeDniCep = (actualLic != null && actualLic.getDni() != null) ? actualLic.getDni() : String.valueOf(idLic);
                    String numCep = obtenerParametro(request, "txtColegiaturaCep", "colegiatura_cep");
                    String nuevaVigencia = obtenerParametro(request, "txtVigenciaHab", "txtVigenciaHabilitacion");
                    String pdfSubido = guardarArchivoSubidoOBase64(
                            request, "fileHabilitacion", "txtHabilitacionBase64", "uploads/pdfs", "cep_" + safeDniCep, ".pdf");
                    String archivoFinal = (pdfSubido != null) ? pdfSubido : (actualLic != null ? actualLic.getArchivoHabilitacion() : "constancia_cep.pdf");
                    String usuarioSesion = (String) session.getAttribute("usuario");

                    boolean okCep = personalDao.actualizarHabilitacionCep(idLic, numCep, nuevaVigencia, archivoFinal, usuarioSesion);
                    if (okCep) {
                        request.setAttribute("mensajeExito", "Constancia de Habilitacion Profesional CEP y fecha de vigencia actualizadas correctamente!");
                    } else {
                        request.setAttribute("error", "No se pudo actualizar la Habilitacion CEP. Verifique la fecha ingresada.");
                    }
                } catch (Exception exCep) {
                    request.setAttribute("error", "Error al renovar habilitacion CEP: " + exCep.getMessage());
                }
                int idRecargaCep = (Integer) session.getAttribute("idPersonal");
                request.setAttribute("personal", personalDao.list(idRecargaCep));
                request.setAttribute("servicios", turnoDao.listarServicios());
                request.setAttribute("patologiasInen", CatalogoInenUtil.PATOLOGIAS_COMORBILIDAD_INEN);
                destino = miFichaPage;
                break;

            case "actualizarcomplementaria":
            case "actualizarficha":
                if (session == null || session.getAttribute("idPersonal") == null) {
                    response.sendRedirect("login.jsp");
                    return;
                }
                try {
                    int idPersonalEdit = (Integer) session.getAttribute("idPersonal");
                    Personal perComp = personalDao.list(idPersonalEdit);
                    if (perComp == null) {
                        perComp = new Personal();
                        perComp.setIdPersonal(idPersonalEdit);
                    }

                    // Actualización de datos de contacto y residencia
                    String celPersonal = request.getParameter("txtCelularPersonal");
                    if (CatalogoInenUtil.noVacio(celPersonal)) {
                        perComp.setCelularPersonal(celPersonal.trim());
                    }
                    String celEmerg = request.getParameter("txtCelularEmergencia");
                    if (CatalogoInenUtil.noVacio(celEmerg)) {
                        perComp.setCelularEmergencia(celEmerg.trim());
                    }
                    String celInst = request.getParameter("txtCelularInstitucional");
                    if (CatalogoInenUtil.noVacio(celInst)) {
                        perComp.setCelularInstitucional(celInst.trim());
                    }
                    String correo = request.getParameter("txtCorreo");
                    if (CatalogoInenUtil.noVacio(correo)) {
                        perComp.setCorreo(correo.trim());
                    }
                    String dist = request.getParameter("txtDistrito");
                    if (CatalogoInenUtil.noVacio(dist)) {
                        perComp.setDistrito(dist.trim().toUpperCase());
                    }
                    String dir = request.getParameter("txtDireccion");
                    if (CatalogoInenUtil.noVacio(dir)) {
                        perComp.setDireccion(dir.trim().toUpperCase());
                    }

                    // Actualización de idiomas y datos complementarios
                    String idiomasUpd = request.getParameter("txtIdiomas");
                    if (CatalogoInenUtil.noVacio(idiomasUpd)) {
                        perComp.setIdiomas(CatalogoInenUtil.sanitizarMayusculas(idiomasUpd, "NINGUNO"));
                    }

                    // Datos Familiares y Tallas de Uniforme
                    perComp.setEstadoCivil(CatalogoInenUtil.sanitizarMayusculas(request.getParameter("cboEstadoCivil"), "SOLTERO(A)"));
                    int numHijos = 0;
                    try {
                        numHijos = Integer.parseInt(CatalogoInenUtil.valorPorDefecto(request.getParameter("txtNumeroHijos"), "0"));
                    } catch (NumberFormatException ignored) {}
                    perComp.setNumeroHijos(Math.max(0, numHijos));
                    perComp.setTallaChaqueta(CatalogoInenUtil.sanitizarMayusculas(request.getParameter("cboTallaChaqueta"), "M"));
                    perComp.setTallaPantalon(CatalogoInenUtil.sanitizarMayusculas(request.getParameter("cboTallaPantalon"), "30"));

                    // Salud Ocupacional INEN: Situacion de Riesgo y Comorbilidad
                    String esRiesgo = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("txtEsPersonalRiesgo"), "NO");
                    perComp.setEsPersonalRiesgo("SI".equals(esRiesgo) ? "SI" : "NO");
                    if ("SI".equals(perComp.getEsPersonalRiesgo())) {
                        String patologia = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("cboDiagnosticoComorbilidad"), "OTRO");
                        String otraPat = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("txtOtraComorbilidad"), "");
                        if ("OTRO".equals(patologia) && CatalogoInenUtil.noVacio(otraPat)) {
                            perComp.setDiagnosticoComorbilidad("OTRO: " + otraPat);
                        } else {
                            perComp.setDiagnosticoComorbilidad(patologia);
                        }
                    } else {
                        perComp.setDiagnosticoComorbilidad("NINGUNO");
                    }

                    // Asignacion de Locker en el INEN
                    String tieneLocker = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("txtTieneLocker"), "NO");
                    perComp.setTieneLocker("SI".equals(tieneLocker) ? "SI" : "NO");
                    if ("SI".equals(perComp.getTieneLocker())) {
                        perComp.setNumeroLocker(CatalogoInenUtil.sanitizarMayusculas(request.getParameter("txtNumeroLocker"), "S/N"));
                        perComp.setCondicionLocker(CatalogoInenUtil.sanitizarMayusculas(request.getParameter("cboCondicionLocker"), "USO INDIVIDUAL"));
                        perComp.setUbicacionLocker(CatalogoInenUtil.sanitizarMayusculas(request.getParameter("cboUbicacionLocker"), "ENFERMERIA"));
                    } else {
                        perComp.setNumeroLocker("NINGUNO");
                        perComp.setCondicionLocker("NO APLICA");
                        perComp.setUbicacionLocker("NO APLICA");
                    }

                    String actorComp = (String) session.getAttribute("usuario");
                    personalDao.actualizarFichaComplementaria(perComp, actorComp);
                    Personal perActualizado = personalDao.list(idPersonalEdit);
                    session.setAttribute("datosAdicionalesCompletos", 1);
                    session.setAttribute("personalSesion", perActualizado);
                    request.setAttribute("personal", perActualizado);
                    request.setAttribute("servicios", turnoDao.listarServicios());
                    request.setAttribute("patologiasInen", CatalogoInenUtil.PATOLOGIAS_COMORBILIDAD_INEN);
                    request.setAttribute("mensajeExito", "Informacion adicional actualizada correctamente en su cuenta.");
                } catch (Exception ex) {
                    request.setAttribute("error", "Error actualizando informacion adicional: " + ex.getMessage());
                }
                destino = miFichaPage;
                break;

            case "guardardatosadicionales":
                if (session == null || session.getAttribute("idPersonal") == null) {
                    response.sendRedirect("login.jsp");
                    return;
                }
                try {
                    int idPerAdic = (Integer) session.getAttribute("idPersonal");
                    String idiomasAdic = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("txtIdiomas"), "NINGUNO");
                    String estadoCivilAdic = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("cboEstadoCivil"), "SOLTERO(A)");
                    int numHijosAdic = 0;
                    try {
                        numHijosAdic = Integer.parseInt(CatalogoInenUtil.valorPorDefecto(request.getParameter("txtNumeroHijos"), "0"));
                    } catch (NumberFormatException ignored) {}
                    String tallaChaqAdic = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("cboTallaChaqueta"), "M");
                    String tallaPantAdic = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("cboTallaPantalon"), "30");
                    String esRiesgoAdic = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("txtEsPersonalRiesgo"), "NO");
                    String patologiaAdic = "NINGUNO";
                    if ("SI".equals(esRiesgoAdic)) {
                        String diag = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("cboDiagnosticoComorbilidad"), "OTRO");
                        String otroDiag = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("txtOtraComorbilidad"), "");
                        patologiaAdic = ("OTRO".equals(diag) && CatalogoInenUtil.noVacio(otroDiag)) ? ("OTRO: " + otroDiag) : diag;
                    }
                    String tieneLockAdic = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("txtTieneLocker"), "NO");
                    String numLockAdic = "NINGUNO";
                    String condLockAdic = "NO APLICA";
                    String ubicLockAdic = "NO APLICA";
                    if ("SI".equals(tieneLockAdic)) {
                        numLockAdic = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("txtNumeroLocker"), "S/N");
                        condLockAdic = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("cboCondicionLocker"), "USO INDIVIDUAL");
                        ubicLockAdic = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("cboUbicacionLocker"), "ENFERMERIA");
                    }

                    String actorAdic = (String) session.getAttribute("usuario");
                    boolean guardadoOk = personalDao.guardarDatosAdicionales(idPerAdic, idiomasAdic, estadoCivilAdic, numHijosAdic,
                            tallaChaqAdic, tallaPantAdic, esRiesgoAdic, patologiaAdic, tieneLockAdic, numLockAdic,
                            condLockAdic, ubicLockAdic, actorAdic);

                    if (guardadoOk) {
                        session.setAttribute("datosAdicionalesCompletos", 1);
                        session.setAttribute("personalSesion", personalDao.list(idPerAdic));
                        request.setAttribute("mostrarModalDatosAdicionales", false);
                        request.setAttribute("mensajeExito", "Informacion adicional registrada correctamente en su cuenta.");
                    } else {
                        request.setAttribute("error", "No se pudo registrar la informacion adicional. Intente nuevamente.");
                    }
                } catch (Exception exAdic) {
                    request.setAttribute("error", "Error al procesar la informacion adicional: " + exAdic.getMessage());
                }
                response.sendRedirect("Controlador?accion=mificha");
                return;

            case "guardar":
            case "guardarregistro":
                try {
                    Personal nuevoPersonal = extraerDatosFormulario(request);
                    if (!CatalogoInenUtil.esRegimenValidoParaGrupo(nuevoPersonal.getRegimen(), nuevoPersonal.getGrupoOcupacional())) {
                        request.setAttribute("errorRegistro", "El regimen TERCERO aplica unicamente a Licenciados y Tecnicos en Enfermeria, no a Personal Administrativo.");
                        request.setAttribute("servicios", turnoDao.listarServicios());
                        destino = addPage;
                        break;
                    }
                    String userProv = Usuario.generarUsernameAutomatico(
                            nuevoPersonal.getNombres(),
                            nuevoPersonal.getApellidos(),
                            nuevoPersonal.getDni()
                    );
                    String passProv = Usuario.generarPasswordAutomatico(nuevoPersonal.getDni());

                    boolean creado = personalDao.registrarPersonalYUsuario(nuevoPersonal, userProv, passProv);
                    if (creado) {
                        request.setAttribute("mensajeExito", "Ficha registrada correctamente. El personal administrativo validara su informacion para habilitar su acceso.");
                        destino = loginPage;
                    } else {
                        request.setAttribute("errorRegistro", "No se pudo registrar la ficha. Verifique los datos ingresados.");
                        request.setAttribute("servicios", turnoDao.listarServicios());
                        destino = addPage;
                    }
                } catch (Exception e) {
                    System.err.println("Error en guardarregistro:  " + e.getMessage());
                    request.setAttribute("errorRegistro", "Error en el registro: " + e.getMessage());
                    request.setAttribute("servicios", turnoDao.listarServicios());
                    destino = addPage;
                }
                break;

            case "verificardni":
                response.setContentType("application/json;charset=UTF-8");
                String dniQuery = request.getParameter("dni");
                String cleanDni = dniQuery != null ? dniQuery.trim().replaceAll("[^0-9]", "") : "";
                StringBuilder jsonDni = new StringBuilder();
                if (cleanDni.length() == 8) {
                    Personal perExistente = personalDao.buscarPorDni(cleanDni);
                    if (perExistente != null) {
                        jsonDni.append("{\"existe\":true,")
                               .append("\"id\":").append(perExistente.getIdPersonal()).append(",")
                               .append("\"nombres\":\"").append(escJson(perExistente.getNombres())).append("\",")
                               .append("\"apellidos\":\"").append(escJson(perExistente.getApellidos())).append("\",")
                               .append("\"estado\":\"").append(escJson(perExistente.getEstadoRegistro())).append("\",")
                               .append("\"cargo\":\"").append(escJson(perExistente.getCargo())).append("\"}");
                    } else {
                        jsonDni.append("{\"existe\":false}");
                    }
                } else {
                    jsonDni.append("{\"existe\":false}");
                }
                response.getWriter().print(jsonDni.toString());
                return;

            case "validar":
            case "solicitudes":
                if (session == null || session.getAttribute("usuario") == null) {
                    response.sendRedirect("login.jsp");
                    return;
                }
                if (!tieneAccesoModulo(session, "solicitudes")) {
                    response.sendRedirect("Controlador?accion=mificha");
                    return;
                }
                List<Personal> pendientes = personalDao.listarPendientes();
                request.setAttribute("listaPendientes", pendientes);
                request.setAttribute("servicios", turnoDao.listarServicios());
                destino = validarPage;
                break;

            case "roles":
            case "crearrolsistema":
            case "guardarpermisosrol":
            case "eliminarrolsistema":
            case "asignarrolpersonal":
                destino = manejarRolesYAccesos(accion.toLowerCase(), request, response, session);
                if (destino == null) {
                    return;
                }
                break;

            case "asignacion":
            case "guardarasignacionservicio":
            case "historialasignacion":
                destino = manejarAsignacionPersonal(accion.toLowerCase(), request, response, session);
                if (destino == null) {
                    return;
                }
                break;

            case "rolconsolidado":
                destino = manejarRolConsolidado(request, response, session);
                if (destino == null) {
                    return;
                }
                break;

            case "marcaje":
            case "consultamarcaje":
            case "registrarmarcaje":
            case "reloj":
            case "buscarreloj":
            case "marcarenvivo":
                destino = manejarConsultaMarcaje(accion.toLowerCase(), request, response, session);
                if (destino == null) {
                    return;
                }
                break;

            case "cambiarestado":
                if (session == null || !tieneAccesoModulo(session, "solicitudes")) {
                    response.sendRedirect("login.jsp");
                    return;
                }
                try {
                    int idPersonal = Integer.parseInt(request.getParameter("id"));
                    String nuevoEstado = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("estado"), "APROBADO");
                    String cargoRecibido = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("cargo"), "ENFERMERA/O");
                    String rolBaseAuto = CatalogoInenUtil.determinarRolBasePorCargo(cargoRecibido);
                    String comentarios = request.getParameter("comentarios");

                    double montoAdminEdit = 0.0;
                    try {
                        String mStr = request.getParameter("remuneracionMensual");
                        if (CatalogoInenUtil.noVacio(mStr)) {
                            montoAdminEdit = Double.parseDouble(mStr.trim().replace(",", ""));
                        }
                    } catch (NumberFormatException ignored) {}

                    boolean ok = false;
                    if (CatalogoInenUtil.noVacio(request.getParameter("nombres"))) {
                        Personal pEdit = new Personal();
                        pEdit.setIdPersonal(idPersonal);
                        pEdit.setTipoDocumento(request.getParameter("tipoDocumento"));
                        pEdit.setDni(request.getParameter("dni"));
                        pEdit.setNombres(request.getParameter("nombres"));
                        pEdit.setApellidos(request.getParameter("apellidos"));
                        pEdit.setSexo(request.getParameter("sexo"));
                        pEdit.setFechaNacimiento(request.getParameter("fechaNacimiento"));
                        pEdit.setCelularPersonal(request.getParameter("celularPersonal"));
                        pEdit.setCelularEmergencia(request.getParameter("celularEmergencia"));
                        pEdit.setCorreo(request.getParameter("correo"));
                        pEdit.setDistrito(request.getParameter("distrito"));
                        pEdit.setDireccion(request.getParameter("direccion"));
                        pEdit.setCargo(cargoRecibido);
                        pEdit.setRegimen(request.getParameter("regimen"));
                        pEdit.setCodigoMarcaje(request.getParameter("codigoMarcaje"));
                        pEdit.setIdServicio(enteroParam(request, "idServicio", 1));
                        pEdit.setFechaInicioLaboral(request.getParameter("fechaInicioLaboral"));
                        pEdit.setLaboroAnteriormente(request.getParameter("laboroAnteriormente"));
                        pEdit.setServicioAnterior(request.getParameter("servicioAnterior"));
                        pEdit.setNumeroConvocatoria(CatalogoInenUtil.sanitizarMayusculas(request.getParameter("numeroConvocatoria"), "SIN ESPECIFICAR"));
                        pEdit.calcularYAsignarRemuneracion(montoAdminEdit);
                        pEdit.setGradoAcademico(request.getParameter("gradoAcademico"));
                        pEdit.setCarrera(request.getParameter("carrera"));
                        pEdit.setTieneEspecialidad(request.getParameter("tieneEspecialidad"));
                        pEdit.setEspecialidad1(request.getParameter("especialidad1"));
                        pEdit.setEstadoEspecialidad1(request.getParameter("estadoEspecialidad1"));
                        pEdit.setRneEspecialidad1(request.getParameter("rneEspecialidad1"));
                        pEdit.setTieneEspecialidad2(request.getParameter("tieneEspecialidad2"));
                        pEdit.setEspecialidad2(request.getParameter("especialidad2"));
                        pEdit.setEstadoEspecialidad2(request.getParameter("estadoEspecialidad2"));
                        pEdit.setRneEspecialidad2(request.getParameter("rneEspecialidad2"));
                        pEdit.setTieneMaestria(request.getParameter("tieneMaestria"));
                        pEdit.setMencionMaestria(request.getParameter("mencionMaestria"));
                        pEdit.setEstadoMaestria(request.getParameter("estadoMaestria"));
                        pEdit.setTieneDoctorado(request.getParameter("tieneDoctorado"));
                        pEdit.setMencionDoctorado(request.getParameter("mencionDoctorado"));
                        pEdit.setEstadoDoctorado(request.getParameter("estadoDoctorado"));
                        pEdit.setColegiaturaCep(request.getParameter("colegiaturaCep"));
                        pEdit.setEstadoHabilitacion(request.getParameter("estadoHabilitacion"));
                        pEdit.setVigenciaHabilitacion(request.getParameter("vigenciaHabilitacion"));

                        ok = personalDao.actualizarValidacionYExpediente(pEdit, nuevoEstado, rolBaseAuto, comentarios);
                    } else {
                        Integer idServicioParam = enteroParam(request, "idServicio", 1);
                        String codigoMarcaje = request.getParameter("codigoMarcaje");
                        String regimen = request.getParameter("regimen");
                        ok = personalDao.actualizarEstadoValidacion(idPersonal, nuevoEstado, idServicioParam, rolBaseAuto, comentarios, codigoMarcaje, regimen);
                    }
                    
                    if (ok && "APROBADO".equalsIgnoreCase(nuevoEstado)) {
                        Personal pAprobado = personalDao.list(idPersonal);
                        if (pAprobado != null) {
                            request.setAttribute("aprobadoReciente", pAprobado);
                            String usuarioAsignado = personalDao.obtenerNombreUsuarioPorPersonal(idPersonal);
                            if (usuarioAsignado == null || usuarioAsignado.isEmpty()) {
                                usuarioAsignado = Usuario.generarUsernameAutomatico(
                                        pAprobado.getNombres(), pAprobado.getApellidos(), pAprobado.getDni());
                            }
                            String claveAsignada = personalDao.obtenerClaveInicialPorPersonal(idPersonal, pAprobado.getDni());
                            request.setAttribute("usuarioProv", usuarioAsignado);
                            request.setAttribute("claveProv", claveAsignada);
                            request.setAttribute("mensajeExito", "Expediente de " + pAprobado.getNombres() + " " + pAprobado.getApellidos() + " revisado y APROBADO. Se generaron automaticamente sus credenciales institucionales (Usuario: " + usuarioAsignado + ").");
                        }
                    } else if (ok) {
                        request.setAttribute("mensajeExito", "Avance de revision, datos editados y comentario guardados correctamente en la solicitud #" + idPersonal + ".");
                    }
                } catch (Exception ex) {
                    System.err.println("Error al procesar cambio de estado: " + ex.getMessage());
                    request.setAttribute("error", "Error procesando el cambio de estado: " + ex.getMessage());
                }
                List<Personal> pendientesActualizados = personalDao.listarPendientes();
                request.setAttribute("listaPendientes", pendientesActualizados);
                request.setAttribute("servicios", turnoDao.listarServicios());
                destino = validarPage;
                break;

            case "servicios":
            case "seleccionarservicio":
            case "turnos":
            case "rolturnos":
                destino = manejarTurnos(accion.toLowerCase(), request, response, session);
                if (destino == null) {
                    return;
                }
                break;

            case "vacaciones":
            case "programarvacacion":
            case "eliminarvacacion":
                destino = manejarVacaciones(accion.toLowerCase(), request, response, session);
                if (destino == null) {
                    return;
                }
                break;

            case "asignarturno":
            case "buscarpersonal":
            case "agregarpersonal":
            case "quitarpersonal":
            case "agregarfaltante":
            case "guardarrol":
            case "reabrirrol":
                manejarAccionTurnoAjax(accion.toLowerCase(), request, response, session);
                return;

            default:
                destino = loginPage;
                break;
        }

        RequestDispatcher dispatcher = request.getRequestDispatcher(destino);
        dispatcher.forward(request, response);
    }

    // ====================================================================================
    //  MODULO ROL DE TURNOS Y PERMISOS JERARQUICOS
    // ====================================================================================

    private static final int ANIO_DEFECTO = 2026;
    private static final int MES_DEFECTO = 12;
    private static final String[] MESES = {"", "ENERO", "FEBRERO", "MARZO", "ABRIL", "MAYO", "JUNIO",
        "JULIO", "AGOSTO", "SETIEMBRE", "OCTUBRE", "NOVIEMBRE", "DICIEMBRE"};

    private boolean haySesion(HttpSession s) {
        return s != null && s.getAttribute("usuario") != null;
    }

    private RolPerfil obtenerPermisosSesion(HttpSession s) {
        if (s == null || s.getAttribute("usuario") == null) {
            return new RolPerfil();
        }
        String rolSesion = (String) s.getAttribute("rol");
        RolPerfil guardado = (RolPerfil) s.getAttribute("permisosRol");
        if (guardado != null && rolSesion != null && guardado.getNombreRol() != null
                && guardado.getNombreRol().equalsIgnoreCase(RolPerfilDAO.normalizarAliasRol(rolSesion))) {
            return guardado;
        }
        RolPerfil cargado = rolPerfilDao.obtenerPorNombre(rolSesion);
        s.setAttribute("rol", cargado.getNombreRol());
        s.setAttribute("permisosRol", cargado);
        return cargado;
    }

    private boolean tieneAccesoModulo(HttpSession s, String modulo) {
        if (!haySesion(s)) return false;
        return obtenerPermisosSesion(s).tienePermiso(modulo);
    }

    private String manejarRolesYAccesos(String accion, HttpServletRequest request, HttpServletResponse response, HttpSession session)
            throws IOException {
        boolean esAjax = "1".equals(request.getParameter("ajax"))
                || "XMLHttpRequest".equalsIgnoreCase(request.getHeader("X-Requested-With"));

        if (!haySesion(session)) {
            if (esAjax) {
                responderJson(response, false, "Su sesion ha expirado.", null);
            } else {
                response.sendRedirect("login.jsp");
            }
            return null;
        }
        if (!tieneAccesoModulo(session, "roles") && !esAdminODirectora(session)) {
            if (esAjax) {
                responderJson(response, false, "No cuenta con permisos para gestionar roles y accesos.", null);
            } else {
                response.sendRedirect("Controlador?accion=mificha");
            }
            return null;
        }

        int idRolSeleccionado = enteroParam(request, "idRol", 0);

        if ("crearrolsistema".equals(accion)) {
            RolPerfil nuevo = new RolPerfil();
            nuevo.setNombreRol(obtenerParametro(request, "txtNombreNuevoRol", "nombreRol"));
            nuevo.setDescripcion(obtenerParametro(request, "txtDescNuevoRol", "descripcion"));
            nuevo.setColorHex(CatalogoInenUtil.valorPorDefecto(obtenerParametro(request, "txtColorNuevoRol", "colorHex"), "#0284c7"));
            nuevo.setTipoAlcance(CatalogoInenUtil.valorPorDefecto(obtenerParametro(request, "cboAlcanceNuevoRol", "tipoAlcance"), "PROPIO"));
            nuevo.setPermTurnos(true);
            nuevo.setPermVacaciones(true);
            nuevo.setPermDescansos(true);
            nuevo.setPermCambios(true);
            nuevo.setPermMiCuenta(true);

            int idCreado = rolPerfilDao.crearRol(nuevo);
            if (idCreado > 0) {
                response.sendRedirect("Controlador?accion=roles&idRol=" + idCreado + "&msg=creado");
            } else {
                response.sendRedirect("Controlador?accion=roles&err=duplicado");
            }
            return null;
        }

        if ("guardarpermisosrol".equals(accion)) {
            int idRolEdit = enteroParam(request, "idRolEdit", idRolSeleccionado);
            RolPerfil edit = new RolPerfil();
            edit.setIdRol(idRolEdit);
            edit.setNombreRol(obtenerParametro(request, "txtNombreRolEdit", "nombreRol"));
            edit.setDescripcion(obtenerParametro(request, "txtDescripcionRolEdit", "descripcion"));
            edit.setColorHex(CatalogoInenUtil.valorPorDefecto(obtenerParametro(request, "txtColorRolEdit", "colorHex"), "#0284c7"));
            edit.setTipoAlcance(CatalogoInenUtil.valorPorDefecto(obtenerParametro(request, "cboAlcanceRolEdit", "tipoAlcance"), "PROPIO"));

            edit.setPermDirectorio(esCheckActivo(request, "perm_directorio"));
            edit.setPermSolicitudes(esCheckActivo(request, "perm_solicitudes"));
            edit.setPermRoles(esCheckActivo(request, "perm_roles"));
            edit.setPermAsignacion(esCheckActivo(request, "perm_asignacion"));
            edit.setPermTurnos(esCheckActivo(request, "perm_turnos"));
            edit.setPermVacaciones(esCheckActivo(request, "perm_vacaciones"));
            edit.setPermDescansos(esCheckActivo(request, "perm_descansos"));
            edit.setPermCambios(esCheckActivo(request, "perm_cambios"));
            edit.setPermMarcaje(esCheckActivo(request, "perm_marcaje"));
            edit.setPermMiCuenta(true);

            RolPerfil previo = rolPerfilDao.obtenerPorId(idRolEdit);
            boolean ok = rolPerfilDao.actualizarPermisosYDatosRol(edit);
            if (ok) {
                RolPerfil actualizado = rolPerfilDao.obtenerPorId(idRolEdit);
                String miRolActual = (String) session.getAttribute("rol");
                if (actualizado != null && previo != null && miRolActual != null
                        && (miRolActual.equalsIgnoreCase(previo.getNombreRol()) || miRolActual.equalsIgnoreCase(actualizado.getNombreRol()))) {
                    session.setAttribute("rol", actualizado.getNombreRol());
                    session.setAttribute("permisosRol", actualizado);
                }
                if (esAjax) {
                    String extra = actualizado != null
                            ? "\"activos\":" + actualizado.getTotalPermisosActivos() + ",\"nombreRol\":\"" + escJson(actualizado.getNombreRol()) + "\""
                            : null;
                    responderJson(response, true, "Permisos e interruptores del rol guardados correctamente.", extra);
                    return null;
                }
                response.sendRedirect("Controlador?accion=roles&idRol=" + idRolEdit + "&msg=guardado");
                return null;
            } else {
                if (esAjax) {
                    responderJson(response, false, "No se pudieron guardar los permisos del rol.", null);
                    return null;
                }
                response.sendRedirect("Controlador?accion=roles&idRol=" + idRolEdit + "&err=guardar");
                return null;
            }
        }

        if ("eliminarrolsistema".equals(accion)) {
            int idEliminar = enteroParam(request, "idRolEliminar", 0);
            boolean okDel = rolPerfilDao.eliminarRolPersonalizado(idEliminar);
            response.sendRedirect("Controlador?accion=roles&msg=" + (okDel ? "eliminado" : "protegido"));
            return null;
        }

        if ("asignarrolpersonal".equals(accion)) {
            int idPersonalAsig = enteroParam(request, "idPersonal", 0);
            String cargoNuevo = obtenerParametro(request, "cargo", "cboCargo");
            String rolNuevo = obtenerParametro(request, "rol", "cboRol");
            String[] srvArr = request.getParameterValues("serviciosAlcance");
            List<Integer> listaAlcance = new java.util.ArrayList<>();
            if (srvArr != null) {
                for (String sId : srvArr) {
                    if (sId != null && !sId.trim().isEmpty()) {
                        for (String token : sId.split(",")) {
                            try {
                                int parsed = Integer.parseInt(token.trim());
                                if (parsed > 0) listaAlcance.add(parsed);
                            } catch (NumberFormatException ignored) {}
                        }
                    }
                }
            }

            boolean okAsig = rolPerfilDao.asignarCargoYRolPersonal(idPersonalAsig, cargoNuevo, rolNuevo, listaAlcance);
            if (okAsig) {
                Integer miIdPer = (Integer) session.getAttribute("idPersonal");
                if (miIdPer != null && miIdPer == idPersonalAsig) {
                    RolPerfil nuevoMiPerfil = rolPerfilDao.obtenerPorNombre(rolNuevo);
                    session.setAttribute("rol", nuevoMiPerfil.getNombreRol());
                    session.setAttribute("permisosRol", nuevoMiPerfil);
                }
            }
            if (esAjax) {
                RolPerfil rpInfo = rolPerfilDao.obtenerPorNombre(rolNuevo);
                String extra = "\"rolAsignado\":\"" + escJson(rpInfo.getNombreRol()) + "\",\"colorHex\":\"" + escJson(rpInfo.getColorHex()) + "\"";
                responderJson(response, okAsig,
                        okAsig ? "Cargo y rol actualizados correctamente en el directorio." : "No se pudo asignar el rol.",
                        extra);
                return null;
            }
            response.sendRedirect("Controlador?accion=roles&idRol=" + idRolSeleccionado + "&msg=" + (okAsig ? "asignado" : "errasig"));
            return null;
        }

        // Vista principal de Roles y Accesos (accion=roles)
        List<RolPerfil> listaRoles = rolPerfilDao.listarRoles();
        RolPerfil rolSeleccionado = null;
        if (idRolSeleccionado > 0) {
            for (RolPerfil r : listaRoles) {
                if (r.getIdRol() == idRolSeleccionado) {
                    rolSeleccionado = r;
                    break;
                }
            }
        }
        if (rolSeleccionado == null && !listaRoles.isEmpty()) {
            rolSeleccionado = listaRoles.get(0);
        }

        List<Personal> directorioPersonal = personalDao.listarAprobados(null);
        List<Servicio> serviciosInen = turnoDao.listarServicios();
        Map<Integer, List<Integer>> mapaAlcance = rolPerfilDao.obtenerMapaAlcanceServicios();

        request.setAttribute("listaRoles", listaRoles);
        request.setAttribute("rolSeleccionado", rolSeleccionado);
        request.setAttribute("listaPersonal", directorioPersonal);
        request.setAttribute("servicios", serviciosInen);
        request.setAttribute("mapaAlcance", mapaAlcance);
        return rolesPage;
    }

    private boolean esCheckActivo(HttpServletRequest request, String param) {
        String v = request.getParameter(param);
        return v != null && ("1".equals(v) || "true".equalsIgnoreCase(v) || "on".equalsIgnoreCase(v));
    }

    private boolean esAdminODirectora(HttpSession s) {
        if (s == null) return false;
        String r = (String) s.getAttribute("rol");
        if (r == null) return false;
        r = r.toUpperCase();
        return r.contains("ADMINISTRATIV") || r.contains("DIRECTORA") || obtenerPermisosSesion(s).tienePermiso("roles");
    }

    private boolean esSupervisorOMas(HttpSession s) {
        if (s == null) return false;
        String r = (String) s.getAttribute("rol");
        if (r == null) return false;
        r = r.toUpperCase();
        return r.contains("ADMINISTRATIV")
                || r.contains("DIRECTORA")
                || r.contains("SUPERVISOR")
                || obtenerPermisosSesion(s).tienePermiso("directorio");
    }

    private boolean esAdministrativo(HttpSession s) {
        return esSupervisorOMas(s);
    }

    private int enteroParam(HttpServletRequest request, String nombre, int defecto) {
        String v = request.getParameter(nombre);
        if (v == null || v.trim().isEmpty()) {
            return defecto;
        }
        try {
            return Integer.parseInt(v.trim());
        } catch (NumberFormatException e) {
            return defecto;
        }
    }

    private String manejarAsignacionPersonal(String accion, HttpServletRequest request, HttpServletResponse response, HttpSession session)
            throws IOException {
        boolean esAjax = "1".equals(request.getParameter("ajax"))
                || "XMLHttpRequest".equalsIgnoreCase(request.getHeader("X-Requested-With"))
                || "historialasignacion".equals(accion);

        if (!haySesion(session)) {
            if (esAjax) {
                responderJson(response, false, "Su sesion ha expirado.", null);
            } else {
                response.sendRedirect("login.jsp");
            }
            return null;
        }
        if (!tieneAccesoModulo(session, "asignacion") && !esAdminODirectora(session)) {
            if (esAjax) {
                responderJson(response, false, "No cuenta con permisos para Asignacion de Personal.", null);
            } else {
                response.sendRedirect("Controlador?accion=mificha");
            }
            return null;
        }

        if ("guardarasignacionservicio".equals(accion)) {
            int idPersonal = enteroParam(request, "idPersonal", 0);
            int idServicio = enteroParam(request, "idServicio", 0);
            String fechaInicio = request.getParameter("fechaInicio");
            String motivo = request.getParameter("motivo");
            String actor = (String) session.getAttribute("usuario");
            boolean ok = asignacionDao.asignarServicioConHistorial(idPersonal, idServicio, fechaInicio, motivo, actor);
            if (esAjax) {
                responderJson(response, ok,
                        ok ? "Servicio asignado correctamente y registrado en el historial." : "No se pudo guardar la asignacion.",
                        null);
                return null;
            }
            response.sendRedirect("Controlador?accion=asignacion");
            return null;
        }

        if ("historialasignacion".equals(accion)) {
            int idPersonal = enteroParam(request, "idPersonal", 0);
            List<HistorialAsignacion> hist = asignacionDao.listarHistorialPorPersonal(idPersonal);
            StringBuilder arr = new StringBuilder("\"items\":[");
            for (int i = 0; i < hist.size(); i++) {
                HistorialAsignacion h = hist.get(i);
                if (i > 0) arr.append(',');
                arr.append("{\"servicio\":\"").append(escJson(h.getNombreServicio()))
                   .append("\",\"periodo\":\"").append(escJson(h.getPeriodoLegible()))
                   .append("\",\"motivo\":\"").append(escJson(h.getMotivo()))
                   .append("\",\"actor\":\"").append(escJson(h.getAsignadoPor()))
                   .append("\",\"activo\":").append(h.isActivo()).append('}');
            }
            arr.append(']');
            responderJson(response, true, "OK", arr.toString());
            return null;
        }

        asignacionDao.asegurarTablaHistorial();
        List<Personal> lista = personalDao.listarAprobados(null);
        Map<String, List<Personal>> mapaGrupos = CatalogoInenUtil.agruparPorGrupoOcupacional(lista);
        request.setAttribute("listaPersonal", lista);
        request.setAttribute("servicios", turnoDao.listarServicios());
        request.setAttribute("totalGrupoLicenciado", mapaGrupos.getOrDefault("LICENCIADO", java.util.Collections.emptyList()).size());
        request.setAttribute("totalGrupoTecnico", mapaGrupos.getOrDefault("TECNICO", java.util.Collections.emptyList()).size());
        request.setAttribute("totalGrupoAdministrativo", mapaGrupos.getOrDefault("ADMINISTRATIVO", java.util.Collections.emptyList()).size());
        return asignacionPage;
    }

    private String manejarRolConsolidado(HttpServletRequest request, HttpServletResponse response, HttpSession session)
            throws IOException {
        if (!haySesion(session)) {
            response.sendRedirect("login.jsp");
            return null;
        }
        RolPerfil rp = obtenerPermisosSesion(session);
        if (!rp.esGestionGlobal() && !esAdminODirectora(session)) {
            response.sendRedirect("Controlador?accion=servicios");
            return null;
        }

        int anio = enteroParam(request, "anio", ANIO_DEFECTO);
        int mes = enteroParam(request, "mes", MES_DEFECTO);
        if (mes < 1 || mes > 12) mes = MES_DEFECTO;
        if (anio < 2000 || anio > 2100) anio = ANIO_DEFECTO;

        int idServicioFiltro = enteroParam(request, "idServicio", 0);
        String cargo = request.getParameter("cargo");
        if (cargo == null || cargo.trim().isEmpty()) cargo = "TODOS";
        String filtroRegimen = request.getParameter("filtroRegimen");
        if (filtroRegimen == null || filtroRegimen.trim().isEmpty()) filtroRegimen = "TODOS";

        List<FilaRolTurno> filas = turnoDao.obtenerRolConsolidadoMensual(anio, mes, idServicioFiltro, cargo, filtroRegimen);
        Map<String, Integer> faltantesPorServicio = turnoDao.obtenerResumenFaltantesPorServicio(filas);

        int totalTerceros = 0;
        int totalFaltantes = 0;
        java.util.Set<Integer> serviciosPresentes = new java.util.HashSet<>();
        for (FilaRolTurno f : filas) {
            serviciosPresentes.add(f.getIdServicio());
            if (f.isFaltante()) totalFaltantes++;
            else if ("T".equalsIgnoreCase(f.getTipoLetra())) totalTerceros++;
        }

        int diasEnMes = java.time.YearMonth.of(anio, mes).lengthOfMonth();
        String[] letrasDias = new String[diasEnMes + 1];
        String[] clasesDia = new String[diasEnMes + 1];
        String[] iniciales = {"", "L", "M", "X", "J", "V", "S", "D"};
        for (int d = 1; d <= diasEnMes; d++) {
            letrasDias[d] = iniciales[java.time.LocalDate.of(anio, mes, d).getDayOfWeek().getValue()];
            if (Config.Feriados.esFeriado(anio, mes, d)) {
                clasesDia[d] = "wk-fer";
            } else if ("S".equals(letrasDias[d])) {
                clasesDia[d] = "wk-sab";
            } else if ("D".equals(letrasDias[d])) {
                clasesDia[d] = "wk-dom";
            } else {
                clasesDia[d] = "";
            }
        }

        request.setAttribute("filasConsolidadas", filas);
        request.setAttribute("totalesDiurnos", turnoDao.calcularTotalesDiurnosPorDia(filas));
        request.setAttribute("totalesNocturnos", turnoDao.calcularTotalesNocturnosPorDia(filas));
        request.setAttribute("faltantesPorServicio", faltantesPorServicio);
        request.setAttribute("totalTerceros", totalTerceros);
        request.setAttribute("totalFaltantes", totalFaltantes);
        request.setAttribute("totalServiciosEnVista", serviciosPresentes.size());
        request.setAttribute("listaServicios", turnoDao.listarServicios());
        request.setAttribute("idServicioActual", idServicioFiltro);
        request.setAttribute("anioActual", anio);
        request.setAttribute("mesActual", mes);
        request.setAttribute("nombreMesActual", MESES[mes]);
        request.setAttribute("cargoActual", cargo);
        request.setAttribute("filtroRegimenActual", filtroRegimen);
        request.setAttribute("diasEnMes", diasEnMes);
        request.setAttribute("letrasDias", letrasDias);
        request.setAttribute("clasesDia", clasesDia);
        return rolConsolidadoPage;
    }

    private String manejarConsultaMarcaje(String accion, HttpServletRequest request, HttpServletResponse response, HttpSession session)
            throws IOException {
        boolean esAjax = "1".equals(request.getParameter("ajax"))
                || "XMLHttpRequest".equalsIgnoreCase(request.getHeader("X-Requested-With"));

        if (!haySesion(session)) {
            if (esAjax) {
                responderJson(response, false, "Su sesion ha expirado.", null);
            } else {
                response.sendRedirect("login.jsp");
            }
            return null;
        }

        RolPerfil rp = obtenerPermisosSesion(session);
        boolean puedeConsultarEquipo = rp.esGestionGlobal() || esSupervisorOMas(session);
        Integer miIdPersonal = (Integer) session.getAttribute("idPersonal");
        if (miIdPersonal == null) miIdPersonal = 1;

        if ("buscarreloj".equals(accion)) {
            String ident = request.getParameter("identificador");
            Map<String, String> info = marcajeDao.consultarEstadoHoyColaborador(ident, 0);
            if (info == null) {
                responderJson(response, false, "No se encontro personal activo con ese DNI o Codigo de Marcaje.", null);
                return null;
            }
            StringBuilder extra = new StringBuilder();
            extra.append("\"idPersonal\":").append(info.get("idPersonal"))
                 .append(",\"dni\":\"").append(escJson(info.get("dni"))).append('"')
                 .append(",\"codigoMarcaje\":\"").append(escJson(info.get("codigoMarcaje"))).append('"')
                 .append(",\"nombreCompleto\":\"").append(escJson(info.get("nombreCompleto"))).append('"')
                 .append(",\"cargo\":\"").append(escJson(info.get("cargo"))).append('"')
                 .append(",\"regimen\":\"").append(escJson(info.get("regimen"))).append('"')
                 .append(",\"servicio\":\"").append(escJson(info.get("servicio"))).append('"')
                 .append(",\"codigoTurnoHoy\":\"").append(escJson(info.get("codigoTurnoHoy"))).append('"')
                 .append(",\"entradaProgHoy\":\"").append(escJson(info.get("entradaProgHoy"))).append('"')
                 .append(",\"salidaProgHoy\":\"").append(escJson(info.get("salidaProgHoy"))).append('"')
                 .append(",\"entradaRegHoy\":\"").append(escJson(info.get("entradaRegHoy"))).append('"')
                 .append(",\"salidaRegHoy\":\"").append(escJson(info.get("salidaRegHoy"))).append('"');
            responderJson(response, true, "Colaborador identificado.", extra.toString());
            return null;
        }

        if ("marcarenvivo".equals(accion)) {
            int idTarget = enteroParam(request, "idPersonal", miIdPersonal);
            String tipoMarca = CatalogoInenUtil.valorPorDefecto(request.getParameter("tipo"), "ENTRADA").toUpperCase();
            if (!puedeConsultarEquipo && !"1".equals(request.getParameter("desdeTerminal"))) {
                idTarget = miIdPersonal;
            }
            String horaMarcada = marcajeDao.marcarAsistenciaEnVivo(idTarget, tipoMarca);
            if (horaMarcada != null) {
                Map<String, String> estadoAct = marcajeDao.consultarEstadoHoyColaborador(null, idTarget);
                String nom = estadoAct != null ? estadoAct.get("nombreCompleto") : "";
                String extra = "\"hora\":\"" + escJson(horaMarcada) + "\",\"tipo\":\"" + escJson(tipoMarca)
                        + "\",\"idPersonal\":" + idTarget + ",\"nombre\":\"" + escJson(nom) + "\"";
                responderJson(response, true,
                        "¡" + tipoMarca + " registrada a las " + horaMarcada + "! Ya figura en la Tarjeta de Control.",
                        extra);
            } else {
                responderJson(response, false, "No se pudo registrar la marcacion.", null);
            }
            return null;
        }

        if ("registrarmarcaje".equals(accion)) {
            int idTarget = enteroParam(request, "idPersonal", miIdPersonal);
            if (!puedeConsultarEquipo) {
                idTarget = miIdPersonal;
            }
            String fechaIso = request.getParameter("fecha");
            String hEnt = request.getParameter("horaEntrada");
            String hSal = request.getParameter("horaSalida");
            String obs = request.getParameter("observacion");
            boolean ok = marcajeDao.registrarMarcacion(idTarget, fechaIso, hEnt, hSal, obs);
            if (esAjax) {
                responderJson(response, ok, ok ? "Marcacion registrada correctamente." : "No se pudo registrar la marcacion.", null);
                return null;
            }
            LocalDate fRedir = LocalDate.now();
            try { if (fechaIso != null && !fechaIso.isEmpty()) fRedir = LocalDate.parse(fechaIso.trim()); } catch (Exception ignored) {}
            response.sendRedirect("Controlador?accion=marcaje&idPersonal=" + idTarget + "&anio=" + fRedir.getYear() + "&mes=" + fRedir.getMonthValue() + "&msg=" + (ok ? "ok" : "err"));
            return null;
        }

        LocalDate hoy = LocalDate.now();
        int anio = enteroParam(request, "anio", hoy.getYear());
        int mes = enteroParam(request, "mes", hoy.getMonthValue());
        if (mes < 1 || mes > 12) mes = hoy.getMonthValue();
        if (anio < 2020 || anio > 2100) anio = hoy.getYear();

        int idConsultado = puedeConsultarEquipo ? enteroParam(request, "idPersonal", miIdPersonal) : miIdPersonal;
        Personal personalConsultado = personalDao.list(idConsultado);
        if (personalConsultado == null) {
            personalConsultado = personalDao.list(miIdPersonal);
            if (personalConsultado != null) idConsultado = personalConsultado.getIdPersonal();
        }

        List<FilaMarcaje> tarjeta = marcajeDao.obtenerTarjetaMensual(idConsultado, anio, mes);
        int totalProgramados = 0;
        int totalAsistencias = 0;
        int totalFaltas = 0;
        int totalTardanzas = 0;
        for (FilaMarcaje fm : tarjeta) {
            if (fm.getEntradaProgramada() != null && !fm.getEntradaProgramada().isEmpty()) {
                totalProgramados++;
            }
            if (fm.getEntradaRegistrada() != null && !fm.getEntradaRegistrada().isEmpty()) {
                totalAsistencias++;
            }
            if ("FALTA".equalsIgnoreCase(fm.getFalta())) {
                totalFaltas++;
            } else if ("TARDANZA".equalsIgnoreCase(fm.getFalta())) {
                totalTardanzas++;
            }
        }

        java.time.LocalDateTime ahora = java.time.LocalDateTime.now();
        String fechaImpresion = ahora.format(java.time.format.DateTimeFormatter.ofPattern("dd/MM/yyyy"));
        String horaImpresion = ahora.format(java.time.format.DateTimeFormatter.ofPattern("HH:mm:ss"));

        request.setAttribute("personalConsultado", personalConsultado);
        request.setAttribute("tarjetaMarcaje", tarjeta);
        request.setAttribute("anioActual", anio);
        request.setAttribute("mesActual", mes);
        request.setAttribute("nombreMesActual", MESES[mes]);
        request.setAttribute("puedeConsultarEquipo", puedeConsultarEquipo);
        if (puedeConsultarEquipo) {
            request.setAttribute("listaPersonalMarcaje", personalDao.listarAprobados(null));
        }
        request.setAttribute("totalProgramados", totalProgramados);
        request.setAttribute("totalAsistencias", totalAsistencias);
        request.setAttribute("totalFaltas", totalFaltas);
        request.setAttribute("totalTardanzas", totalTardanzas);
        request.setAttribute("fechaImpresion", fechaImpresion);
        request.setAttribute("horaImpresion", horaImpresion);
        request.setAttribute("hoyIso", hoy.toString());
        request.setAttribute("estadoMiHoy", marcajeDao.consultarEstadoHoyColaborador(null, miIdPersonal));
        request.setAttribute("marcacionesHoyLista", marcajeDao.listarMarcacionesHoy(15));
        request.setAttribute("tabInicialMarcaje", ("reloj".equals(accion) || "reloj".equalsIgnoreCase(request.getParameter("tab"))) ? "reloj" : "tarjeta");
        return marcajePage;
    }

    /** Programacion anual de Vacaciones (2026/2027/2028) con control de cupo, antiguedad, casos excepcionales y sincronizacion VC. */
    @SuppressWarnings("unchecked")
    private String manejarVacaciones(String accion, HttpServletRequest request, HttpServletResponse response, HttpSession session)
            throws IOException {
        boolean esAjax = "1".equals(request.getParameter("ajax"))
                || "XMLHttpRequest".equalsIgnoreCase(request.getHeader("X-Requested-With"))
                || "programarvacacion".equals(accion)
                || "eliminarvacacion".equals(accion);

        if (!haySesion(session)) {
            if (esAjax) {
                responderJson(response, false, "Su sesion expiro. Vuelva a iniciar sesion.", null);
            } else {
                response.sendRedirect("login.jsp");
            }
            return null;
        }

        RolPerfil rp = obtenerPermisosSesion(session);
        if (!rp.tienePermiso("vacaciones") && !esAdminODirectora(session)) {
            if (esAjax) {
                responderJson(response, false, "No cuenta con permisos para el modulo de Vacaciones.", null);
            } else {
                response.sendRedirect("Controlador?accion=mificha");
            }
            return null;
        }

        boolean esAlcanceGlobal = rp.esGestionGlobal();
        boolean esAlcanceMultiple = "MULTIPLES".equalsIgnoreCase(rp.getTipoAlcance()) && !esAlcanceGlobal;
        boolean esAlcancePropio = !esAlcanceGlobal && !esAlcanceMultiple;

        String rolUpper = rp.getNombreRol() != null ? rp.getNombreRol().toUpperCase() : "";
        boolean puedeEditarVac = esAlcanceGlobal || esAlcanceMultiple
                || rolUpper.contains("SUPERVISOR")
                || rolUpper.contains("ADMINISTRATIV")
                || rolUpper.contains("DIRECTORA");

        Integer idPerSesion = (Integer) session.getAttribute("idPersonal");
        Personal perSesion = (idPerSesion != null) ? personalDao.list(idPerSesion) : null;
        int miServicioAsignado = (perSesion != null && perSesion.getIdServicio() > 0) ? perSesion.getIdServicio() : 26;

        List<Servicio> todosServicios = turnoDao.listarServicios();
        List<Servicio> serviciosDisponibles = new java.util.ArrayList<>();
        List<Integer> serviciosPermitidos = new java.util.ArrayList<>();

        if (esAlcanceGlobal) {
            serviciosDisponibles.addAll(todosServicios);
        } else if (esAlcanceMultiple) {
            List<Integer> bloque = (idPerSesion != null)
                    ? rolPerfilDao.obtenerMapaAlcanceServicios().get(idPerSesion) : null;
            if (bloque != null && !bloque.isEmpty()) {
                serviciosPermitidos.addAll(bloque);
            } else {
                serviciosPermitidos.add(miServicioAsignado);
            }
            for (Servicio s : todosServicios) {
                if (serviciosPermitidos.contains(s.getIdServicio())) {
                    serviciosDisponibles.add(s);
                }
            }
        } else {
            serviciosPermitidos.add(miServicioAsignado);
            for (Servicio s : todosServicios) {
                if (s.getIdServicio() == miServicioAsignado) {
                    serviciosDisponibles.add(s);
                }
            }
        }

        // Accion AJAX: registrar vacacion ordinaria o caso excepcional (Adelanto / Pendiente)
        if ("programarvacacion".equals(accion)) {
            if (!puedeEditarVac) {
                responderJson(response, false, "Solo la jefatura o el personal administrativo pueden programar vacaciones.", null);
                return null;
            }
            try {
                int idPersonal = Integer.parseInt(request.getParameter("idPersonal"));
                int periodoAnio = enteroParam(request, "periodoAnio", ANIO_DEFECTO);
                java.time.LocalDate fechaInicio = java.time.LocalDate.parse(request.getParameter("fechaInicio").trim());
                int dias = Integer.parseInt(request.getParameter("dias"));
                String tipoVac = request.getParameter("tipoVacacion");
                boolean esExcep = "1".equals(request.getParameter("esExcepcional"))
                        || "true".equalsIgnoreCase(request.getParameter("esExcepcional"));
                String motivo = request.getParameter("motivo");
                String actor = (String) session.getAttribute("usuario");

                Map<String, Object> r = vacacionDao.registrarVacacion(
                        idPersonal, periodoAnio, fechaInicio, dias,
                        tipoVac, esExcep, motivo, actor, idPerSesion,
                        esAlcanceGlobal, esAlcanceMultiple, miServicioAsignado, serviciosPermitidos);

                boolean ok = Boolean.TRUE.equals(r.get("success"));
                String msg = String.valueOf(r.get("msg"));
                StringBuilder extra = new StringBuilder();
                if (Boolean.TRUE.equals(r.get("cupoLleno"))) {
                    extra.append("\"cupoLleno\":true")
                         .append(",\"mesBloqueado\":\"").append(escJson(String.valueOf(r.get("mesBloqueado")))).append('"')
                         .append(",\"cupoActual\":\"").append(escJson(String.valueOf(r.get("cupoActual")))).append('"')
                         .append(",\"ocupantes\":[");
                    List<Map<String, String>> ocs = (List<Map<String, String>>) r.get("ocupantes");
                    if (ocs != null) {
                        for (int i = 0; i < ocs.size(); i++) {
                            if (i > 0) extra.append(',');
                            Map<String, String> oc = ocs.get(i);
                            extra.append("{\"nombre\":\"").append(escJson(oc.get("nombre")))
                                 .append("\",\"cargo\":\"").append(escJson(oc.get("cargo")))
                                 .append("\",\"rango\":\"").append(escJson(oc.get("rango")))
                                 .append("\",\"dias\":\"").append(escJson(oc.get("dias")))
                                 .append("\",\"tipo\":\"").append(escJson(oc.get("tipo"))).append("\"}");
                        }
                    }
                    extra.append(']');
                }
                responderJson(response, ok, msg, extra.length() > 0 ? extra.toString() : null);
            } catch (Exception ex) {
                responderJson(response, false, "Los datos de fecha o dias no son validos.", null);
            }
            return null;
        }

        // Accion AJAX: eliminar vacacion y quitar sus VC del rol de turnos
        if ("eliminarvacacion".equals(accion)) {
            if (!puedeEditarVac) {
                responderJson(response, false, "No cuenta con permisos para eliminar vacaciones.", null);
                return null;
            }
            try {
                int idVac = Integer.parseInt(request.getParameter("idVacacion"));
                String err = vacacionDao.eliminarVacacion(idVac, esAlcanceGlobal, esAlcanceMultiple, miServicioAsignado, serviciosPermitidos);
                responderJson(response, err == null, err == null ? "Vacacion eliminada y retirada del Rol de Turnos." : err, null);
            } catch (Exception ex) {
                responderJson(response, false, "Identificador de vacacion invalido.", null);
            }
            return null;
        }

        // Vista principal de Programacion Anual de Vacaciones
        int anio = enteroParam(request, "anio", ANIO_DEFECTO);
        if (anio < 2025 || anio > 2030) anio = ANIO_DEFECTO;

        String cargo = request.getParameter("cargo");
        if (cargo == null || cargo.trim().isEmpty()) cargo = "TODOS";

        int idServicio;
        if (esAlcancePropio) {
            idServicio = miServicioAsignado;
        } else if (esAlcanceMultiple) {
            idServicio = enteroParam(request, "idServicio", 0);
            if (idServicio > 0 && !serviciosPermitidos.contains(idServicio)) {
                idServicio = 0;
            }
        } else {
            idServicio = enteroParam(request, "idServicio", 0);
        }

        boolean esModoGlobal = (idServicio == 0) && !esAlcancePropio;
        Map<String, Object> vista = vacacionDao.obtenerVistaVacaciones(
                anio, idServicio, esAlcanceMultiple ? serviciosPermitidos : null, cargo);

        String nombreServicioActual = esModoGlobal
                ? (esAlcanceMultiple ? "MIS SERVICIOS ASIGNADOS" : "TODOS LOS SERVICIOS")
                : turnoDao.obtenerNombreServicio(idServicio);

        String tituloGrupo;
        if ("TECNICA/O EN ENFERMERIA".equalsIgnoreCase(cargo)) {
            tituloGrupo = "TECNICAS/OS EN ENFERMERIA";
        } else if ("ENFERMERA/O".equalsIgnoreCase(cargo)) {
            tituloGrupo = "LICENCIADAS/OS EN ENFERMERIA";
        } else {
            tituloGrupo = "PERSONAL DE ENFERMERIA";
        }

        // Serializar mapa de ocupantes por servicio/mes a JSON limpio para alertas instantaneas en el navegador
        Map<Integer, Map<Integer, List<Map<String, String>>>> ocMapa =
                (Map<Integer, Map<Integer, List<Map<String, String>>>>) vista.get("ocupantesPorSrvMes");
        Map<Integer, Integer> cupoMapa = (Map<Integer, Integer>) vista.get("cupoPorServicio");
        StringBuilder jsonOcupantes = new StringBuilder("{");
        boolean firstSrv = true;
        if (ocMapa != null) {
            for (Map.Entry<Integer, Map<Integer, List<Map<String, String>>>> es : ocMapa.entrySet()) {
                if (!firstSrv) jsonOcupantes.append(',');
                firstSrv = false;
                jsonOcupantes.append('"').append(es.getKey()).append("\":{");
                boolean firstM = true;
                for (Map.Entry<Integer, List<Map<String, String>>> em : es.getValue().entrySet()) {
                    if (!firstM) jsonOcupantes.append(',');
                    firstM = false;
                    jsonOcupantes.append('"').append(em.getKey()).append("\":[");
                    List<Map<String, String>> l = em.getValue();
                    for (int i = 0; i < l.size(); i++) {
                        if (i > 0) jsonOcupantes.append(',');
                        Map<String, String> it = l.get(i);
                        jsonOcupantes.append("{\"id\":").append(it.get("idPersonal"))
                                     .append(",\"nombre\":\"").append(escJson(it.get("nombre")))
                                     .append("\",\"cargo\":\"").append(escJson(it.get("cargo")))
                                     .append("\",\"rango\":\"").append(escJson(it.get("rango")))
                                     .append("\",\"dias\":\"").append(escJson(it.get("dias")))
                                     .append("\",\"tipo\":\"").append(escJson(it.get("tipo"))).append("\"}");
                    }
                    jsonOcupantes.append(']');
                }
                jsonOcupantes.append('}');
            }
        }
        jsonOcupantes.append('}');

        StringBuilder jsonCupos = new StringBuilder("{");
        boolean firstC = true;
        if (cupoMapa != null) {
            for (Map.Entry<Integer, Integer> ec : cupoMapa.entrySet()) {
                if (!firstC) jsonCupos.append(',');
                firstC = false;
                jsonCupos.append('"').append(ec.getKey()).append("\":").append(ec.getValue());
            }
        }
        jsonCupos.append('}');

        String fechaHoraImpresion = java.time.LocalDateTime.now()
                .format(java.time.format.DateTimeFormatter.ofPattern("d/M/yyyy HH:mm:ss"));

        request.setAttribute("puedeEditar", puedeEditarVac);
        request.setAttribute("esAlcanceGlobal", esAlcanceGlobal);
        request.setAttribute("esAlcanceMultiple", esAlcanceMultiple);
        request.setAttribute("puedeFiltrarServicios", !esAlcancePropio);
        request.setAttribute("esModoGlobal", esModoGlobal);
        request.setAttribute("listaServicios", serviciosDisponibles);
        request.setAttribute("idServicioActual", idServicio);
        request.setAttribute("nombreServicioActual", nombreServicioActual);
        request.setAttribute("anioActual", anio);
        request.setAttribute("cargoActual", cargo);
        request.setAttribute("tituloGrupo", tituloGrupo);
        request.setAttribute("filasVacaciones", vista.get("filasVacaciones"));
        request.setAttribute("dotacionPorServicio", vista.get("dotacionPorServicio"));
        request.setAttribute("cupoPorServicio", cupoMapa);
        request.setAttribute("dotacionActual", vista.get("dotacionActual"));
        request.setAttribute("cupoMensualActual", vista.get("cupoMensualActual"));
        request.setAttribute("conteoMes", vista.get("conteoMes"));
        request.setAttribute("jsonOcupantes", jsonOcupantes.toString());
        request.setAttribute("jsonCupos", jsonCupos.toString());
        request.setAttribute("fechaHoraImpresion", fechaHoraImpresion);
        return vacacionesPage;
    }

    /** Matriz directa del Rol de Turnos adaptada al rol y alcance territorial del usuario. */
    private String manejarTurnos(String accion, HttpServletRequest request, HttpServletResponse response, HttpSession session)
            throws IOException {
        if (!haySesion(session)) {
            response.sendRedirect("login.jsp");
            return null;
        }
        RolPerfil rp = obtenerPermisosSesion(session);
        if (!rp.tienePermiso("turnos") && !esAdminODirectora(session)) {
            response.sendRedirect("Controlador?accion=mificha");
            return null;
        }

        boolean esAlcanceGlobal = rp.esGestionGlobal();
        boolean esAlcanceMultiple = "MULTIPLES".equalsIgnoreCase(rp.getTipoAlcance()) && !esAlcanceGlobal;
        boolean esAlcancePropio = !esAlcanceGlobal && !esAlcanceMultiple;

        String rolUpper = rp.getNombreRol() != null ? rp.getNombreRol().toUpperCase() : "";
        boolean puedeEditarRol = esAlcanceGlobal || esAlcanceMultiple
                || rolUpper.contains("SUPERVISOR")
                || rolUpper.contains("ADMINISTRATIV")
                || rolUpper.contains("DIRECTORA");

        Integer idPerSesion = (Integer) session.getAttribute("idPersonal");
        Personal perSesion = (idPerSesion != null) ? personalDao.list(idPerSesion) : null;
        int miServicioAsignado = (perSesion != null && perSesion.getIdServicio() > 0) ? perSesion.getIdServicio() : 26;

        List<Servicio> todosServicios = turnoDao.listarServicios();
        List<Servicio> serviciosDisponibles = new java.util.ArrayList<>();
        List<Integer> serviciosPermitidos = new java.util.ArrayList<>();

        if (esAlcanceGlobal) {
            serviciosDisponibles.addAll(todosServicios);
        } else if (esAlcanceMultiple) {
            List<Integer> bloque = (idPerSesion != null)
                    ? rolPerfilDao.obtenerMapaAlcanceServicios().get(idPerSesion) : null;
            if (bloque != null && !bloque.isEmpty()) {
                serviciosPermitidos.addAll(bloque);
            } else {
                serviciosPermitidos.add(miServicioAsignado);
            }
            for (Servicio s : todosServicios) {
                if (serviciosPermitidos.contains(s.getIdServicio())) {
                    serviciosDisponibles.add(s);
                }
            }
        } else {
            serviciosPermitidos.add(miServicioAsignado);
            for (Servicio s : todosServicios) {
                if (s.getIdServicio() == miServicioAsignado) {
                    serviciosDisponibles.add(s);
                }
            }
        }

        int anio = enteroParam(request, "anio", ANIO_DEFECTO);
        int mes = enteroParam(request, "mes", MES_DEFECTO);
        if (mes < 1 || mes > 12) { mes = MES_DEFECTO; }
        if (anio < 2000 || anio > 2100) { anio = ANIO_DEFECTO; }

        String cargo = request.getParameter("cargo");
        if (cargo == null || cargo.trim().isEmpty()) {
            cargo = "TODOS";
        }
        String filtroRegimen = request.getParameter("filtroRegimen");
        if (filtroRegimen == null || filtroRegimen.trim().isEmpty()) {
            filtroRegimen = "TODOS";
        }

        // Acceso directo a turnos.jsp sin pasar por pantalla intermedia de tarjetas:
        // - PROPIO (Supervisora I / Lic / Tec): entra directo y bloqueado a su servicio asignado
        // - TODOS (Administrativo / Directora / Sup. General): entra directo a Programacion Global (idServicio=0) y filtra por servicio (incl. ENF - RETEN)
        // - MULTIPLES (Supervisora II): entra directo a su bloque de servicios asignados (idServicio=0) y filtra dentro de su bloque
        int idServicio;
        if (esAlcancePropio) {
            idServicio = miServicioAsignado;
        } else if (esAlcanceMultiple) {
            idServicio = enteroParam(request, "idServicio", 0);
            if (idServicio > 0 && !serviciosPermitidos.contains(idServicio)) {
                idServicio = 0;
            }
        } else {
            idServicio = enteroParam(request, "idServicio", 0);
        }

        boolean esModoGlobal = (idServicio == 0) && !esAlcancePropio;
        List<FilaRolTurno> filasRol;
        String nombreServicioActual;
        Modelo.RolEstado estado;

        if (esModoGlobal) {
            filasRol = turnoDao.obtenerRolConsolidadoMensual(
                    anio, mes, 0, cargo, filtroRegimen,
                    esAlcanceMultiple ? serviciosPermitidos : null);
            nombreServicioActual = esAlcanceMultiple
                    ? "MIS SERVICIOS ASIGNADOS"
                    : "TODOS LOS SERVICIOS";
            estado = new Modelo.RolEstado();
        } else {
            filasRol = turnoDao.obtenerRolMensual(idServicio, anio, mes, cargo, filtroRegimen);
            nombreServicioActual = turnoDao.obtenerNombreServicio(idServicio);
            estado = turnoDao.obtenerEstadoRol(idServicio, anio, mes);
        }

        int diasEnMes = java.time.YearMonth.of(anio, mes).lengthOfMonth();
        String[] letrasDias = new String[diasEnMes + 1];
        boolean[] feriados = new boolean[diasEnMes + 1];
        String[] clasesDia = new String[diasEnMes + 1];
        String[] iniciales = {"", "L", "M", "X", "J", "V", "S", "D"};
        for (int d = 1; d <= diasEnMes; d++) {
            letrasDias[d] = iniciales[java.time.LocalDate.of(anio, mes, d).getDayOfWeek().getValue()];
            feriados[d] = Config.Feriados.esFeriado(anio, mes, d);
            if (feriados[d]) {
                clasesDia[d] = "wk-fer";
            } else if ("S".equals(letrasDias[d])) {
                clasesDia[d] = "wk-sab";
            } else if ("D".equals(letrasDias[d])) {
                clasesDia[d] = "wk-dom";
            } else {
                clasesDia[d] = "";
            }
        }

        String tituloGrupo;
        if ("TECNICA/O EN ENFERMERIA".equalsIgnoreCase(cargo)) {
            tituloGrupo = "TECNICAS/OS EN ENFERMERIA";
        } else if ("ENFERMERA/O".equalsIgnoreCase(cargo)) {
            tituloGrupo = "LICENCIADAS/OS EN ENFERMERIA";
        } else {
            tituloGrupo = "PERSONAL DE ENFERMERIA";
        }

        String fechaHoraImpresion = java.time.LocalDateTime.now()
                .format(java.time.format.DateTimeFormatter.ofPattern("d/M/yyyy HH:mm:ss"));

        request.setAttribute("puedeEditar", puedeEditarRol);
        request.setAttribute("esAlcanceGlobal", esAlcanceGlobal);
        request.setAttribute("esAlcanceMultiple", esAlcanceMultiple);
        request.setAttribute("puedeFiltrarServicios", !esAlcancePropio);
        request.setAttribute("esModoGlobal", esModoGlobal);
        request.setAttribute("servicioUnicoBloqueado", esAlcancePropio);
        request.setAttribute("filasRol", filasRol);
        request.setAttribute("totalesDiurnos", turnoDao.calcularTotalesDiurnosPorDia(filasRol));
        request.setAttribute("totalesNocturnos", turnoDao.calcularTotalesNocturnosPorDia(filasRol));
        request.setAttribute("catalogoTurnos", turnoDao.listarCatalogoTurnos());
        request.setAttribute("listaServicios", serviciosDisponibles);
        request.setAttribute("idServicioActual", idServicio);
        request.setAttribute("nombreServicioActual", nombreServicioActual);
        request.setAttribute("anioActual", anio);
        request.setAttribute("mesActual", mes);
        request.setAttribute("nombreMesActual", MESES[mes]);
        request.setAttribute("cargoActual", cargo);
        request.setAttribute("tituloGrupo", tituloGrupo);
        request.setAttribute("filtroRegimenActual", filtroRegimen);
        request.setAttribute("diasEnMes", diasEnMes);
        request.setAttribute("letrasDias", letrasDias);
        request.setAttribute("feriados", feriados);
        request.setAttribute("clasesDia", clasesDia);
        request.setAttribute("rolEstado", estado);
        request.setAttribute("rolGuardado", estado.isGuardado());
        request.setAttribute("fechaHoraImpresion", fechaHoraImpresion);
        return turnosPage;
    }

    /** Acciones AJAX del rol de turnos. Siempre responden JSON {success, msg, ...}. */
    private void manejarAccionTurnoAjax(String accion, HttpServletRequest request, HttpServletResponse response, HttpSession session)
            throws IOException {
        if (!haySesion(session)) {
            responderJson(response, false, "Su sesion expiro. Vuelva a iniciar sesion.", null);
            return;
        }
        RolPerfil rpAjax = obtenerPermisosSesion(session);
        String rolAjaxUp = rpAjax.getNombreRol() != null ? rpAjax.getNombreRol().toUpperCase() : "";
        boolean puedeEditarAjax = rpAjax.esGestionGlobal()
                || "MULTIPLES".equalsIgnoreCase(rpAjax.getTipoAlcance())
                || rolAjaxUp.contains("SUPERVISOR")
                || rolAjaxUp.contains("ADMINISTRATIV")
                || rolAjaxUp.contains("DIRECTORA");
        if (!puedeEditarAjax) {
            responderJson(response, false, "No cuenta con permisos para modificar el rol de turnos.", null);
            return;
        }

        Integer idUsuarioPersonal = (Integer) session.getAttribute("idPersonal");
        String msgBloqueado = "El rol de este mes esta guardado. Reabra la edicion para poder modificarlo.";

        try {
            int idServicio = Integer.parseInt(request.getParameter("idServicio"));

            // Control estricto de alcance territorial por rol
            if (!rpAjax.esGestionGlobal()) {
                Personal perAjax = (idUsuarioPersonal != null) ? personalDao.list(idUsuarioPersonal) : null;
                int miSrvAjax = (perAjax != null && perAjax.getIdServicio() > 0) ? perAjax.getIdServicio() : 0;
                if ("MULTIPLES".equalsIgnoreCase(rpAjax.getTipoAlcance())) {
                    List<Integer> permitidos = (idUsuarioPersonal != null)
                            ? rolPerfilDao.obtenerMapaAlcanceServicios().get(idUsuarioPersonal) : null;
                    boolean okSrv = (permitidos != null && !permitidos.isEmpty())
                            ? permitidos.contains(idServicio)
                            : (idServicio == miSrvAjax);
                    if (!okSrv) {
                        responderJson(response, false, "No tiene permisos para modificar un servicio fuera de su bloque asignado.", null);
                        return;
                    }
                } else if (idServicio != miSrvAjax) {
                    responderJson(response, false, "Solo puede modificar la programacion de su servicio asignado.", null);
                    return;
                }
            }

            switch (accion) {
                case "buscarpersonal": {
                    List<java.util.Map<String, Object>> res = turnoDao.buscarPersonalParaServicio(request.getParameter("q"), idServicio);
                    StringBuilder items = new StringBuilder("\"items\":[");
                    boolean primero = true;
                    for (java.util.Map<String, Object> m : res) {
                        if (!primero) {
                            items.append(',');
                        }
                        primero = false;
                        items.append("{\"id\":").append(m.get("id"))
                             .append(",\"dni\":\"").append(escJson(String.valueOf(m.get("dni")))).append('"')
                             .append(",\"nombre\":\"").append(escJson(String.valueOf(m.get("nombre")))).append('"')
                             .append(",\"regimen\":\"").append(escJson(String.valueOf(m.get("regimen")))).append('"')
                             .append(",\"cargo\":\"").append(escJson(String.valueOf(m.get("cargo")))).append('"')
                             .append(",\"servicio\":\"").append(escJson(String.valueOf(m.get("servicio")))).append('"')
                             .append(",\"estado\":\"").append(m.get("estado")).append('"')
                             .append(",\"mensaje\":\"").append(escJson(String.valueOf(m.get("mensaje")))).append("\"}");
                    }
                    items.append(']');
                    responderJson(response, true, "", items.toString());
                    return;
                }

                case "asignarturno": {
                    int idPersonal = Integer.parseInt(request.getParameter("idPersonal"));
                    java.time.LocalDate fecha = java.time.LocalDate.parse(request.getParameter("fecha"));
                    if (turnoDao.rolGuardado(idServicio, fecha.getYear(), fecha.getMonthValue())) {
                        responderJson(response, false, msgBloqueado, null);
                        return;
                    }
                    String error = turnoDao.asignarTurno(idPersonal, idServicio, fecha.toString(),
                            request.getParameter("codigoTurno"), idUsuarioPersonal);
                    responderJson(response, error == null, error == null ? "OK" : error, null);
                    return;
                }

                default:
                    break;
            }

            int anio = Integer.parseInt(request.getParameter("anio"));
            int mes = Integer.parseInt(request.getParameter("mes"));

            switch (accion) {
                case "guardarrol": {
                    boolean ok = turnoDao.guardarRol(idServicio, anio, mes, idUsuarioPersonal);
                    responderJson(response, ok, ok ? "Rol guardado correctamente." : "No se pudo guardar el rol.", null);
                    return;
                }
                case "reabrirrol": {
                    boolean ok = turnoDao.reabrirRol(idServicio, anio, mes, idUsuarioPersonal);
                    responderJson(response, ok, ok ? "Edicion reabierta." : "No se pudo reabrir la edicion.", null);
                    return;
                }
                default:
                    break;
            }

            // Altas y bajas de personal: no se permiten con el rol guardado
            if (turnoDao.rolGuardado(idServicio, anio, mes)) {
                responderJson(response, false, msgBloqueado, null);
                return;
            }

            String error;
            String exito;
            if (accion.equals("agregarpersonal")) {
                error = turnoDao.agregarPersonal(Integer.parseInt(request.getParameter("idPersonal")), idServicio);
                exito = "Personal agregado al servicio.";
            } else if (accion.equals("quitarpersonal")) {
                error = turnoDao.quitarPersonal(Integer.parseInt(request.getParameter("idPersonal")), idServicio, anio, mes);
                exito = "Personal retirado del servicio.";
            } else {
                error = turnoDao.agregarFaltante(idServicio, request.getParameter("tipo"));
                exito = "Faltante agregado al rol.";
            }
            responderJson(response, error == null, error == null ? exito : error, null);

        } catch (NumberFormatException | java.time.format.DateTimeParseException ex) {
            responderJson(response, false, "Los datos enviados no son validos.", null);
        }
    }

    private void responderJson(HttpServletResponse response, boolean ok, String msg, String extra) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");
        StringBuilder sb = new StringBuilder("{\"success\":").append(ok)
                .append(",\"msg\":\"").append(escJson(msg)).append('"');
        if (extra != null && !extra.isEmpty()) {
            sb.append(',').append(extra);
        }
        sb.append('}');
        response.getWriter().print(sb);
    }

    private static String escJson(String s) {
        if (s == null) {
            return "";
        }
        StringBuilder sb = new StringBuilder(s.length() + 8);
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '"': sb.append("\\\""); break;
                case '\\': sb.append("\\\\"); break;
                case '\n': sb.append("\\n"); break;
                case '\r': sb.append("\\r"); break;
                case '\t': sb.append("\\t"); break;
                default:
                    if (c < 0x20) {
                        sb.append(String.format("\\u%04x", (int) c));
                    } else {
                        sb.append(c);
                    }
            }
        }
        return sb.toString();
    }

    private String obtenerParametro(HttpServletRequest request, String... nombres) {
        if (nombres == null) return null;
        for (String nombre : nombres) {
            String valor = request.getParameter(nombre);
            if (CatalogoInenUtil.noVacio(valor)) {
                return valor.trim();
            }
        }
        return null;
    }

    private Personal extraerDatosFormulario(HttpServletRequest request) {
        Personal p = new Personal();

        String dni = obtenerParametro(request, "txtDni");
        String safeDni = CatalogoInenUtil.noVacio(dni) ? dni.replaceAll("[^a-zA-Z0-9]", "") : "user";
        String nombres = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtNombres"), "");
        String apellidos = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtApellidos"), "");
        String tipoDoc = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtTipoDoc"), "DNI");
        String sexo = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtSexo"), "FEMENINO");
        String fechaNac = obtenerParametro(request, "txtFechaNac");

        String celPersonal = obtenerParametro(request, "txtCelPersonal", "txtCelularPersonal");
        String celEmergencia = obtenerParametro(request, "txtCelEmergencia", "txtCelularEmergencia");
        String tieneCelInst = obtenerParametro(request, "txtTieneCelInst", "txtTieneCelInstitucional");
        String celInstitucional = obtenerParametro(request, "txtCelInstitucional", "txtCelularInstitucional");
        String direccion = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtDireccion"), "");
        String distrito = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboDistrito", "txtDistrito"), "SURQUILLO");
        String otroDistrito = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtOtroDistrito", "txtDistritoOtro"), "");
        if (("OTRO DISTRITO".equalsIgnoreCase(distrito) || "OTRO".equalsIgnoreCase(distrito)) && CatalogoInenUtil.noVacio(otroDistrito)) {
            distrito = otroDistrito;
        }

        String regimen = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboRegimen", "txtRegimen"), "CAS REGULAR");
        String codigoMarcaje = obtenerParametro(request, "txtCodigoMarcaje");
        String cargo = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboCargo", "txtCargo"), "ENFERMERA/O");
        String fechaInicio = obtenerParametro(request, "txtFechaInicio", "txtFechaInicioLaboral");

        String laboroAnt = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtLaboroAnt", "txtLaboroAnteriormente"), "NO");
        String servAnt = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtServicioAnt", "txtServicioAnterior"), "NINGUNO");

        String carrera = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtCarrera", "cboCarreraAdmin"), "ENFERMERIA");
        String grado = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtGradoAcademico", "cboGradoAdmin"), "LICENCIADO");
        String universidad = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtUniversidad", "txtUniversidadInstituto"), "NO ESPECIFICADO");
        String colegiaturaCep = obtenerParametro(request, "txtColegiaturaCep");

        String tieneEsp = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtTieneEsp", "txtTieneEspecialidad"), "NO");
        String esp1 = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboEsp1", "txtEsp1", "txtEspecialidad1"), "");
        String esp1Otra = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtEsp1Otra"), "");
        if ("OTRA ESPECIALIDAD".equalsIgnoreCase(esp1) && CatalogoInenUtil.noVacio(esp1Otra)) {
            esp1 = esp1Otra;
        }
        String estadoEsp1 = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboEstadoEsp1", "txtEstadoEspecialidad1"), "REGISTRADO EN EL CEP");
        String cicloEsp1 = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtCicloEsp1", "txtCicloEspecialidad1"), "");
        String rneEsp1 = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtRneEsp1", "txtRneEspecialidad1"), "");
        String tramiteEsp1 = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboTramiteEsp1", "txtTramiteCepEsp1"), "NO APLICA");

        String tieneEsp2 = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtTieneEsp2", "txtTieneEspecialidad2"), "NO");
        String esp2 = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboEsp2", "txtEsp2", "txtEspecialidad2"), "");
        String esp2Otra = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtEsp2Otra"), "");
        if ("OTRA ESPECIALIDAD".equalsIgnoreCase(esp2) && CatalogoInenUtil.noVacio(esp2Otra)) {
            esp2 = esp2Otra;
        }
        String estadoEsp2 = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboEstadoEsp2", "txtEstadoEspecialidad2"), "REGISTRADO EN EL CEP");
        String cicloEsp2 = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtCicloEsp2", "txtCicloEspecialidad2"), "");
        String rneEsp2 = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtRneEsp2", "txtRneEspecialidad2"), "");
        String tramiteEsp2 = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboTramiteEsp2", "txtTramiteCepEsp2"), "NO APLICA");

        String vigenciaHab = obtenerParametro(request, "txtVigenciaHab", "txtVigenciaHabilitacion");

        String tieneMaestria = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtTieneMaestria"), "NO");
        String mencionMaestria = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtMencionMaestria"), "NINGUNA");
        String estadoMaestria = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboEstadoMaestria", "txtEstadoMaestria"), "NINGUNO");

        String tieneDoctorado = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtTieneDoctorado"), "NO");
        String mencionDoctorado = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtMencionDoctorado"), "NINGUNA");
        String estadoDoctorado = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboEstadoDoctorado", "txtEstadoDoctorado"), "NINGUNO");

        String tieneIdiomas = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtTieneIdiomas"), "NO");
        String idiomasRaw = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtIdiomas"), "NINGUNO");
        String idiomas = ("SI".equalsIgnoreCase(tieneIdiomas) && CatalogoInenUtil.noVacio(idiomasRaw) && !"NINGUNO".equalsIgnoreCase(idiomasRaw))
                ? idiomasRaw
                : "NINGUNO";

        String archSunedu = obtenerParametro(request, "txtArchivoSunedu");
        String archHab = obtenerParametro(request, "txtArchivoHabilitacion");
        String archDni = obtenerParametro(request, "txtArchivoDni");
        String fotoPerfil = obtenerParametro(request, "txtFotoPerfil");

        // Guardar archivos reales si fueron subidos por Multipart (soportando fileFoto y fileFotoPerfil) o Base64
        String fotoGuardada = guardarArchivoSubidoOBase64(
                request, "fileFoto", "txtFotoBase64", "uploads/fotos", "foto_" + safeDni, ".jpg");
        if (fotoGuardada == null) {
            fotoGuardada = guardarArchivoSubidoOBase64(
                    request, "fileFotoPerfil", "txtFotoBase64", "uploads/fotos", "foto_" + safeDni, ".jpg");
        }
        if (fotoGuardada != null) {
            fotoPerfil = fotoGuardada;
        }

        String pdfSuneduGuardado = guardarArchivoSubidoOBase64(
                request, "fileSunedu", "txtSuneduBase64", "uploads/pdfs", "sunedu_" + safeDni, ".pdf");
        if (pdfSuneduGuardado != null) {
            archSunedu = pdfSuneduGuardado;
        }

        String pdfHabGuardado = guardarArchivoSubidoOBase64(
                request, "fileHabilitacion", "txtHabilitacionBase64", "uploads/pdfs", "cep_" + safeDni, ".pdf");
        if (pdfHabGuardado != null) {
            archHab = pdfHabGuardado;
        }

        // Asignacion de identidad y contacto sanitizada
        p.setDni(CatalogoInenUtil.valorPorDefecto(dni, ""));
        p.setNombres(nombres);
        p.setApellidos(apellidos);
        p.setTipoDocumento(tipoDoc);
        p.setSexo(sexo);
        p.setFechaNacimiento(fechaNac);

        p.setCelularPersonal(CatalogoInenUtil.soloDigitos(celPersonal));
        p.setCelularEmergencia(CatalogoInenUtil.soloDigitos(celEmergencia));

        // Regla Celular Institucional: si es NO, guardar "NO TIENE" en la BD
        String digitosInst = CatalogoInenUtil.soloDigitos(celInstitucional);
        if ("SI".equalsIgnoreCase(tieneCelInst) && CatalogoInenUtil.noVacio(digitosInst) && !"000000000".equals(digitosInst)) {
            p.setCelularInstitucional(digitosInst);
        } else {
            p.setCelularInstitucional("NO TIENE");
        }

        String correo = obtenerParametro(request, "txtCorreo");
        p.setCorreo(correo != null ? correo.trim().toLowerCase() : "");
        p.setDireccion(direccion);
        p.setDistrito(distrito);

        p.setCargo(cargo);
        String grupoOcup = CatalogoInenUtil.determinarGrupoOcupacional(cargo);
        p.setGrupoOcupacional(grupoOcup);

        String numConvocatoria = CatalogoInenUtil.sanitizarMayusculas(
                obtenerParametro(request, "txtNumeroConvocatoria", "numeroConvocatoria"), "SIN ESPECIFICAR");
        p.setNumeroConvocatoria(numConvocatoria);

        double montoAdminForm = 0.0;
        try {
            String mAdm = obtenerParametro(request, "txtRemuneracionAdmin", "remuneracionMensual");
            if (CatalogoInenUtil.noVacio(mAdm)) {
                montoAdminForm = Double.parseDouble(mAdm.trim().replace(",", ""));
            }
        } catch (NumberFormatException ignored) {}
        p.calcularYAsignarRemuneracion(montoAdminForm);

        p.setRegimen(regimen);
        p.setCodigoMarcaje(CatalogoInenUtil.normalizarCodigoMarcaje(regimen, codigoMarcaje));

        p.setIdServicio(1);
        p.setFechaInicioLaboral(fechaInicio);
        p.setLaboroAnteriormente("SI".equalsIgnoreCase(laboroAnt) ? "SI" : "NO");
        p.setServicioAnterior("SI".equalsIgnoreCase(laboroAnt) && CatalogoInenUtil.noVacio(servAnt) && !"NINGUNO".equalsIgnoreCase(servAnt) && !"PERSONAL NUEVO".equalsIgnoreCase(servAnt)
                ? servAnt
                : "PERSONAL NUEVO");
        p.setUniversidadInstituto("ADMINISTRATIVO".equals(grupoOcup) && CatalogoInenUtil.noVacio(universidad) && !"NO ESPECIFICADO".equalsIgnoreCase(universidad)
                ? universidad
                : "NO APLICA");
        p.setIdiomas(CatalogoInenUtil.noVacio(idiomas) && !"NINGUNO".equalsIgnoreCase(idiomas) ? idiomas : "POR COMPLETAR");

        // Datos de Bienestar, Tallas, Salud Ocupacional y Casillero (Locker)
        String estadoCivil = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboEstadoCivil"), "SOLTERO(A)");
        int numHijos = 0;
        try {
            String nhStr = obtenerParametro(request, "txtNumeroHijos");
            if (CatalogoInenUtil.noVacio(nhStr)) {
                numHijos = Math.max(0, Integer.parseInt(nhStr.trim()));
            }
        } catch (NumberFormatException ignored) {}

        String tallaChaqueta = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboTallaChaqueta"), "M");
        String tallaPantalon = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboTallaPantalon"), "30");

        String esRiesgo = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtEsPersonalRiesgo"), "NO");
        String diagComorbilidad = "NINGUNO";
        if ("SI".equalsIgnoreCase(esRiesgo)) {
            String diagSel = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboDiagnosticoComorbilidad"), "NINGUNO");
            String diagOtro = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtOtraComorbilidad"), "");
            if ("OTRO".equalsIgnoreCase(diagSel) || diagSel.startsWith("OTRO")) {
                diagComorbilidad = CatalogoInenUtil.noVacio(diagOtro) ? ("OTRO: " + diagOtro) : "OTRO DIAGNOSTICO";
            } else {
                diagComorbilidad = diagSel;
            }
        }

        String tieneLocker = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtTieneLocker"), "NO");
        String numLocker = "NINGUNO";
        String condLocker = "NO APLICA";
        String ubicLocker = "NO APLICA";
        if ("SI".equalsIgnoreCase(tieneLocker)) {
            String nl = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtNumeroLocker"), "");
            numLocker = CatalogoInenUtil.noVacio(nl) ? nl : "S/N";
            condLocker = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboCondicionLocker"), "USO INDIVIDUAL");
            ubicLocker = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboUbicacionLocker"), "VESTIDOR PISO 1");
        }

        p.setEstadoCivil(estadoCivil);
        p.setNumeroHijos(numHijos);
        p.setTallaChaqueta(tallaChaqueta);
        p.setTallaPantalon(tallaPantalon);
        p.setEsPersonalRiesgo(esRiesgo);
        p.setDiagnosticoComorbilidad(diagComorbilidad);
        p.setTieneLocker(tieneLocker);
        p.setNumeroLocker(numLocker);
        p.setCondicionLocker(condLocker);
        p.setUbicacionLocker(ubicLocker);
        p.setDatosAdicionalesCompletos(1);

        if ("TECNICO".equals(grupoOcup)) {
            // Regla automatica para Tecnica/o en Enfermeria (sin redundancia)
            p.setGradoAcademico("TITULADO TECNICO");
            p.setCarrera("TECNICA EN ENFERMERIA");
            p.setTieneMaestria("NO");
            p.setMencionMaestria("NINGUNA");
            p.setEstadoMaestria("NINGUNO");
            p.setTieneDoctorado("NO");
            p.setMencionDoctorado("NINGUNA");
            p.setEstadoDoctorado("NINGUNO");
            p.setColegiaturaCep("0000");
            p.setEstadoHabilitacion("NO APLICA");
            p.setVigenciaHabilitacion(null);
            p.setTieneEspecialidad("NO");
            p.setEspecialidad1(null);
            p.setEstadoEspecialidad1(null);
            p.setCicloEspecialidad1(null);
            p.setRneEspecialidad1(null);
            p.setTramiteCepEsp1("NO APLICA");
            p.setTieneEspecialidad2("NO");
            p.setEspecialidad2(null);
            p.setEstadoEspecialidad2(null);
            p.setCicloEspecialidad2(null);
            p.setRneEspecialidad2(null);
            p.setTramiteCepEsp2("NO APLICA");
        } else if ("LICENCIADO".equals(grupoOcup)) {
            // Regla para Licenciado en Enfermeria (General o Especialista)
            p.setGradoAcademico("LICENCIADO");
            p.setCarrera("ENFERMERIA");

            p.setTieneMaestria("SI".equalsIgnoreCase(tieneMaestria) ? "SI" : "NO");
            p.setMencionMaestria("SI".equalsIgnoreCase(tieneMaestria) ? mencionMaestria : "NINGUNA");
            p.setEstadoMaestria("SI".equalsIgnoreCase(tieneMaestria) ? estadoMaestria : "NINGUNO");

            p.setTieneDoctorado("SI".equalsIgnoreCase(tieneDoctorado) ? "SI" : "NO");
            p.setMencionDoctorado("SI".equalsIgnoreCase(tieneDoctorado) ? mencionDoctorado : "NINGUNA");
            p.setEstadoDoctorado("SI".equalsIgnoreCase(tieneDoctorado) ? estadoDoctorado : "NINGUNO");

            // Colegiatura CEP a 6 digitos con relleno de 0 (Java SE puro)
            p.setColegiaturaCep(CatalogoInenUtil.normalizarColegiaturaCep("LICENCIADO", colegiaturaCep));
            p.setVigenciaHabilitacion(vigenciaHab);
            p.setEstadoHabilitacion(CatalogoInenUtil.calcularEstadoHabilitacionCep("LICENCIADO", vigenciaHab));

            boolean cuentaEsp = "SI".equalsIgnoreCase(tieneEsp) || cargo.contains("ESPECIALISTA");
            p.setTieneEspecialidad(cuentaEsp ? "SI" : "NO");
            if (cuentaEsp) {
                p.setEspecialidad1(esp1);
                p.setEstadoEspecialidad1(estadoEsp1);
                if ("ESTUDIANTE".equalsIgnoreCase(estadoEsp1)) {
                    p.setCicloEspecialidad1(cicloEsp1);
                    p.setRneEspecialidad1("");
                    p.setTramiteCepEsp1("EN CURSO UNIVERSITARIO");
                } else if (estadoEsp1.contains("REGISTRADO") || "TITULADO".equalsIgnoreCase(estadoEsp1)) {
                    p.setCicloEspecialidad1("");
                    p.setRneEspecialidad1(rneEsp1);
                    p.setTramiteCepEsp1("REGISTRADO EN EL CEP");
                } else {
                    p.setCicloEspecialidad1("");
                    p.setRneEspecialidad1("");
                    p.setTramiteCepEsp1(tramiteEsp1);
                }

                p.setTieneEspecialidad2("SI".equalsIgnoreCase(tieneEsp2) ? "SI" : "NO");
                if ("SI".equalsIgnoreCase(tieneEsp2)) {
                    p.setEspecialidad2(esp2);
                    p.setEstadoEspecialidad2(estadoEsp2);
                    if ("ESTUDIANTE".equalsIgnoreCase(estadoEsp2)) {
                        p.setCicloEspecialidad2(cicloEsp2);
                        p.setRneEspecialidad2("");
                        p.setTramiteCepEsp2("EN CURSO UNIVERSITARIO");
                    } else if (estadoEsp2.contains("REGISTRADO") || "TITULADO".equalsIgnoreCase(estadoEsp2)) {
                        p.setCicloEspecialidad2("");
                        p.setRneEspecialidad2(rneEsp2);
                        p.setTramiteCepEsp2("REGISTRADO EN EL CEP");
                    } else {
                        p.setCicloEspecialidad2("");
                        p.setRneEspecialidad2("");
                        p.setTramiteCepEsp2(tramiteEsp2);
                    }
                } else {
                    p.setEspecialidad2(null);
                    p.setEstadoEspecialidad2(null);
                    p.setCicloEspecialidad2(null);
                    p.setRneEspecialidad2(null);
                    p.setTramiteCepEsp2("NO APLICA");
                }
            } else {
                p.setEspecialidad1(null);
                p.setEstadoEspecialidad1(null);
                p.setCicloEspecialidad1(null);
                p.setRneEspecialidad1(null);
                p.setTramiteCepEsp1("NO APLICA");
                p.setTieneEspecialidad2("NO");
                p.setEspecialidad2(null);
                p.setEstadoEspecialidad2(null);
                p.setCicloEspecialidad2(null);
                p.setRneEspecialidad2(null);
                p.setTramiteCepEsp2("NO APLICA");
            }
        } else {
            // Personal Administrativo (Grupo 3)
            String gradoAdmin = CatalogoInenUtil.valorPorDefecto(grado, "BACHILLER");
            String carreraAdmin = CatalogoInenUtil.valorPorDefecto(carrera, "ADMINISTRACION");
            String carreraOtra = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtCarreraOtra"), "");
            String cicloAdmin = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtCicloAdmin"), "");
            if ("OTRA CARRERA".equalsIgnoreCase(carreraAdmin) && CatalogoInenUtil.noVacio(carreraOtra)) {
                carreraAdmin = carreraOtra;
            } else if ("SECUNDARIA COMPLETA".equalsIgnoreCase(gradoAdmin)) {
                carreraAdmin = "NO APLICA (SECUNDARIA COMPLETA)";
            }
            if (gradoAdmin.startsWith("ESTUDIANTE") && CatalogoInenUtil.noVacio(cicloAdmin) && !gradoAdmin.contains("CICLO")) {
                gradoAdmin = gradoAdmin + " (" + cicloAdmin + ")";
            }
            p.setGradoAcademico(gradoAdmin);
            p.setCarrera(carreraAdmin);
            p.setTieneMaestria("NO");
            p.setMencionMaestria("NINGUNA");
            p.setEstadoMaestria("NINGUNO");
            p.setTieneDoctorado("NO");
            p.setMencionDoctorado("NINGUNA");
            p.setEstadoDoctorado("NINGUNO");
            p.setColegiaturaCep("0000");
            p.setEstadoHabilitacion("NO APLICA");
            p.setVigenciaHabilitacion(null);
            p.setTieneEspecialidad("NO");
            p.setEspecialidad1(null);
            p.setEstadoEspecialidad1(null);
            p.setCicloEspecialidad1(null);
            p.setRneEspecialidad1(null);
            p.setTramiteCepEsp1("NO APLICA");
            p.setTieneEspecialidad2("NO");
            p.setEspecialidad2(null);
            p.setEstadoEspecialidad2(null);
            p.setCicloEspecialidad2(null);
            p.setRneEspecialidad2(null);
            p.setTramiteCepEsp2("NO APLICA");
        }

        p.setArchivoSunedu(CatalogoInenUtil.valorPorDefecto(archSunedu, "constancia_sunedu.pdf"));
        p.setArchivoHabilitacion(CatalogoInenUtil.valorPorDefecto(archHab, "constancia_cep.pdf"));
        p.setArchivoDni(CatalogoInenUtil.valorPorDefecto(archDni, "documento_identidad.pdf"));
        p.setFotoPerfil(CatalogoInenUtil.valorPorDefecto(fotoPerfil, "default_nurse.png"));

        return p;
    }

    /**
     * Guarda un archivo recibido via Multipart (Part) o via cadena DataURI Base64 en la carpeta web/uploads/...
     * Devuelve la ruta relativa (ej. "uploads/fotos/foto_47852145_1729.jpg") o null si no se subio archivo nuevo.
     */
    private String guardarArchivoSubidoOBase64(HttpServletRequest request, String partName, String base64ParamName,
            String subCarpeta, String prefijoArchivo, String extDefecto) {
        try {
            byte[] bytesArchivo = null;
            String ext = extDefecto;

            // 1. Intentar leer desde Multipart Part si la peticion es multipart/form-data
            String contentType = request.getContentType();
            if (contentType != null && contentType.toLowerCase().startsWith("multipart/")) {
                try {
                    Part part = request.getPart(partName);
                    if (part != null && part.getSize() > 0) {
                        String submitted = part.getSubmittedFileName();
                        if (submitted != null && submitted.lastIndexOf('.') != -1) {
                            String subExt = submitted.substring(submitted.lastIndexOf('.')).toLowerCase();
                            if (subExt.matches("\\.(png|jpg|jpeg|webp|pdf)")) {
                                ext = subExt;
                            }
                        }
                        try (InputStream is = part.getInputStream();
                             java.io.ByteArrayOutputStream bos = new java.io.ByteArrayOutputStream()) {
                            byte[] buf = new byte[8192];
                            int r;
                            while ((r = is.read(buf)) != -1) {
                                bos.write(buf, 0, r);
                            }
                            bytesArchivo = bos.toByteArray();
                        }
                    }
                } catch (Exception ignored) {
                }
            }

            // 2. Respaldo: leer desde parametro Base64 (ej. captura de camara o lector FileReader)
            if (bytesArchivo == null || bytesArchivo.length == 0) {
                String dataUri = request.getParameter(base64ParamName);
                if (dataUri != null && dataUri.startsWith("data:") && dataUri.contains(";base64,")) {
                    String header = dataUri.substring(5, dataUri.indexOf(";base64,")).toLowerCase();
                    if (header.contains("png")) {
                        ext = ".png";
                    } else if (header.contains("jpeg") || header.contains("jpg")) {
                        ext = ".jpg";
                    } else if (header.contains("pdf")) {
                        ext = ".pdf";
                    }
                    String b64 = dataUri.substring(dataUri.indexOf(";base64,") + 8).trim();
                    bytesArchivo = Base64.getDecoder().decode(b64);
                }
            }

            if (bytesArchivo == null || bytesArchivo.length == 0) {
                return null;
            }

            String nombreArchivo = prefijoArchivo + "_" + (System.currentTimeMillis() % 1000000) + ext;
            String rutaRelativa = subCarpeta + "/" + nombreArchivo;

            // Guardar en el directorio desplegado (build/web/uploads/...)
            String realRoot = getServletContext().getRealPath("/");
            if (realRoot != null) {
                File destinoBuild = new File(realRoot, rutaRelativa.replace('/', File.separatorChar));
                if (destinoBuild.getParentFile() != null) {
                    destinoBuild.getParentFile().mkdirs();
                }
                try (FileOutputStream fos = new FileOutputStream(destinoBuild)) {
                    fos.write(bytesArchivo);
                }

                // Tambien guardar en la carpeta fuente web/uploads/... para que persista tras compilaciones Ant
                File dirBuildWeb = new File(realRoot);
                File dirProyecto = dirBuildWeb.getParentFile() != null ? dirBuildWeb.getParentFile().getParentFile() : null;
                if (dirProyecto != null && new File(dirProyecto, "web").exists()) {
                    File destinoSource = new File(new File(dirProyecto, "web"), rutaRelativa.replace('/', File.separatorChar));
                    if (destinoSource.getParentFile() != null) {
                        destinoSource.getParentFile().mkdirs();
                    }
                    try (FileOutputStream fos2 = new FileOutputStream(destinoSource)) {
                        fos2.write(bytesArchivo);
                    }
                }
            }

            return rutaRelativa;
        } catch (Exception e) {
            System.err.println("Error guardando archivo subido (" + partName + "): " + e.getMessage());
            return null;
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }
}
