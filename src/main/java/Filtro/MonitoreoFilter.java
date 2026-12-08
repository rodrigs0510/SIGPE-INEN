package Filtro;

import java.io.IOException;
import java.util.UUID;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.slf4j.MDC;
import util.MonitoreoMetricas;

/**
 * Filtro transversal de Observabilidad y Monitoreo de SIGPE-INEN (Semana 16).
 * Registra trazas (traceId), usuario e IP en Logback (MDC), mide latencia de respuesta
 * y alerta en nivel WARN cuando una peticion excede el umbral de tiempo.
 */
@WebFilter(filterName = "MonitoreoFilter", urlPatterns = {"/*"})
public class MonitoreoFilter implements Filter {

    private static final Logger LOG = LoggerFactory.getLogger(MonitoreoFilter.class);

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        LOG.info("MonitoreoFilter inicializado - Observabilidad SIGPE-INEN activa.");
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        if (!(request instanceof HttpServletRequest) || !(response instanceof HttpServletResponse)) {
            chain.doFilter(request, response);
            return;
        }

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        String uri = req.getRequestURI() != null ? req.getRequestURI() : "";

        // Ignorar archivos estaticos para no saturar metricas ni logs
        String uriLower = uri.toLowerCase();
        if (uriLower.endsWith(".css") || uriLower.endsWith(".js")
                || uriLower.endsWith(".png") || uriLower.endsWith(".jpg")
                || uriLower.endsWith(".ico") || uriLower.endsWith(".woff2")) {
            chain.doFilter(request, response);
            return;
        }

        long inicio = System.currentTimeMillis();
        String traceId = UUID.randomUUID().toString().substring(0, 8);
        String ip = req.getRemoteAddr() != null ? req.getRemoteAddr() : "local";
        HttpSession sesion = req.getSession(false);
        String usuario = (sesion != null && sesion.getAttribute("usuario") != null)
                ? String.valueOf(sesion.getAttribute("usuario"))
                : "ANONIMO";

        MDC.put("traceId", traceId);
        MDC.put("ip", ip);
        MDC.put("usuario", usuario);
        resp.setHeader("X-Trace-Id", traceId);

        int status = 200;
        try {
            chain.doFilter(request, response);
            status = resp.getStatus();
        } catch (IOException | ServletException | RuntimeException ex) {
            status = 500;
            LOG.error("Excepcion no controlada en {} {} -> {}", req.getMethod(), uri, ex.getMessage());
            throw ex;
        } finally {
            long duracionMs = System.currentTimeMillis() - inicio;
            MonitoreoMetricas.registrarPeticion(status, duracionMs);

            String accion = req.getParameter("accion");
            String detalleRuta = accion != null ? (uri + "?accion=" + accion) : uri;
            if (status >= 500) {
                LOG.error("HTTP {} {} | estado={} | latencia={}ms", req.getMethod(), detalleRuta, status, duracionMs);
            } else if (duracionMs > 1000) {
                LOG.warn("RESPUESTA LENTA HTTP {} {} | estado={} | latencia={}ms", req.getMethod(), detalleRuta, status, duracionMs);
            } else if (status >= 400) {
                LOG.warn("HTTP {} {} | estado={} | latencia={}ms", req.getMethod(), detalleRuta, status, duracionMs);
            } else {
                LOG.debug("HTTP {} {} | estado={} | latencia={}ms", req.getMethod(), detalleRuta, status, duracionMs);
            }
            MDC.clear();
        }
    }

    @Override
    public void destroy() {
        LOG.info("MonitoreoFilter detenido.");
    }
}
