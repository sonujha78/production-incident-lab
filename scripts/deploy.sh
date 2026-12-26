#!/usr/bin/env bash
# Blue-green deploy with automatic rollback. Usage: scripts/deploy.sh <image-tag>
set -euo pipefail
cd "$(dirname "$0")/.."
TAG=${1:?usage: deploy.sh <image-tag>}

set_env() {
  if grep -q "^$1=" .env; then sed -i "s|^$1=.*|$1=$2|" .env; else echo "$1=$2" >> .env; fi
}
switch_to() {
  printf 'upstream api {\n    server api-%s:8000;\n}\n' "$1" > nginx/upstream.conf
  docker compose exec -T nginx nginx -t -q
  docker compose exec -T nginx nginx -s reload
}

active=$(grep -oE 'api-(blue|green)' nginx/upstream.conf | cut -d- -f2)
if [ "$active" = blue ]; then new=green; else new=blue; fi
var="${new^^}_TAG"
previous=$(grep "^$var=" .env | cut -d= -f2)

abort() {
  echo "DEPLOY FAILED: $1. Traffic stays on $active."
  docker compose logs "api-$new" --tail 10
  docker compose stop "api-$new"
  set_env "$var" "$previous"
  exit 1
}

echo "Active: $active. Deploying $TAG to $new."
set_env "$var" "$TAG"
docker compose pull -q "api-$new" || abort "image pull failed"
docker compose up -d --no-deps --force-recreate "api-$new"

ready=no
for _ in $(seq 1 15); do
  if docker compose exec -T "api-$new" python -c \
    "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/ready')" 2>/dev/null; then
    ready=yes; break
  fi
  sleep 2
done
[ "$ready" = yes ] || abort "readiness check failed"

switch_to "$new"
sleep 2

for _ in $(seq 1 20); do
  code=$(curl -s -o /dev/null -w '%{http_code}' -m 10 -X POST localhost:8080/orders \
    -H 'Content-Type: application/json' -d '{"item":"smoke-test","amount":1}' || true)
  if [ "$code" != 201 ]; then
    switch_to "$active"
    abort "smoke test got HTTP $code after switch, rolled back"
  fi
done

set_env WORKER_TAG "$TAG"
docker compose up -d --no-deps worker
echo "DEPLOY OK: $new is live with $TAG"
