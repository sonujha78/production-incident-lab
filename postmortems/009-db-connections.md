# Postmortem: Database connections exhausted (simulated)

**Impact:** A new connection was refused.

**Detection:** Error message and pg_stat_activity.

**Root cause:** A role limited to 3 connections, all held.

**Fix:** Terminated the holding sessions.

**Prevention:** Connection pooling and statement timeouts.
