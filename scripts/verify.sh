#!/usr/bin/env bash
# Builds, lints and tests every application. Backend e2e tests need PostgreSQL and Redis:
#   docker compose up -d postgres redis && (cd apps/backend && npx prisma migrate deploy && npm run db:seed)
# Usage: scripts/verify.sh [--skip-e2e] [--skip-flutter]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKIP_E2E=false
SKIP_FLUTTER=false
for arg in "$@"; do
  case "$arg" in
    --skip-e2e) SKIP_E2E=true ;;
    --skip-flutter) SKIP_FLUTTER=true ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done

step() { printf '\n\033[1m==> %s\033[0m\n' "$1"; }

step "Backend: install, lint, typecheck, build, unit tests"
cd "$ROOT/apps/backend"
npm ci --ignore-scripts && npm rebuild @prisma/engines >/dev/null
npm run lint
npm run build
npm run typecheck
npm test
if [[ "$SKIP_E2E" == false ]]; then
  step "Backend: e2e tests"
  npm run test:e2e
fi

step "API path audit (clients vs OpenAPI)"
python3 "$ROOT/scripts/audit-api-paths.py" "$ROOT/docs/api/openapi.json"

step "Admin: install, lint, build, tests"
cd "$ROOT/apps/admin"
npm ci --ignore-scripts
npm run lint
npm run build
npm test

if [[ "$SKIP_FLUTTER" == false ]]; then
  for app in user-app partner-app; do
    step "Flutter $app: analyze and test"
    cd "$ROOT/apps/$app"
    flutter pub get
    flutter analyze
    flutter test
  done
fi

step "All checks passed"
