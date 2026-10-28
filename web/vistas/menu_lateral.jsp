<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%-- Menú lateral reutilizable de SIGPE-INEN. Uso:
     <jsp:include page="menu_lateral.jsp"><jsp:param name="activo" value="turnos"/></jsp:include>
     Se puede contraer a una barra de iconos con el botón de arriba (se recuerda la elección). --%>
<style>
    .sg-sidebar {
        width: 232px;
        flex: 0 0 232px;
        background: linear-gradient(180deg, #0a2f57 0%, #08294d 100%);
        color: #dbe7f5;
        display: flex;
        flex-direction: column;
        height: 100vh;
        position: sticky;
        top: 0;
        transition: width .2s ease, flex-basis .2s ease;
        overflow: hidden;
        z-index: 50;
        font-family: 'Poppins', 'Segoe UI', sans-serif;
    }
    .sg-sidebar.collapsed { width: 62px; flex-basis: 62px; }

    .sg-side-top {
        display: flex; align-items: center; gap: .6rem;
        padding: .85rem .9rem;
        border-bottom: 1px solid rgba(255,255,255,.1);
        min-height: 58px;
    }
    .sg-toggle {
        background: rgba(255,255,255,.08); border: none; color: #fff; cursor: pointer;
        width: 34px; height: 34px; border-radius: 8px; flex: 0 0 34px; font-size: .95rem;
    }
    .sg-toggle:hover { background: rgba(255,255,255,.18); }
    .sg-brand { font-weight: 700; font-size: .95rem; letter-spacing: .4px; color: #fff; white-space: nowrap; }
    .sg-brand small { display: block; font-weight: 500; font-size: .66rem; color: #93b4d6; letter-spacing: 0; }

    .sg-nav { list-style: none; margin: 0; padding: .6rem .5rem; flex: 1; overflow-y: auto; }
    .sg-nav li a {
        display: flex; align-items: center; gap: .8rem;
        padding: .62rem .8rem; margin-bottom: .2rem;
        color: #c5d6ea; text-decoration: none; border-radius: 9px;
        font-size: .84rem; font-weight: 500; white-space: nowrap;
        transition: background .15s, color .15s;
    }
    .sg-nav li a i { width: 18px; text-align: center; font-size: .95rem; flex: 0 0 18px; }
    .sg-nav li a:hover { background: rgba(255,255,255,.1); color: #fff; }
    .sg-nav li.activo a { background: #0284c7; color: #fff; font-weight: 600; box-shadow: 0 3px 10px rgba(2,132,199,.35); }
    .sg-nav .sg-sep { height: 1px; background: rgba(255,255,255,.1); margin: .5rem .4rem; }

    .sg-side-bottom { border-top: 1px solid rgba(255,255,255,.1); padding: .7rem .5rem; }
    .sg-user { display: flex; align-items: center; gap: .65rem; padding: .35rem .6rem .6rem; white-space: nowrap; }
    .sg-user .av {
        width: 32px; height: 32px; border-radius: 50%; background: #0284c7; color: #fff;
        display: flex; align-items: center; justify-content: center; font-weight: 700; font-size: .8rem; flex: 0 0 32px;
    }
    .sg-user .nm { font-size: .76rem; font-weight: 600; color: #fff; line-height: 1.2; overflow: hidden; text-overflow: ellipsis; max-width: 150px; }
    .sg-user .rl { font-size: .66rem; color: #93b4d6; }

    .sg-sidebar.collapsed .sg-label,
    .sg-sidebar.collapsed .sg-brand,
    .sg-sidebar.collapsed .sg-user .txt { display: none; }
    .sg-sidebar.collapsed .sg-nav li a { justify-content: center; padding: .65rem 0; }
    .sg-sidebar.collapsed .sg-side-top { justify-content: center; padding: .85rem 0; }
    .sg-sidebar.collapsed .sg-user { justify-content: center; padding: .35rem 0 .6rem; }

    @media print { .sg-sidebar { display: none !important; } }
</style>

<aside id="sgSidebar" class="sg-sidebar">
    <div class="sg-side-top">
        <button type="button" class="sg-toggle" id="sgToggle" title="Mostrar / ocultar menú"><i class="fa fa-bars"></i></button>
        <a href="Controlador?accion=inicio" class="sg-brand" style="text-decoration:none;">SIGPE-INEN<small>Dotación de Personal</small></a>
    </div>

    <ul class="sg-nav">
        <li class="${param.activo == 'inicio' ? 'activo' : ''}"><a href="Controlador?accion=inicio" title="Inicio"><i class="fa fa-home"></i><span class="sg-label">Inicio</span></a></li>
        <li class="${param.activo == 'directorio' ? 'activo' : ''}"><a href="Controlador?accion=directorio" title="Directorio de Personal"><i class="fa fa-users"></i><span class="sg-label">Directorio Personal</span></a></li>
        <li class="${param.activo == 'turnos' || param.activo == 'servicios' ? 'activo' : ''}"><a href="Controlador?accion=servicios" title="Rol de Turnos"><i class="fa fa-calendar-alt"></i><span class="sg-label">Rol de Turnos</span></a></li>
        <c:if test="${sessionScope.rol == 'ADMINISTRATIVO'}">
            <li class="${param.activo == 'validar' ? 'activo' : ''}"><a href="Controlador?accion=validar" title="Validación de registros"><i class="fa fa-shield-alt"></i><span class="sg-label">Validación de registros</span></a></li>
        </c:if>
        <li class="sg-sep"></li>
        <li><a href="#" title="Reportes"><i class="fa fa-chart-bar"></i><span class="sg-label">Reportes</span></a></li>
        <li><a href="#" title="Configuración"><i class="fa fa-cog"></i><span class="sg-label">Configuración</span></a></li>
    </ul>

    <div class="sg-side-bottom">
        <div class="sg-user">
            <div class="av"><i class="fa fa-user"></i></div>
            <div class="txt">
                <div class="nm"><c:out value="${sessionScope.nombreCompleto != null ? sessionScope.nombreCompleto : 'Personal INEN'}"/></div>
                <div class="rl"><c:out value="${sessionScope.rol}"/></div>
            </div>
        </div>
        <ul class="sg-nav" style="padding:0;flex:none;">
            <li><a href="Controlador?accion=logout" title="Cerrar sesión" style="color:#fca5a5;"><i class="fa fa-sign-out-alt"></i><span class="sg-label">Cerrar sesión</span></a></li>
        </ul>
    </div>
</aside>

<script>
    (function () {
        var sb = document.getElementById('sgSidebar');
        var key = 'sigpe.menu';
        var guardado = null;
        try { guardado = localStorage.getItem(key); } catch (e) { }
        // Sin preferencia guardada: contraído en pantallas angostas para aprovechar el espacio
        var contraido = guardado ? guardado === 'contraido' : window.innerWidth < 1500;
        sb.classList.toggle('collapsed', contraido);
        document.getElementById('sgToggle').addEventListener('click', function () {
            var c = sb.classList.toggle('collapsed');
            try { localStorage.setItem(key, c ? 'contraido' : 'expandido'); } catch (e) { }
        });
    })();
</script>
