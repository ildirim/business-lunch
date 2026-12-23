#!/usr/bin/env node
// Walks one lunch through a running system over HTTP: restaurant, plan, subscriber, QR code, scan.
// It creates demo records and cannot remove them, so it only runs with --yes.
// Usage: ADMIN_EMAIL=... ADMIN_PASSWORD=... node scripts/smoke-test.mjs --yes [http://localhost:8080]
import assert from 'node:assert/strict';
import { randomBytes, randomUUID } from 'node:crypto';

const args = process.argv.slice(2);
const origin = args.find((arg) => arg.startsWith('http')) ?? 'http://localhost:8080';
const { ADMIN_EMAIL, ADMIN_PASSWORD } = process.env;
if (!args.includes('--yes') || !ADMIN_EMAIL || !ADMIN_PASSWORD) {
  console.error('This creates demo records. Set ADMIN_EMAIL and ADMIN_PASSWORD and pass --yes.');
  process.exit(2);
}

const run = randomBytes(4).toString('hex');
const password = randomBytes(12).toString('hex');

async function call(method, path, token, body) {
  const response = await fetch(`${origin}/api/v1${path}`, {
    method,
    headers: {
      ...(body && { 'content-type': 'application/json' }),
      ...(token && { authorization: `Bearer ${token}` }),
    },
    body: body && JSON.stringify(body),
  });
  const json = await response.json();
  return { status: response.status, data: json.data, error: json.error };
}
async function must(method, path, token, body) {
  const { status, data, error } = await call(method, path, token, body);
  assert.ok(status < 300, `${method} ${path}: ${status} ${JSON.stringify(error)}`);
  return data;
}
const step = (text) => console.log(`ok  ${text}`);

const ready = await fetch(`${origin}/health/ready`);
assert.equal(ready.status, 200);
step('PostgreSQL and Redis are reachable');

const login = { email: ADMIN_EMAIL, password: ADMIN_PASSWORD };
const { accessToken: admin } = await must('POST', '/auth/admin/login', null, login);
step('administrator signs in');

const restaurant = await must('POST', '/admin/restaurants', admin, {
  name: `Demo Bistro ${run}`,
  legalName: 'Demo Bistro LLC',
  taxId: `DEMO-${run}`,
});
const branch = await must('POST', `/admin/restaurants/${restaurant.id}/branches`, admin, {
  name: 'Centre',
  address: '1 Main Street',
  city: 'Demo City',
  latitude: 40.4093,
  longitude: 49.8671,
});
const menu = await must('POST', `/admin/branches/${branch.id}/menus`, admin, {
  name: 'Daily lunch',
  payoutMinor: 850,
  currency: 'USD',
  availableDays: [1, 2, 3, 4, 5, 6, 7],
  availableFrom: '00:00',
  availableUntil: '23:59',
});
await must('PUT', `/admin/menus/${menu.id}/items`, admin, {
  items: [{ name: 'Lentil soup' }, { name: 'Grilled chicken' }],
});
const plan = await must('POST', '/admin/plans', admin, {
  code: `DEMO_${run.toUpperCase()}`,
  name: `Demo plan ${run}`,
  tier: 1,
  durationMonths: 1,
  priceMinor: 9900,
  currency: 'USD',
});
await must('PUT', `/admin/plans/${plan.id}/menus/${menu.id}`, admin, {});
step('restaurant, branch, menu and plan are set up');

const staffEmail = `cashier-${run}@example.com`;
await must('POST', `/admin/restaurants/${restaurant.id}/staff`, admin, {
  email: staffEmail,
  password,
  fullName: 'Demo Cashier',
  role: 'CASHIER',
  branchId: branch.id,
});
const { accessToken: staff } = await must('POST', '/auth/partner/login', null, {
  email: staffEmail,
  password,
});
step('cashier signs in');

const { accessToken: user } = await must('POST', '/auth/user/register', null, {
  email: `user-${run}@example.com`,
  password,
  fullName: 'Demo User',
  deviceId: randomUUID(),
});
const me = await must('GET', '/auth/me', user);
await must('POST', '/admin/subscriptions', admin, {
  userId: me.id,
  planId: plan.id,
  paymentReference: `SMOKE-${run}`,
});
step('user registers and gets a subscription');

const qr = await must('POST', '/user/qr-tokens', user, { menuId: menu.id });
const lunch = await must('POST', '/partner/redemptions', staff, { token: qr.token });
assert.equal(lunch.menu.name, 'Daily lunch');
step('cashier scans the code and serves the lunch');

const again = await call('POST', '/partner/redemptions', staff, { token: qr.token });
assert.equal(again.error?.code, 'QR_ALREADY_USED');
const limit = await call('POST', '/user/qr-tokens', user, { menuId: menu.id });
assert.equal(limit.error?.code, 'DAILY_LIMIT_REACHED');
step('a second lunch is refused');

const audit = await must('GET', `/admin/audit-logs?entityId=${lunch.id}`, admin);
assert.equal(audit[0]?.action, 'lunch.redeemed');
step('the redemption is in the audit log');
console.log('Everything works.');
