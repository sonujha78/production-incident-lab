# Runbook: High CPU

1. Check: `docker stats --no-stream`
2. Then: `docker compose logs SERVICE --tail 50`
3. Fix: find the busy process, then scale or raise the limit.
