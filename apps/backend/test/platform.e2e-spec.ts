import { randomUUID } from 'node:crypto';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { setupApp } from '../src/app.setup';
import { BusinessClock, toDbDate } from '../src/common/business-clock';
import { PrismaService } from '../src/infrastructure/prisma/prisma.module';
import { RedisService } from '../src/infrastructure/redis/redis.module';
import { AdminUsersService } from '../src/modules/admin-users/admin-users.service';

const PASSWORD = 'correct horse battery';
// Redis outlives a run and remembers failed logins by address, so every run has its own addresses.
const DOMAIN = `${randomUUID()}.example.com`;
const ADMIN = { email: `root@${DOMAIN}`, password: PASSWORD };
const EVERY_DAY = [1, 2, 3, 4, 5, 6, 7];

type Method = 'get' | 'post' | 'put' | 'patch' | 'delete';

describe('Business Lunch API', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let admin: string;
  let serial = 0;

  const call = (method: Method, path: string, token?: string, body?: object) => {
    const req = request(app.getHttpServer())[method](`/api/v1${path}`);
    if (token) void req.set('authorization', `Bearer ${token}`);
    return body ? req.send(body) : req;
  };
  /** Calls as administrator and returns the data. */
  const manage = async (method: Method, path: string, body?: object, status?: number) => {
    const res = await call(method, path, admin, body);
    expect({ path, status: res.status, error: res.body.error }).toEqual({
      path,
      status: status ?? (method === 'post' ? 201 : 200),
      error: undefined,
    });
    return res.body.data;
  };

  const createUser = async (extra: object = {}) => {
    const email = `user${++serial}@${DOMAIN}`;
    const deviceId = randomUUID();
    const res = await call('post', '/auth/user/register', undefined, {
      email,
      password: PASSWORD,
      fullName: 'Test User',
      deviceId,
      ...extra,
    });
    expect(res.status).toBe(201);
    const { accessToken: token, refreshToken } = res.body.data;
    const me = await call('get', '/auth/me', token);
    return { id: me.body.data.id as string, email, deviceId, token, refreshToken };
  };

  const createMenu = async (branchId: string, extra: object = {}) =>
    manage('post', `/admin/branches/${branchId}/menus`, {
      name: 'Daily lunch',
      payoutMinor: 850,
      currency: 'USD',
      availableDays: EVERY_DAY,
      availableFrom: '00:00',
      availableUntil: '23:59',
      ...extra,
    });

  const createPlan = async (extra: object = {}) =>
    manage('post', '/admin/plans', {
      code: `PLAN_${++serial}`,
      name: 'Basic',
      tier: 1,
      durationMonths: 1,
      priceMinor: 9901,
      currency: 'USD',
      ...extra,
    });

  /** A restaurant with one branch, one menu, a plan that includes it, and a signed-in cashier. */
  const createPartner = async (planExtra: object = {}) => {
    const restaurant = await manage('post', '/admin/restaurants', {
      name: 'Bistro',
      legalName: 'Bistro LLC',
      taxId: `TAX-${++serial}`,
    });
    const branch = await manage('post', `/admin/restaurants/${restaurant.id}/branches`, {
      name: 'Centre',
      address: '1 Main St',
      city: 'Town',
      latitude: 40.4093,
      longitude: 49.8671,
    });
    const menu = await createMenu(branch.id);
    const plan = await createPlan(planExtra);
    await manage('put', `/admin/plans/${plan.id}/menus/${menu.id}`, {});
    return { restaurant, branch, menu, plan, staff: await createStaff(restaurant.id, branch.id) };
  };

  const createStaff = async (restaurantId: string, branchId?: string) => {
    const email = `staff${++serial}@${DOMAIN}`;
    await manage('post', `/admin/restaurants/${restaurantId}/staff`, {
      email,
      password: PASSWORD,
      fullName: 'Staff Member',
      role: branchId ? 'CASHIER' : 'MANAGER',
      branchId,
    });
    const res = await call('post', '/auth/partner/login', undefined, { email, password: PASSWORD });
    expect(res.status).toBe(200);
    return res.body.data.accessToken as string;
  };

  const subscribe = (userId: string, planId: string, extra: object = {}) =>
    manage('post', '/admin/subscriptions', {
      userId,
      planId,
      paymentReference: 'RCPT-1',
      ...extra,
    });

  const issueQr = async (token: string, menuId: string) => {
    const res = await call('post', '/user/qr-tokens', token, { menuId });
    expect(res.body.error).toBeUndefined();
    return res.body.data.token as string;
  };
  const redeem = (staff: string, token: string) =>
    call('post', '/partner/redemptions', staff, { token });

  beforeAll(async () => {
    const module = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = module.createNestApplication<NestExpressApplication>({ bodyParser: false });
    setupApp(app);
    await app.init();
    prisma = app.get(PrismaService);
    expect(await app.get(AdminUsersService).bootstrap(ADMIN)).toBe('created');
    expect(await app.get(AdminUsersService).bootstrap(ADMIN)).toBe('kept');
    const res = await call('post', '/auth/admin/login', undefined, ADMIN);
    admin = res.body.data.accessToken;
  });
  afterAll(() => app.close());

  describe('platform', () => {
    it('reports liveness and readiness', async () => {
      const live = await request(app.getHttpServer()).get('/health/live');
      expect(live.body).toEqual({ status: 'ok' });
      const ready = await request(app.getHttpServer()).get('/health/ready');
      expect(ready.status).toBe(200);
      expect(ready.body.info).toEqual({ database: { status: 'up' }, redis: { status: 'up' } });
    });

    it('is not ready, but alive, when a dependency is down', async () => {
      const ping = jest.spyOn(app.get(RedisService).client, 'ping').mockRejectedValue(new Error());
      const ready = await request(app.getHttpServer()).get('/health/ready');
      ping.mockRestore();
      expect(ready.status).toBe(503);
      expect(ready.body.error.details.error.redis.status).toBe('down');
      expect((await request(app.getHttpServer()).get('/health/live')).status).toBe(200);
    });

    it('publishes the OpenAPI document with request schemas', async () => {
      const { body } = await request(app.getHttpServer()).get('/docs/openapi.json');
      expect(Object.keys(body.paths).length).toBeGreaterThan(40);
      expect(body.paths['/api/v1/partner/redemptions'].post).toBeDefined();
    });

    it('uses one envelope for success and failure', async () => {
      const ok = await call('get', '/admin/plans?x=1', admin).set('x-request-id', 'trace-12345');
      expect(ok.body).toMatchObject({ success: true, data: [], requestId: 'trace-12345' });
      expect(ok.headers['x-request-id']).toBe('trace-12345');
      const missing = await call('get', '/nowhere');
      expect(missing.status).toBe(404);
      expect(missing.body).toMatchObject({ success: false, error: { code: 'NOT_FOUND' } });
    });

    it('lists invalid and unknown fields', async () => {
      const res = await call('post', '/admin/restaurants', admin, { name: 'x', hack: 1 });
      expect(res.status).toBe(400);
      expect(res.body.error.code).toBe('VALIDATION_FAILED');
      expect((res.body.error.details as { field: string }[]).map((d) => d.field)).toEqual(
        expect.arrayContaining(['name', 'legalName', 'taxId', 'hack']),
      );
    });

    it('answers bad references and nulls with 4xx, not 500', async () => {
      const orphan = await call('post', `/admin/restaurants/${randomUUID()}/branches`, admin, {
        name: 'Nowhere',
        address: '1 Main St',
        city: 'Town',
        latitude: 1,
        longitude: 1,
      });
      expect(orphan.status).toBe(422);
      const plan = await createPlan();
      const nulled = await call('patch', `/admin/plans/${plan.id}`, admin, { name: null });
      expect(nulled.status).toBe(400);
      const ghost = await call('patch', `/admin/plans/${randomUUID()}`, admin, { name: 'Ghost' });
      expect(ghost.status).toBe(404);
    });
  });

  describe('authentication', () => {
    it('gives the same answer for a wrong password and an unknown account', async () => {
      const { email } = await createUser();
      const attempt = (address: string) =>
        call('post', '/auth/user/login', undefined, {
          email: address,
          password: 'wrong password',
          deviceId: randomUUID(),
        });
      const known = await attempt(email);
      const unknown = await attempt(`nobody@${DOMAIN}`);
      expect(known.status).toBe(401);
      expect(known.body.error).toEqual(unknown.body.error);
    });

    it('locks an account after repeated failures', async () => {
      const { email, deviceId } = await createUser();
      const attempt = (password: string) =>
        call('post', '/auth/user/login', undefined, { email, password, deviceId });
      for (let i = 0; i < 10; i++) expect((await attempt('wrong password')).status).toBe(401);
      const locked = await attempt(PASSWORD);
      expect(locked.status).toBe(429);
      expect(locked.body.error.code).toBe('TOO_MANY_LOGIN_ATTEMPTS');
    });

    it('keeps the administrator refresh token in an HttpOnly cookie', async () => {
      const agent = request.agent(app.getHttpServer());
      const login = await agent.post('/api/v1/auth/admin/login').send(ADMIN);
      expect(login.body.data.refreshToken).toBeUndefined();
      const cookie = String(login.headers['set-cookie']);
      expect(cookie).toMatch(/HttpOnly/);
      expect(cookie).toMatch(/Secure/);
      expect(cookie).toMatch(/SameSite=Strict/);
      // The cookie is Secure and the test server is not, so it is sent by hand.
      const refreshed = await call('post', '/auth/admin/refresh').set(
        'cookie',
        cookie.split(';')[0] ?? '',
      );
      expect(refreshed.status).toBe(200);
      expect(refreshed.body.data.accessToken).toBeDefined();
    });

    it('rotates refresh tokens, tolerates a retry and ends the session on reuse', async () => {
      const user = await createUser();
      const refresh = (refreshToken: string) =>
        call('post', '/auth/user/refresh', undefined, { refreshToken });

      const [a, b] = await Promise.all([refresh(user.refreshToken), refresh(user.refreshToken)]);
      expect([a.status, b.status]).toEqual([200, 200]);
      expect(a.body.data.refreshToken).toBe(b.body.data.refreshToken);

      await prisma.authSession.updateMany({
        where: { userId: user.id },
        data: { rotatedAt: new Date(Date.now() - 60_000) },
      });
      expect((await refresh(user.refreshToken)).body.error.code).toBe('SESSION_REVOKED');
      expect((await refresh(a.body.data.refreshToken)).status).toBe(401);
      expect((await call('get', '/auth/me', a.body.data.accessToken)).status).toBe(401);
    });

    it('does not accept a refresh token as access token, or across account types', async () => {
      const user = await createUser();
      expect((await call('get', '/auth/me', user.refreshToken)).status).toBe(401);
      const wrong = await call('post', '/auth/partner/refresh', undefined, {
        refreshToken: user.refreshToken,
      });
      expect(wrong.status).toBe(401);
    });

    it('ends the session on logout and on suspension', async () => {
      const one = await createUser();
      expect((await call('post', '/auth/logout', one.token)).status).toBe(200);
      expect((await call('get', '/auth/me', one.token)).status).toBe(401);
      const two = await createUser();
      await manage('patch', `/admin/users/${two.id}/status`, { status: 'SUSPENDED' });
      expect((await call('get', '/auth/me', two.token)).status).toBe(401);
    });

    it('binds an account to one device', async () => {
      const user = await createUser();
      const login = (deviceId: string) =>
        call('post', '/auth/user/login', undefined, {
          email: user.email,
          password: PASSWORD,
          deviceId,
        });
      expect((await login(user.deviceId)).status).toBe(200);
      const early = await login(randomUUID());
      expect(early.status).toBe(403);
      expect(early.body.error.code).toBe('DEVICE_CHANGE_COOLDOWN');

      await prisma.userDevice.updateMany({
        where: { userId: user.id },
        data: { boundAt: new Date(Date.now() - 25 * 3_600_000) },
      });
      expect((await login(randomUUID())).status).toBe(200);
      expect((await call('get', '/auth/me', user.token)).status).toBe(401);

      await manage('post', `/admin/users/${user.id}/device-reset`, undefined, 200);
      expect((await login(randomUUID())).status).toBe(200);
    });
  });

  describe('permissions', () => {
    const loginAs = async (role: string) => {
      const email = `${role.toLowerCase()}${++serial}@${DOMAIN}`;
      await manage('post', '/admin/admins', {
        email,
        password: PASSWORD,
        fullName: role,
        roles: [role],
      });
      const res = await call('post', '/auth/admin/login', undefined, { email, password: PASSWORD });
      return res.body.data.accessToken as string;
    };

    it('separates administrators, users and staff', async () => {
      const user = await createUser();
      expect((await call('get', '/admin/users')).status).toBe(401);
      expect((await call('get', '/admin/users', user.token)).body.error.code).toBe(
        'WRONG_ACCOUNT_TYPE',
      );
      expect((await call('get', '/user/subscription', admin)).status).toBe(403);
    });

    it('limits administrators to their role', async () => {
      const support = await loginAs('SUPPORT');
      expect((await call('get', '/admin/users', support)).status).toBe(200);
      const denied = await call('post', '/admin/plans', support, {});
      expect(denied.body.error.code).toBe('PERMISSION_DENIED');
    });

    it('stops an administrator from handing out permissions they lack', async () => {
      await manage('post', '/admin/roles', {
        code: 'HR_LEAD',
        name: 'HR',
        permissions: ['admins:read', 'admins:manage'],
      });
      const hr = await loginAs('HR_LEAD');
      const escalation = await call('post', '/admin/admins', hr, {
        email: 'evil@example.com',
        password: PASSWORD,
        fullName: 'Evil',
        roles: ['SUPER_ADMIN'],
      });
      expect(escalation.body.error.code).toBe('CANNOT_GRANT_PERMISSION');
      const { data } = (await call('get', '/admin/admins?search=root', hr)).body;
      const lockout = await call('patch', `/admin/admins/${data[0].id}/status`, hr, {
        status: 'SUSPENDED',
      });
      expect(lockout.status).toBe(403);
    });
  });

  describe('plans', () => {
    it('refuses a higher-tier menu unless assigned deliberately', async () => {
      const { branch, plan } = await createPartner();
      const premium = await createMenu(branch.id, { name: 'Steak', minTier: 3 });
      const path = `/admin/plans/${plan.id}/menus/${premium.id}`;
      const refused = await call('put', path, admin, {});
      expect(refused.body.error.code).toBe('MENU_TIER_TOO_HIGH');
      await manage('put', path, { tierOverride: true });
    });
  });

  describe('subscriptions and payment allocation', () => {
    it('charges a B2C user 100% and allows one active subscription', async () => {
      const { plan } = await createPartner();
      const user = await createUser();
      const noReceipt = await call('post', '/admin/subscriptions', admin, {
        userId: user.id,
        planId: plan.id,
      });
      expect(noReceipt.body.error.code).toBe('PAYMENT_REFERENCE_REQUIRED');

      const { payment } = await subscribe(user.id, plan.id);
      expect(payment).toMatchObject({ amountMinor: 9901, status: 'PAID' });
      expect(payment.allocations).toHaveLength(1);
      expect(payment.allocations[0]).toMatchObject({ payerType: 'USER', amountMinor: 9901 });

      const again = await call('post', '/admin/subscriptions', admin, {
        userId: user.id,
        planId: plan.id,
        paymentReference: 'RCPT-2',
      });
      expect(again.body.error.code).toBe('ALREADY_SUBSCRIBED');
    });

    it('splits the price for an approved employee', async () => {
      const registered = await call('post', '/companies/register', undefined, {
        name: 'Acme',
        taxId: `ACME-${++serial}`,
        contactName: 'Jo Doe',
        contactEmail: 'jo@example.com',
        contactPhone: '+15551234567',
      });
      expect(registered.body.data).toEqual({
        id: expect.any(String),
        name: 'Acme',
        status: 'PENDING',
      });
      const companyId = registered.body.data.id;
      const { joinCode } = await manage('patch', `/admin/companies/${companyId}/status`, {
        status: 'ACTIVE',
      });
      const user = await createUser({ companyJoinCode: joinCode });
      const [employee] = await manage('get', `/admin/companies/${companyId}/employees`);
      expect(employee.status).toBe('PENDING');
      await manage('patch', `/admin/company-employees/${employee.id}`, {
        status: 'ACTIVE',
        fundingType: 'SHARED',
        companyShareBps: 5000,
      });

      const { plan } = await createPartner();
      const { payment } = await subscribe(user.id, plan.id);
      expect(payment.status).toBe('PARTIALLY_PAID');
      expect(payment.allocations).toEqual(
        expect.arrayContaining([
          expect.objectContaining({ payerType: 'USER', amountMinor: 4951, status: 'PAID' }),
          expect.objectContaining({
            payerType: 'COMPANY',
            companyId,
            amountMinor: 4950,
            status: 'AWAITING_INVOICE',
          }),
        ]),
      );
    });

    it('applies a promo code no more often than allowed', async () => {
      const { plan } = await createPartner({ priceMinor: 10000 });
      const code = `SAVE${++serial}`;
      await manage('post', '/admin/promo-codes', {
        code,
        discountType: 'PERCENT',
        discountValue: 2500,
        maxRedemptions: 1,
        validFrom: '2020-01-01',
        validUntil: '2100-01-01',
      });
      const users = await Promise.all([createUser(), createUser()]);
      const results = await Promise.all(
        users.map((user) =>
          call('post', '/admin/subscriptions', admin, {
            userId: user.id,
            planId: plan.id,
            paymentReference: 'RCPT-3',
            promoCode: code,
          }),
        ),
      );
      expect(results.map((r) => r.status).sort()).toEqual([201, 422]);
      const paid = results.find((r) => r.status === 201)?.body.data.payment;
      expect(paid).toMatchObject({ discountMinor: 2500, amountMinor: 7500 });
    });
  });

  describe('redemption', () => {
    it('serves a lunch once, records the payout and tells the user', async () => {
      const { restaurant, menu, plan, staff } = await createPartner();
      const user = await createUser();
      await subscribe(user.id, plan.id);

      const menus = (await call('get', '/user/menus', user.token)).body.data;
      expect(menus).toHaveLength(1);
      expect(menus[0].payoutMinor).toBeUndefined();
      expect(Number(menus[0].branch.latitude)).toBeCloseTo(40.4093);

      const qr = await issueQr(user.token, menu.id);
      const served = await redeem(staff, qr);
      expect(served.status).toBe(201);
      expect(served.body.data.user.fullName).toBe('Test User');

      expect((await redeem(staff, qr)).body.error.code).toBe('QR_ALREADY_USED');
      const second = await call('post', '/user/qr-tokens', user.token, { menuId: menu.id });
      expect(second.body.error.code).toBe('DAILY_LIMIT_REACHED');

      // A later price change does not touch what is owed for lunches already served.
      await manage('patch', `/admin/menus/${menu.id}`, { payoutMinor: 999 });
      const row = await prisma.redemption.findUniqueOrThrow({ where: { id: served.body.data.id } });
      expect(row).toMatchObject({ payoutMinor: 850, restaurantId: restaurant.id });

      const audit = await manage('get', `/admin/audit-logs?entityId=${row.id}`);
      expect(audit[0]).toMatchObject({ action: 'lunch.redeemed', actorType: 'STAFF' });
      const inbox = (await call('get', '/user/notifications', user.token)).body.data;
      expect((inbox as { type: string }[]).map((n) => n.type)).toContain('LUNCH_REDEEMED');
      const own = (await call('get', '/partner/redemptions', staff)).body.data;
      expect(own).toHaveLength(1);
      expect(own[0].payoutMinor).toBeUndefined();
    });

    it('survives simultaneous scans of one code', async () => {
      const { menu, plan, staff } = await createPartner({ maxLunchesDaily: 5 });
      const user = await createUser();
      await subscribe(user.id, plan.id);
      const qr = await issueQr(user.token, menu.id);
      const results = await Promise.all(Array.from({ length: 6 }, () => redeem(staff, qr)));
      expect(results.map((r) => r.status).sort()).toEqual([201, 409, 409, 409, 409, 409]);
    });

    it('keeps the daily limit when two different codes are scanned at once', async () => {
      const { menu, plan, staff } = await createPartner();
      const user = await createUser();
      await subscribe(user.id, plan.id);
      const codes = [await issueQr(user.token, menu.id), await issueQr(user.token, menu.id)];
      // Normally the second code withdraws the first. Put it back to test the last line of defence.
      await prisma.qrToken.updateMany({ where: { userId: user.id }, data: { status: 'ISSUED' } });
      const results = await Promise.all(codes.map((code) => redeem(staff, code)));
      expect(results.map((r) => r.status).sort()).toEqual([201, 422]);
    });

    it('refuses expired, replaced, foreign and invented codes, and audits the refusal', async () => {
      const { menu, plan, staff } = await createPartner();
      const other = await createPartner();
      const user = await createUser();
      await subscribe(user.id, plan.id);

      const first = await issueQr(user.token, menu.id);
      const second = await issueQr(user.token, menu.id);
      expect((await redeem(staff, first)).body.error.code).toBe('QR_REVOKED');
      expect((await redeem(other.staff, second)).body.error.code).toBe('WRONG_BRANCH');
      expect((await redeem(staff, `BL1.${'A'.repeat(43)}`)).body.error.code).toBe('QR_INVALID');
      expect((await redeem(staff, 'https://example.com')).status).toBe(400);

      await prisma.qrToken.updateMany({
        where: { userId: user.id, status: 'ISSUED' },
        data: { expiresAt: new Date(Date.now() - 1000) },
      });
      expect((await redeem(staff, second)).body.error.code).toBe('QR_EXPIRED');
      const refusals = await prisma.auditLog.findMany({
        where: { action: 'lunch.redemption_refused' },
      });
      expect(refusals.map((r) => (r.metadata as { reason: string }).reason)).toEqual(
        expect.arrayContaining(['QR_REVOKED', 'WRONG_BRANCH', 'QR_INVALID', 'QR_EXPIRED']),
      );
      expect(await prisma.redemption.count({ where: { userId: user.id } })).toBe(0);
    });

    it('checks the rules again at the counter', async () => {
      const { menu, plan, staff } = await createPartner();
      const user = await createUser();
      const { id } = await subscribe(user.id, plan.id);
      const qr = await issueQr(user.token, menu.id);
      await manage('post', `/admin/subscriptions/${id}/cancel`, undefined, 200);
      expect((await redeem(staff, qr)).body.error.code).toBe('NO_ACTIVE_SUBSCRIPTION');
    });

    it('refuses a menu outside the plan', async () => {
      const { branch, plan } = await createPartner();
      const extra = await createMenu(branch.id, { name: 'Not included' });
      const user = await createUser();
      await subscribe(user.id, plan.id);
      const res = await call('post', '/user/qr-tokens', user.token, { menuId: extra.id });
      expect(res.body.error.code).toBe('MENU_NOT_IN_PLAN');
    });
  });

  describe('settlement', () => {
    it('settles past lunches exactly once', async () => {
      const { restaurant, menu, plan, staff } = await createPartner();
      const user = await createUser();
      await subscribe(user.id, plan.id);
      await redeem(staff, await issueQr(user.token, menu.id));

      const clock = app.get(BusinessClock);
      const today = clock.local().date;
      const yesterday = clock.local(new Date(Date.now() - 86_400_000)).date;
      const body = { restaurantId: restaurant.id, periodStart: yesterday, periodEnd: yesterday };

      const early = await call('post', '/admin/settlements', admin, { ...body, periodEnd: today });
      expect(early.body.error.code).toBe('PERIOD_NOT_OVER');

      await prisma.redemption.updateMany({
        where: { restaurantId: restaurant.id },
        data: { businessDate: toDbDate(yesterday) },
      });
      const runs = await Promise.all([
        call('post', '/admin/settlements', admin, body),
        call('post', '/admin/settlements', admin, body),
      ]);
      expect(runs.map((r) => r.status).sort()).toEqual([201, 422]);
      const [settlement] = runs.find((r) => r.status === 201)?.body.data ?? [];
      expect(settlement).toMatchObject({ redemptionCount: 1, totalMinor: 850, status: 'PENDING' });

      const pay = () =>
        call('post', `/admin/settlements/${settlement.id}/pay`, admin, { paymentRef: 'WIRE-1' });
      expect((await pay()).body.data.status).toBe('PAID');
      expect((await pay()).body.error.code).toBe('NOT_PENDING');

      expect((await call('get', '/partner/settlements', staff)).status).toBe(403);
      const manager = await createStaff(restaurant.id);
      const seen = await call('get', '/partner/settlements', manager);
      expect(seen.body.data).toHaveLength(1);
    });
  });

  describe('database rules', () => {
    it('keeps the audit log append-only', async () => {
      await expect(prisma.auditLog.deleteMany()).rejects.toThrow(/append-only/);
      await expect(prisma.auditLog.updateMany({ data: { action: 'x' } })).rejects.toThrow(
        /append-only/,
      );
    });
  });
});
