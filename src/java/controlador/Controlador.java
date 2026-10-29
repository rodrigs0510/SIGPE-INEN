package Controlador;

import Modelo.FilaRolTurno;
import Modelo.Personal;
import Modelo.Servicio;
import Modelo.Turno;
import Modelo.Usuario;
import ModeloDAO.PersonalDAO;
import ModeloDAO.TurnoDAO;
import ModeloDAO.UsuarioDAO;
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
import com.google.common.collect.Multimap;
import org.apache.commons.lang3.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import util.CatalogoInenUtil;
import util.ReporteExcelPoiUtil;

@WebServlet(name = "Controlador", urlPatterns = {"/Controlador"})
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,
    maxFileSize = 15 * 1024 * 1024,
    maxRequestSize = 40 * 1024 * 1024
)
public class Controlador extends HttpServlet {

    private static final Logger LOG = LoggerFactory.getLogger(Controlador.class);

    String loginPage = "login.jsp";
    String inicioPage = "vistas/inicio.jsp";
    String listarPage = "vistas/listar.jsp";
    String addPage = "vistas/add.jsp";
    String miFichaPage = "vistas/mificha.jsp";
    String fichaControlPage = "vistas/ficha_control.jsp";
    String validarPage = "vistas/validar.jsp";
    String turnosPage = "vistas/turnos.jsp";
    String seleccionServicioPage = "vistas/seleccion_servicio.jsp";

    PersonalDAO personalDao = new PersonalDAO();
    UsuarioDAO usuarioDao = new UsuarioDAO();
    TurnoDAO turnoDao = new TurnoDAO();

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
                } else if (c.contains("TECNIC") || c.contains("TÉCNIC")) {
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

        switch (accion.toLowerCase()) {
            case "loginform":
                destino = loginPage;
                break;

            case "login":
                String user = request.getParameter("txtUsuario");
                String pass = request.getParameter("txtPassword");
                Usuario u = usuarioDao.validar(user != null ? user.trim() : "", pass != null ? pass.trim() : "");

                if (user == null || user.trim().isEmpty() || pass == null || pass.trim().isEmpty()) {
                    request.setAttribute("error", "Por favor ingrese su usuario y contraseña.");
                    destino = loginPage;
                } else if (u == null) {
                    request.setAttribute("error", "Usuario o contraseña incorrectos.");
                    destino = loginPage;
                } else {
                    // Guardar datos en sesión
                    session = request.getSession(true);
                    session.setAttribute("usuario", u.getNombreUsuario());
                    session.setAttribute("rol", u.getRol());
                    session.setAttribute("rolOriginal", u.getRol());
                    session.setAttribute("nombreCompleto", u.getNombreCompleto());
                    session.setAttribute("idPersonal", u.getIdPersonal());
                    session.setAttribute("idPersonalOriginal", u.getIdPersonal());
                    session.setAttribute("nombreOriginal", u.getNombreCompleto());
                    session.setAttribute("estadoCuenta", u.getEstadoCuenta());

                    // Redirección profesional a la Página de Inicio (Dashboard Principal)
                    cargarDatosInicio(request);
                    destino = inicioPage;
                }
                break;

            case "cambiarvistarol":
                if (session == null || session.getAttribute("usuario") == null) {
                    response.sendRedirect("login.jsp");
                    return;
                }
                String rolOrig = (String) session.getAttribute("rolOriginal");
                if ("ADMINISTRATIVO".equalsIgnoreCase(rolOrig)) {
                    String nuevoRolVista = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("rolVista"), "ADMINISTRATIVO");
                    session.setAttribute("rol", nuevoRolVista);
                    // Ajustar colaborador de demostración según el rol seleccionado para visualizar su ficha de control real
                    if ("TECNICO".equalsIgnoreCase(nuevoRolVista)) {
                        Personal pDemoTec = personalDao.list(26); // BUSTILLOS PUMA FLOR DE MARIA (Técnica en Enfermería)
                        if (pDemoTec != null) {
                            session.setAttribute("idPersonal", pDemoTec.getIdPersonal());
                            session.setAttribute("nombreCompleto", pDemoTec.getNombres() + " " + pDemoTec.getApellidos());
                        }
                    } else if ("LICENCIADO".equalsIgnoreCase(nuevoRolVista)) {
                        Personal pDemoLic = personalDao.list(13); // ALVARADO MENDOZA CARMEN ROSA (Enfermera)
                        if (pDemoLic != null) {
                            session.setAttribute("idPersonal", pDemoLic.getIdPersonal());
                            session.setAttribute("nombreCompleto", pDemoLic.getNombres() + " " + pDemoLic.getApellidos());
                        }
                    } else if ("SUPERVISORA I".equalsIgnoreCase(nuevoRolVista)) {
                        Personal pDemoSup1 = personalDao.list(45); // MAGALLANES ARIAS CATHERINE YOHANNA (Supervisora I)
                        if (pDemoSup1 != null) {
                            session.setAttribute("idPersonal", pDemoSup1.getIdPersonal());
                            session.setAttribute("nombreCompleto", pDemoSup1.getNombres() + " " + pDemoSup1.getApellidos());
                        }
                    } else if ("SUPERVISORA II".equalsIgnoreCase(nuevoRolVista)) {
                        Personal pDemoSup2 = personalDao.list(3); // LEGUA GARCIA JACKELINE DJANA (Supervisora II)
                        if (pDemoSup2 != null) {
                            session.setAttribute("idPersonal", pDemoSup2.getIdPersonal());
                            session.setAttribute("nombreCompleto", pDemoSup2.getNombres() + " " + pDemoSup2.getApellidos());
                        }
                    } else if ("DIRECTORA".equalsIgnoreCase(nuevoRolVista)) {
                        Personal pDemoDir = personalDao.list(4); // CALVO DE LA VEGA SILVIA LILIANA (Directora)
                        if (pDemoDir != null) {
                            session.setAttribute("idPersonal", pDemoDir.getIdPersonal());
                            session.setAttribute("nombreCompleto", pDemoDir.getNombres() + " " + pDemoDir.getApellidos());
                        }
                    } else {
                        Integer idOrig = (Integer) session.getAttribute("idPersonalOriginal");
                        String nomOrig = (String) session.getAttribute("nombreOriginal");
                        if (idOrig != null) session.setAttribute("idPersonal", idOrig);
                        if (nomOrig != null) session.setAttribute("nombreCompleto", nomOrig);
                    }
                }
                response.sendRedirect("Controlador?accion=inicio");
                return;

            case "inicio":
            case "home":
            case "dashboard":
                if (session == null || session.getAttribute("usuario") == null) {
                    response.sendRedirect("login.jsp");
                    return;
                }
                cargarDatosInicio(request);
                destino = inicioPage;
                break;

            case "logout":
                if (session != null) {
                    session.invalidate();
                }
                response.sendRedirect("login.jsp");
                return;

            case "fichacontrol":
            case "mifichacontrol":
                if (session == null || session.getAttribute("idPersonal") == null) {
                    response.sendRedirect("login.jsp");
                    return;
                }
                int idSesionControl = (Integer) session.getAttribute("idPersonal");
                String rolActualControl = (String) session.getAttribute("rol");
                boolean puedeSupervisar = "ADMINISTRATIVO".equalsIgnoreCase(rolActualControl)
                        || "DIRECTORA".equalsIgnoreCase(rolActualControl)
                        || "SUPERVISORA II".equalsIgnoreCase(rolActualControl)
                        || "SUPERVISORA I".equalsIgnoreCase(rolActualControl);

                int idPersonalConsulta = idSesionControl;
                if (puedeSupervisar && StringUtils.isNotBlank(request.getParameter("idPersonal"))) {
                    idPersonalConsulta = enteroParam(request, "idPersonal", idSesionControl);
                }

                Personal perControl = personalDao.list(idPersonalConsulta);
                if (perControl == null) {
                    perControl = personalDao.list(idSesionControl);
                }
                int anioCtrl = enteroParam(request, "anio", ANIO_DEFECTO);
                int mesCtrl = enteroParam(request, "mes", MES_DEFECTO);
                if (mesCtrl < 1 || mesCtrl > 12) mesCtrl = MES_DEFECTO;
                if (anioCtrl < 2000 || anioCtrl > 2100) anioCtrl = ANIO_DEFECTO;

                List<java.util.Map<String, Object>> turnosPer = turnoDao.obtenerTurnosFichaControlPersonal(
                        perControl != null ? perControl.getIdPersonal() : idSesionControl, anioCtrl, mesCtrl);

                double sumaHoras = 0;
                int contDiurnos = 0;
                int contNocturnos = 0;
                java.util.Map<Integer, java.util.Map<String, Object>> mapaDias = new java.util.HashMap<>();
                for (java.util.Map<String, Object> itemT : turnosPer) {
                    double h = (itemT.get("horas") instanceof Number) ? ((Number) itemT.get("horas")).doubleValue() : 0.0;
                    sumaHoras += h;
                    String tg = String.valueOf(itemT.get("tipoGuardia"));
                    if ("DIURNA".equalsIgnoreCase(tg)) contDiurnos++;
                    else if ("NOCTURNA".equalsIgnoreCase(tg)) contNocturnos++;
                    Integer dMes = (Integer) itemT.get("diaMes");
                    if (dMes != null) {
                        mapaDias.put(dMes, itemT);
                    }
                }

                int diasMesCtrl = java.time.YearMonth.of(anioCtrl, mesCtrl).lengthOfMonth();
                String supServicio = (perControl != null)
                        ? turnoDao.obtenerSupervisoraDeServicio(perControl.getIdServicio())
                        : "POR ASIGNAR";

                request.setAttribute("personalControl", perControl);
                request.setAttribute("supervisoraServicio", supServicio);
                request.setAttribute("turnosProgramados", turnosPer);
                request.setAttribute("mapaTurnosPorDia", mapaDias);
                request.setAttribute("totalHorasMes", sumaHoras);
                request.setAttribute("totalTurnosMes", turnosPer.size());
                request.setAttribute("totalDiurnosMes", contDiurnos);
                request.setAttribute("totalNocturnosMes", contNocturnos);
                request.setAttribute("anioActual", anioCtrl);
                request.setAttribute("mesActual", mesCtrl);
                request.setAttribute("nombreMesActual", MESES[mesCtrl]);
                request.setAttribute("diasEnMes", diasMesCtrl);
                request.setAttribute("puedeSupervisarFichas", puedeSupervisar);
                if (puedeSupervisar) {
                    request.setAttribute("listaPersonalSelector", personalDao.listarAprobados(null));
                }
                destino = fichaControlPage;
                break;

            case "directorio":
            case "listar":
                if (session == null || session.getAttribute("usuario") == null) {
                    response.sendRedirect("login.jsp");
                    return;
                }
                if (!esSupervisorOMas(session)) {
                    response.sendRedirect("Controlador?accion=fichacontrol");
                    return;
                }
                String filtro = request.getParameter("filtro");
                List<Personal> lista = personalDao.listarAprobados(filtro);
                Multimap<String, Personal> mapaGrupos = CatalogoInenUtil.agruparPorGrupoOcupacional(lista);
                request.setAttribute("listaPersonal", lista);
                request.setAttribute("servicios", turnoDao.listarServicios());
                request.setAttribute("totalGrupoLicenciado", mapaGrupos.get("LICENCIADO").size());
                request.setAttribute("totalGrupoTecnico", mapaGrupos.get("TECNICO").size());
                request.setAttribute("totalGrupoAdministrativo", mapaGrupos.get("ADMINISTRATIVO").size());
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
                        request.setAttribute("mensajeExito", "Nivel jerárquico actualizado a " + nuevoNivelRol
                                + " y servicio asignado correctamente para " + (pUpd != null ? pUpd.getApellidos() + ", " + pUpd.getNombres() : ("#" + idPerRol)) + ".");
                    } else {
                        request.setAttribute("error", "No se pudo actualizar el nivel jerárquico del colaborador.");
                    }
                } catch (Exception exRol) {
                    request.setAttribute("error", "Error al actualizar el nivel: " + exRol.getMessage());
                }
                List<Personal> listaRecarga = personalDao.listarAprobados(null);
                Multimap<String, Personal> mapaGruposRecarga = CatalogoInenUtil.agruparPorGrupoOcupacional(listaRecarga);
                request.setAttribute("listaPersonal", listaRecarga);
                request.setAttribute("servicios", turnoDao.listarServicios());
                request.setAttribute("totalGrupoLicenciado", mapaGruposRecarga.get("LICENCIADO").size());
                request.setAttribute("totalGrupoTecnico", mapaGruposRecarga.get("TECNICO").size());
                request.setAttribute("totalGrupoAdministrativo", mapaGruposRecarga.get("ADMINISTRATIVO").size());
                request.setAttribute("filtroActual", "");
                destino = listarPage;
                break;

            case "exportarexcel":
                if (session == null || session.getAttribute("usuario") == null) {
                    response.sendRedirect("login.jsp");
                    return;
                }
                try {
                    String filtroExcel = request.getParameter("filtro");
                    List<Personal> listaExportar = personalDao.listarAprobados(filtroExcel);
                    byte[] excelBytes = ReporteExcelPoiUtil.generarExcelDirectorioPersonal(listaExportar);
                    String actorExcel = (String) session.getAttribute("usuario");
                    personalDao.registrarAuditoria(actorExcel, "DIRECTORIO_EXCEL_POI", "EXPORTAR_XLS",
                            "Exportación de padrón Excel Apache POI (" + listaExportar.size() + " registros)", "INFO");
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

            case "registro":
            case "add":
                request.setAttribute("modo", "crear");
                request.setAttribute("servicios", turnoDao.listarServicios());
                request.setAttribute("especialidadesCatalogo", CatalogoInenUtil.ESPECIALIDADES_ENFERMERIA_PERU);
                destino = addPage;
                break;

            case "mificha":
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
                        request.setAttribute("mensajeExito", "¡Constancia de Habilitación Profesional CEP y fecha de vigencia actualizadas correctamente!");
                    } else {
                        request.setAttribute("error", "No se pudo actualizar la Habilitación CEP. Verifique la fecha ingresada.");
                    }
                } catch (Exception exCep) {
                    request.setAttribute("error", "Error al renovar habilitación CEP: " + exCep.getMessage());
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

                    // Contacto y Domicilio actualizable
                    String celPer = obtenerParametro(request, "txtCelPersonal", "txtCelularPersonal");
                    String celEme = obtenerParametro(request, "txtCelEmergencia", "txtCelularEmergencia");
                    String tieneInst = obtenerParametro(request, "txtTieneCelInst", "txtTieneCelInstitucional");
                    String celInst = obtenerParametro(request, "txtCelInstitucional", "txtCelularInstitucional");
                    String correoUpd = request.getParameter("txtCorreo");
                    String dirUpd = request.getParameter("txtDireccion");
                    String distUpd = obtenerParametro(request, "cboDistrito", "txtDistrito");
                    String otroDistUpd = request.getParameter("txtOtroDistrito");

                    if (StringUtils.isNotBlank(celPer)) perComp.setCelularPersonal(StringUtils.getDigits(celPer));
                    if (StringUtils.isNotBlank(celEme)) perComp.setCelularEmergencia(StringUtils.getDigits(celEme));
                    if ("SI".equalsIgnoreCase(tieneInst) && StringUtils.isNotBlank(StringUtils.getDigits(celInst))) {
                        perComp.setCelularInstitucional(StringUtils.getDigits(celInst));
                    } else if (tieneInst != null) {
                        perComp.setCelularInstitucional("NO TIENE");
                    }
                    if (StringUtils.isNotBlank(correoUpd)) perComp.setCorreo(correoUpd.trim().toLowerCase());
                    if (StringUtils.isNotBlank(dirUpd)) perComp.setDireccion(CatalogoInenUtil.sanitizarMayusculas(dirUpd, perComp.getDireccion()));
                    if ("OTRO DISTRITO".equalsIgnoreCase(distUpd) && StringUtils.isNotBlank(otroDistUpd)) {
                        perComp.setDistrito(CatalogoInenUtil.sanitizarMayusculas(otroDistUpd, "LIMA"));
                    } else if (StringUtils.isNotBlank(distUpd)) {
                        perComp.setDistrito(CatalogoInenUtil.sanitizarMayusculas(distUpd, perComp.getDistrito()));
                    }

                    String idiomasUpd = request.getParameter("txtIdiomas");
                    if (StringUtils.isNotBlank(idiomasUpd)) {
                        perComp.setIdiomas(CatalogoInenUtil.sanitizarMayusculas(idiomasUpd, perComp.getIdiomas()));
                    }

                    // Datos Familiares y Tallas de Uniforme
                    perComp.setEstadoCivil(CatalogoInenUtil.sanitizarMayusculas(request.getParameter("cboEstadoCivil"), "SOLTERO(A)"));
                    int numHijos = 0;
                    try {
                        numHijos = Integer.parseInt(StringUtils.defaultIfBlank(request.getParameter("txtNumeroHijos"), "0"));
                    } catch (NumberFormatException ignored) {}
                    perComp.setNumeroHijos(Math.max(0, numHijos));
                    perComp.setTallaChaqueta(CatalogoInenUtil.sanitizarMayusculas(request.getParameter("cboTallaChaqueta"), "M"));
                    perComp.setTallaPantalon(CatalogoInenUtil.sanitizarMayusculas(request.getParameter("cboTallaPantalon"), "30"));

                    // Salud Ocupacional INEN: Situación de Riesgo y Comorbilidad
                    String esRiesgo = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("txtEsPersonalRiesgo"), "NO");
                    perComp.setEsPersonalRiesgo("SI".equals(esRiesgo) ? "SI" : "NO");
                    if ("SI".equals(perComp.getEsPersonalRiesgo())) {
                        String patologia = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("cboDiagnosticoComorbilidad"), "OTRO");
                        String otraPat = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("txtOtraComorbilidad"), "");
                        if ("OTRO".equals(patologia) && StringUtils.isNotBlank(otraPat)) {
                            perComp.setDiagnosticoComorbilidad("OTRO: " + otraPat);
                        } else {
                            perComp.setDiagnosticoComorbilidad(patologia);
                        }
                    } else {
                        perComp.setDiagnosticoComorbilidad("NINGUNO");
                    }

                    // Asignación de Locker en el INEN
                    String tieneLocker = CatalogoInenUtil.sanitizarMayusculas(request.getParameter("txtTieneLocker"), "NO");
                    perComp.setTieneLocker("SI".equals(tieneLocker) ? "SI" : "NO");
                    if ("SI".equals(perComp.getTieneLocker())) {
                        perComp.setNumeroLocker(CatalogoInenUtil.sanitizarMayusculas(request.getParameter("txtNumeroLocker"), "S/N"));
                        perComp.setCondicionLocker(CatalogoInenUtil.sanitizarMayusculas(request.getParameter("cboCondicionLocker"), "USO UNICO"));
                        perComp.setUbicacionLocker(CatalogoInenUtil.sanitizarMayusculas(request.getParameter("cboUbicacionLocker"), "ENFERMERIA"));
                    } else {
                        perComp.setNumeroLocker("NINGUNO");
                        perComp.setCondicionLocker("NO APLICA");
                        perComp.setUbicacionLocker("NO APLICA");
                    }

                    String actorComp = (String) session.getAttribute("usuario");
                    personalDao.actualizarFichaComplementaria(perComp, actorComp);
                    request.setAttribute("personal", personalDao.list(idPersonalEdit));
                    request.setAttribute("servicios", turnoDao.listarServicios());
                    request.setAttribute("patologiasInen", CatalogoInenUtil.PATOLOGIAS_COMORBILIDAD_INEN);
                    request.setAttribute("mensajeExito", "¡Tu Ficha Complementaria (Bienestar, Salud Ocupacional y Locker) fue actualizada con éxito!");
                } catch (Exception ex) {
                    request.setAttribute("error", "Error actualizando ficha: " + ex.getMessage());
                }
                destino = miFichaPage;
                break;

            case "guardar":
            case "guardarregistro":
                try {
                    Personal nuevoPersonal = extraerDatosFormulario(request);
                    if (!CatalogoInenUtil.esRegimenValidoParaGrupo(nuevoPersonal.getRegimen(), nuevoPersonal.getGrupoOcupacional())) {
                        request.setAttribute("errorRegistro", "Regla Institucional INEN: El régimen TERCERO (Locador de Servicio) aplica únicamente a Licenciados y Técnicos en Enfermería, no a Personal Administrativo.");
                        request.setAttribute("servicios", turnoDao.listarServicios());
                        destino = addPage;
                        break;
                    }
                    String userProv = personalDao.generarUsuarioInstitucional(
                            nuevoPersonal.getNombres(),
                            nuevoPersonal.getApellidos(),
                            nuevoPersonal.getDni()
                    );
                    String passProv = nuevoPersonal.getDni();

                    boolean creado = personalDao.registrarPersonalYUsuario(nuevoPersonal, userProv, passProv);
                    if (creado) {
                        request.setAttribute("mensajeExito", "¡Ficha registrada correctamente! Su expediente ha sido enviado en estado PENDIENTE. El Departamento Administrativo revisará y validará sus documentos para entregarle sus credenciales de acceso.");
                        destino = loginPage;
                    } else {
                        request.setAttribute("errorRegistro", "No se pudo registrar la ficha. Verifique que el número de documento no exista ya en el sistema.");
                        request.setAttribute("servicios", turnoDao.listarServicios());
                        destino = addPage;
                    }
                } catch (Exception e) {
                    LOG.error("Error en guardarregistro: {}", e.getMessage());
                    request.setAttribute("errorRegistro", "Error en el registro: " + e.getMessage());
                    request.setAttribute("servicios", turnoDao.listarServicios());
                    destino = addPage;
                }
                break;

            case "validar":
                if (session == null || session.getAttribute("usuario") == null) {
                    response.sendRedirect("login.jsp");
                    return;
                }
                if (!esAdminODirectora(session)) {
                    response.sendRedirect("Controlador?accion=fichacontrol");
                    return;
                }
                List<Personal> pendientes = personalDao.listarPendientes();
                request.setAttribute("listaPendientes", pendientes);
                request.setAttribute("servicios", turnoDao.listarServicios());
                destino = validarPage;
                break;

            case "cambiarestado":
                if (session == null || !esAdminODirectora(session)) {
                    response.sendRedirect("login.jsp");
                    return;
                }
                try {
                    int idPersonal = Integer.parseInt(request.getParameter("id"));
                    String nuevoEstado = request.getParameter("estado");
                    Integer idServicioParam = null;
                    if (StringUtils.isNotBlank(request.getParameter("idServicio"))) {
                        idServicioParam = enteroParam(request, "idServicio", 1);
                    }
                    String rolParam = request.getParameter("rol");
                    boolean ok = personalDao.actualizarEstadoValidacion(idPersonal, nuevoEstado, idServicioParam, rolParam);
                    
                    if (ok && "APROBADO".equalsIgnoreCase(nuevoEstado)) {
                        Personal pAprobado = personalDao.list(idPersonal);
                        if (pAprobado != null) {
                            request.setAttribute("aprobadoReciente", pAprobado);
                            String usuarioAsignado = personalDao.obtenerNombreUsuarioPorPersonal(idPersonal);
                            if (usuarioAsignado == null || usuarioAsignado.isEmpty()) {
                                usuarioAsignado = personalDao.generarUsuarioInstitucional(
                                        pAprobado.getNombres(), pAprobado.getApellidos(), pAprobado.getDni());
                            }
                            request.setAttribute("usuarioProv", usuarioAsignado);
                            request.setAttribute("claveProv", pAprobado.getDni());
                            request.setAttribute("mensajeExito", "¡Personal " + pAprobado.getNombres() + " " + pAprobado.getApellidos() + " APROBADO con éxito! Nivel asignado: " + pAprobado.getRolSistema() + ". Se han generado sus credenciales de acceso (Usuario: " + usuarioAsignado + ") para entrega.");
                        }
                    } else if (ok && "OBSERVADO".equalsIgnoreCase(nuevoEstado)) {
                        request.setAttribute("mensajeInfo", "La ficha #" + idPersonal + " ha sido marcada como OBSERVADA.");
                    } else if (ok && "RECHAZADO".equalsIgnoreCase(nuevoEstado)) {
                        request.setAttribute("mensajeInfo", "La ficha #" + idPersonal + " ha sido RECHAZADA.");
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

            case "asignarturno":
            case "buscarpersonal":
            case "agregarpersonal":
            case "quitarpersonal":
            case "agregarfaltante":
            case "guardarrol":
            case "reabrirrol":
                manejarAccionTurnoAjax(accion.toLowerCase(), request, response, session);
                return;

            case "solicitarrecuperacion":
            case "verificarcodigorecuperacion":
            case "restablecerpassword":
            case "configurarsmtp":
            case "obtenersmtp":
                manejarRecuperacionAjax(accion.toLowerCase(), request, response);
                return;

            default:
                destino = loginPage;
                break;
        }

        RequestDispatcher dispatcher = request.getRequestDispatcher(destino);
        dispatcher.forward(request, response);
    }

    // ====================================================================================
    //  MÓDULO ROL DE TURNOS Y PERMISOS JERÁRQUICOS
    // ====================================================================================

    private static final int ANIO_DEFECTO = 2026;
    private static final int MES_DEFECTO = 12;
    private static final String[] MESES = {"", "ENERO", "FEBRERO", "MARZO", "ABRIL", "MAYO", "JUNIO",
        "JULIO", "AGOSTO", "SETIEMBRE", "OCTUBRE", "NOVIEMBRE", "DICIEMBRE"};

    private boolean haySesion(HttpSession s) {
        return s != null && s.getAttribute("usuario") != null;
    }

    private boolean esAdminODirectora(HttpSession s) {
        if (s == null) return false;
        String r = (String) s.getAttribute("rol");
        return "ADMINISTRATIVO".equalsIgnoreCase(r) || "DIRECTORA".equalsIgnoreCase(r);
    }

    private boolean esSupervisorOMas(HttpSession s) {
        if (s == null) return false;
        String r = (String) s.getAttribute("rol");
        return "ADMINISTRATIVO".equalsIgnoreCase(r)
                || "DIRECTORA".equalsIgnoreCase(r)
                || "SUPERVISORA II".equalsIgnoreCase(r)
                || "SUPERVISORA I".equalsIgnoreCase(r);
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

    /** Panel de selección de servicios o matriz del rol de un servicio. Devuelve la vista, o null si ya respondió. */
    private String manejarTurnos(String accion, HttpServletRequest request, HttpServletResponse response, HttpSession session)
            throws IOException {
        if (!haySesion(session)) {
            response.sendRedirect("login.jsp");
            return null;
        }
        request.setAttribute("puedeEditar", esAdministrativo(session));

        String idServParam = request.getParameter("idServicio");
        boolean soloSeleccion = accion.equals("servicios") || accion.equals("seleccionarservicio")
                || idServParam == null || idServParam.trim().isEmpty();
        int anioSel = enteroParam(request, "anio", ANIO_DEFECTO);
        int mesSel = enteroParam(request, "mes", MES_DEFECTO);
        if (mesSel < 1 || mesSel > 12) { mesSel = MES_DEFECTO; }
        if (anioSel < 2000 || anioSel > 2100) { anioSel = ANIO_DEFECTO; }
        if (soloSeleccion) {
            request.setAttribute("anio", anioSel);
            request.setAttribute("mes", mesSel);
            request.setAttribute("nombreMes", MESES[mesSel]);
            request.setAttribute("listaServiciosResumen", turnoDao.listarServiciosConResumen(anioSel, mesSel));
            return seleccionServicioPage;
        }

        int idServicio = enteroParam(request, "idServicio", 26);
        int anio = enteroParam(request, "anio", ANIO_DEFECTO);
        int mes = enteroParam(request, "mes", MES_DEFECTO);
        if (mes < 1 || mes > 12) {
            mes = MES_DEFECTO;
        }
        if (anio < 2000 || anio > 2100) {
            anio = ANIO_DEFECTO;
        }

        String cargo = request.getParameter("cargo");
        if (cargo == null || cargo.trim().isEmpty()) {
            cargo = "TODOS";
        }
        String filtroRegimen = request.getParameter("filtroRegimen");
        if (filtroRegimen == null || filtroRegimen.trim().isEmpty()) {
            filtroRegimen = "TODOS";
        }

        List<FilaRolTurno> filasRol = turnoDao.obtenerRolMensual(idServicio, anio, mes, cargo, filtroRegimen);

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
            tituloGrupo = "TÉCNICAS/OS EN ENFERMERÍA";
        } else if ("ENFERMERA/O".equalsIgnoreCase(cargo)) {
            tituloGrupo = "LICENCIADAS/OS EN ENFERMERÍA";
        } else {
            tituloGrupo = "PERSONAL DE ENFERMERÍA";
        }

        Modelo.RolEstado estado = turnoDao.obtenerEstadoRol(idServicio, anio, mes);

        request.setAttribute("filasRol", filasRol);
        request.setAttribute("totalesDiurnos", turnoDao.calcularTotalesDiurnosPorDia(filasRol));
        request.setAttribute("totalesNocturnos", turnoDao.calcularTotalesNocturnosPorDia(filasRol));
        request.setAttribute("catalogoTurnos", turnoDao.listarCatalogoTurnos());
        request.setAttribute("listaServicios", turnoDao.listarServicios());
        request.setAttribute("idServicioActual", idServicio);
        request.setAttribute("nombreServicioActual", turnoDao.obtenerNombreServicio(idServicio));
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
        return turnosPage;
    }

    /** Acciones AJAX del rol de turnos. Siempre responden JSON {success, msg, ...}. */
    private void manejarAccionTurnoAjax(String accion, HttpServletRequest request, HttpServletResponse response, HttpSession session)
            throws IOException {
        if (!haySesion(session)) {
            responderJson(response, false, "Su sesión expiró. Vuelva a iniciar sesión.", null);
            return;
        }
        if (!esAdministrativo(session)) {
            responderJson(response, false, "Solo el personal administrativo puede modificar el rol de turnos.", null);
            return;
        }

        Integer idUsuarioPersonal = (Integer) session.getAttribute("idPersonal");
        String msgBloqueado = "El rol de este mes está guardado. Reabra la edición para poder modificarlo.";

        try {
            int idServicio = Integer.parseInt(request.getParameter("idServicio"));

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
                    responderJson(response, ok, ok ? "Edición reabierta." : "No se pudo reabrir la edición.", null);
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
            responderJson(response, false, "Los datos enviados no son válidos.", null);
        }
    }


    /** Flujo AJAX de recuperación de contraseña por correo (Modo Híbrido SMTP + Respaldo Local). */
    private void manejarRecuperacionAjax(String accion, HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            switch (accion) {
                case "obtenersmtp": {
                    Config.CorreoService.ConfigSmtp cfg = Config.CorreoService.obtenerConfig();
                    String extra = "\"smtpUser\":\"" + escJson(cfg.user) + "\",\"configurado\":" + cfg.estaConfigurado();
                    responderJson(response, true, "OK", extra);
                    return;
                }
                case "configurarsmtp": {
                    String smtpUser = request.getParameter("smtpUser");
                    String smtpPass = request.getParameter("smtpPass");
                    boolean ok = Config.CorreoService.guardarConfig(smtpUser, smtpPass);
                    Config.CorreoService.ConfigSmtp cfg = Config.CorreoService.obtenerConfig();
                    String extra = "\"configurado\":" + cfg.estaConfigurado() + ",\"smtpUser\":\"" + escJson(cfg.user) + "\"";
                    responderJson(response, ok,
                            cfg.estaConfigurado()
                                ? "Credenciales SMTP de Gmail guardadas. Los códigos se enviarán al correo real."
                                : "Configuración limpiada. Se usará la Bandeja de Respaldo Local.",
                            extra);
                    return;
                }
                case "solicitarrecuperacion": {
                    String identificador = request.getParameter("identificador");
                    String correo = request.getParameter("correo");
                    java.util.Map<String, Object> res = usuarioDao.buscarCuentaParaRecuperacion(identificador, correo);
                    if (!Boolean.TRUE.equals(res.get("ok"))) {
                        responderJson(response, false, String.valueOf(res.get("msg")), null);
                        return;
                    }
                    String nombreUsuario = String.valueOf(res.get("nombreUsuario"));
                    String nombreCompleto = String.valueOf(res.get("nombreCompleto"));
                    String correoDestino = String.valueOf(res.get("correoDestino"));
                    String codigo = String.valueOf(res.get("codigo"));

                    Config.CorreoService.ResultadoEnvio envio = Config.CorreoService.enviarCodigoRecuperacion(
                            correoDestino, nombreCompleto, nombreUsuario, codigo);

                    StringBuilder extra = new StringBuilder();
                    extra.append("\"enviadoReal\":").append(envio.enviadoSmtpReal)
                         .append(",\"usuario\":\"").append(escJson(nombreUsuario)).append('"')
                         .append(",\"nombreCompleto\":\"").append(escJson(nombreCompleto)).append('"')
                         .append(",\"correo\":\"").append(escJson(correoDestino)).append('"');
                    if (!envio.enviadoSmtpReal) {
                        extra.append(",\"codigoDemo\":\"").append(escJson(codigo)).append('"');
                    }
                    if (envio.errorSmtp != null) {
                        extra.append(",\"errorSmtp\":\"").append(escJson(envio.errorSmtp)).append('"');
                    }
                    responderJson(response, true, envio.mensaje, extra.toString());
                    return;
                }
                case "verificarcodigorecuperacion": {
                    String identificador = request.getParameter("identificador");
                    String codigo = request.getParameter("codigo");
                    boolean valido = usuarioDao.verificarCodigoRecuperacion(identificador, codigo);
                    responderJson(response, valido,
                            valido ? "Código verificado correctamente." : "El código ingresado es incorrecto o ha expirado.",
                            null);
                    return;
                }
                case "restablecerpassword": {
                    String identificador = request.getParameter("identificador");
                    String codigo = request.getParameter("codigo");
                    String nueva = request.getParameter("nuevaPassword");
                    String confirmar = request.getParameter("confirmarPassword");
                    if (nueva == null || nueva.trim().length() < 4) {
                        responderJson(response, false, "La nueva contraseña debe tener al menos 4 caracteres.", null);
                        return;
                    }
                    if (!nueva.equals(confirmar)) {
                        responderJson(response, false, "Las contraseñas ingresadas no coinciden.", null);
                        return;
                    }
                    boolean ok = usuarioDao.restablecerPasswordConCodigo(identificador, codigo, nueva);
                    responderJson(response, ok,
                            ok ? "¡Contraseña actualizada con éxito! Ya puede iniciar sesión con su nueva clave."
                               : "No se pudo actualizar la contraseña. El código expiró o no es válido.",
                            null);
                    return;
                }
                default:
                    responderJson(response, false, "Acción no reconocida.", null);
            }
        } catch (Exception e) {
            responderJson(response, false, "Error procesando la solicitud: " + e.getMessage(), null);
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
            if (StringUtils.isNotBlank(valor)) {
                return valor.trim();
            }
        }
        return null;
    }

    private Personal extraerDatosFormulario(HttpServletRequest request) {
        Personal p = new Personal();

        String dni = obtenerParametro(request, "txtDni");
        String safeDni = StringUtils.isNotBlank(dni) ? dni.replaceAll("[^a-zA-Z0-9]", "") : "user";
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
        if (("OTRO DISTRITO".equalsIgnoreCase(distrito) || "OTRO".equalsIgnoreCase(distrito)) && StringUtils.isNotBlank(otroDistrito)) {
            distrito = otroDistrito;
        }

        String regimen = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboRegimen", "txtRegimen"), "CAS REGULAR");
        String codigoMarcaje = obtenerParametro(request, "txtCodigoMarcaje");
        String cargo = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboCargo", "txtCargo"), "ENFERMERA/O");
        String fechaInicio = obtenerParametro(request, "txtFechaInicio", "txtFechaInicioLaboral");

        String laboroAnt = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtLaboroAnt", "txtLaboroAnteriormente"), "NO");
        String servAnt = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtServicioAnt", "txtServicioAnterior"), "NINGUNO");

        String carrera = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtCarrera", "cboCarreraAdmin"), "ENFERMERÍA");
        String grado = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtGradoAcademico", "cboGradoAdmin"), "LICENCIADO");
        String universidad = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtUniversidad", "txtUniversidadInstituto"), "NO ESPECIFICADO");
        String colegiaturaCep = obtenerParametro(request, "txtColegiaturaCep");

        String tieneEsp = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtTieneEsp", "txtTieneEspecialidad"), "NO");
        String esp1 = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboEsp1", "txtEsp1", "txtEspecialidad1"), "");
        String esp1Otra = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtEsp1Otra"), "");
        if ("OTRA ESPECIALIDAD".equalsIgnoreCase(esp1) && StringUtils.isNotBlank(esp1Otra)) {
            esp1 = esp1Otra;
        }
        String estadoEsp1 = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboEstadoEsp1", "txtEstadoEspecialidad1"), "REGISTRADO EN EL CEP");
        String cicloEsp1 = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtCicloEsp1", "txtCicloEspecialidad1"), "");
        String rneEsp1 = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtRneEsp1", "txtRneEspecialidad1"), "");
        String tramiteEsp1 = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboTramiteEsp1", "txtTramiteCepEsp1"), "NO APLICA");

        String tieneEsp2 = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtTieneEsp2", "txtTieneEspecialidad2"), "NO");
        String esp2 = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "cboEsp2", "txtEsp2", "txtEspecialidad2"), "");
        String esp2Otra = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtEsp2Otra"), "");
        if ("OTRA ESPECIALIDAD".equalsIgnoreCase(esp2) && StringUtils.isNotBlank(esp2Otra)) {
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
        String idiomas = ("SI".equalsIgnoreCase(tieneIdiomas) && StringUtils.isNotBlank(idiomasRaw) && !"NINGUNO".equalsIgnoreCase(idiomasRaw))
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

        // Asignación de identidad y contacto sanitizada
        p.setDni(StringUtils.defaultIfBlank(dni, ""));
        p.setNombres(nombres);
        p.setApellidos(apellidos);
        p.setTipoDocumento(tipoDoc);
        p.setSexo(sexo);
        p.setFechaNacimiento(fechaNac);

        p.setCelularPersonal(StringUtils.getDigits(celPersonal));
        p.setCelularEmergencia(StringUtils.getDigits(celEmergencia));

        // Regla Celular Institucional: si es NO, guardar "NO TIENE" en la BD
        String digitosInst = StringUtils.getDigits(celInstitucional);
        if ("SI".equalsIgnoreCase(tieneCelInst) && StringUtils.isNotBlank(digitosInst) && !"000000000".equals(digitosInst)) {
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

        p.setRegimen(regimen);
        p.setCodigoMarcaje(CatalogoInenUtil.normalizarCodigoMarcaje(regimen, codigoMarcaje));

        p.setIdServicio(1);
        p.setFechaInicioLaboral(fechaInicio);
        p.setLaboroAnteriormente("SI".equalsIgnoreCase(laboroAnt) ? "SI" : "NO");
        p.setServicioAnterior("SI".equalsIgnoreCase(laboroAnt) && StringUtils.isNotBlank(servAnt) && !"NINGUNO".equalsIgnoreCase(servAnt) && !"PERSONAL NUEVO".equalsIgnoreCase(servAnt)
                ? servAnt
                : "PERSONAL NUEVO");
        p.setUniversidadInstituto("ADMINISTRATIVO".equals(grupoOcup) && StringUtils.isNotBlank(universidad) && !"NO ESPECIFICADO".equalsIgnoreCase(universidad)
                ? universidad
                : "NO APLICA");
        p.setIdiomas(idiomas);

        if ("TECNICO".equals(grupoOcup)) {
            // Regla automática para Técnica/o en Enfermería (sin redundancia)
            p.setGradoAcademico("TITULADO TECNICO");
            p.setCarrera("TÉCNICA EN ENFERMERÍA");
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
            // Regla para Licenciado en Enfermería (General o Especialista)
            p.setGradoAcademico("LICENCIADO");
            p.setCarrera("ENFERMERÍA");

            p.setTieneMaestria("SI".equalsIgnoreCase(tieneMaestria) ? "SI" : "NO");
            p.setMencionMaestria("SI".equalsIgnoreCase(tieneMaestria) ? mencionMaestria : "NINGUNA");
            p.setEstadoMaestria("SI".equalsIgnoreCase(tieneMaestria) ? estadoMaestria : "NINGUNO");

            p.setTieneDoctorado("SI".equalsIgnoreCase(tieneDoctorado) ? "SI" : "NO");
            p.setMencionDoctorado("SI".equalsIgnoreCase(tieneDoctorado) ? mencionDoctorado : "NINGUNA");
            p.setEstadoDoctorado("SI".equalsIgnoreCase(tieneDoctorado) ? estadoDoctorado : "NINGUNO");

            // Colegiatura CEP a 6 dígitos con relleno de 0 (Apache Commons StringUtils.leftPad)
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
            String gradoAdmin = StringUtils.defaultIfBlank(grado, "BACHILLER");
            String carreraAdmin = StringUtils.defaultIfBlank(carrera, "ADMINISTRACIÓN");
            String carreraOtra = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtCarreraOtra"), "");
            String cicloAdmin = CatalogoInenUtil.sanitizarMayusculas(obtenerParametro(request, "txtCicloAdmin"), "");
            if ("OTRA CARRERA".equalsIgnoreCase(carreraAdmin) && StringUtils.isNotBlank(carreraOtra)) {
                carreraAdmin = carreraOtra;
            } else if ("SECUNDARIA COMPLETA".equalsIgnoreCase(gradoAdmin)) {
                carreraAdmin = "NO APLICA (SECUNDARIA COMPLETA)";
            }
            if (gradoAdmin.startsWith("ESTUDIANTE") && StringUtils.isNotBlank(cicloAdmin) && !gradoAdmin.contains("CICLO")) {
                gradoAdmin = gradoAdmin + " (" + cicloAdmin + ")";
            }
            p.setGradoAcademico(gradoAdmin);
            p.setCarrera(carreraAdmin);
            p.setTieneMaestria("SI".equalsIgnoreCase(tieneMaestria) ? "SI" : "NO");
            p.setMencionMaestria("SI".equalsIgnoreCase(tieneMaestria) ? mencionMaestria : "NINGUNA");
            p.setEstadoMaestria("SI".equalsIgnoreCase(tieneMaestria) ? estadoMaestria : "NINGUNO");
            p.setTieneDoctorado("SI".equalsIgnoreCase(tieneDoctorado) ? "SI" : "NO");
            p.setMencionDoctorado("SI".equalsIgnoreCase(tieneDoctorado) ? mencionDoctorado : "NINGUNA");
            p.setEstadoDoctorado("SI".equalsIgnoreCase(tieneDoctorado) ? estadoDoctorado : "NINGUNO");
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

        p.setArchivoSunedu(StringUtils.defaultIfBlank(archSunedu, "constancia_sunedu.pdf"));
        p.setArchivoHabilitacion(StringUtils.defaultIfBlank(archHab, "constancia_cep.pdf"));
        p.setArchivoDni(StringUtils.defaultIfBlank(archDni, "documento_identidad.pdf"));
        p.setFotoPerfil(StringUtils.defaultIfBlank(fotoPerfil, "default_nurse.png"));

        return p;
    }

    /**
     * Guarda un archivo recibido vía Multipart (Part) o vía cadena DataURI Base64 en la carpeta web/uploads/...
     * Devuelve la ruta relativa (ej. "uploads/fotos/foto_47852145_1729.jpg") o null si no se subió archivo nuevo.
     */
    private String guardarArchivoSubidoOBase64(HttpServletRequest request, String partName, String base64ParamName,
            String subCarpeta, String prefijoArchivo, String extDefecto) {
        try {
            byte[] bytesArchivo = null;
            String ext = extDefecto;

            // 1. Intentar leer desde Multipart Part si la petición es multipart/form-data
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

            // 2. Respaldo: leer desde parámetro Base64 (ej. captura de cámara o lector FileReader)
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

                // También guardar en la carpeta fuente web/uploads/... para que persista tras compilaciones Ant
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
