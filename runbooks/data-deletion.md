# Runbook: Data deletion

1. Check: `stop writes`
2. Then: `ls -lt /var/backups/incident-lab`
3. Fix: restore the latest dump in a single transaction.
