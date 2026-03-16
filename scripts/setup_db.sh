#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MIGRATIONS_DIR="$REPO_ROOT/src/carta/db/migrations"
COMPOSE_FILE="$REPO_ROOT/docker-compose.yml"

echo "Starting local Postgres + pgvector container..."
docker compose -f "$COMPOSE_FILE" up -d db

echo "Waiting for database readiness..."
until docker compose -f "$COMPOSE_FILE" exec -T db pg_isready -U postgres -d postgres >/dev/null 2>&1; do
  sleep 1
done

echo "Ensuring CARTA database exists..."
docker compose -f "$COMPOSE_FILE" exec -T db psql -U postgres -d postgres -tc "SELECT 1 FROM pg_database WHERE datname = 'carta'" \
  | grep -q 1 || docker compose -f "$COMPOSE_FILE" exec -T db psql -U postgres -d postgres -c "CREATE DATABASE carta"

echo "Applying migrations..."
for migration in "$MIGRATIONS_DIR"/*.sql; do
  echo "  -> $(basename "$migration")"
  docker compose -f "$COMPOSE_FILE" exec -T db psql -v ON_ERROR_STOP=1 -U postgres -d carta < "$migration"
done

echo "Database setup complete."
echo "App connection settings:"
echo "  DB_HOST=localhost"
echo "  DB_PORT=5432"
echo "  DB_NAME=carta"
echo "  DB_USER=carta_service"
echo "  DB_PASSWORD=replace_with_secure_password"
