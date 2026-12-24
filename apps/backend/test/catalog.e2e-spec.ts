import { offsetCoordinates } from '../src/common/geo/haversine.js';
import { activateSubscription, adminToken, createCatalog, createUser } from './support/fixtures.js';
import { API, createTestApp, type TestContext, uid } from './support/test-app.js';

describe('Restaurants, branches, menus and plans', () => {
  let ctx: TestContext;
  let auth: { Authorization: string };

  beforeAll(async () => {
    ctx = await createTestApp();
    auth = { Authorization: `Bearer ${(await adminToken(ctx)).token}` };
  });
  afterAll(async () => {
    await ctx?.close();
  });

  const branchBody = (overrides: Record<string, unknown> = {}) => ({
    name: `Branch ${uid()}`,
    addressLine: '10 Main Street',
    city: 'Catalog City',
    latitude: 40.1,
    longitude: 29.1,
    timezone: 'Europe/Istanbul',
    openingHours: [{ day: 1, open: '09:00', close: '22:00' }],
    lunchStartTime: '11:30',
    lunchEndTime: '15:00',
    ...overrides,
  });

  const menuBody = (overrides: Record<string, unknown> = {}) => ({
    name: 'Set lunch',
    regularPrice: '14.90',
    restaurantPayoutAmount: '9.50',
    currency: 'USD',
    availableDays: [1, 2, 3, 4, 5],
    startTime: '11:30',
    endTime: '15:00',
    status: 'ACTIVE',
    ...overrides,
  });

  it('performs restaurant CRUD with search, filters, sorting and soft delete', async () => {
    const tag = uid();
    const ids: string[] = [];
    for (const name of [`Zeta ${tag}`, `Alpha ${tag}`, `Mid ${tag}`]) {
      const res = await ctx.http().post(`${API}/admin/restaurants`).set(auth).send({ name, contactEmail: 'Info@Example.TEST', status: 'ACTIVE' }).expect(201);
      expect(res.body.data.contactEmail).toBe('info@example.test');
      ids.push(res.body.data.id);
    }
    const list = await ctx.http().get(`${API}/admin/restaurants`).query({ search: tag, sortBy: 'name', sortOrder: 'asc', pageSize: 2 }).set(auth).expect(200);
    expect(list.body.data).toMatchObject({ page: 1, pageSize: 2, total: 3, totalPages: 2 });
    expect(list.body.data.items.map((r: { name: string }) => r.name)).toEqual([`Alpha ${tag}`, `Mid ${tag}`]);

    await ctx.http().patch(`${API}/admin/restaurants/${ids[0]}`).set(auth).send({ description: 'Updated' }).expect(200);
    const paused = await ctx.http().patch(`${API}/admin/restaurants/${ids[0]}/status`).set(auth).send({ status: 'PAUSED' }).expect(200);
    expect(paused.body.data.status).toBe('PAUSED');
    const filtered = await ctx.http().get(`${API}/admin/restaurants`).query({ search: tag, status: 'PAUSED' }).set(auth).expect(200);
    expect(filtered.body.data.total).toBe(1);

    await ctx.http().delete(`${API}/admin/restaurants/${ids[0]}`).set(auth).expect(204);
    await ctx.http().get(`${API}/admin/restaurants/${ids[0]}`).set(auth).expect(404);
    expect(await ctx.prisma.restaurant.findUnique({ where: { id: ids[0] } })).toMatchObject({ status: 'TERMINATED' });
    await ctx.http().post(`${API}/admin/restaurants`).set(auth).send({ name: 'bad', logoUrl: 'http://insecure.test/logo.png' }).expect(400);
  });

  it('performs branch CRUD and validates coordinates, time zones and lunch windows', async () => {
    const restaurant = (await ctx.http().post(`${API}/admin/restaurants`).set(auth).send({ name: `Branchy ${uid()}` }).expect(201)).body.data;
    const base = `${API}/admin/restaurants/${restaurant.id}/branches`;
    await ctx.http().post(base).set(auth).send(branchBody({ latitude: 95 })).expect(400);
    await ctx.http().post(base).set(auth).send(branchBody({ timezone: 'Mars/Olympus' })).expect(400);
    const window = await ctx.http().post(base).set(auth).send(branchBody({ lunchStartTime: '15:00', lunchEndTime: '11:00' })).expect(400);
    expect(window.body.error.code).toBe('INVALID_LUNCH_WINDOW');

    const created = (await ctx.http().post(base).set(auth).send(branchBody()).expect(201)).body.data;
    expect(created).toMatchObject({ restaurantId: restaurant.id, latitude: 40.1, longitude: 29.1, isLunchAvailable: true });
    await ctx.http().post(base).set(auth).send(branchBody({ name: 'Second' })).expect(201);
    const list = await ctx.http().get(base).set(auth).expect(200);
    expect(list.body.data.total).toBe(2);

    await ctx.http().get(`${API}/admin/branches/${created.id}`).set(auth).expect(200);
    const patched = await ctx.http().patch(`${API}/admin/branches/${created.id}`).set(auth).send({ isLunchAvailable: false, phone: '+905551234567' }).expect(200);
    expect(patched.body.data.isLunchAvailable).toBe(false);
    await ctx.http().patch(`${API}/admin/branches/${created.id}/status`).set(auth).send({ status: 'TEMPORARILY_CLOSED' }).expect(200);
    await ctx.http().delete(`${API}/admin/branches/${created.id}`).set(auth).expect(204);
    await ctx.http().get(`${API}/admin/branches/${created.id}`).set(auth).expect(404);
  });

  it('performs menu and menu-item CRUD; menus differ per branch', async () => {
    const restaurant = (await ctx.http().post(`${API}/admin/restaurants`).set(auth).send({ name: `Menus ${uid()}` }).expect(201)).body.data;
    const b1 = (await ctx.http().post(`${API}/admin/restaurants/${restaurant.id}/branches`).set(auth).send(branchBody()).expect(201)).body.data;
    const b2 = (await ctx.http().post(`${API}/admin/restaurants/${restaurant.id}/branches`).set(auth).send(branchBody()).expect(201)).body.data;

    const bad = await ctx.http().post(`${API}/admin/branches/${b1.id}/menus`).set(auth).send(menuBody({ startTime: '15:00', endTime: '12:00' })).expect(400);
    expect(bad.body.error.code).toBe('INVALID_TIME_WINDOW');
    await ctx.http().post(`${API}/admin/branches/${b1.id}/menus`).set(auth).send(menuBody({ regularPrice: '12.345' })).expect(400);

    const m1 = (await ctx.http().post(`${API}/admin/branches/${b1.id}/menus`).set(auth).send(menuBody()).expect(201)).body.data;
    const m2 = (await ctx.http().post(`${API}/admin/branches/${b2.id}/menus`).set(auth).send(menuBody({ regularPrice: '16.00', restaurantPayoutAmount: '11.00' })).expect(201)).body.data;
    expect(m1.restaurantPayoutAmount).toBe('9.5');
    expect(m2.restaurantPayoutAmount).toBe('11');

    const item = (await ctx.http().post(`${API}/admin/menus/${m1.id}/items`).set(auth).send({ name: 'Soup' }).expect(201)).body.data;
    await ctx.http().post(`${API}/admin/menus/${m1.id}/items`).set(auth).send({ name: 'Main', displayOrder: 5 }).expect(201);
    await ctx.http().patch(`${API}/admin/menu-items/${item.id}`).set(auth).send({ description: 'Lentil' }).expect(200);
    const items = await ctx.http().get(`${API}/admin/menus/${m1.id}/items`).set(auth).expect(200);
    expect(items.body.data.map((i: { name: string }) => i.name)).toEqual(['Soup', 'Main']);
    await ctx.http().delete(`${API}/admin/menu-items/${item.id}`).set(auth).expect(204);

    await ctx.http().patch(`${API}/admin/menus/${m1.id}`).set(auth).send({ regularPrice: '15.50' }).expect(200);
    await ctx.http().patch(`${API}/admin/menus/${m1.id}/status`).set(auth).send({ status: 'INACTIVE' }).expect(200);
    const listed = await ctx.http().get(`${API}/admin/branches/${b1.id}/menus`).query({ status: 'INACTIVE' }).set(auth).expect(200);
    expect(listed.body.data.total).toBe(1);
    await ctx.http().delete(`${API}/admin/menus/${m2.id}`).set(auth).expect(204);
    await ctx.http().get(`${API}/admin/menus/${m2.id}`).set(auth).expect(404);
  });

  it('creates plans, assigns only eligible active menus and keeps active plans non-empty', async () => {
    const catalog = await createCatalog(ctx);
    const plan = (
      await ctx.http().post(`${API}/admin/subscription-plans`).set(auth).send({ name: `Plan ${uid()}`, price: '149.00', currency: 'USD', durationMonths: 6, dailyLunchLimit: 1 }).expect(201)
    ).body.data;
    expect(plan).toMatchObject({ isActive: false, durationMonths: 6, totalLunchLimit: null, monthlyLunchLimit: null });
    const activateEmpty = await ctx.http().patch(`${API}/admin/subscription-plans/${plan.id}`).set(auth).send({ isActive: true }).expect(422);
    expect(activateEmpty.body.error.code).toBe('PLAN_HAS_NO_MENUS');

    const draft = await ctx.prisma.lunchMenu.create({
      data: { branchId: catalog.branchId, name: 'Draft', regularPrice: '10', restaurantPayoutAmount: '5', currency: 'USD', availableDays: [1], startTime: '11:00', endTime: '14:00', status: 'DRAFT' },
    });
    const eur = await ctx.prisma.lunchMenu.create({
      data: { branchId: catalog.branchId, name: 'Euro', regularPrice: '10', restaurantPayoutAmount: '5', currency: 'EUR', availableDays: [1], startTime: '11:00', endTime: '14:00', status: 'ACTIVE' },
    });
    const rejected = await ctx.http().post(`${API}/admin/subscription-plans/${plan.id}/menus`).set(auth).send({ menuIds: [catalog.standardMenuId, draft.id, eur.id] }).expect(422);
    expect(rejected.body.error.code).toBe('MENUS_NOT_ELIGIBLE');
    expect(rejected.body.error.details).toEqual(
      expect.arrayContaining([
        { menuId: draft.id, reason: 'MENU_NOT_ACTIVE' },
        { menuId: eur.id, reason: 'CURRENCY_MISMATCH' },
      ]),
    );

    const attached = await ctx.http().post(`${API}/admin/subscription-plans/${plan.id}/menus`).set(auth).send({ menuIds: [catalog.standardMenuId, catalog.premiumMenuId] }).expect(200);
    expect(attached.body.data).toHaveLength(2);
    await ctx.http().post(`${API}/admin/subscription-plans/${plan.id}/menus`).set(auth).send({ menuIds: [catalog.standardMenuId] }).expect(200); // idempotent
    await ctx.http().patch(`${API}/admin/subscription-plans/${plan.id}`).set(auth).send({ isActive: true }).expect(200);

    await ctx.http().delete(`${API}/admin/subscription-plans/${plan.id}/menus/${catalog.premiumMenuId}`).set(auth).expect(204);
    const last = await ctx.http().delete(`${API}/admin/subscription-plans/${plan.id}/menus/${catalog.standardMenuId}`).set(auth).expect(422);
    expect(last.body.error.code).toBe('PLAN_NEEDS_MENUS');
    const menus = await ctx.http().get(`${API}/admin/subscription-plans/${plan.id}/menus`).set(auth).expect(200);
    expect(menus.body.data.map((m: { id: string }) => m.id)).toEqual([catalog.standardMenuId]);

    // Subscriber catalogue lists only active plans.
    const user = await createUser(ctx, { bindDevice: false });
    const plans = await ctx.http().get(`${API}/subscriptions/plans`).set('Authorization', `Bearer ${user.token}`).expect(200);
    expect(plans.body.data.map((p: { id: string }) => p.id)).toContain(plan.id);
    await ctx.http().delete(`${API}/admin/subscription-plans/${plan.id}`).set(auth).expect(204);
    await ctx.http().get(`${API}/subscriptions/plans/${plan.id}`).set('Authorization', `Bearer ${user.token}`).expect(404);
  });

  describe('discovery', () => {
    it('filters by radius, sorts by distance and reports plan eligibility', async () => {
      const origin = { latitude: 38.5, longitude: 27.1 };
      const near = await createCatalog(ctx, { origin: offsetCoordinates(origin, 400, 0) });
      const mid = await createCatalog(ctx, { origin: offsetCoordinates(origin, 1500, 90) });
      await createCatalog(ctx, { origin: offsetCoordinates(origin, 9000, 180) });
      const user = await createUser(ctx, { bindDevice: false });
      await activateSubscription(ctx, user.id, mid.planId); // plan of "mid" only includes mid's standard menu
      const headers = { Authorization: `Bearer ${user.token}` };

      const res = await ctx.http().get(`${API}/restaurants`).query({ ...origin, radiusKm: 3, sortBy: 'distance' }).set(headers).expect(200);
      const ids = res.body.data.items.map((r: { id: string }) => r.id);
      expect(ids).toEqual([near.restaurantId, mid.restaurantId]);
      expect(res.body.data.items[0].distanceMeters).toBeGreaterThan(380);
      expect(res.body.data.items[0].distanceMeters).toBeLessThan(420);
      expect(res.body.data.context).toMatchObject({ hasActiveSubscription: true });

      const eligible = await ctx.http().get(`${API}/restaurants`).query({ ...origin, radiusKm: 3, eligibleOnly: true }).set(headers).expect(200);
      expect(eligible.body.data.items.map((r: { id: string }) => r.id)).toEqual([mid.restaurantId]);

      const area = await ctx.http().get(`${API}/restaurants`).query({ minLatitude: 38.49, maxLatitude: 38.51, minLongitude: 27.09, maxLongitude: 27.13 }).set(headers).expect(200);
      expect(area.body.data.items.map((r: { id: string }) => r.id)).toEqual(expect.arrayContaining([near.restaurantId, mid.restaurantId]));

      await ctx.http().get(`${API}/restaurants`).query({ sortBy: 'distance' }).set(headers).expect(400);

      const menus = await ctx.http().get(`${API}/branches/${mid.branchId}/menus`).set(headers).expect(200);
      const byName = Object.fromEntries(menus.body.data.items.map((m: { name: string }) => [m.name, m]));
      expect(byName.Standard.eligibility).toMatchObject({ eligible: true, reason: null });
      expect(byName.Premium.eligibility).toMatchObject({ eligible: false, reason: 'NOT_IN_PLAN' });
      expect(byName.Standard.availability.availableNow).toBe(true);
      expect(byName.Standard).not.toHaveProperty('restaurantPayoutAmount');

      const onlyEligible = await ctx.http().get(`${API}/branches/${mid.branchId}/menus`).query({ eligibleOnly: true }).set(headers).expect(200);
      expect(onlyEligible.body.data.items.map((m: { name: string }) => m.name)).toEqual(['Standard']);

      await ctx.http().get(`${API}/restaurants/${mid.restaurantId}`).query(origin).set(headers).expect(200);
      const branches = await ctx.http().get(`${API}/restaurants/${mid.restaurantId}/branches`).query(origin).set(headers).expect(200);
      expect(branches.body.data[0].distanceMeters).toBeGreaterThan(1400);
      await ctx.http().get(`${API}/branches/${mid.branchId}`).set(headers).expect(200);
      await ctx.http().get(`${API}/menus/${mid.premiumMenuId}`).set(headers).expect(200);
    });
  });
});
