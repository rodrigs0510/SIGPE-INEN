package Filtro;

import javax.servlet.annotation.WebListener;
import javax.servlet.http.HttpSessionEvent;
import javax.servlet.http.HttpSessionListener;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import util.MonitoreoMetricas;

/**
 * Listener de sesiones HTTP para contabilizar usuarios concurrentes en tiempo real (Semana 16).
 */
@WebListener
public class SesionListener implements HttpSessionListener {

    private static final Logger LOG = LoggerFactory.getLogger(SesionListener.class);

    @Override
    public void sessionCreated(HttpSessionEvent se) {
        MonitoreoMetricas.incrementarSesion();
        LOG.debug("Nueva sesion HTTP creada (id={})", se.getSession().getId());
    }

    @Override
    public void sessionDestroyed(HttpSessionEvent se) {
        MonitoreoMetricas.decrementarSesion();
        LOG.debug("Sesion HTTP finalizada (id={})", se.getSession().getId());
    }
}
