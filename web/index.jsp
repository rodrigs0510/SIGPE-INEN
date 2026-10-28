<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Si ya existe sesión activa, ingresar directo a Inicio; de lo contrario al login
    if (session != null && session.getAttribute("usuario") != null) {
        response.sendRedirect("Controlador?accion=inicio");
    } else {
        response.sendRedirect("login.jsp");
    }
%>