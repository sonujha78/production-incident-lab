# Postmortem: TLS certificate expiry (simulated)

**Impact:** Certificate had less than 7 days left.

**Detection:** openssl x509 -checkend.

**Root cause:** A 1-day certificate.

**Fix:** Issued a 90-day certificate and reloaded Nginx.

**Prevention:** Automated renewal and expiry alerts.
