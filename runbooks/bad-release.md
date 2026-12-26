# Runbook: Bad release

1. Check: `curl localhost:8080/version`
2. Then: `docker compose logs nginx --tail 30`
3. Fix: deploy the previous tag with scripts/deploy.sh.
