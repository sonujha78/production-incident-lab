# Runbook: Queue backlog

1. Check: `rabbitmqctl list_queues name messages consumers`
2. Then: `docker compose logs worker --tail 30`
3. Fix: restart or scale the worker.
