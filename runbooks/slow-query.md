# Runbook: Slow query

1. Check: `EXPLAIN ANALYZE the query`
2. Then: `check existing indexes`
3. Fix: CREATE INDEX CONCURRENTLY.
