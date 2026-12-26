# Postmortem 004: Slow query (simulated)
**Impact:** A lookup on 2,000,000 rows did a parallel sequential scan (40.4 ms).
**Detection:** EXPLAIN ANALYZE.
**Root cause:** No index on user_id.
**Fix:** CREATE INDEX CONCURRENTLY. Execution time dropped to 0.23 ms.
**Prevention:** Review query plans before release and monitor slow queries.
