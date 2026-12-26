#!/usr/bin/env bash
cd "$(dirname "$0")/.."
svc=$(grep -oE 'api-(blue|green)' nginx/upstream.conf)
id=$(docker compose ps -q "$svc")
t() { for i in 1 2 3 4 5; do curl -s -o /dev/null -w '%{time_total}s ' localhost:8080/version; sleep 1; done; echo; }
echo -n "Before: "; t
docker update --cpus 0.2 "$id" >/dev/null
for i in 1 2 3 4; do docker compose exec -d "$svc" timeout 40 python -c "while True: pass"; done
sleep 5
echo -n "During: "; t
docker stats --no-stream "$id"
sleep 40
docker update --cpus "$(nproc)" "$id" >/dev/null
echo -n "After: "; t
