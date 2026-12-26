#!/usr/bin/env bash
cd "$(dirname "$0")/.."
c=$(grep -oE 'api-(blue|green)' nginx/upstream.conf)
docker compose stop "$c"
echo "HTTP status: $(curl -s -o /dev/null -w '%{http_code}' -m 10 localhost:8080/version)"
docker compose logs nginx --tail 3
docker compose ps -a "$c"
docker compose start "$c"; sleep 8
docker compose exec -T nginx nginx -s reload; sleep 2
echo "After fix: $(curl -s -o /dev/null -w '%{http_code}' localhost:8080/version)"
