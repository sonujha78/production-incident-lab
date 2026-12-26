# Postmortem 001: Low disk space alert (real incident)

**Date:** 2026-12-26

**Impact:** No outage. The root filesystem had 28G free of 185G (85% used).

**Detection:** The Prometheus alert DiskAlmostFull (less than 15% free) fired.

**Investigation:** df -h and df -i showed a space problem, not inodes (17% used).
docker system df and du located Docker images, volumes, build cache and developer caches.

**Action:** Removed the Docker build cache, dangling images and the npm cache.
Volumes were deliberately not pruned because they may hold data from other projects.

**Result:** 35G free, 80% used

**Prevention:** Keep the disk alert, rotate container logs, review docker system df regularly.
