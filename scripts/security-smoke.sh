#!/usr/bin/env bash
# HTTP-level security checks against a RUNNING deployment (gateway or backend):
# security headers, CORS allow-list, error envelope without internals, body limit, auth on
# protected routes and sign-in rate limiting.
#
# Usage: BASE_URL=http://localhost:8090 ALLOWED_ORIGIN=http://localhost:8090 scripts/security-smoke.sh
# Note: the rate-limit check uses up the sign-in budget of this IP for one minute.
set -uo pipefail

BASE_URL="${BASE_URL:-http://localhost:8090}"
API="$BASE_URL/api/v1"
ALLOWED_ORIGIN="${ALLOWED_ORIGIN:-http://localhost:8090}"
failures=0
pass() { printf '  \033[32mPASS\033[0m %s\n' "$1"; }
fail() { printf '  \033[31mFAIL\033[0m %s\n' "$1"; failures=$((failures + 1)); }
check() { if eval "$2"; then pass "$1"; else fail "$1"; fi; }

headers=$(curl -s -D - -o /dev/null "$API/restaurants")
check "X-Content-Type-Options: nosniff" 'grep -qi "^x-content-type-options: nosniff" <<<"$headers"'
check "Strict-Transport-Security set" 'grep -qi "^strict-transport-security:" <<<"$headers"'
check "No X-Powered-By" '! grep -qi "^x-powered-by:" <<<"$headers"'
check "X-Request-Id echoed" 'grep -qi "^x-request-id:" <<<"$headers"'

check "Protected route without token → 401 envelope" '[[ $(curl -s "$API/admin/users") == *"\"success\":false"* && $(curl -s -o /dev/null -w "%{http_code}" "$API/admin/users") == 401 ]]'
check "Forged token → 401" '[[ $(curl -s -o /dev/null -w "%{http_code}" -H "Authorization: Bearer eyJhbGciOiJIUzI1NiJ9.e30.x" "$API/users/me") == 401 ]]'

evil=$(curl -s -D - -o /dev/null -X OPTIONS -H "Origin: https://evil.example" -H "Access-Control-Request-Method: POST" "$API/auth/login")
check "CORS: unknown origin not allowed" '! grep -qi "^access-control-allow-origin: https://evil.example" <<<"$evil"'
good=$(curl -s -D - -o /dev/null -X OPTIONS -H "Origin: $ALLOWED_ORIGIN" -H "Access-Control-Request-Method: POST" "$API/auth/login")
check "CORS: configured origin allowed with credentials" 'grep -qi "^access-control-allow-origin: $ALLOWED_ORIGIN" <<<"$good" && grep -qi "^access-control-allow-credentials: true" <<<"$good"'

bad=$(curl -s -H "Content-Type: application/json" -d '{"login":' "$API/auth/login")
check "Malformed JSON → 400 without stack trace" '[[ $bad == *"\"success\":false"* && $bad != *"at "*".js"* && $bad != *"stack"* ]]'
big=$(head -c 1200000 /dev/zero | tr '\0' 'a')
check "Body over 1 MB rejected (413)" '[[ $(printf "{\"login\":\"%s\"}" "$big" | curl -s -o /dev/null -w "%{http_code}" -H "Content-Type: application/json" --data-binary @- "$API/auth/login") == 413 ]]'
check "Unknown fields rejected (400 VALIDATION_FAILED)" '[[ $(curl -s -H "Content-Type: application/json" -d "{\"login\":\"a@b.co\",\"password\":\"x\",\"role\":\"ADMIN\"}" "$API/auth/login") == *VALIDATION_FAILED* ]]'

last=""
for _ in $(seq 1 12); do
  last=$(curl -s -D - -o /dev/null -H "Content-Type: application/json" -d '{"login":"nobody@example.com","password":"Wrong-password-1"}' "$API/auth/login")
done
check "Sign-in rate limit → 429 with Retry-After" 'grep -q "^HTTP/[0-9.]* 429" <<<"$last" && grep -qi "^retry-after:" <<<"$last"'

docs=$(curl -s -o /dev/null -w "%{http_code}" "$BASE_URL/docs")
echo "  INFO Swagger UI at /docs answers $docs (must be 404 in production: SWAGGER_ENABLED=false)"

if [[ $failures -gt 0 ]]; then echo "$failures check(s) failed"; exit 1; fi
echo "All security smoke checks passed"
