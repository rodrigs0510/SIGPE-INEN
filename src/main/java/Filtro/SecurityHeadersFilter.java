package Filtro;

import java.io.IOException;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Filtro de encabezados de seguridad HTTP para SIGPE-INEN (Semana 14 - Pruebas de Seguridad).
 * Mitiga riesgos de Clickjacking, MIME Sniffing y almacenamiento en cache de vistas sensibles.
 */
@WebFilter(filterName = "SecurityHeadersFilter", urlPatterns = {"/*"})
public class SecurityHeadersFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        // Sin configuracion adicional requerida
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        if (response instanceof HttpServletResponse && request instanceof HttpServletRequest) {
            HttpServletResponse httpResp = (HttpServletResponse) response;
            HttpServletRequest httpReq = (HttpServletRequest) request;

            // Encabezados recomendados en la Semana 14 (OWASP)
            httpResp.setHeader("X-Frame-Options", "SAMEORIGIN");
            httpResp.setHeader("X-Content-Type-Options", "nosniff");
            httpResp.setHeader("Referrer-Policy", "strict-origin-when-cross-origin");
            httpResp.setHeader("X-XSS-Protection", "1; mode=block");

            String uri = httpReq.getRequestURI() != null ? httpReq.getRequestURI().toLowerCase() : "";
            boolean esEstatico = uri.endsWith(".css") || uri.endsWith(".js")
                    || uri.endsWith(".png") || uri.endsWith(".jpg") || uri.endsWith(".ico");
            if (!esEstatico) {
                httpResp.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
                httpResp.setHeader("Pragma", "no-cache");
            }
        }
        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
        // Sin recursos que liberar
    }
}
