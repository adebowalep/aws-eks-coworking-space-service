#!/usr/bin/env bash
# Seed PostgreSQL through an existing connection (e.g. kubectl port-forward on 5433).
# Usage: DB_PASSWORD=... [DB_HOST=127.0.0.1 DB_PORT=5433 DB_USERNAME=myuser DB_NAME=mydatabase] scripts/seed-database.sh
source "$(dirname "$0")/lib.sh"; need psql
: "${DB_PASSWORD:?set DB_PASSWORD}"
export PGPASSWORD="$DB_PASSWORD"
args=(-h "${DB_HOST:-127.0.0.1}" -p "${DB_PORT:-5433}" -U "${DB_USERNAME:-myuser}" -d "${DB_NAME:-mydatabase}" -v ON_ERROR_STOP=1 -q)
for f in 1_create_tables 2_seed_users 3_seed_tokens; do echo "applying db/$f.sql"; psql "${args[@]}" -f "$ROOT/db/$f.sql"; done
psql "${args[@]}" -t -c "select 'users='||count(*) from users" -c "select 'tokens='||count(*) from tokens"
