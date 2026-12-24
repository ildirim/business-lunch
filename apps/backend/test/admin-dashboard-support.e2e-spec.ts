import { activateSubscription, adminToken, createCatalog, createStaff, createUser, locationAt, PASSWORD } from './support/fixtures.js';
import { API, createTestApp, type TestContext, uid } from './support/test-app.js';

describe('Admin dashboard support endpoints', () => {
  let ctx: TestContext;

  beforeAll(async () => {
    ctx = await createTestApp();
  });
  afterAll(async () => {
    await ctx?.close();
  });

  describe('cookie session mode', () => {
    it('keeps the refresh token in an httpOnly cookie and out of the body', async () => {
      const role = await ctx.prisma.role.findUniqueOrThrow({ where: { code: 'SUPPORT' } });
      const email = `cookie-${uid()}@example.test`;
      await ctx.prisma.adminUser.create({ data: { email, fullName: 'Cookie Admin', passwordHash: await ctx.hasher.hash(PASSWORD), roles: { create: { roleId: role.id } } } });

      const login = await ctx.http().post(`${API}/auth/admin/login`).send({ email, password: PASSWORD, session: 'cookie' }).expect(200);
      expect(login.body.data.tokens.accessToken).toBeDefined();
      expect(login.body.data.tokens).not.toHaveProperty('refreshToken');
      const setCookie = String(login.headers['set-cookie']);
      expect(setCookie).toMatch(/bl_admin_rt=/);
      expect(setCookie).toMatch(/HttpOnly/i);
      expect(setCookie).toMatch(/SameSite=Strict/i);
      expect(setCookie).toMatch(/Path=\/api\/v1\/auth\/admin/);
      const cookie = setCookie.split(';')[0];

      const refreshed = await ctx.http().post(`${API}/auth/admin/refresh`).set('Cookie', cookie).send({}).expect(200);
      expect(refreshed.body.data).not.toHaveProperty('refreshToken');
      const rotated = String(refreshed.headers['set-cookie']).split(';')[0];
      expect(rotated).not.toBe(cookie);

      // Reusing the old cookie revokes the session and clears the cookie.
      const reuse = await ctx.http().post(`${API}/auth/admin/refresh`).set('Cookie', cookie).send({}).expect(401);
      expect(String(reuse.headers['set-cookie'])).toMatch(/bl_admin_rt=;/);
      await ctx.http().post(`${API}/auth/admin/refresh`).set('Cookie', rotated).send({}).expect(401);

      // Missing cookie and body.
      await ctx.http().post(`${API}/auth/admin/refresh`).send({}).expect(401);

      const second = await ctx.http().post(`${API}/auth/admin/login`).send({ email, password: PASSWORD, session: 'cookie' }).expect(200);
      const secondCookie = String(second.headers['set-cookie']).split(';')[0];
      const logout = await ctx.http().post(`${API}/auth/admin/logout`).set('Cookie', secondCookie).send({}).expect(204);
      expect(String(logout.headers['set-cookie'])).toMatch(/bl_admin_rt=;/);
      await ctx.http().get(`${API}/auth/admin/me`).set('Authorization', `Bearer ${second.body.data.tokens.accessToken}`).expect(401);
    });
  });

  describe('GET /admin/menus', () => {
    it('searches menus across restaurants and branches and filters assignable ones', async () => {
      const { token } = await adminToken(ctx);
      const auth = { Authorization: `Bearer ${token}` };
      const tag = uid();
      const a = await createCatalog(ctx);
      await ctx.prisma.restaurant.update({ where: { id: a.restaurantId }, data: { name: `Searchable ${tag}` } });
      await ctx.prisma.lunchMenu.update({ where: { id: a.premiumMenuId }, data: { status: 'INACTIVE' } });

      const all = await ctx.http().get(`${API}/admin/menus`).query({ search: tag }).set(auth).expect(200);
      expect(all.body.data.total).toBe(2);
      expect(all.body.data.items[0].branch.restaurant.name).toBe(`Searchable ${tag}`);
      const assignable = await ctx.http().get(`${API}/admin/menus`).query({ search: tag, assignableOnly: true }).set(auth).expect(200);
      expect(assignable.body.data.items.map((m: { id: string }) => m.id)).toEqual([a.standardMenuId]);
      const byRestaurant = await ctx.http().get(`${API}/admin/menus`).query({ restaurantId: a.restaurantId, status: 'INACTIVE' }).set(auth).expect(200);
      expect(byRestaurant.body.data.items.map((m: { id: string }) => m.id)).toEqual([a.premiumMenuId]);
      const support = await adminToken(ctx, 'SUPPORT');
      await ctx.http().get(`${API}/admin/menus`).set({ Authorization: `Bearer ${support.token}` }).expect(200);
    });
  });

  describe('GET /admin/reports/dashboard', () => {
    it('returns totals, liabilities and chart series from real data', async () => {
      ctx.clock.set('2027-10-13T10:00:00.000Z');
      const { token } = await adminToken(ctx);
      const auth = { Authorization: `Bearer ${token}` };
      const catalog = await createCatalog(ctx, { limits: { daily: null } });
      const user = await createUser(ctx);
      await activateSubscription(ctx, user.id, catalog.planId);
      const staff = await createStaff(ctx, catalog.restaurantId, [catalog.branchId]);
      for (let i = 0; i < 2; i += 1) {
        const qr = await ctx.http().post(`${API}/qr/generate`).set({ Authorization: `Bearer ${user.token}`, 'X-Device-Id': user.deviceId, 'X-Device-Secret': user.deviceSecret }).send({ branchId: catalog.branchId, lunchMenuId: catalog.standardMenuId, location: locationAt(ctx, 20) }).expect(201);
        const scan = await ctx.http().post(`${API}/partner/qr/scan`).set({ Authorization: `Bearer ${staff.token}`, 'X-Device-Id': staff.deviceId }).send({ qrPayload: qr.body.data.qrPayload, branchId: catalog.branchId, scannerLocation: locationAt(ctx, 5) }).expect(200);
        await ctx.http().post(`${API}/partner/qr/confirm`).set({ Authorization: `Bearer ${staff.token}`, 'X-Device-Id': staff.deviceId }).send({ verificationId: scan.body.data.verificationId }).expect(200);
      }

      const res = await ctx.http().get(`${API}/admin/reports/dashboard`).set(auth).expect(200);
      const data = res.body.data;
      expect(data.totals.users).toBe(await ctx.prisma.user.count());
      expect(data.totals.b2cUsers + data.totals.b2bUsers).toBe(data.totals.users);
      expect(data.totals.activeSubscribers).toBeGreaterThanOrEqual(1);
      expect(data.totals.redemptions).toBe(await ctx.prisma.lunchRedemption.count({ where: { status: 'COMPLETED' } }));
      expect(data.charts.dailyRedemptions).toHaveLength(30);
      expect(data.charts.dailyRedemptions.at(-1)).toEqual({ date: '2027-10-13', count: 2 });
      expect(data.charts.restaurantPerformance.find((r: { restaurantId: string }) => r.restaurantId === catalog.restaurantId)).toMatchObject({ redemptions: 2, payout: '15' });
      const usd = data.payoutLiabilities.find((l: { currency: string }) => l.currency === 'USD');
      expect(Number(usd.unsettled)).toBeGreaterThanOrEqual(15);
      expect(data.charts.subscriptionsByPlan.some((p: { planId: string }) => p.planId === catalog.planId)).toBe(true);

      const cashierless = await adminToken(ctx, 'SUPPORT');
      await ctx.http().get(`${API}/admin/reports/dashboard`).set({ Authorization: `Bearer ${cashierless.token}` }).expect(403);
    });
  });
});
