# Production Incident Lab

A small order and payment platform run like a production system on one Ubuntu machine, without Kubernetes.

## Why
To practise the problems DevOps engineers face day to day: break the system, find the cause, fix it and write it down. This is a personal lab, not production experience.

## Architecture
```mermaid
flowchart LR
  U[User / k6] --> N[Nginx]
  N --> B[API blue]
  N -.-> G[API green]
  B --> P[(PostgreSQL)]
  B --> R[(Redis)]
  B --> Q[RabbitMQ]
  Q --> W[Worker]
  W --> P
```

## Delivery
```mermaid
flowchart LR
  D[git push] --> S[Gitleaks] --> T[Tests] --> I[Build] --> V[Trivy] --> H[GHCR]
  H --> X[deploy.sh] --> C{Ready and smoke test pass?}
  C -->|yes| L[New colour live]
  C -->|no| O[Stay on or return to old colour]
```

## Observability
```mermaid
flowchart LR
  A[API, RabbitMQ, node-exporter] --> Pr[Prometheus] --> Am[Alertmanager]
  Ct[Container logs] --> Al[Alloy] --> Lk[Loki]
  Pr --> Gf[Grafana]
  Lk --> Gf
```

## Run it
1. Copy `.env.example` to `.env`, set passwords, and add `IMAGE`, `BLUE_TAG`, `GREEN_TAG`, `WORKER_TAG`.
2. `ansible-playbook -i ansible/inventory.ini ansible/site.yml --ask-become-pass`
3. `terraform -chdir=terraform init && terraform -chdir=terraform apply`
4. `printf 'upstream api {\n    server api-blue:8000;\n}\n' > nginx/upstream.conf`
5. `docker compose up -d`
6. Deploy: `scripts/deploy.sh <image-tag>`

## Measured results
| Test | Result |
| --- | --- |
| k6 load test | 1100 requests, 0% failed, p95 82 ms |
| Bad release | rolled back about 2 s after the switch |
| Slow query, 2M rows | 40.4 ms to 0.23 ms with an index |
| Queue backlog of 150 | drained in about 35 s |
| Restore of 1120 rows | 0.22 s |

## Incidents
Ten incidents: gateway timeout, bad release, disk space (a real alert), OOM kill, CPU throttling, database connections, slow query, queue backlog, TLS expiry and data deletion.
See [postmortems](postmortems/) and [runbooks](runbooks/).

## Limitations and next steps
- Single machine, so no high availability.
- Deploys are started manually; a pull-based deploy agent is not built yet.
- Backups stay on the same disk; off-host copies and WAL archiving are needed.
- Alerts are visible in the UI only.

## Licence
MIT
