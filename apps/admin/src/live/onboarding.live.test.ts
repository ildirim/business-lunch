/**
 * Live scenario, stage 1 (Scenarios A and B): an administrator onboards a restaurant, two branches,
 * Standard and Premium menus, staff, two plans and a promo code, using the dashboard's own form
 * schemas, request builders and API client against the running backend.
 */
import { authApi } from '../api/auth';
import { branchesApi, menusApi, restaurantsApi, staffApi } from '../api/catalog';
import { toApiError } from '../api/client';
import { plansApi, promosApi } from '../api/commerce';
import { branchSchema, toBranchBody } from '../features/branches/branchForm';
import { menuItemSchema, menuSchema, toMenuBody } from '../features/menus/menuSchema';
import { planSchema, toPlanBody } from '../features/plans/planSchema';
import { promoSchema, toPromoBody } from '../features/promos/promoSchema';
import { restaurantSchema, toRestaurantBody } from '../features/restaurants/restaurantForm';
import { staffSchema, toStaffCreate } from '../features/staff/staffForm';
import { cleanBody } from '../lib/forms';
import { enabled, type LiveState, writeState } from './liveState';

const run = Date.now().toString(36).toUpperCase();
const CURRENCY = 'AZN';
// Two branches ~1.2 km apart in Baku.
const BRANCH_POINTS = [
  { name: 'Nizami', latitude: 40.3777, longitude: 49.8457 },
  { name: 'Fountain Square', latitude: 40.3717, longitude: 49.8352 },
];
const MENU_TIERS = [
  { tier: 'STANDARD' as const, name: 'Business lunch', regularPrice: 14.9, payout: 9.5 },
  { tier: 'PREMIUM' as const, name: 'Chef premium', regularPrice: 29.9, payout: 19.75 },
];

describe.skipIf(!enabled)('live: restaurant onboarding and plans (admin dashboard client)', () => {
  const state: Partial<LiveState> = { runId: run, currency: CURRENCY, branches: [], menus: [], staff: [] };

  it('signs in as an administrator', async () => {
    const admin = await authApi.login(process.env.LIVE_ADMIN_EMAIL!, process.env.LIVE_ADMIN_PASSWORD!);
    expect(admin.permissions).toContain('restaurants:write');
  });

  it('Scenario A: creates and activates a restaurant with two located branches and priced menus', async () => {
    const restaurant = await restaurantsApi.create(
      toRestaurantBody(
        restaurantSchema.parse({
          name: `QA Bistro ${run}`,
          legalName: `QA Bistro ${run} LLC`,
          taxId: '',
          description: 'Created by the live acceptance run',
          logoUrl: '',
          contactEmail: `qa-${run.toLowerCase()}@example.com`,
          contactPhone: '+994125550000',
          website: '',
          status: 'ONBOARDING',
        }),
        'create',
      ),
    );
    expect(restaurant.status).toBe('ONBOARDING');
    state.restaurantId = restaurant.id;

    for (const point of BRANCH_POINTS) {
      const branch = await branchesApi.create(
        restaurant.id,
        toBranchBody(
          branchSchema.parse({
            name: `${point.name} ${run}`,
            addressLine: `${point.name} street 1`,
            city: 'Baku',
            district: '',
            postalCode: '',
            phone: '',
            latitude: point.latitude,
            longitude: point.longitude,
            timezone: 'Asia/Baku',
            openingHours: [1, 2, 3, 4, 5, 6, 7].map((day) => ({ day, open: '00:00', close: '23:59' })),
            isLunchAvailable: true,
            lunchStartTime: '00:00',
            lunchEndTime: '23:59',
            status: 'ACTIVE',
          }),
          'create',
        ),
      );
      expect(branch).toMatchObject({ latitude: point.latitude, longitude: point.longitude, timezone: 'Asia/Baku' });
      state.branches!.push({ id: branch.id, name: branch.name, latitude: branch.latitude, longitude: branch.longitude });

      for (const tier of MENU_TIERS) {
        const { branchId, body } = toMenuBody(
          menuSchema.parse({
            branchId: branch.id,
            name: `${tier.name} ${point.name}`,
            description: `${tier.tier.toLowerCase()} menu`,
            imageUrl: '',
            regularPrice: tier.regularPrice,
            restaurantPayoutAmount: tier.payout,
            currency: CURRENCY,
            availableDays: [1, 2, 3, 4, 5, 6, 7],
            startTime: '00:00',
            endTime: '23:59',
            status: 'DRAFT',
            validFrom: null,
            validUntil: null,
          }),
          'create',
        );
        const menu = await menusApi.create(branchId, body);
        for (const [i, item] of ['Lentil soup', 'Chicken plov', 'Shepherd salad'].entries()) {
          await menusApi.createItem(menu.id, cleanBody(menuItemSchema.parse({ name: item, description: '', imageUrl: '', displayOrder: i + 1 }), 'create'));
        }
        const active = await menusApi.setStatus(menu.id, 'ACTIVE');
        expect(active.status).toBe('ACTIVE');
        expect(Number(active.regularPrice)).toBe(tier.regularPrice);
        expect(Number(active.restaurantPayoutAmount)).toBe(tier.payout);
        state.menus!.push({ id: menu.id, branchId: branch.id, name: menu.name, tier: tier.tier, regularPrice: tier.regularPrice.toFixed(2), payout: tier.payout.toFixed(2) });
      }
    }
    // A draft menu that must never become plan-eligible.
    const { branchId, body } = toMenuBody(
      menuSchema.parse({
        branchId: state.branches![0].id,
        name: 'Unpublished draft',
        description: '',
        imageUrl: '',
        regularPrice: 10,
        restaurantPayoutAmount: 6,
        currency: CURRENCY,
        availableDays: [1],
        startTime: '12:00',
        endTime: '13:00',
        status: 'DRAFT',
        validFrom: null,
        validUntil: null,
      }),
      'create',
    );
    state.draftMenuId = (await menusApi.create(branchId, body)).id;

    const activated = await restaurantsApi.setStatus(restaurant.id, 'ACTIVE');
    expect(activated.status).toBe('ACTIVE');
    const detail = await restaurantsApi.get(restaurant.id);
    expect(detail.branches).toHaveLength(2);
  });

  it('creates staff for each branch', async () => {
    state.staffPassword = `Cashier${run}9x`;
    for (const [i, branch] of state.branches!.entries()) {
      const phone = `+99450${String(Date.now()).slice(-6)}${i}`;
      const { branchId, body } = toStaffCreate(
        staffSchema.parse({ fullName: `Cashier ${i + 1}`, phone, email: '', role: 'CASHIER', status: 'ACTIVE', branchIds: [branch.id], password: state.staffPassword }),
      );
      const staff = await staffApi.create(branchId, body);
      expect(staff.branches.map((b) => b.id)).toEqual([branch.id]);
      state.staff!.push({ branchId: branch.id, phone });
    }
  });

  it('Scenario B: Standard and Premium plans with menu eligibility, and a promo code', async () => {
    const plan = async (name: string, price: number, tier: 'STANDARD' | 'PREMIUM') => {
      const created = await plansApi.create(
        toPlanBody(
          planSchema.parse({ name: `${name} ${run}`, description: '', price, currency: CURRENCY, durationMonths: 1, dailyLunchLimit: 1, monthlyLunchLimit: 22, totalLunchLimit: null }),
          'create',
        ),
      );
      expect(created).toMatchObject({ durationMonths: 1, isActive: false });
      const menuIds = state.menus!.filter((m) => tier === 'PREMIUM' || m.tier === 'STANDARD').map((m) => m.id);
      await plansApi.attach(created.id, menuIds);
      expect((await plansApi.menus(created.id)).map((m) => m.id).sort()).toEqual([...menuIds].sort());
      expect((await plansApi.update(created.id, { isActive: true })).isActive).toBe(true);
      return created.id;
    };
    state.standardPlanId = await plan('Standard', 120, 'STANDARD');
    state.premiumPlanId = await plan('Premium', 220, 'PREMIUM');

    // Eligibility: a draft menu cannot be assigned to a plan.
    const refused = await plansApi.attach(state.standardPlanId, [state.draftMenuId!]).catch((e: unknown) => toApiError(e));
    expect(refused).toMatchObject({ code: 'MENUS_NOT_ELIGIBLE' });

    state.promoCode = `QA${run}`;
    const promo = await promosApi.create(
      toPromoBody(
        promoSchema.parse({
          code: state.promoCode,
          description: 'Live acceptance run',
          discountType: 'PERCENTAGE',
          discountValue: 10,
          currency: null,
          minPurchaseAmount: null,
          maxTotalUsage: 100,
          perUserLimit: 1,
          startsAt: new Date(Date.now() - 60_000).toISOString(),
          expiresAt: new Date(Date.now() + 7 * 86_400_000).toISOString(),
          isActive: true,
          planIds: [state.standardPlanId, state.premiumPlanId],
        }),
        'create',
      ),
    );
    expect(promo.code).toBe(state.promoCode);
    writeState(state as LiveState);
  });
});
