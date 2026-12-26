#!/usr/bin/env bash
cd "$(dirname "$0")/.."
adm() { docker compose exec -T postgres sh -c "psql -U \"\$POSTGRES_USER\" -d \"\$POSTGRES_DB\" -c \"$1\""; }
lim() { docker compose exec -T postgres sh -c "psql -U lab_limited -d \"\$POSTGRES_DB\" -c \"$1\""; }
adm "DROP ROLE IF EXISTS lab_limited"
adm "CREATE ROLE lab_limited LOGIN CONNECTION LIMIT 3"
for i in 1 2 3; do lim "SELECT pg_sleep(20)" >/dev/null 2>&1 & done
sleep 3
echo "--- fourth connection"; lim "SELECT 1"
echo "--- who holds them"; adm "SELECT pid, usename, state, query FROM pg_stat_activity WHERE usename = 'lab_limited'"
adm "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE usename = 'lab_limited'"
wait
echo "--- after fix"; lim "SELECT 1"
adm "DROP ROLE lab_limited"
