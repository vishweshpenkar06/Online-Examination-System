#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

MAVEN_BIN="${MAVEN_HOME:-$HOME/opt/apache-maven-3.9.16}/bin"
TOMCAT_HOME="${TOMCAT_HOME:-${CATALINA_HOME:-$HOME/opt/apache-tomcat-10.1.63}}"
APP_URL="${APP_URL:-http://localhost:8080/}"

if [[ ! -x "$TOMCAT_HOME/bin/startup.sh" ]]; then
    echo "Tomcat not found at $TOMCAT_HOME. Set TOMCAT_HOME or CATALINA_HOME." >&2
    exit 1
fi

export PATH="$MAVEN_BIN:$PATH"
mvn -B clean package

"$TOMCAT_HOME/bin/shutdown.sh" >/dev/null 2>&1 || true
sleep 2
rm -rf "$TOMCAT_HOME/webapps/ROOT" "$TOMCAT_HOME/webapps/ROOT.war"
cp target/online-exam.war "$TOMCAT_HOME/webapps/ROOT.war"
"$TOMCAT_HOME/bin/startup.sh" >/dev/null

echo "Deployed to $APP_URL"
echo "Tomcat logs: $TOMCAT_HOME/logs/catalina.out"
