# Postmortem: Bad release (simulated)

**Impact:** A faulty release received traffic for about 2 seconds before rollback.

**Detection:** Smoke test after the Nginx switch returned HTTP 500.

**Root cause:** Injected application error that readiness did not cover.

**Fix:** Automatic switch back to the previous colour.

**Prevention:** Canary releases and smoke tests before the switch.
