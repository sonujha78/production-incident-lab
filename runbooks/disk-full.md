# Runbook: Disk full

1. Check: `df -h / && df -i /`
2. Then: `docker system df`
3. Fix: remove build cache and dangling images; never prune unknown volumes.
