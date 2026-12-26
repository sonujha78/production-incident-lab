# Postmortem 005: Queue backlog (simulated)
**Impact:** 150 payments stayed pending with no consumer.
**Detection:** The QueueBacklog alert and rabbitmqctl list_queues.
**Root cause:** The worker was stopped.
**Fix:** Started the worker. The queue drained in about 35 seconds.
**Prevention:** Alert on consumer count and run more than one worker.
