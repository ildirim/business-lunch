#!/usr/bin/env bash
# Creates .env from .env.example with freshly generated secrets.
# Usage: scripts/setup-env.sh [--force]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="$ROOT/.env"

if [[ -f "$TARGET" && "${1:-}" != "--force" ]]; then
  echo ".env already exists. Re-run with --force to overwrite it." >&2
  exit 1
fi
command -v openssl >/dev/null || { echo "openssl is required" >&2; exit 1; }

rand_hex() { openssl rand -hex "$1"; }
rand_b64() { openssl rand -base64 48 | tr -d '\n'; }

PG_PASSWORD="$(rand_hex 16)"
REDIS_PASSWORD="$(rand_hex 16)"
JWT_SECRET="$(rand_b64)"
QR_SECRET="$(rand_b64)"
PAYMENT_SECRET="$(rand_b64)"
DEMO_PASSWORD="Demo-$(rand_hex 6)1"
ADMIN_PASSWORD="Adm1n-$(rand_hex 9)"

# '|' as the sed delimiter: base64 never contains it.
sed \
  -e "s|CHANGE_ME_postgres_password|$PG_PASSWORD|g" \
  -e "s|CHANGE_ME_redis_password|$REDIS_PASSWORD|g" \
  -e "s|^JWT_ACCESS_SECRET=.*|JWT_ACCESS_SECRET=$JWT_SECRET|" \
  -e "s|^QR_TOKEN_SECRET=.*|QR_TOKEN_SECRET=$QR_SECRET|" \
  -e "s|^PAYMENT_SANDBOX_WEBHOOK_SECRET=.*|PAYMENT_SANDBOX_WEBHOOK_SECRET=$PAYMENT_SECRET|" \
  -e "s|^SEED_DEMO_PASSWORD=.*|SEED_DEMO_PASSWORD=$DEMO_PASSWORD|" \
  -e "s|^SEED_ADMIN_PASSWORD=.*|SEED_ADMIN_PASSWORD=$ADMIN_PASSWORD|" \
  "$ROOT/.env.example" > "$TARGET"
chmod 600 "$TARGET"

echo "Wrote $TARGET"
echo "Initial admin: $(grep '^SEED_ADMIN_EMAIL=' "$TARGET" | cut -d= -f2) / $ADMIN_PASSWORD"
echo "Change SEED_ADMIN_EMAIL in .env before the first seed if needed."
