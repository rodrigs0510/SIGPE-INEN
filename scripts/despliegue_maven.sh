#!/bin/bash
# Script de Despliegue Maven + Tomcat (Linux/Unix) - SIGPE-INEN (Semana 15 y 17)
set -e
PERFIL="${1:-prod}"
TOMCAT_WEBAPPS="${TOMCAT_HOME:-/opt/tomcat}/webapps"
cd "$(dirname "$0")/.."
mvn clean test package -P"$PERFIL"
cp target/SIGPE-INEN.war "$TOMCAT_WEBAPPS/SIGPE-INEN.war"
echo "$(date '+%Y-%m-%d %H:%M:%S') | DESPLIEGUE | perfil=$PERFIL | WAR copiado a $TOMCAT_WEBAPPS"
