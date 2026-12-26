# Runbook: Too many connections

1. Check: `SELECT * FROM pg_stat_activity`
2. Then: `docker compose logs postgres --tail 30`
3. Fix: terminate stuck sessions and add pooling.
