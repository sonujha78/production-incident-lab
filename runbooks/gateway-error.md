# Runbook: 502 or 504

1. Check: `docker compose ps -a`
2. Then: `docker compose logs nginx --tail 30`
3. Fix: start the upstream, then reload Nginx.
