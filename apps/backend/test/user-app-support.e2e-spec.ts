import { activateSubscription, createCatalog, createStaff, createUser, locationAt, type CatalogFixture, type StaffFixture, type UserFixture } from './support/fixtures.js';
import { API, createTestApp, type TestContext } from './support/test-app.js';

describe('User app support endpoints', () => {
  let ctx: TestContext;

  beforeAll(async () => {
    ctx = await createTestApp();
  });
  afterAll(async () => {
    await ctx?.close();
  });

  const as = (u: UserFixture) => ({ Authorization: `Bearer ${u.token}` });

  async function redeem(user: UserFixture, catalog: CatalogFixture, staff: StaffFixture) {
    const qr = await ctx.http().post(`${API}/qr/generate`).set({ ...as(user), 'X-Device-Id': user.deviceId, 'X-Device-Secret': user.deviceSecret }).send({ branchId: catalog.branchId, lunchMenuId: catalog.standardMenuId, location: locationAt(ctx, 30) }).expect(201);
    const scan = await ctx.http().post(`${API}/partner/qr/scan`).set({ Authorization: `Bearer ${staff.token}`, 'X-Device-Id': staff.deviceId }).send({ qrPayload: qr.body.data.qrPayload, branchId: catalog.branchId, scannerLocation: locationAt(ctx, 5) }).expect(200);
    await ctx.http().post(`${API}/partner/qr/confirm`).set({ Authorization: `Bearer ${staff.token}`, 'X-Device-Id': staff.deviceId }).send({ verificationId: scan.body.data.verificationId }).expect(200);
  }

  it('discovery rows carry the nearest branch and eligible menu counts', async () => {
    const origin = { latitude: 36.9, longitude: 30.7 };
    const catalog = await createCatalog(ctx, { origin });
    const user = await createUser(ctx, { bindDevice: false });
    await activateSubscription(ctx, user.id, catalog.planId);
    const res = await ctx.http().get(`${API}/restaurants`).query({ ...origin, radiusKm: 1 }).set(as(user)).expect(200);
    const row = res.body.data.items.find((r: { id: string }) => r.id === catalog.restaurantId);
    expect(row).toMatchObject({ eligibleMenuCount: 1, eligibleMenusAvailableNow: 1, servingLunchNow: true, nearestBranch: { id: catalog.branchId, addressLine: '1 Test Street', latitude: origin.latitude, longitude: origin.longitude } });
  });

  it('filters redemption history by date and restaurant', async () => {
    ctx.clock.set('2027-11-02T10:00:00.000Z');
    const a = await createCatalog(ctx, { limits: { daily: null } });
    const b = await createCatalog(ctx, { limits: { daily: null } });
    await ctx.prisma.subscriptionPlanMenu.create({ data: { subscriptionPlanId: a.planId, lunchMenuId: b.standardMenuId } });
    const user = await createUser(ctx);
    await activateSubscription(ctx, user.id, a.planId);
    const staffA = await createStaff(ctx, a.restaurantId, [a.branchId]);
    const staffB = await createStaff(ctx, b.restaurantId, [b.branchId]);
    await redeem(user, a, staffA);
    ctx.clock.set('2027-11-04T10:00:00.000Z');
    await redeem(user, { ...b, standardMenuId: b.standardMenuId }, staffB);

    const all = await ctx.http().get(`${API}/users/me/redemptions`).set(as(user)).expect(200);
    expect(all.body.data.total).toBe(2);
    expect(all.body.data.items[0]).toMatchObject({ restaurant: { id: b.restaurantId }, branch: { addressLine: '1 Test Street' } });
    const byRestaurant = await ctx.http().get(`${API}/users/me/redemptions`).query({ restaurantId: a.restaurantId }).set(as(user)).expect(200);
    expect(byRestaurant.body.data.items.map((r: { restaurant: { id: string } }) => r.restaurant.id)).toEqual([a.restaurantId]);
    const byDate = await ctx.http().get(`${API}/users/me/redemptions`).query({ from: '2027-11-03', to: '2027-11-30' }).set(as(user)).expect(200);
    expect(byDate.body.data.items.map((r: { restaurant: { id: string } }) => r.restaurant.id)).toEqual([b.restaurantId]);
  });

  it('lists the plans that include a menu (upgrade options)', async () => {
    const catalog = await createCatalog(ctx);
    const premium = await ctx.prisma.subscriptionPlan.create({
      data: { name: 'Premium', price: '200', currency: 'USD', durationMonths: 1, isActive: true, menus: { create: [{ lunchMenuId: catalog.standardMenuId }, { lunchMenuId: catalog.premiumMenuId }] } },
    });
    const user = await createUser(ctx, { bindDevice: false });
    const res = await ctx.http().get(`${API}/subscriptions/plans`).query({ menuId: catalog.premiumMenuId }).set(as(user)).expect(200);
    expect(res.body.data.map((p: { id: string }) => p.id)).toEqual([premium.id]);
    const both = await ctx.http().get(`${API}/subscriptions/plans`).query({ menuId: catalog.standardMenuId }).set(as(user)).expect(200);
    expect(both.body.data.map((p: { id: string }) => p.id).sort()).toEqual([catalog.planId, premium.id].sort());
  });

  it('lets a user cancel their pending purchase and releases the promo', async () => {
    const catalog = await createCatalog(ctx);
    const user = await createUser(ctx, { bindDevice: false });
    await ctx.http().post(`${API}/subscriptions/me/pending/cancel`).set(as(user)).expect(404);
    await ctx.prisma.promoCode.create({ data: { code: 'CANCELME', discountType: 'PERCENTAGE', discountValue: '10', startsAt: new Date('2020-01-01'), expiresAt: new Date('2030-01-01'), maxTotalUsage: 1 } });
    const purchase = await ctx.http().post(`${API}/subscriptions/purchase`).set(as(user)).send({ planId: catalog.planId, promoCode: 'CANCELME' }).expect(201);
    const cancelled = await ctx.http().post(`${API}/subscriptions/me/pending/cancel`).set(as(user)).expect(200);
    expect(cancelled.body.data.subscription).toMatchObject({ id: purchase.body.data.subscription.id, status: 'CANCELLED', cancellationReason: 'cancelled_by_user' });
    expect(cancelled.body.data.payment.status).toBe('CANCELLED');
    expect((await ctx.prisma.promoCode.findUniqueOrThrow({ where: { code: 'CANCELME' } })).usageCount).toBe(0);
  });
});
