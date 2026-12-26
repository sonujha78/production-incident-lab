#!/usr/bin/env bash
cd "$(dirname "$0")/.."
img=$(docker compose images -q worker | head -1)
docker rm -f lab-oom >/dev/null 2>&1
docker run --name lab-oom --memory=100m --memory-swap=100m "$img" python -c "x = b'x' * (500 * 1024 * 1024)"
docker inspect lab-oom --format 'OOMKilled={{.State.OOMKilled}} ExitCode={{.State.ExitCode}}'
docker rm lab-oom >/dev/null
echo "With 700m limit:"
docker run --rm --memory=700m "$img" python -c "x = b'x' * (500 * 1024 * 1024); print('ok')"
