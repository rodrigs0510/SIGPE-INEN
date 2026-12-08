package util;

import Config.AppConfig;
import Config.Conexion;
import java.io.File;
import java.lang.management.ManagementFactory;
import java.lang.management.OperatingSystemMXBean;
import java.time.Instant;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicLong;

/**
 * Recolector simple de metricas de rendimiento y salud del sistema SIGPE-INEN (Semana 16 - Monitoreo).
 * Centraliza: Throughput, Latencia, Tasa de Errores, Disponibilidad, CPU, RAM, Disco, MySQL y Alertas.
 */
public final class MonitoreoMetricas {

    private static final long INICIO_MS = System.currentTimeMillis();
    private static final AtomicLong TOTAL_PETICIONES = new AtomicLong(0);
    private static final AtomicLong ERRORES_4XX = new AtomicLong(0);
    private static final AtomicLong ERRORES_5XX = new AtomicLong(0);
    private static final AtomicLong SUMA_LATENCIA_MS = new AtomicLong(0);
    private static final AtomicLong MAX_LATENCIA_MS = new AtomicLong(0);
    private static final AtomicLong PETICIONES_LENTAS = new AtomicLong(0);
    private static final AtomicInteger SESIONES_ACTIVAS = new AtomicInteger(0);

    private MonitoreoMetricas() {
    }

    public static void registrarPeticion(int statusHttp, long duracionMs) {
        TOTAL_PETICIONES.incrementAndGet();
        SUMA_LATENCIA_MS.addAndGet(duracionMs);
        MAX_LATENCIA_MS.accumulateAndGet(duracionMs, Math::max);
        int umbralLento = AppConfig.getInt("SIGPE_LATENCIA_MAX_MS", "monitor.alerta.latencia.ms", 1000);
        if (duracionMs > umbralLento) {
            PETICIONES_LENTAS.incrementAndGet();
        }
        if (statusHttp >= 500) {
            ERRORES_5XX.incrementAndGet();
        } else if (statusHttp >= 400) {
            ERRORES_4XX.incrementAndGet();
        }
    }

    public static void incrementarSesion() {
        SESIONES_ACTIVAS.incrementAndGet();
    }

    public static void decrementarSesion() {
        SESIONES_ACTIVAS.updateAndGet(v -> Math.max(0, v - 1));
    }

    public static long getTotalPeticiones() {
        return TOTAL_PETICIONES.get();
    }

    public static long getTotalErrores() {
        return ERRORES_4XX.get() + ERRORES_5XX.get();
    }

    public static double getLatenciaPromedioMs() {
        long total = TOTAL_PETICIONES.get();
        return total == 0 ? 0.0 : Math.round((SUMA_LATENCIA_MS.get() * 100.0) / total) / 100.0;
    }

    public static double getTasaErroresPct() {
        long total = TOTAL_PETICIONES.get();
        if (total == 0) {
            return 0.0;
        }
        return Math.round((ERRORES_5XX.get() * 10000.0) / total) / 100.0;
    }

    public static double getDisponibilidadPct(boolean bdActiva) {
        if (!bdActiva) {
            return 0.0;
        }
        double err = getTasaErroresPct();
        return Math.max(0.0, Math.round((100.0 - err) * 100.0) / 100.0);
    }

    public static long getUptimeSegundos() {
        return (System.currentTimeMillis() - INICIO_MS) / 1000L;
    }

    public static double getCpuUsoPct() {
        try {
            OperatingSystemMXBean bean = ManagementFactory.getOperatingSystemMXBean();
            if (bean instanceof com.sun.management.OperatingSystemMXBean) {
                double cpu = ((com.sun.management.OperatingSystemMXBean) bean).getCpuLoad();
                if (cpu >= 0.0) {
                    return Math.round(cpu * 10000.0) / 100.0;
                }
            }
        } catch (Exception ignored) {
        }
        return 0.0;
    }

    public static double getRamJvmUsoPct() {
        Runtime rt = Runtime.getRuntime();
        long max = rt.maxMemory();
        long usada = rt.totalMemory() - rt.freeMemory();
        if (max <= 0) {
            return 0.0;
        }
        return Math.round((usada * 10000.0) / max) / 100.0;
    }

    public static long getRamJvmUsadaMb() {
        Runtime rt = Runtime.getRuntime();
        return (rt.totalMemory() - rt.freeMemory()) / (1024L * 1024L);
    }

    public static long getRamJvmMaximaMb() {
        return Runtime.getRuntime().maxMemory() / (1024L * 1024L);
    }

    public static double getDiscoUsoPct() {
        try {
            File raiz = new File(".").getAbsoluteFile();
            long total = raiz.getTotalSpace();
            long libre = raiz.getUsableSpace();
            if (total > 0) {
                return Math.round(((total - libre) * 10000.0) / total) / 100.0;
            }
        } catch (Exception ignored) {
        }
        return 0.0;
    }

    public static long getDiscoLibreGb() {
        try {
            return new File(".").getAbsoluteFile().getUsableSpace() / (1024L * 1024L * 1024L);
        } catch (Exception ignored) {
            return 0L;
        }
    }

    /**
     * Genera un resumen completo de metricas, KPIs y alertas activas segun umbrales de Semana 16.
     */
    public static Map<String, Object> obtenerResumenCompleto() {
        long latenciaBdMs = Conexion.probarLatenciaBdMs();
        boolean bdActiva = latenciaBdMs >= 0;
        double cpuPct = getCpuUsoPct();
        double ramPct = getRamJvmUsoPct();
        double discoPct = getDiscoUsoPct();
        double latProm = getLatenciaPromedioMs();
        double tasaErr = getTasaErroresPct();
        double dispPct = getDisponibilidadPct(bdActiva);

        int umbralCpu = AppConfig.getInt("SIGPE_CPU_MAX", "monitor.alerta.cpu", 85);
        int umbralRam = AppConfig.getInt("SIGPE_RAM_MAX", "monitor.alerta.ram", 85);
        int umbralDisco = AppConfig.getInt("SIGPE_DISCO_MAX", "monitor.alerta.disco", 90);

        List<Map<String, String>> alertas = new ArrayList<>();
        if (!bdActiva) {
            alertas.add(crearAlerta("CRITICA", "Base de datos MySQL sin respuesta (sigpe_inen)", "Verificar servicio MySQL80 en puerto 3307"));
        }
        if (cpuPct > 95.0) {
            alertas.add(crearAlerta("CRITICA", "Uso de CPU superior al 95% (" + cpuPct + "%)", "Revisar procesos activos en el servidor"));
        } else if (cpuPct > umbralCpu) {
            alertas.add(crearAlerta("ADVERTENCIA", "Uso de CPU elevado (" + cpuPct + "% > " + umbralCpu + "%)", "Monitorear carga del servidor Tomcat"));
        }
        if (ramPct > umbralRam) {
            alertas.add(crearAlerta("ADVERTENCIA", "Memoria JVM elevada (" + ramPct + "% > " + umbralRam + "%)", "Evaluar incremento de heap JVM (-Xmx)"));
        }
        if (discoPct > umbralDisco) {
            alertas.add(crearAlerta("ALTA", "Espacio en disco critico (" + discoPct + "% > " + umbralDisco + "%)", "Ejecutar script limpieza_logs.ps1"));
        }
        if (tasaErr > 5.0) {
            alertas.add(crearAlerta("ADVERTENCIA", "Tasa de errores HTTP 5xx elevada (" + tasaErr + "%)", "Revisar logs/sigpe-inen.log"));
        }

        Map<String, Object> m = new LinkedHashMap<>();
        m.put("sistema", AppConfig.get("SIGPE_APP_NAME", "app.nombre", "SIGPE-INEN"));
        m.put("version", AppConfig.get("SIGPE_APP_VERSION", "app.version", "1.0.0"));
        m.put("entorno", AppConfig.get("SIGPE_ENV", "app.entorno", "desarrollo"));
        m.put("estadoGeneral", bdActiva ? (alertas.isEmpty() ? "UP" : "WARNING") : "DOWN");
        m.put("timestamp", Instant.now().toString());
        m.put("uptimeSegundos", getUptimeSegundos());
        m.put("bdEstado", bdActiva ? "CONECTADO" : "CAIDO");
        m.put("bdLatenciaMs", latenciaBdMs);
        m.put("cpuUsoPct", cpuPct);
        m.put("ramUsoPct", ramPct);
        m.put("ramUsadaMb", getRamJvmUsadaMb());
        m.put("ramMaximaMb", getRamJvmMaximaMb());
        m.put("discoUsoPct", discoPct);
        m.put("discoLibreGb", getDiscoLibreGb());
        m.put("sesionesActivas", SESIONES_ACTIVAS.get());
        m.put("totalPeticiones", TOTAL_PETICIONES.get());
        m.put("errores4xx", ERRORES_4XX.get());
        m.put("errores5xx", ERRORES_5XX.get());
        m.put("tasaErroresPct", tasaErr);
        m.put("latenciaPromedioMs", latProm);
        m.put("latenciaMaximaMs", MAX_LATENCIA_MS.get());
        m.put("peticionesLentas", PETICIONES_LENTAS.get());
        m.put("disponibilidadPct", dispPct);
        m.put("alertas", alertas);
        return m;
    }

    /**
     * Exporta metricas en formato de texto compatible con Prometheus (Semana 16).
     */
    public static String exportarFormatoPrometheus() {
        Map<String, Object> m = obtenerResumenCompleto();
        StringBuilder sb = new StringBuilder();
        sb.append("# HELP sigpe_up Estado general del sistema SIGPE-INEN (1=UP, 0=DOWN)\n");
        sb.append("# TYPE sigpe_up gauge\n");
        sb.append("sigpe_up ").append("CONECTADO".equals(m.get("bdEstado")) ? 1 : 0).append("\n");
        sb.append("# HELP sigpe_cpu_usage_percent Porcentaje de uso de CPU del sistema\n");
        sb.append("# TYPE sigpe_cpu_usage_percent gauge\n");
        sb.append("sigpe_cpu_usage_percent ").append(m.get("cpuUsoPct")).append("\n");
        sb.append("# HELP sigpe_jvm_memory_usage_percent Porcentaje de memoria JVM utilizada\n");
        sb.append("# TYPE sigpe_jvm_memory_usage_percent gauge\n");
        sb.append("sigpe_jvm_memory_usage_percent ").append(m.get("ramUsoPct")).append("\n");
        sb.append("# HELP sigpe_disk_usage_percent Porcentaje de uso de disco\n");
        sb.append("# TYPE sigpe_disk_usage_percent gauge\n");
        sb.append("sigpe_disk_usage_percent ").append(m.get("discoUsoPct")).append("\n");
        sb.append("# HELP sigpe_http_requests_total Total de peticiones HTTP procesadas\n");
        sb.append("# TYPE sigpe_http_requests_total counter\n");
        sb.append("sigpe_http_requests_total ").append(m.get("totalPeticiones")).append("\n");
        sb.append("# HELP sigpe_http_errors_5xx_total Total de errores internos HTTP 5xx\n");
        sb.append("# TYPE sigpe_http_errors_5xx_total counter\n");
        sb.append("sigpe_http_errors_5xx_total ").append(m.get("errores5xx")).append("\n");
        sb.append("# HELP sigpe_http_latency_avg_ms Tiempo de respuesta promedio en milisegundos\n");
        sb.append("# TYPE sigpe_http_latency_avg_ms gauge\n");
        sb.append("sigpe_http_latency_avg_ms ").append(m.get("latenciaPromedioMs")).append("\n");
        sb.append("# HELP sigpe_db_latency_ms Latencia de ping a MySQL en milisegundos\n");
        sb.append("# TYPE sigpe_db_latency_ms gauge\n");
        sb.append("sigpe_db_latency_ms ").append(m.get("bdLatenciaMs")).append("\n");
        sb.append("# HELP sigpe_active_sessions Sesiones de usuario activas en Tomcat\n");
        sb.append("# TYPE sigpe_active_sessions gauge\n");
        sb.append("sigpe_active_sessions ").append(m.get("sesionesActivas")).append("\n");
        return sb.toString();
    }

    private static Map<String, String> crearAlerta(String prioridad, String mensaje, String accion) {
        Map<String, String> a = new LinkedHashMap<>();
        a.put("prioridad", prioridad);
        a.put("mensaje", mensaje);
        a.put("accion", accion);
        return a;
    }

    /**
     * Lee las ultimas N lineas del archivo de log activo (sigpe-inen.log) para el visor del panel.
     */
    public static List<String> leerUltimasLineasLog(int maxLineas) {
        List<String> resultado = new ArrayList<>();
        String base = System.getProperty("catalina.base", ".");
        File archivoLog = new File(base + File.separator + "logs" + File.separator + "sigpe-inen.log");
        if (!archivoLog.exists()) {
            archivoLog = new File("logs" + File.separator + "sigpe-inen.log");
        }
        if (!archivoLog.exists()) {
            return resultado;
        }
        try {
            List<String> todas = java.nio.file.Files.readAllLines(archivoLog.toPath(), java.nio.charset.StandardCharsets.UTF_8);
            int desde = Math.max(0, todas.size() - maxLineas);
            for (int i = todas.size() - 1; i >= desde; i--) {
                resultado.add(todas.get(i));
            }
        } catch (Exception ignored) {
        }
        return resultado;
    }
}
