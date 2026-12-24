# Admin dashboard

The platform team's dashboard for the Business Lunch platform. It talks only to the real NestJS API (`/api/v1`, Swagger at `/docs`).

**Stack:** React 19, TypeScript, Vite 8, **Ant Design 6** (the only UI library), TanStack Query, Axios, React Router 8, React Hook Form + Zod, Recharts, Day.js, Leaflet with OpenStreetMap tiles (no map API key).

## Run

```bash
# 1. Backend running on :3000 (see apps/backend/README.md), or the whole stack via docker compose
cd apps/admin
npm ci
npm run dev                  # http://localhost:5173 (proxies /api and /health to DEV_BACKEND_URL)
```

Sign in with an administrator account. The first super admin comes from `SEED_ADMIN_EMAIL` / `SEED_ADMIN_PASSWORD` in the root `.env`. With Docker Compose the dashboard is served at http://localhost:8090.

| Script | Purpose |
| --- | --- |
| `dev` / `preview` | Dev server / serve the production build |
| `build` | Type-check (`tsc -b`) and bundle (route-level code splitting, vendor chunks, hidden source maps) |
| `typecheck`, `lint` | TypeScript, oxlint |
| `test` | Vitest + Testing Library (24 tests) |
| `test:live` | Live workflow tests against a running backend (used by `scripts/live-acceptance.sh`) |

| Variable (build time) | Default | Purpose |
| --- | --- | --- |
| `VITE_API_BASE_URL` | `/api/v1` | API base. Relative behind the gateway or dev proxy |
| `VITE_APP_NAME` | `Business Lunch Admin` | Title |
| `DEV_BACKEND_URL` (dev server only) | `http://localhost:3000` | Proxy target |

## Features

| Area | What you can do |
| --- | --- |
| Dashboard | Totals (users, active subscribers, B2C/B2B, restaurants, branches, active menus, redemptions), this month's subscription revenue, restaurant payout liabilities. Charts: monthly revenue, daily redemptions, subscriptions by plan, restaurant performance, B2C vs B2B |
| Administrators | List, search and filter. Create, edit, assign roles, activate/deactivate, delete. You can't lock yourself out |
| Roles & permissions | System roles (SUPER_ADMIN, ADMIN, RESTAURANT_MANAGER, SUPPORT) are read-only. Custom roles have a permission matrix |
| Restaurants | List with logo, contact, branch count, status and created date. Search, filter, sort, create, edit, activate/deactivate, delete. The detail page has General, Branches, Staff, Menus, Redemption statistics and Settlement history tabs |
| Branches | Create and edit with **click-on-map location** (lat/lng kept in sync, 200 m geofence shown), address, IANA time zone, opening-hours editor, lunch availability and window. The detail page has General, Location, Menus, Staff and Redemptions tabs |
| Staff | Per restaurant and branch: create, edit (role, branches, status, password reset), remove |
| Lunch menus | List across restaurants, create and edit per branch, activate/deactivate, delete. Items (add/edit/remove, display order). **Customer preview** |
| Subscription plans | Create and edit with any whole number of months (1, 2, 3, 6, 12 presets) and daily/monthly/total limits (each can be Unlimited). Put on or off sale. **Assigned menus** section plus a **Restaurant → Branch → Menu selector** |
| Promo codes | Create and edit (type, value, window, max uses, per-user limit, minimum purchase, applicable plans), activate/deactivate, usage statistics and per-user history |
| Users | Search name, email or phone. Filter B2C/B2B and status. Detail page: account, active subscription, subscription, payment and redemption history, devices, activate/suspend/disable |
| Companies | Create and edit, verify, billing account. Employees and invitations (invite, resend, revoke, remove). Per-employee allocation (100% employee / 50-50 / 100% company). Subscriptions with company and employee contributions |
| Subscriptions & payments | Filtered lists (status, plan, method, dates, search) with detail drawers showing allocations, promo discount and transaction IDs |
| Redemptions | Filters (status, restaurant, branch, dates). Cancel with a reason (only unsettled ones) |
| Audit log | The append-only audit trail with presets for QR fraud signals, suspicious locations, sign-in failures, payments and settlements; JSON details shown as text |
| Settlements | Payables report by date range. Generate per period (optionally one restaurant). Approve, mark as paid (payment reference required), cancel. Detail drawer with a per-branch breakdown |

## Design decisions

* **Token storage:** the access token lives in memory only. The refresh token is an `httpOnly`, `SameSite=Strict` cookie the API sets in `session: "cookie"` mode, so JavaScript can't read it. On reload the session is restored with that cookie. Concurrent 401s share one refresh (refresh tokens are single-use). If the refresh is rejected, the user goes back to sign-in. A transient failure (server unreachable, rate limited) shows a retry screen instead of signing out.
* **Permissions:**
  * Navigation, routes and every action button are gated by the signed-in admin's permissions (`useAuth().can`, `<Can>`, `PermissionRoute`).
  * The API enforces the same rules.
  * Out-of-role pages show a 403 screen.
* **Prices:**
  * The customer-facing regular price and the internal restaurant payout appear in separate, labelled panels.
  * Changing either on an existing menu requires an explicit "only affects future redemptions" acknowledgement before saving.
  * Redemptions keep the values recorded when they happened.
* **Plan menus:** the selector mirrors the API rule. Only active menus of active branches and restaurants in the plan's currency can be selected, and blocked rows say why. The API re-validates.
* **Duplicate actions:** buttons become disabled or loading while a request runs, workflow buttons only appear for valid transitions, and the API rejects invalid or concurrent transitions.
* **Lists** keep page, size, sort, search and filters in the URL (shareable, survive reloads).
* **States:** every query has loading, empty and error (with retry) states. Every mutation shows a success or error toast.

## Structure

```
src/
  api/          client.ts (Axios, interceptors, single-flight cookie refresh), typed endpoint modules per domain
  auth/         AuthProvider (session restore), useAuth/useCan, <Can>, RequireAuth, PermissionRoute, permission codes
  app/          providers, theme, lazy routes, query client
  components/   DataTable, FilterBar, PageHeader, FormModal, QueryState, StatusTag, Money, MapPicker, form fields (RHF ↔ antd)
  features/     one folder per area (pages, modals, drawers, schemas)
  layout/       sidebar navigation (permission-filtered), header with profile menu
  lib/          formatting, URL list state, mutation helper, form helpers, option lists
```

## Tests

`npm test` covers:

* the API client: in-memory token, cookie refresh single-flight, session expiry, error mapping;
* session restore (401 vs transient failure);
* permission gating and the 403 page;
* sign-in validation and errors;
* plan menu assignment rules and selection;
* the menu payout-change acknowledgement;
* the settlement workflow (approve confirmation, payment reference required, single submission);
* the audit log (API filters, fraud highlighting, inert rendering of stored data).

Form schemas and request builders live next to each form (`features/*/…Form.ts`, `menuSchema.ts`, `planSchema.ts`, `promoSchema.ts`). `src/live/*.live.test.ts` drives them through the real API client against a running backend.

## Docker

The `Dockerfile` builds the SPA and serves it from nginx on port 8080 (SPA fallback, immutable asset caching). Security headers are in `security-headers.conf` and included in every location. The CSP allows `https:` images for OpenStreetMap tiles and menu/logo URLs. Scripts and API calls stay same-origin.
