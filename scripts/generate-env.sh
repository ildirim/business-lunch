#!/usr/bin/env bash
# Creates .env from .env.example with fresh random secrets. Never overwrites an existing .env.
set -euo pipefail
cd "$(dirname "$0")/.."

if [ -e .env ]; then
  echo ".env already exists, nothing changed." >&2
  exit 1
fi

secret() { openssl rand -hex 32; }
postgres=$(secret)
redis=$(secret)

umask 077
while IFS= read -r line; do
  case "$line" in
    \#*) ;;
    POSTGRES_PASSWORD=GENERATE) line="POSTGRES_PASSWORD=$postgres" ;;
    REDIS_PASSWORD=GENERATE) line="REDIS_PASSWORD=$redis" ;;
    *GENERATE_POSTGRES*) line="${line/GENERATE_POSTGRES/$postgres}" ;;
    *GENERATE_REDIS*) line="${line/GENERATE_REDIS/$redis}" ;;
    *=GENERATE) line="${line%GENERATE}$(secret)" ;;
  esac
  printf '%s\n' "$line"
done < .env.example > .env

echo "Created .env. Set BOOTSTRAP_ADMIN_EMAIL and BUSINESS_TIMEZONE in it before the first start."
