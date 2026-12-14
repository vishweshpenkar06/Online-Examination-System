#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

ENV_FILE="${EXAM_ENV_FILE:-$HOME/opt/exam/env.sh}"
if [[ -f "$ENV_FILE" ]]; then
    set -a
    . "$ENV_FILE"
    set +a
fi

CONTAINER="${EXAM_MYSQL_CONTAINER:-exam-mysql}"
DB_NAME="${EXAM_DB_NAME:-online_exam}"
ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD:-}"

if [[ -z "$ROOT_PASSWORD" ]]; then
    echo "MYSQL_ROOT_PASSWORD is not set. Configure it in $ENV_FILE." >&2
    exit 1
fi

if [[ -z "${CONTAINER_RUNTIME:-}" ]]; then
    if command -v podman >/dev/null 2>&1; then
        CONTAINER_RUNTIME=podman
    elif command -v docker >/dev/null 2>&1; then
        CONTAINER_RUNTIME=docker
    else
        echo "Neither podman nor docker is available." >&2
        exit 1
    fi
fi

if ! "$CONTAINER_RUNTIME" exec "$CONTAINER" true >/dev/null 2>&1; then
    echo "Container '$CONTAINER' is not running." >&2
    exit 1
fi

if "$CONTAINER_RUNTIME" exec "$CONTAINER" mysql -N -B -uroot -p"$ROOT_PASSWORD" "$DB_NAME" \
        -e "SHOW TABLES LIKE 'users';" 2>/dev/null | grep -q '^users$'; then
    echo "Database '$DB_NAME' already contains tables. Refusing to overwrite it." >&2
    echo "Drop and recreate the database manually if you want a fresh start." >&2
    exit 1
fi

"$CONTAINER_RUNTIME" exec -i "$CONTAINER" mysql -uroot -p"$ROOT_PASSWORD" "$DB_NAME" < db/schema.sql
"$CONTAINER_RUNTIME" exec -i "$CONTAINER" mysql -uroot -p"$ROOT_PASSWORD" "$DB_NAME" < db/seed.sql

echo "Loaded schema and seed data into '$DB_NAME'."
