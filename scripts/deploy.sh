#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

MAVEN_BIN="${MAVEN_HOME:-$HOME/opt/apache-maven-3.9.16}/bin"
TOMCAT_HOME="${TOMCAT_HOME:-${CATALINA_HOME:-$HOME/opt/apache-tomcat-10.1.63}}"
APP_URL="${APP_URL:-http://localhost:8080/}"
HEALTH_URL="${HEALTH_URL:-${APP_URL%/}/health}"

if [[ ! -x "$TOMCAT_HOME/bin/startup.sh" || ! -x "$TOMCAT_HOME/bin/shutdown.sh" ]]; then
    echo "Tomcat not found at $TOMCAT_HOME. Set TOMCAT_HOME or CATALINA_HOME." >&2
    exit 1
fi
if [[ ! -d "$TOMCAT_HOME/webapps" ]]; then
    echo "Tomcat webapps directory missing at $TOMCAT_HOME/webapps" >&2
    exit 1
fi

export PATH="$MAVEN_BIN:$PATH"
mvn -B clean package

BACKUP_WAR=""
if [[ -f "$TOMCAT_HOME/webapps/ROOT.war" ]]; then
    BACKUP_WAR="$TOMCAT_HOME/webapps/ROOT.war.bak.$(date +%Y%m%d%H%M%S)"
    cp "$TOMCAT_HOME/webapps/ROOT.war" "$BACKUP_WAR"
    echo "Backed up previous WAR to $BACKUP_WAR"
fi

"$TOMCAT_HOME/bin/shutdown.sh" >/dev/null 2>&1 || true
sleep 2
rm -rf "$TOMCAT_HOME/webapps/ROOT" "$TOMCAT_HOME/webapps/ROOT.war"
cp target/online-exam.war "$TOMCAT_HOME/webapps/ROOT.war"
"$TOMCAT_HOME/bin/startup.sh" >/dev/null

healthy=false
for _ in $(seq 1 30); do
    if curl -fsS "$HEALTH_URL" >/dev/null 2>&1; then
        healthy=true
        break
    fi
    sleep 2
done

if [[ "$healthy" != "true" ]]; then
    echo "Health check failed for $HEALTH_URL" >&2
    if [[ -n "$BACKUP_WAR" ]]; then
        echo "Rolling back to $BACKUP_WAR" >&2
        "$TOMCAT_HOME/bin/shutdown.sh" >/dev/null 2>&1 || true
        sleep 2
        rm -rf "$TOMCAT_HOME/webapps/ROOT" "$TOMCAT_HOME/webapps/ROOT.war"
        cp "$BACKUP_WAR" "$TOMCAT_HOME/webapps/ROOT.war"
        "$TOMCAT_HOME/bin/startup.sh" >/dev/null
    fi
    exit 1
fi

echo "Deployed to $APP_URL"
echo "Health check passed: $HEALTH_URL"
echo "Tomcat logs: $TOMCAT_HOME/logs/catalina.out"
