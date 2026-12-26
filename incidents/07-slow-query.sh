#!/usr/bin/env bash
cd "$(dirname "$0")/.."
q() { docker compose exec -T postgres sh -c "psql -U \"\$POSTGRES_USER\" -d \"\$POSTGRES_DB\" -c \"$1\""; }
q "DROP TABLE IF EXISTS lab_events"
q "CREATE TABLE lab_events AS SELECT g AS id, (random()*100000)::int AS user_id, now() AS created_at FROM generate_series(1,2000000) g"
q "ANALYZE lab_events"
echo "--- before index"; q "EXPLAIN ANALYZE SELECT * FROM lab_events WHERE user_id = 4242"
q "CREATE INDEX CONCURRENTLY idx_lab_events_user ON lab_events(user_id)"
echo "--- after index"; q "EXPLAIN ANALYZE SELECT * FROM lab_events WHERE user_id = 4242"
q "DROP TABLE lab_events"
