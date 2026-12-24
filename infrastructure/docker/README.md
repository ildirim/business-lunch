# Containers

| Service | Image / build | Notes |
| --- | --- | --- |
| `postgres` | `postgres:17-alpine` | Volume `postgres-data`. Port bound to `127.0.0.1:${POSTGRES_HOST_PORT}` |
| `redis` | `redis:7-alpine` | Password-protected, AOF persistence, `noeviction` (rate-limit counters must not be evicted silently) |
| `migrate` | `apps/backend/Dockerfile` | One-shot: `prisma migrate deploy` + idempotent seed. Must finish before `backend` starts |
| `backend` | `apps/backend/Dockerfile` | Multi-stage Node 24 Alpine image, runs as `node` under `tini`, healthcheck on `/health/live` |
| `admin` | `apps/admin/Dockerfile` | Static SPA on `nginx:1.27-alpine` with a CSP; source maps are not shipped |
| `gateway` | `nginx:1.27-alpine` + `infrastructure/nginx/nginx.conf` | Single origin: `/` → admin, `/api` `/docs` `/health` → backend; per-IP `limit_req` |

Dockerfiles live next to each app so every app builds independently (`docker build apps/backend`).

Common commands:

```bash
docker compose up -d --build            # whole stack
docker compose up -d postgres redis     # only dependencies, for local development
docker compose run --rm migrate         # apply migrations + seed again
docker compose logs -f backend          # JSON logs
docker compose down                     # stop (keeps data)
docker compose down -v                  # stop and delete volumes
```

In production, terminate TLS in front of the gateway (load balancer or ingress) and run
`migrate` as a release step.
