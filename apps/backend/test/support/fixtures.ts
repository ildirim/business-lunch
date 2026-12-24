import { offsetCoordinates } from '../../src/common/geo/haversine.js';
import { API, type TestContext, uid } from './test-app.js';

export const PASSWORD = 'Test-Password-123';

export const BRANCH_ORIGIN = { latitude: 41.0082, longitude: 28.9784 };

/** Signs in an admin holding `roleCode` (created on the fly). */
export async function adminToken(ctx: TestContext, roleCode = 'SUPER_ADMIN'): Promise<{ token: string; id: string }> {
  const role = await ctx.prisma.role.findUniqueOrThrow({ where: { code: roleCode } });
  const email = `admin-${uid()}@example.test`;
  const admin = await ctx.prisma.adminUser.create({
    data: { email, fullName: `Admin ${roleCode}`, passwordHash: await ctx.hasher.hash(PASSWORD), roles: { create: { roleId: role.id } } },
  });
  const res = await ctx.http().post(`${API}/auth/admin/login`).send({ email, password: PASSWORD }).expect(200);
  return { token: res.body.data.tokens.accessToken as string, id: admin.id };
}

export interface CatalogFixture {
  restaurantId: string;
  branchId: string;
  standardMenuId: string;
  premiumMenuId: string;
  planId: string;
}

/** Active restaurant + branch (UTC, lunch all day, every day) with a standard and a premium menu. */
export async function createCatalog(
  ctx: TestContext,
  options: { origin?: { latitude: number; longitude: number }; currency?: string; limits?: { daily?: number | null; monthly?: number | null; total?: number | null }; durationMonths?: number } = {},
): Promise<CatalogFixture> {
  const origin = options.origin ?? BRANCH_ORIGIN;
  const currency = options.currency ?? 'USD';
  const restaurant = await ctx.prisma.restaurant.create({ data: { name: `Resto ${uid()}`, status: 'ACTIVE' } });
  const branch = await ctx.prisma.restaurantBranch.create({
    data: {
      restaurantId: restaurant.id,
      name: `Branch ${uid()}`,
      addressLine: '1 Test Street',
      city: 'Testville',
      latitude: origin.latitude,
      longitude: origin.longitude,
      timezone: 'UTC',
      openingHours: [],
      lunchStartTime: '00:00',
      lunchEndTime: '23:59',
    },
  });
  const menuBase = { branchId: branch.id, currency, availableDays: [1, 2, 3, 4, 5, 6, 7], startTime: '00:00', endTime: '23:59', status: 'ACTIVE' as const };
  const standard = await ctx.prisma.lunchMenu.create({ data: { ...menuBase, name: 'Standard', regularPrice: '12.00', restaurantPayoutAmount: '7.50' } });
  const premium = await ctx.prisma.lunchMenu.create({ data: { ...menuBase, name: 'Premium', regularPrice: '30.00', restaurantPayoutAmount: '18.00' } });
  const plan = await ctx.prisma.subscriptionPlan.create({
    data: {
      name: `Basic ${uid()}`,
      price: '100.00',
      currency,
      durationMonths: options.durationMonths ?? 1,
      dailyLunchLimit: options.limits?.daily === undefined ? 1 : options.limits.daily,
      monthlyLunchLimit: options.limits?.monthly ?? null,
      totalLunchLimit: options.limits?.total ?? null,
      isActive: true,
      menus: { create: [{ lunchMenuId: standard.id }] },
    },
  });
  return { restaurantId: restaurant.id, branchId: branch.id, standardMenuId: standard.id, premiumMenuId: premium.id, planId: plan.id };
}

export interface UserFixture {
  id: string;
  email: string;
  token: string;
  deviceId: string;
  deviceSecret: string;
}

/** Registers a user through the API and binds a device. */
export async function createUser(ctx: TestContext, options: { bindDevice?: boolean } = {}): Promise<UserFixture> {
  const email = `user-${uid()}@example.test`;
  const phone = `+9055${Math.floor(10_000_000 + Math.random() * 89_999_999)}`;
  const reg = await ctx.http().post(`${API}/auth/register`).send({ fullName: 'Test User', email, phone, password: PASSWORD }).expect(201);
  const token = reg.body.data.tokens.accessToken as string;
  const deviceId = `device-${uid()}-${uid()}`;
  let deviceSecret = '';
  if (options.bindDevice !== false) {
    const dev = await ctx
      .http()
      .post(`${API}/users/me/devices`)
      .set('Authorization', `Bearer ${token}`)
      .send({ deviceId, platform: 'ANDROID', password: PASSWORD })
      .expect(201);
    deviceSecret = dev.body.data.deviceSecret as string;
  }
  return { id: reg.body.data.user.id as string, email, token, deviceId, deviceSecret };
}

/** Gives the user an ACTIVE subscription to `planId` starting now (bypasses payment for QR tests). */
export async function activateSubscription(ctx: TestContext, userId: string, planId: string): Promise<string> {
  const plan = await ctx.prisma.subscriptionPlan.findUniqueOrThrow({ where: { id: planId } });
  const now = ctx.clock.now();
  const endsAt = new Date(now);
  endsAt.setUTCMonth(endsAt.getUTCMonth() + plan.durationMonths);
  const sub = await ctx.prisma.userSubscription.create({
    data: {
      userId,
      planId,
      status: 'ACTIVE',
      allocationType: 'USER_PAYS_100',
      planName: plan.name,
      durationMonths: plan.durationMonths,
      dailyLunchLimit: plan.dailyLunchLimit,
      monthlyLunchLimit: plan.monthlyLunchLimit,
      totalLunchLimit: plan.totalLunchLimit,
      listPrice: plan.price,
      totalPrice: plan.price,
      userContribution: plan.price,
      currency: plan.currency,
      paymentStatus: 'SUCCEEDED',
      startsAt: now,
      endsAt,
      activatedAt: now,
    },
  });
  return sub.id;
}

export interface StaffFixture {
  id: string;
  token: string;
  deviceId: string;
}

export async function createStaff(ctx: TestContext, restaurantId: string, branchIds: string[], role: 'OWNER' | 'MANAGER' | 'CASHIER' = 'CASHIER'): Promise<StaffFixture> {
  const phone = `+9056${Math.floor(10_000_000 + Math.random() * 89_999_999)}`;
  const staff = await ctx.prisma.restaurantStaff.create({
    data: {
      restaurantId,
      fullName: 'Test Cashier',
      phone,
      passwordHash: await ctx.hasher.hash(PASSWORD),
      role,
      branches: { create: branchIds.map((branchId) => ({ branchId })) },
    },
  });
  const deviceId = `scanner-${uid()}-${uid()}`;
  const res = await ctx.http().post(`${API}/partner/auth/login`).send({ login: phone, password: PASSWORD, deviceId }).expect(200);
  return { id: staff.id, token: res.body.data.tokens.accessToken as string, deviceId };
}

export function locationAt(ctx: TestContext, meters: number, origin = BRANCH_ORIGIN, extra: Record<string, unknown> = {}) {
  return { ...offsetCoordinates(origin, meters, 90), accuracyMeters: 12, capturedAt: ctx.clock.now().toISOString(), ...extra };
}
