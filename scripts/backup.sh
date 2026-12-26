#!/usr/bin/env bash
# Compressed PostgreSQL dump, keeps the last 7 days.
set -euo pipefail
cd "$(dirname "$0")/.."
DIR=/var/backups/incident-lab
FILE="$DIR/orders-$(date +%Y%m%d-%H%M%S).sql.gz"
docker compose exec -T postgres sh -c \
  'pg_dump --clean --if-exists -U "$POSTGRES_USER" -d "$POSTGRES_DB"' | gzip > "$FILE.part"
gzip -t "$FILE.part"
mv "$FILE.part" "$FILE"
find "$DIR" -name 'orders-*.sql.gz' -mtime +7 -delete
echo "$FILE"
