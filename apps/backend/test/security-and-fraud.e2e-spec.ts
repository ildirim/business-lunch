/**
 * Integration, security and QR-fraud acceptance checks that complement the feature suites:
 * object-level authorization (IDOR), role boundaries, QR state consistency and failure recovery,
 * geofence edge cases, B2B allocation and input hardening.
 */
import { randomUUID } from 'node:crypto';
import { activateSubscription, adminToken, BRANCH_ORIGIN, createCatalog, createStaff, createUser, locationAt, PASSWORD, type CatalogFixture, type StaffFixture, type UserFixture } from './support/fixtures.js';
import { API, createTestApp, uid, type TestContext } from './support/test-app.js';

describe('Security and fraud acceptance', () => {
  let ctx: TestContext;

  beforeAll(async () => {
    ctx = await createTestApp();
  });
  afterAll(async () => {
    await ctx?.close();
  });

  const bearer = (token: string) => ({ Authorization: `Bearer ${token}` });
  const userHeaders = (u: UserFixture) => ({ ...bearer(u.token), 'X-Device-Id': u.deviceId, 'X-Device-Secret': u.deviceSecret });
  const staffHeaders = (s: StaffFixture) => ({ ...bearer(s.token), 'X-Device-Id': s.deviceId });

  type Point = { latitude: number; longitude: number };

  interface Scenario {
    catalog: CatalogFixture;
    user: UserFixture;
    staff: StaffFixture;
    subscriptionId: string;
    origin: Point;
  }

  /** Branch coordinates by branch id (updated when a test moves a branch). */
  const origins = new Map<string, Point>();

  async function scenario(options: Parameters<typeof createCatalog>[1] = {}): Promise<Scenario> {
    ctx.clock.set('2028-03-01T10:00:00.000Z');
    const origin = { latitude: Number((41.2 + Math.random() / 10).toFixed(6)), longitude: 29.1 };
    const catalog = await createCatalog(ctx, { origin, ...options });
    origins.set(catalog.branchId, origin);
    const user = await createUser(ctx);
    const subscriptionId = await activateSubscription(ctx, user.id, catalog.planId);
    const staff = await createStaff(ctx, catalog.restaurantId, [catalog.branchId]);
    return { catalog, user, staff, subscriptionId, origin };
  }

  const generate = (s: Pick<Scenario, 'user' | 'catalog'>, meters = 30, extra: Record<string, unknown> = {}, menuId?: string) =>
    ctx
      .http()
      .post(`${API}/qr/generate`)
      .set(userHeaders(s.user))
      .send({ branchId: s.catalog.branchId, lunchMenuId: menuId ?? s.catalog.standardMenuId, location: { ...locationAt(ctx, meters, origins.get(s.catalog.branchId)), ...extra } });

  const scan = (staff: StaffFixture, qrPayload: string, branchId: string) =>
    ctx.http().post(`${API}/partner/qr/scan`).set(staffHeaders(staff)).send({ qrPayload, branchId, scannerLocation: locationAt(ctx, 5, origins.get(branchId)) });

  const confirm = (staff: StaffFixture, verificationId: string) => ctx.http().post(`${API}/partner/qr/confirm`).set(staffHeaders(staff)).send({ verificationId });

  describe('object-level authorization (IDOR)', () => {
    it('keeps every user inside their own subscriptions, payments, redemptions and notifications', async () => {
      const s = await scenario({ limits: { daily: null } });
      const other = await createUser(ctx);
      const qr = (await generate(s).expect(201)).body.data;
      const scanned = (await scan(s.staff, qr.qrPayload, s.catalog.branchId).expect(200)).body.data;
      await confirm(s.staff, scanned.verificationId).expect(200);

      const purchase = (await ctx.http().post(`${API}/subscriptions/purchase`).set(bearer(other.token)).send({ planId: s.catalog.planId }).expect(201)).body.data;
      // The owner can read the payment; nobody else can, not even with a valid token.
      await ctx.http().get(`${API}/payments/${purchase.payment.id}`).set(bearer(other.token)).expect(200);
      expect((await ctx.http().get(`${API}/payments/${purchase.payment.id}`).set(bearer(s.user.token)).expect(404)).body.error.code).toMatch(/NOT_FOUND/);
      await ctx.http().post(`${API}/payments/${purchase.payment.id}/sandbox/complete`).set(bearer(s.user.token)).send({ outcome: 'succeeded' }).expect(404);

      // Lists are scoped to the caller.
      expect((await ctx.http().get(`${API}/users/me/redemptions`).set(bearer(other.token)).expect(200)).body.data.total).toBe(0);
      const history = (await ctx.http().get(`${API}/subscriptions/history`).set(bearer(other.token)).expect(200)).body.data.items;
      expect(history.map((h: { id: string }) => h.id)).not.toContain(s.subscriptionId);
      const mine = (await ctx.http().get(`${API}/subscriptions/me`).set(bearer(other.token)).expect(200)).body.data;
      expect(mine.active).toBeNull();

      // Another user's notification cannot be touched.
      const note = await ctx.prisma.notification.findFirstOrThrow({ where: { recipientId: s.user.id, template: 'LUNCH_REDEEMED' } });
      await ctx.http().patch(`${API}/notifications/${note.id}/read`).set(bearer(other.token)).expect(404);
      expect((await ctx.prisma.notification.findUniqueOrThrow({ where: { id: note.id } })).readAt).toBeNull();

      // A QR status is only visible to its owner.
      await ctx.http().get(`${API}/qr/status/${qr.tokenId}`).set(bearer(other.token)).expect(404);
      // Unknown or malformed ids never leak (validation or 404).
      await ctx.http().get(`${API}/payments/not-a-uuid`).set(bearer(other.token)).expect(400);
    });

    it('keeps staff inside their restaurant and branches', async () => {
      const a = await scenario();
      const b = await scenario();
      const qr = (await generate(a).expect(201)).body.data;
      const scanned = (await scan(a.staff, qr.qrPayload, a.catalog.branchId).expect(200)).body.data;
      const done = (await confirm(a.staff, scanned.verificationId).expect(200)).body.data.redemption;

      await ctx.http().get(`${API}/partner/redemptions/${done.id}`).set(staffHeaders(b.staff)).expect(404);
      await ctx.http().get(`${API}/partner/branches/${a.catalog.branchId}`).set(staffHeaders(b.staff)).expect(404);
      await ctx.http().get(`${API}/partner/branches/${a.catalog.branchId}/menus`).set(staffHeaders(b.staff)).expect(404);
      await ctx.http().get(`${API}/partner/redemptions`).query({ branchId: a.catalog.branchId }).set(staffHeaders(b.staff)).expect(404);
      await ctx.http().get(`${API}/partner/statistics`).query({ branchId: a.catalog.branchId }).set(staffHeaders(b.staff)).expect(403);
      await ctx.http().get(`${API}/partner/qr/activity`).query({ branchId: a.catalog.branchId }).set(staffHeaders(b.staff)).expect(404);
      const list = (await ctx.http().get(`${API}/partner/redemptions`).set(staffHeaders(b.staff)).expect(200)).body.data;
      expect(list.items.map((r: { id: string }) => r.id)).not.toContain(done.id);
      // Staff tokens never open admin or user APIs.
      await ctx.http().get(`${API}/admin/redemptions`).set(staffHeaders(b.staff)).expect(403);
      await ctx.http().get(`${API}/users/me`).set(staffHeaders(b.staff)).expect(403);
    });
  });

  describe('administrator roles', () => {
    it('regular ADMINs cannot perform SUPER_ADMIN-only operations', async () => {
      const superAdmin = await adminToken(ctx, 'SUPER_ADMIN');
      const admin = await adminToken(ctx, 'ADMIN');
      const support = await adminToken(ctx, 'SUPPORT');
      const adminRole = await ctx.prisma.role.findUniqueOrThrow({ where: { code: 'ADMIN' } });
      const superRole = await ctx.prisma.role.findUniqueOrThrow({ where: { code: 'SUPER_ADMIN' } });
      const newAdmin = { email: `new-${uid()}@example.test`, fullName: 'New Admin', password: PASSWORD, roleIds: [superRole.id] };

      // Creating administrators, changing roles and deleting admins need SUPER_ADMIN permissions.
      expect((await ctx.http().post(`${API}/admin/users`).set(bearer(admin.token)).send(newAdmin).expect(403)).body.error.code).toBe('MISSING_PERMISSION');
      await ctx.http().patch(`${API}/admin/users/${admin.id}`).set(bearer(admin.token)).send({ roleIds: [superRole.id] }).expect(403);
      await ctx.http().delete(`${API}/admin/users/${superAdmin.id}`).set(bearer(admin.token)).expect(403);
      await ctx.http().post(`${API}/admin/roles`).set(bearer(admin.token)).send({ code: 'ESCALATE', name: 'x', permissions: ['admin-users:write'] }).expect(403);
      await ctx.http().patch(`${API}/admin/roles/${adminRole.id}`).set(bearer(admin.token)).send({ permissions: ['admin-users:write'] }).expect(403);
      // ADMIN still runs the platform; SUPPORT is read-only.
      await ctx.http().get(`${API}/admin/users`).set(bearer(admin.token)).expect(200);
      await ctx.http().post(`${API}/admin/restaurants`).set(bearer(admin.token)).send({ name: `R ${uid()}` }).expect(201);
      await ctx.http().post(`${API}/admin/restaurants`).set(bearer(support.token)).send({ name: `R ${uid()}` }).expect(403);
      // SUPER_ADMIN can.
      await ctx.http().post(`${API}/admin/users`).set(bearer(superAdmin.token)).send({ ...newAdmin, roleIds: [adminRole.id] }).expect(201);
    });
  });

  describe('QR state, consistency and failure recovery', () => {
    it('rejects a code whose subscription expired after it was generated', async () => {
      const s = await scenario();
      const qr = (await generate(s).expect(201)).body.data;
      const now = ctx.clock.now().getTime();
      await ctx.prisma.userSubscription.update({ where: { id: s.subscriptionId }, data: { startsAt: new Date(now - 31 * 86_400_000), endsAt: new Date(now - 1000) } });
      expect((await scan(s.staff, qr.qrPayload, s.catalog.branchId).expect(422)).body.error.code).toBe('SUBSCRIPTION_NOT_ACTIVE');
      expect(await ctx.prisma.lunchRedemption.count({ where: { qrTokenId: qr.tokenId } })).toBe(0);
    });

    it('re-checks plan eligibility at scan and confirmation time', async () => {
      const s = await scenario();
      const qr = (await generate(s).expect(201)).body.data;
      const scanned = (await scan(s.staff, qr.qrPayload, s.catalog.branchId).expect(200)).body.data;
      // The menu is taken out of the plan between verification and confirmation.
      await ctx.prisma.subscriptionPlanMenu.deleteMany({ where: { subscriptionPlanId: s.catalog.planId, lunchMenuId: s.catalog.standardMenuId } });
      expect((await confirm(s.staff, scanned.verificationId).expect(403)).body.error.code).toBe('MENU_NOT_IN_PLAN');
      expect(await ctx.prisma.lunchRedemption.count({ where: { qrTokenId: qr.tokenId } })).toBe(0);
    });

    it('leaves no partial redemption when the confirmation transaction fails, and keeps Redis and PostgreSQL consistent', async () => {
      const s = await scenario({ limits: { daily: 1 } });
      // Code 1 is verified but not yet confirmed…
      const first = (await generate(s).expect(201)).body.data;
      const held = (await scan(s.staff, first.qrPayload, s.catalog.branchId).expect(200)).body.data;
      // …meanwhile code 2 uses today's only lunch.
      const second = (await generate(s).expect(201)).body.data;
      const scanned2 = (await scan(s.staff, second.qrPayload, s.catalog.branchId).expect(200)).body.data;
      await confirm(s.staff, scanned2.verificationId).expect(200);

      // Confirming code 1 re-checks the limit inside the transaction and rolls back completely.
      expect((await confirm(s.staff, held.verificationId).expect(422)).body.error.code).toBe('DAILY_LIMIT_REACHED');
      expect(await ctx.prisma.lunchRedemption.count({ where: { qrTokenId: first.tokenId } })).toBe(0);
      expect(await ctx.prisma.lunchRedemption.count({ where: { subscriptionId: s.subscriptionId } })).toBe(1);
      expect((await ctx.prisma.qrToken.findUniqueOrThrow({ where: { id: first.tokenId } })).status).toBe('REVOKED');
      const live = JSON.parse((await ctx.redis.client.get(`qr:token:${first.tokenId}`)) ?? '{}');
      expect(live.status).toBe('FAILED');
      // The failed code can never be redeemed afterwards.
      expect((await confirm(s.staff, held.verificationId).expect(409)).body.error.code).toBe('QR_FAILED');
      expect((await scan(s.staff, first.qrPayload, s.catalog.branchId).expect(409)).body.error.code).toBe('QR_FAILED');

      // Redeemed code: Redis and PostgreSQL agree.
      const redeemed = await ctx.prisma.qrToken.findUniqueOrThrow({ where: { id: second.tokenId }, include: { redemption: true } });
      const redisState = JSON.parse((await ctx.redis.client.get(`qr:token:${second.tokenId}`)) ?? '{}');
      expect(redeemed.status).toBe('REDEEMED');
      expect(redisState).toMatchObject({ status: 'REDEEMED', redemptionId: redeemed.redemption!.id });
    });

    it('still refuses a redeemed code after its Redis state has expired', async () => {
      const s = await scenario({ limits: { daily: null } });
      const qr = (await generate(s).expect(201)).body.data;
      const scanned = (await scan(s.staff, qr.qrPayload, s.catalog.branchId).expect(200)).body.data;
      await confirm(s.staff, scanned.verificationId).expect(200);
      await ctx.redis.client.del(`qr:token:${qr.tokenId}`);
      // Within the 30 s the signature is still valid; the database says it was used.
      expect((await scan(s.staff, qr.qrPayload, s.catalog.branchId).expect(409)).body.error.code).toBe('QR_ALREADY_USED');
      const status = (await ctx.http().get(`${API}/qr/status/${qr.tokenId}`).set(bearer(s.user.token)).expect(200)).body.data;
      expect(status.status).toBe('REDEEMED');

      // An unredeemed code whose state is gone is treated as expired, never as valid.
      const unused = (await generate(s).expect(201)).body.data;
      await ctx.redis.client.del(`qr:token:${unused.tokenId}`);
      expect((await scan(s.staff, unused.qrPayload, s.catalog.branchId).expect(410)).body.error.code).toBe('QR_EXPIRED');
    });

    it('cannot be redeemed by another user presenting it or by another restaurant', async () => {
      const s = await scenario();
      const foreign = await scenario();
      const qr = (await generate(s).expect(201)).body.data;
      // Foreign staff scanning at their own branch: the code belongs to another branch.
      expect((await scan(foreign.staff, qr.qrPayload, foreign.catalog.branchId).expect(422)).body.error.code).toBe('QR_BRANCH_MISMATCH');
      // Foreign staff naming the code's branch: not their branch.
      expect((await scan(foreign.staff, qr.qrPayload, s.catalog.branchId).expect(403)).body.error.code).toBe('BRANCH_NOT_AUTHORIZED');
      // The code is bound to the user's subscription, so whoever shows it, it redeems the owner's
      // lunch at most once; it cannot be generated with another user's device secret.
      const other = await createUser(ctx);
      await ctx.http().post(`${API}/qr/generate`).set({ ...bearer(other.token), 'X-Device-Id': s.user.deviceId, 'X-Device-Secret': s.user.deviceSecret }).send({}).expect(400);
    });
  });

  describe('geofence edge cases (server-side haversine)', () => {
    it('accepts 199 m and rejects 201 m', async () => {
      const s = await scenario({ limits: { daily: null } });
      const inside = await generate(s, 199);
      expect(inside.status, JSON.stringify(inside.body)).toBe(201);
      expect(inside.body.data.distanceMeters).toBeCloseTo(199, 0);
      ctx.clock.advance(60_000);
      const res = await generate(s, 201).expect(422);
      expect(res.body.error).toMatchObject({ code: 'LOCATION_OUT_OF_RANGE', details: { maxDistanceMeters: 200 } });
      expect(res.body.error.details.distanceMeters).toBeGreaterThan(200);
    });

    it('rejects missing and invalid coordinates, poor accuracy and stale fixes', async () => {
      const s = await scenario();
      const send = (location: unknown) =>
        ctx.http().post(`${API}/qr/generate`).set(userHeaders(s.user)).send({ branchId: s.catalog.branchId, lunchMenuId: s.catalog.standardMenuId, location });
      expect((await send(undefined).expect(400)).body.error.code).toBe('VALIDATION_FAILED');
      expect((await send({ latitude: 41.2, accuracyMeters: 10, capturedAt: ctx.clock.now().toISOString() }).expect(400)).body.error.code).toBe('VALIDATION_FAILED');
      expect((await send({ latitude: 91, longitude: 29, accuracyMeters: 10, capturedAt: ctx.clock.now().toISOString() }).expect(400)).body.error.code).toBe('VALIDATION_FAILED');
      expect((await send({ latitude: 'x', longitude: 29, accuracyMeters: 10, capturedAt: ctx.clock.now().toISOString() }).expect(400)).body.error.code).toBe('VALIDATION_FAILED');
      expect((await generate(s, 20, { accuracyMeters: 450 }).expect(422)).body.error.code).toBe('LOCATION_ACCURACY_TOO_LOW');
      expect((await generate(s, 20, { accuracyMeters: 0 }).expect(422)).body.error.code).toBe('LOCATION_ACCURACY_INVALID');
      expect((await generate(s, 20, { capturedAt: new Date(ctx.clock.now().getTime() - 10 * 60_000).toISOString() }).expect(422)).body.error.code).toBe('LOCATION_STALE');
      expect((await generate(s, 20, { capturedAt: new Date(ctx.clock.now().getTime() + 10 * 60_000).toISOString() }).expect(422)).body.error.code).toBe('LOCATION_TIMESTAMP_IN_FUTURE');
    });

    it('measures against the branch coordinates as they are now', async () => {
      const s = await scenario({ limits: { daily: null } });
      const before = s.origin;
      const admin = await adminToken(ctx, 'ADMIN');
      // The admin moves the branch ~1 km east.
      const moved = { latitude: before.latitude, longitude: Number((before.longitude + 0.012).toFixed(6)) };
      const patch = await ctx.http().patch(`${API}/admin/branches/${s.catalog.branchId}`).set(bearer(admin.token)).send(moved);
      expect(patch.status, JSON.stringify(patch.body)).toBe(200);
      origins.set(s.catalog.branchId, moved);
      ctx.clock.advance(30 * 60_000);
      // Standing at the old position is now out of range…
      const old = await ctx.http().post(`${API}/qr/generate`).set(userHeaders(s.user)).send({ branchId: s.catalog.branchId, lunchMenuId: s.catalog.standardMenuId, location: locationAt(ctx, 0, before) }).expect(422);
      expect(old.body.error.code).toBe('LOCATION_OUT_OF_RANGE');
      // …and the new position is accepted, for the customer and the scanner alike.
      ctx.clock.advance(30 * 60_000);
      const qr = (await generate(s, 20).expect(201)).body.data;
      await scan(s.staff, qr.qrPayload, s.catalog.branchId).expect(200);
    });
  });

  describe('B2B allocation (Scenario F complement)', () => {
    it('employee pays 100%: allocations always add up to the total', async () => {
      const superAdmin = await adminToken(ctx);
      const { planId } = await createCatalog(ctx);
      const company = (
        await ctx.http().post(`${API}/admin/companies`).set(bearer(superAdmin.token)).send({ legalName: `Co ${uid()}`, displayName: 'Co', taxId: `T-${uid()}`, contactEmail: 'hr@co.test', defaultAllocationType: 'USER_PAYS_100' }).expect(201)
      ).body.data;
      await ctx.http().post(`${API}/admin/companies/${company.id}/verify`).set(bearer(superAdmin.token)).expect(200);
      const email = `emp-${uid()}@co.test`;
      await ctx.http().post(`${API}/admin/companies/${company.id}/employees`).set(bearer(superAdmin.token)).send({ email }).expect(201);
      const code = /invitation code ([A-Z0-9]{10})/.exec(ctx.delivery.lastTo(email)?.body ?? '')?.[1];
      // A wrong code and a code for another email are both rejected.
      await ctx.http().post(`${API}/auth/register`).send({ fullName: 'Emp', email, phone: `+9058${Math.floor(10_000_000 + Math.random() * 89_999_999)}`, password: PASSWORD, invitationCode: 'ZZZZZZZZZZ' }).expect(422);
      await ctx.http().post(`${API}/auth/register`).send({ fullName: 'Emp', email: `x-${email}`, phone: `+9058${Math.floor(10_000_000 + Math.random() * 89_999_999)}`, password: PASSWORD, invitationCode: code }).expect(422);
      const reg = (await ctx.http().post(`${API}/auth/register`).send({ fullName: 'Emp', email, phone: `+9058${Math.floor(10_000_000 + Math.random() * 89_999_999)}`, password: PASSWORD, invitationCode: code }).expect(201)).body.data;
      expect(reg.user).toMatchObject({ accountType: 'B2B', company: { id: company.id } });

      const { subscription, payment } = (await ctx.http().post(`${API}/subscriptions/purchase`).set(bearer(reg.tokens.accessToken)).send({ planId }).expect(201)).body.data;
      expect(subscription).toMatchObject({ allocationType: 'USER_PAYS_100', totalPrice: '100', userContribution: '100', companyContribution: '0' });
      expect(payment.amount).toBe('100');
      const allocations = await ctx.prisma.paymentAllocation.findMany({ where: { subscriptionId: subscription.id } });
      expect(allocations.reduce((sum: number, a: { amount: unknown }) => sum + Number(a.amount), 0)).toBe(Number(subscription.totalPrice));
      expect(allocations.filter((a) => a.payerType === 'COMPANY').every((a) => Number(a.amount) === 0)).toBe(true);
    });
  });

  describe('input hardening', () => {
    it('treats SQL metacharacters as data and rejects unknown fields and oversized bodies', async () => {
      const admin = await adminToken(ctx, 'ADMIN');
      const injection = "x' OR 1=1; DROP TABLE restaurants; --";
      expect((await ctx.http().get(`${API}/admin/restaurants`).query({ search: injection }).set(bearer(admin.token)).expect(200)).body.data.total).toBe(0);
      expect((await ctx.http().get(`${API}/restaurants`).query({ search: injection, latitude: BRANCH_ORIGIN.latitude, longitude: BRANCH_ORIGIN.longitude }).set(bearer((await createUser(ctx, { bindDevice: false })).token)).expect(200)).body.data.total).toBe(0);
      expect(await ctx.prisma.restaurant.count()).toBeGreaterThan(0);

      // Stored markup is returned as inert JSON text (the clients render it as text, never HTML).
      const xss = '<img src=x onerror=alert(1)>';
      const created = (await ctx.http().post(`${API}/admin/restaurants`).set(bearer(admin.token)).send({ name: `XSS ${uid()}`, description: xss }).expect(201)).body.data;
      expect(created.description).toBe(xss);

      expect((await ctx.http().post(`${API}/admin/restaurants`).set(bearer(admin.token)).send({ name: 'Extra', isAdmin: true }).expect(400)).body.error.code).toBe('VALIDATION_FAILED');
      await ctx.http().post(`${API}/auth/login`).send({ login: 'a@b.c', password: 'x'.repeat(2 * 1024 * 1024) }).expect(413);
      // Non-UUID path parameters never reach the database.
      await ctx.http().get(`${API}/admin/restaurants/${encodeURIComponent("1' OR '1'='1")}`).set(bearer(admin.token)).expect(400);
      await ctx.http().get(`${API}/admin/restaurants/${randomUUID()}`).set(bearer(admin.token)).expect(404);
    });
  });
});
