<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Pagina de entrada: si hay sesion activa entra al directorio, si no va al login
    if (session != null && session.getAttribute("usuario") != null) {
        response.sendRedirect("Controlador?accion=directorio");
    } else {
        response.sendRedirect("login.jsp");
    }
%>
