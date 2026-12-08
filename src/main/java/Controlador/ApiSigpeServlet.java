package Controlador;

import Config.AppConfig;
import Modelo.Personal;
import ModeloDAO.MarcajeDAO;
import ModeloDAO.PersonalDAO;
import java.io.IOException;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * Servlet de API REST en formato JSON (/api/resumen y /api/marcaje).
 * Protegido mediante sesion activa o encabezado X-API-Key (Semana 14 - Seguridad en APIs).
 */
@WebServlet(name = "ApiSigpeServlet", urlPatterns = {"/api/resumen", "/api/marcaje"})
public class ApiSigpeServlet extends HttpServlet {

    private static final Logger LOG = LoggerFactory.getLogger(ApiSigpeServlet.class);
    private final PersonalDAO personalDao = new PersonalDAO();
    private final MarcajeDAO marcajeDao = new MarcajeDAO();

    /**
     * Valida que la peticion a la API provenga de un usuario autenticado
     * o de un cliente autorizado con el encabezado X-API-Key.
     */
    public static boolean estaAutorizado(HttpServletRequest request) {
        if (request == null) {
            return false;
        }
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("usuario") != null) {
            return true;
        }
        String apiKeyRecibida = request.getHeader("X-API-Key");
        String apiKeyConfigurada = AppConfig.get("SIGPE_API_KEY", "api.key", "SIGPE-INEN-2026-KEY");
        return apiKeyRecibida != null && !apiKeyRecibida.trim().isEmpty()
                && apiKeyRecibida.trim().equals(apiKeyConfigurada);
    }

    /**
     * Valida formato seguro de numero de documento (solo digitos, 8 a 12 caracteres).
     */
    public static boolean esDocumentoValido(String dni) {
        return dni != null && dni.trim().matches("^[0-9]{8,12}$");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");

        if (!estaAutorizado(request)) {
            LOG.warn("Acceso no autorizado bloqueado en {} desde IP={}",
                    request.getServletPath(), request.getRemoteAddr());
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.getWriter().print("{\"ok\":false,\"codigo\":401,\"mensaje\":\"No autorizado. Inicie sesion o envie el encabezado X-API-Key.\"}");
            return;
        }

        String path = request.getServletPath();
        if ("/api/marcaje".equalsIgnoreCase(path)) {
            String dni = request.getParameter("dni");
            if (!esDocumentoValido(dni)) {
                LOG.warn("Parametro dni invalido en /api/marcaje desde IP={}", request.getRemoteAddr());
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().print("{\"ok\":false,\"codigo\":400,\"mensaje\":\"Parametro dni invalido. Ingrese entre 8 y 12 digitos numericos.\"}");
                return;
            }
            Map<String, String> info = marcajeDao.consultarEstadoHoyColaborador(dni.trim(), 0);
            if (info == null) {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.getWriter().print("{\"ok\":false,\"codigo\":404,\"mensaje\":\"Colaborador no encontrado\"}");
                return;
            }
            StringBuilder json = new StringBuilder("{");
            json.append("\"ok\":true,")
                .append("\"dni\":\"").append(esc(info.get("dni"))).append("\",")
                .append("\"colaborador\":\"").append(esc(info.get("nombreCompleto"))).append("\",")
                .append("\"regimen\":\"").append(esc(info.get("regimen"))).append("\",")
                .append("\"servicio\":\"").append(esc(info.get("servicio"))).append("\",")
                .append("\"turnoHoy\":\"").append(esc(info.get("codigoTurnoHoy"))).append("\",")
                .append("\"entradaProgramada\":\"").append(esc(info.get("entradaProgHoy"))).append("\",")
                .append("\"salidaProgramada\":\"").append(esc(info.get("salidaProgHoy"))).append("\",")
                .append("\"entradaRegistrada\":\"").append(esc(info.get("entradaRegHoy"))).append("\",")
                .append("\"salidaRegistrada\":\"").append(esc(info.get("salidaRegHoy"))).append("\"")
                .append("}");
            LOG.info("Consulta API /api/marcaje exitosa para dni={}", dni.trim());
            response.getWriter().print(json.toString());
            return;
        }

        List<Personal> activos = personalDao.listarAprobados(null);
        int terceros = 0;
        int cas = 0;
        int nombrados = 0;
        for (Personal p : activos) {
            String reg = p.getRegimen() != null ? p.getRegimen().toUpperCase() : "";
            if (reg.contains("TERCER")) terceros++;
            else if (reg.contains("CAS")) cas++;
            else if (reg.contains("NOMBR")) nombrados++;
        }

        StringBuilder res = new StringBuilder("{");
        res.append("\"ok\":true,")
           .append("\"sistema\":\"SIGPE-INEN\",")
           .append("\"version\":\"1.0.0\",")
           .append("\"totalPersonalActivo\":").append(activos.size()).append(",")
           .append("\"nombrados\":").append(nombrados).append(",")
           .append("\"cas\":").append(cas).append(",")
           .append("\"terceros\":").append(terceros)
           .append("}");
        LOG.info("Consulta API /api/resumen exitosa (totalActivos={})", activos.size());
        response.getWriter().print(res.toString());
    }

    private String esc(String s) {
        return s == null ? "" : s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
