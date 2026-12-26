#!/usr/bin/env bash
cd "$(dirname "$0")/.."
mkdir -p nginx/certs
cert() { openssl req -x509 -newkey rsa:2048 -nodes -days "$1" -subj /CN=localhost \
  -keyout nginx/certs/lab.key -out nginx/certs/lab.crt 2>/dev/null; docker compose exec -T nginx nginx -s reload; sleep 2; }
served() { openssl s_client -connect localhost:8443 -servername localhost </dev/null 2>/dev/null | openssl x509 "$@"; }
check() { served -noout -enddate; served -noout -checkend 604800 || echo "ALERT: expires within 7 days"; }
openssl req -x509 -newkey rsa:2048 -nodes -days 1 -subj /CN=localhost -keyout nginx/certs/lab.key -out nginx/certs/lab.crt 2>/dev/null
cat > nginx/tls.conf << 'CONF'
server {
    listen 443 ssl;
    ssl_certificate /etc/nginx/conf.d/certs/lab.crt;
    ssl_certificate_key /etc/nginx/conf.d/certs/lab.key;
    location / { proxy_pass http://api; }
}
CONF
docker compose exec -T nginx nginx -s reload; sleep 2
echo "--- short-lived certificate"; check
echo "--- renew"; cert 90; check
