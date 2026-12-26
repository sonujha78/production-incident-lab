# Postmortem 003: Gateway timeout (simulated)
**Impact:** API requests returned HTTP 504 while the active container was stopped.
**Detection:** curl status code and the Nginx error log (upstream timed out).
**Root cause:** The only live upstream container was stopped.
**Fix:** Started the container and reloaded Nginx. Requests returned 200.
**Prevention:** Run more than one replica per colour and alert on instance health.
