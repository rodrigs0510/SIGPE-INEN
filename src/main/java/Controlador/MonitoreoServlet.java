package Controlador;

import java.io.IOException;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import util.MonitoreoMetricas;

/**
 * Endpoints de Monitoreo de Salud y Rendimiento de SIGPE-INEN (Semana 16).
 * - GET /api/health  : verificacion rapida de salud de Tomcat + MySQL (para scripts y cron).
 * - GET /api/metrics : metricas completas en JSON o formato Prometheus (?format=prometheus).
 */
@WebServlet(name = "MonitoreoServlet", urlPatterns = {"/api/health", "/api/metrics"})
public class MonitoreoServlet extends HttpServlet {

    private static final Logger LOG = LoggerFactory.getLogger(MonitoreoServlet.class);

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();
        Map<String, Object> m = MonitoreoMetricas.obtenerResumenCompleto();

        if ("/api/health".equalsIgnoreCase(path)) {
            response.setContentType("application/json;charset=UTF-8");
            boolean bdOk = "CONECTADO".equals(m.get("bdEstado"));
            response.setStatus(bdOk ? HttpServletResponse.SC_OK : HttpServletResponse.SC_SERVICE_UNAVAILABLE);

            StringBuilder json = new StringBuilder("{");
            json.append("\"status\":\"").append(m.get("estadoGeneral")).append("\",")
                .append("\"sistema\":\"").append(m.get("sistema")).append("\",")
                .append("\"version\":\"").append(m.get("version")).append("\",")
                .append("\"entorno\":\"").append(m.get("entorno")).append("\",")
                .append("\"baseDatos\":\"").append(m.get("bdEstado")).append("\",")
                .append("\"bdLatenciaMs\":").append(m.get("bdLatenciaMs")).append(",")
                .append("\"uptimeSegundos\":").append(m.get("uptimeSegundos")).append(",")
                .append("\"timestamp\":\"").append(m.get("timestamp")).append("\"")
                .append("}");
            response.getWriter().print(json.toString());
            return;
        }

        // /api/metrics requiere sesion activa o encabezado X-API-Key
        if (!ApiSigpeServlet.estaAutorizado(request)) {
            LOG.warn("Intento no autorizado a /api/metrics desde IP={}", request.getRemoteAddr());
            response.setContentType("application/json;charset=UTF-8");
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.getWriter().print("{\"ok\":false,\"codigo\":401,\"mensaje\":\"No autorizado. Envie X-API-Key o inicie sesion.\"}");
            return;
        }

        String formato = request.getParameter("format");
        if ("prometheus".equalsIgnoreCase(formato)) {
            response.setContentType("text/plain; version=0.0.4; charset=UTF-8");
            response.getWriter().print(MonitoreoMetricas.exportarFormatoPrometheus());
            return;
        }

        response.setContentType("application/json;charset=UTF-8");
        @SuppressWarnings("unchecked")
        List<Map<String, String>> alertas = (List<Map<String, String>>) m.get("alertas");
        StringBuilder sb = new StringBuilder("{");
        sb.append("\"ok\":true,")
          .append("\"sistema\":\"").append(m.get("sistema")).append("\",")
          .append("\"version\":\"").append(m.get("version")).append("\",")
          .append("\"estadoGeneral\":\"").append(m.get("estadoGeneral")).append("\",")
          .append("\"uptimeSegundos\":").append(m.get("uptimeSegundos")).append(",")
          .append("\"baseDatos\":{\"estado\":\"").append(m.get("bdEstado")).append("\",\"latenciaMs\":").append(m.get("bdLatenciaMs")).append("},")
          .append("\"servidor\":{")
          .append("\"cpuUsoPct\":").append(m.get("cpuUsoPct")).append(",")
          .append("\"ramUsoPct\":").append(m.get("ramUsoPct")).append(",")
          .append("\"ramUsadaMb\":").append(m.get("ramUsadaMb")).append(",")
          .append("\"ramMaximaMb\":").append(m.get("ramMaximaMb")).append(",")
          .append("\"discoUsoPct\":").append(m.get("discoUsoPct")).append(",")
          .append("\"discoLibreGb\":").append(m.get("discoLibreGb")).append("},")
          .append("\"rendimiento\":{")
          .append("\"sesionesActivas\":").append(m.get("sesionesActivas")).append(",")
          .append("\"totalPeticiones\":").append(m.get("totalPeticiones")).append(",")
          .append("\"errores4xx\":").append(m.get("errores4xx")).append(",")
          .append("\"errores5xx\":").append(m.get("errores5xx")).append(",")
          .append("\"tasaErroresPct\":").append(m.get("tasaErroresPct")).append(",")
          .append("\"latenciaPromedioMs\":").append(m.get("latenciaPromedioMs")).append(",")
          .append("\"latenciaMaximaMs\":").append(m.get("latenciaMaximaMs")).append(",")
          .append("\"peticionesLentas\":").append(m.get("peticionesLentas")).append(",")
          .append("\"disponibilidadPct\":").append(m.get("disponibilidadPct")).append("},")
          .append("\"alertas\":[");
        for (int i = 0; i < alertas.size(); i++) {
            Map<String, String> a = alertas.get(i);
            if (i > 0) sb.append(",");
            sb.append("{\"prioridad\":\"").append(a.get("prioridad"))
              .append("\",\"mensaje\":\"").append(a.get("mensaje"))
              .append("\",\"accion\":\"").append(a.get("accion")).append("\"}");
        }
        sb.append("]}");
        response.getWriter().print(sb.toString());
    }
}
