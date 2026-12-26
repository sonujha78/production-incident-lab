# Runbook: OOM kill

1. Check: `docker inspect CONTAINER`
2. Then: `sudo dmesg | grep -i oom`
3. Fix: fix the leak or adjust the limit.
