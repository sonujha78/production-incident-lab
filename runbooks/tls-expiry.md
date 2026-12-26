# Runbook: Certificate expiry

1. Check: `openssl x509 -enddate`
2. Then: `openssl x509 -checkend 604800`
3. Fix: renew and reload Nginx.
