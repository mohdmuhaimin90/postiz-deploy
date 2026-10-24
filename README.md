# postiz-deploy

Self-hosted [Postiz](https://github.com/gitroomhq/postiz-app) for TinyTots Digital —
one calendar for Facebook Page, Instagram, Threads and TikTok.

## What runs

| Container | Role |
|---|---|
| `postiz` | Next.js UI (5000) + NestJS API (3000) |
| `postiz-postgres` | Postiz database |
| `postiz-redis` | Session/cache |
| `temporal`, `temporal-postgresql`, `temporal-elasticsearch` | post scheduling engine |
| `temporal-ui` | workflow debug UI (internal only) |

No host ports are published. The only entry is the Coolify Traefik proxy
(`coolify` network, alias `postiz`) at:

    https://postiz.149.118.152.222.sslip.io

## Secrets

All secrets live in `.env` (chmod 600, gitignored). `render.sh` substitutes them
into the compose file with `envsubst`. Nothing secret is committed.

```bash
cp .env.example .env
openssl rand -hex 32   # JWT_SECRET
openssl rand -hex 24   # POSTGRES_PASSWORD
openssl rand -hex 24   # TEMPORAL_PASSWORD
chmod 600 .env
./render.sh > /tmp/postiz-compose.yaml
docker compose -f /tmp/postiz-compose.yaml up -d
```

## First-run checklist

1. Open the URL, register the owner account (first account = organisation owner).
2. Add channels: Facebook Page, Instagram, Threads, TikTok — each needs the app
   credentials in `.env` (`FACEBOOK_APP_*`, `THREADS_APP_*`, `TIKTOK_*`).
3. Set `DISABLE_REGISTRATION=true` in `.env`, re-render, `docker compose up -d postiz`.
4. Create an API token in Postiz settings — Hermes/n8n use that to queue posts.

## Upgrades

Versions are pinned. Bump the image tag, re-render, `docker compose up -d`.
Read the release notes first: this project has a history of security advisories
(SSRF, path traversal, XSS). Never expose a stale version to the internet.

## Restore / reset

Volumes: `postiz_postgres-volume`, `postiz_postiz-config`, `postiz_postiz-uploads`,
`postiz_temporal-*`. Back them up with the fleet backup before upgrades.
