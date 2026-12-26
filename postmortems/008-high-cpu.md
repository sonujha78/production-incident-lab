# Postmortem: CPU throttling (simulated)

**Impact:** Response time rose from about 3 ms to as high as 378 ms.

**Detection:** curl timings and docker stats.

**Root cause:** CPU limit lowered to 0.2 with four busy loops.

**Fix:** Stopped the loops and raised the limit.

**Prevention:** Alert on latency and set realistic CPU limits.
