# Endpoint reference

Generated from the running application's OpenAPI document (`docs/api/openapi.json`, also served at `/docs/openapi.json`). Request/response schemas, validation rules and examples are in Swagger UI at `/docs`. The development-only sandbox payment route is absent when `NODE_ENV=production`. `scripts/audit-api-paths.py` checks that every client call exists here.

146 operations.

## Health

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/health/live` | public |
| GET | `/health/ready` | public |

## Auth · Admin

| Method | Path | Auth |
| --- | --- | --- |
| POST | `/api/v1/auth/admin/forgot-password` | public |
| POST | `/api/v1/auth/admin/login` | public |
| POST | `/api/v1/auth/admin/logout` | public |
| GET | `/api/v1/auth/admin/me` | bearer |
| POST | `/api/v1/auth/admin/refresh` | public |
| POST | `/api/v1/auth/admin/reset-password` | public |

## Auth · User

| Method | Path | Auth |
| --- | --- | --- |
| POST | `/api/v1/auth/forgot-password` | public |
| POST | `/api/v1/auth/login` | public |
| POST | `/api/v1/auth/logout` | public |
| POST | `/api/v1/auth/refresh` | public |
| POST | `/api/v1/auth/register` | public |
| POST | `/api/v1/auth/reset-password` | public |
| POST | `/api/v1/auth/verification/confirm` | bearer |
| POST | `/api/v1/auth/verification/send` | bearer |

## Partner · Auth

| Method | Path | Auth |
| --- | --- | --- |
| POST | `/api/v1/partner/auth/forgot-password` | public |
| POST | `/api/v1/partner/auth/login` | public |
| POST | `/api/v1/partner/auth/logout` | public |
| POST | `/api/v1/partner/auth/refresh` | public |
| POST | `/api/v1/partner/auth/reset-password` | public |
| GET | `/api/v1/partner/me` | bearer |

## Users

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/users/me` | bearer |
| PATCH | `/api/v1/users/me` | bearer |
| POST | `/api/v1/users/me/company-invitations/accept` | bearer |
| GET | `/api/v1/users/me/devices` | bearer |
| POST | `/api/v1/users/me/devices` | bearer |
| DELETE | `/api/v1/users/me/devices/{id}` | bearer |
| GET | `/api/v1/users/me/redemptions` | bearer |

## Subscriptions

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/subscriptions/history` | bearer |
| GET | `/api/v1/subscriptions/me` | bearer |
| POST | `/api/v1/subscriptions/me/pending/cancel` | bearer |
| GET | `/api/v1/subscriptions/plans` | bearer |
| GET | `/api/v1/subscriptions/plans/{id}` | bearer |
| POST | `/api/v1/subscriptions/purchase` | bearer |
| POST | `/api/v1/subscriptions/validate-promo-code` | bearer |

## Discovery

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/branches/{id}` | bearer |
| GET | `/api/v1/branches/{id}/menus` | bearer |
| GET | `/api/v1/menus/{id}` | bearer |
| GET | `/api/v1/restaurants` | bearer |
| GET | `/api/v1/restaurants/{id}` | bearer |
| GET | `/api/v1/restaurants/{id}/branches` | bearer |

## QR

| Method | Path | Auth |
| --- | --- | --- |
| POST | `/api/v1/qr/generate` | bearer |
| GET | `/api/v1/qr/status/{tokenId}` | bearer |
| POST | `/api/v1/qr/verify` | bearer |

## Payments

| Method | Path | Auth |
| --- | --- | --- |
| POST | `/api/v1/payments/webhooks/{provider}` | signature |
| GET | `/api/v1/payments/{id}` | bearer |
| POST | `/api/v1/payments/{id}/sandbox/complete` | bearer |

## Notifications

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/notifications/me` | bearer |
| PATCH | `/api/v1/notifications/{id}/read` | bearer |

## Partner · Branches

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/partner/branches` | bearer |
| GET | `/api/v1/partner/branches/{id}` | bearer |
| PATCH | `/api/v1/partner/branches/{id}/lunch-availability` | bearer |
| GET | `/api/v1/partner/branches/{id}/menus` | bearer |

## Partner · QR

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/partner/qr/activity` | bearer |
| POST | `/api/v1/partner/qr/confirm` | bearer |
| POST | `/api/v1/partner/qr/scan` | bearer |

## Partner · Redemptions

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/partner/redemptions` | bearer |
| GET | `/api/v1/partner/redemptions/{id}` | bearer |
| GET | `/api/v1/partner/statistics` | bearer |

## Admin · Administrators

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/admin/users` | bearer |
| POST | `/api/v1/admin/users` | bearer |
| DELETE | `/api/v1/admin/users/{id}` | bearer |
| GET | `/api/v1/admin/users/{id}` | bearer |
| PATCH | `/api/v1/admin/users/{id}` | bearer |

## Admin · Roles & permissions

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/admin/permissions` | bearer |
| GET | `/api/v1/admin/roles` | bearer |
| POST | `/api/v1/admin/roles` | bearer |
| PATCH | `/api/v1/admin/roles/{id}` | bearer |

## Admin · App users

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/admin/app-users` | bearer |
| GET | `/api/v1/admin/app-users/{id}` | bearer |
| PATCH | `/api/v1/admin/app-users/{id}/status` | bearer |

## Admin · Companies

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/admin/companies` | bearer |
| POST | `/api/v1/admin/companies` | bearer |
| DELETE | `/api/v1/admin/companies/{id}` | bearer |
| GET | `/api/v1/admin/companies/{id}` | bearer |
| PATCH | `/api/v1/admin/companies/{id}` | bearer |
| PUT | `/api/v1/admin/companies/{id}/billing-account` | bearer |
| POST | `/api/v1/admin/companies/{id}/verify` | bearer |

## Admin · Company employees

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/admin/companies/{companyId}/employees` | bearer |
| POST | `/api/v1/admin/companies/{companyId}/employees` | bearer |
| DELETE | `/api/v1/admin/company-employees/{id}` | bearer |
| PATCH | `/api/v1/admin/company-employees/{id}` | bearer |
| POST | `/api/v1/admin/company-employees/{id}/resend-invitation` | bearer |

## Admin · Restaurants

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/admin/restaurants` | bearer |
| POST | `/api/v1/admin/restaurants` | bearer |
| DELETE | `/api/v1/admin/restaurants/{id}` | bearer |
| GET | `/api/v1/admin/restaurants/{id}` | bearer |
| PATCH | `/api/v1/admin/restaurants/{id}` | bearer |
| PATCH | `/api/v1/admin/restaurants/{id}/status` | bearer |

## Admin · Restaurant branches

| Method | Path | Auth |
| --- | --- | --- |
| DELETE | `/api/v1/admin/branches/{id}` | bearer |
| GET | `/api/v1/admin/branches/{id}` | bearer |
| PATCH | `/api/v1/admin/branches/{id}` | bearer |
| PATCH | `/api/v1/admin/branches/{id}/status` | bearer |
| GET | `/api/v1/admin/restaurants/{restaurantId}/branches` | bearer |
| POST | `/api/v1/admin/restaurants/{restaurantId}/branches` | bearer |

## Admin · Restaurant staff

| Method | Path | Auth |
| --- | --- | --- |
| POST | `/api/v1/admin/branches/{branchId}/staff` | bearer |
| GET | `/api/v1/admin/restaurants/{restaurantId}/staff` | bearer |
| DELETE | `/api/v1/admin/staff/{id}` | bearer |
| GET | `/api/v1/admin/staff/{id}` | bearer |
| PATCH | `/api/v1/admin/staff/{id}` | bearer |

## Admin · Lunch menus

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/admin/branches/{branchId}/menus` | bearer |
| POST | `/api/v1/admin/branches/{branchId}/menus` | bearer |
| GET | `/api/v1/admin/menus` | bearer |
| DELETE | `/api/v1/admin/menus/{id}` | bearer |
| GET | `/api/v1/admin/menus/{id}` | bearer |
| PATCH | `/api/v1/admin/menus/{id}` | bearer |
| PATCH | `/api/v1/admin/menus/{id}/status` | bearer |

## Admin · Menu items

| Method | Path | Auth |
| --- | --- | --- |
| DELETE | `/api/v1/admin/menu-items/{id}` | bearer |
| PATCH | `/api/v1/admin/menu-items/{id}` | bearer |
| GET | `/api/v1/admin/menus/{menuId}/items` | bearer |
| POST | `/api/v1/admin/menus/{menuId}/items` | bearer |

## Admin · Subscription plans

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/admin/subscription-plans` | bearer |
| POST | `/api/v1/admin/subscription-plans` | bearer |
| DELETE | `/api/v1/admin/subscription-plans/{id}` | bearer |
| GET | `/api/v1/admin/subscription-plans/{id}` | bearer |
| PATCH | `/api/v1/admin/subscription-plans/{id}` | bearer |
| GET | `/api/v1/admin/subscription-plans/{id}/menus` | bearer |
| POST | `/api/v1/admin/subscription-plans/{id}/menus` | bearer |
| DELETE | `/api/v1/admin/subscription-plans/{id}/menus/{menuId}` | bearer |

## Admin · Promo codes

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/admin/promo-codes` | bearer |
| POST | `/api/v1/admin/promo-codes` | bearer |
| DELETE | `/api/v1/admin/promo-codes/{id}` | bearer |
| GET | `/api/v1/admin/promo-codes/{id}` | bearer |
| PATCH | `/api/v1/admin/promo-codes/{id}` | bearer |
| GET | `/api/v1/admin/promo-codes/{id}/usages` | bearer |

## Admin · Subscriptions

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/admin/subscriptions` | bearer |
| GET | `/api/v1/admin/subscriptions/{id}` | bearer |

## Admin · Payments

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/admin/payments` | bearer |
| GET | `/api/v1/admin/payments/{id}` | bearer |

## Admin · Redemptions

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/admin/redemptions` | bearer |
| GET | `/api/v1/admin/redemptions/statistics` | bearer |
| GET | `/api/v1/admin/redemptions/{id}` | bearer |
| POST | `/api/v1/admin/redemptions/{id}/cancel` | bearer |

## Admin · Settlements

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/admin/settlements` | bearer |
| POST | `/api/v1/admin/settlements/generate` | bearer |
| GET | `/api/v1/admin/settlements/{id}` | bearer |
| PATCH | `/api/v1/admin/settlements/{id}/status` | bearer |

## Admin · Reports

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/admin/reports/dashboard` | bearer |
| GET | `/api/v1/admin/reports/overview` | bearer |
| GET | `/api/v1/admin/reports/settlements` | bearer |

## Admin · Notifications

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/admin/notifications` | bearer |

## Admin · Audit logs

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/admin/audit-logs` | bearer |
| GET | `/api/v1/admin/audit-logs/{id}` | bearer |

## Partner · Staff

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/api/v1/partner/staff` | bearer |
| GET | `/api/v1/partner/staff/{id}` | bearer |
