#!/usr/bin/env bash
# Restores the latest backup into a throwaway database and times it.
set -euo pipefail
cd "$(dirname "$0")/.."
FILE=$(ls -t /var/backups/incident-lab/orders-*.sql.gz | head -1)
pg() { docker compose exec -T postgres sh -c "$1"; }
start=$(date +%s%N)
pg 'dropdb --if-exists -U "$POSTGRES_USER" restore_test && createdb -U "$POSTGRES_USER" restore_test'
gunzip -c "$FILE" | pg 'psql -q -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d restore_test' > /dev/null
rows=$(pg 'psql -tA -U "$POSTGRES_USER" -d restore_test -c "SELECT count(*) FROM orders"')
pg 'dropdb -U "$POSTGRES_USER" restore_test'
echo "Restored $FILE: $rows rows in $(( ($(date +%s%N) - start) / 1000000 )) ms"
