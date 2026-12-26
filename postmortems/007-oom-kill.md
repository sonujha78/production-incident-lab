# Postmortem: Out of memory kill (simulated)

**Impact:** A test container was killed with exit code 137.

**Detection:** docker inspect showed OOMKilled=true.

**Root cause:** Allocating 500 MB under a 100 MB limit.

**Fix:** Ran with a 700 MB limit.

**Prevention:** Set limits from measured usage and alert on memory.
