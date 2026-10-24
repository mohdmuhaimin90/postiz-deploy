#!/usr/bin/env bash
# Render docker-compose.yaml with real secrets from .env (chmod 600).
# Usage: ./render.sh > /tmp/postiz-compose.yaml
set -euo pipefail
cd "$(dirname "$0")"
[ -f .env ] || { echo "missing .env — copy .env.example first" >&2; exit 1; }
set -a; . ./.env; set +a
for v in JWT_SECRET POSTGRES_PASSWORD TEMPORAL_PASSWORD; do
  [ -n "${!v:-}" ] || { echo "missing $v in .env" >&2; exit 1; }
done
envsubst < docker-compose.yaml
