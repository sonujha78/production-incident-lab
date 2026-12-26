#!/usr/bin/env bash
cd "$(dirname "$0")/.."
depth() { docker compose exec -T rabbitmq rabbitmqctl -q list_queues name messages consumers; }
docker compose stop worker
for i in $(seq 1 150); do
  curl -s -o /dev/null -X POST localhost:8080/orders -H 'Content-Type: application/json' -d '{"item":"backlog","amount":1}'
done
sleep 80
depth
curl -s localhost:9090/api/v1/alerts | jq -r '.data.alerts[] | "\(.labels.alertname) \(.state)"'
docker compose start worker
start=$(date +%s)
until depth | grep -qE '^payments[[:space:]]+0[[:space:]]'; do sleep 2; done
echo "Queue drained in about $(( $(date +%s) - start )) seconds"
