#!/usr/bin/env bash
# Cross-application acceptance run against a RUNNING backend (development mode with the sandbox
# payment provider, so the sandbox webhook can confirm payments):
#
#   1. admin dashboard client   – Scenario A (restaurant, branches, menus, staff) and B (plans, promo)
#   2. user app repositories    – Scenario C (registration, promo, purchase, payment), D 1–6, E
#   3. partner app repositories – Scenario D 7–14 (scan, confirm, replay protection, history)
#   4. user app repositories    – Scenario D 12–13 (redeemed status, history, daily limit)
#   5. admin dashboard client   – Scenario D 15–16 and G (payouts, settlement, duplicates)
#
# Usage: LIVE_API_URL=http://localhost:3000/api/v1 scripts/live-acceptance.sh
# Admin credentials default to SEED_ADMIN_EMAIL / SEED_ADMIN_PASSWORD from the root .env.
# USER_APP_DIR / PARTNER_APP_DIR may point to copies of the Flutter apps (flutter test cannot run
# from a path that contains parentheses).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
: "${LIVE_API_URL:?Set LIVE_API_URL, e.g. http://localhost:3000/api/v1}"
env_value() { grep -E "^$1=" "$ROOT/.env" | head -1 | cut -d= -f2-; }
export LIVE_ADMIN_EMAIL="${LIVE_ADMIN_EMAIL:-$(env_value SEED_ADMIN_EMAIL)}"
export LIVE_ADMIN_PASSWORD="${LIVE_ADMIN_PASSWORD:-$(env_value SEED_ADMIN_PASSWORD)}"
export LIVE_STATE="${LIVE_STATE:-$(mktemp -t bl-live-XXXXXX).json}"
USER_APP_DIR="${USER_APP_DIR:-$ROOT/apps/user-app}"
PARTNER_APP_DIR="${PARTNER_APP_DIR:-$ROOT/apps/partner-app}"
export LIVE_API_URL

step() { printf '\n\033[1m==> %s\033[0m\n' "$1"; }

curl -sf "${LIVE_API_URL%/api/v1}/health/ready" >/dev/null || { echo "Backend not ready at $LIVE_API_URL" >&2; exit 1; }

# Compile the Flutter test binaries first so the 30-second QR window is not spent compiling.
(cd "$PARTNER_APP_DIR" && flutter test test/live/redeem_live_test.dart >/dev/null 2>&1 || true)

step "1/5 Admin: onboarding (Scenarios A, B)"
(cd "$ROOT/apps/admin" && npx vitest run -c vitest.live.config.ts src/live/onboarding.live.test.ts)

step "2/5 User app: registration, purchase, discovery, QR (Scenarios C, D, E)"
(cd "$USER_APP_DIR" && flutter test test/live/subscribe_and_generate_live_test.dart)

step "3/5 Partner app: scan and confirm (Scenario D)"
(cd "$PARTNER_APP_DIR" && flutter test test/live/redeem_live_test.dart)

step "4/5 User app: redemption status and history (Scenario D)"
(cd "$USER_APP_DIR" && flutter test test/live/after_redemption_live_test.dart)

step "5/5 Admin: redemptions, payouts, settlement (Scenarios D, G)"
(cd "$ROOT/apps/admin" && npx vitest run -c vitest.live.config.ts src/live/settlement.live.test.ts)

step "Live acceptance run passed (state: $LIVE_STATE)"
