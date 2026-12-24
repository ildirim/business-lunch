import { offsetCoordinates } from '../common/geo/haversine.js';
import { money } from '../common/money/money.js';
import { addCalendarMonths, toLocalDateTime } from '../common/time/local-time.js';
import { evaluateLocation, type GeofencePolicy } from './geolocation.js';
import { checkMenuAvailability } from './menu-availability.js';
import { allocatePayment } from './payment-allocation.js';
import { evaluatePromo, type PromoRules } from './promo-discount.js';
import { evaluateLunchLimits } from './redemption-limits.js';
import { calculateSettlementTotals, payoutSnapshot } from './settlement.js';
import { computeSubscriptionPeriod, subscriptionMonthWindow } from './subscription-period.js';

const iso = (value: string) => new Date(value);

describe('subscription periods (calendar months, UTC)', () => {
  it.each([
    ['2026-01-15T10:00:00Z', 1, '2026-02-15T10:00:00.000Z'],
    ['2026-01-31T10:00:00Z', 1, '2026-02-28T10:00:00.000Z'],
    ['2028-01-31T10:00:00Z', 1, '2028-02-29T10:00:00.000Z'],
    ['2026-03-31T00:00:00Z', 3, '2026-06-30T00:00:00.000Z'],
    ['2026-08-31T23:59:59Z', 6, '2027-02-28T23:59:59.000Z'],
    ['2026-05-10T08:30:00Z', 12, '2027-05-10T08:30:00.000Z'],
    ['2026-05-10T08:30:00Z', 7, '2026-12-10T08:30:00.000Z'],
  ])('%s + %i months = %s', (start, months, expected) => {
    expect(computeSubscriptionPeriod(iso(start), months).endsAt.toISOString()).toBe(expected);
  });

  it('rejects non-positive durations', () => {
    expect(() => computeSubscriptionPeriod(new Date(), 0)).toThrow();
    expect(() => computeSubscriptionPeriod(new Date(), 1.5)).toThrow();
  });

  it('finds the subscription month containing now', () => {
    const start = iso('2026-01-31T09:00:00Z');
    expect(subscriptionMonthWindow(start, iso('2026-02-10T00:00:00Z'))).toEqual({ from: start, to: iso('2026-02-28T09:00:00Z') });
    expect(subscriptionMonthWindow(start, iso('2026-03-01T00:00:00Z'))).toEqual({
      from: iso('2026-02-28T09:00:00Z'),
      to: iso('2026-03-31T09:00:00Z'),
    });
    expect(subscriptionMonthWindow(start, iso('2026-03-15T00:00:00Z')).from).toEqual(iso('2026-02-28T09:00:00Z'));
  });

  it('addCalendarMonths handles year rollover and negatives', () => {
    expect(addCalendarMonths(iso('2026-11-30T00:00:00Z'), 3).toISOString()).toBe('2027-02-28T00:00:00.000Z');
    expect(addCalendarMonths(iso('2026-03-31T00:00:00Z'), -1).toISOString()).toBe('2026-02-28T00:00:00.000Z');
  });
});

describe('local time', () => {
  it('converts to the branch time zone', () => {
    // 2026-06-01 is a Monday. 09:30 UTC = 12:30 in Istanbul (UTC+3).
    expect(toLocalDateTime(iso('2026-06-01T09:30:00Z'), 'Europe/Istanbul')).toEqual({ date: '2026-06-01', time: '12:30', isoWeekday: 1 });
    // Late UTC evening is already the next day in Baku (UTC+4).
    expect(toLocalDateTime(iso('2026-06-01T21:30:00Z'), 'Asia/Baku')).toEqual({ date: '2026-06-02', time: '01:30', isoWeekday: 2 });
  });
});

describe('menu availability', () => {
  const restaurant = { status: 'ACTIVE', deletedAt: null };
  const branch = { status: 'ACTIVE', deletedAt: null, isLunchAvailable: true, lunchStartTime: '11:30', lunchEndTime: '15:00', timezone: 'Europe/Istanbul' };
  const menu = {
    status: 'ACTIVE',
    deletedAt: null,
    availableDays: [1, 2, 3, 4, 5],
    startTime: '12:00',
    endTime: '14:30',
    validFrom: null,
    validUntil: null,
  };
  const mondayNoonLocal = iso('2026-06-01T09:30:00Z'); // 12:30 Istanbul

  it('is available inside every window', () => {
    expect(checkMenuAvailability(menu, branch, restaurant, mondayNoonLocal)).toMatchObject({ available: true, reasons: [] });
  });

  it('respects weekdays, serving hours and validity', () => {
    expect(checkMenuAvailability(menu, branch, restaurant, iso('2026-06-06T09:30:00Z')).reasons).toContain('NOT_SERVED_TODAY');
    expect(checkMenuAvailability(menu, branch, restaurant, iso('2026-06-01T11:30:00Z')).reasons).toContain('OUTSIDE_SERVING_HOURS'); // 14:30 end is exclusive
    expect(checkMenuAvailability({ ...menu, validUntil: iso('2026-05-31T00:00:00Z') }, branch, restaurant, mondayNoonLocal).reasons).toContain('MENU_EXPIRED');
    expect(checkMenuAvailability(menu, { ...branch, isLunchAvailable: false }, restaurant, mondayNoonLocal).reasons).toContain('LUNCH_NOT_OFFERED');
    expect(checkMenuAvailability({ ...menu, status: 'INACTIVE' }, branch, { status: 'PAUSED', deletedAt: null }, mondayNoonLocal).reasons).toEqual(
      expect.arrayContaining(['MENU_INACTIVE', 'RESTAURANT_INACTIVE']),
    );
  });
});

describe('lunch limits', () => {
  it('treats null limits as unlimited', () => {
    expect(evaluateLunchLimits({ dailyLunchLimit: null, monthlyLunchLimit: null, totalLunchLimit: null }, { today: 50, thisMonth: 500, total: 5000 })).toEqual({
      allowed: true,
      violation: null,
      remaining: { today: null, thisMonth: null, total: null },
    });
  });

  it.each([
    [{ dailyLunchLimit: 1, monthlyLunchLimit: 20, totalLunchLimit: 100 }, { today: 1, thisMonth: 5, total: 5 }, 'DAILY_LIMIT_REACHED'],
    [{ dailyLunchLimit: 2, monthlyLunchLimit: 20, totalLunchLimit: 100 }, { today: 0, thisMonth: 20, total: 20 }, 'MONTHLY_LIMIT_REACHED'],
    [{ dailyLunchLimit: 2, monthlyLunchLimit: null, totalLunchLimit: 10 }, { today: 0, thisMonth: 3, total: 10 }, 'TOTAL_LIMIT_REACHED'],
  ])('reports %#', (limits, usage, violation) => {
    expect(evaluateLunchLimits(limits, usage)).toMatchObject({ allowed: false, violation });
  });
});

describe('geofence', () => {
  const branch = { latitude: 41.0082, longitude: 28.9784 };
  const policy: GeofencePolicy = { maxDistanceMeters: 200, maxAccuracyMeters: 100, maxLocationAgeSeconds: 60, maxFutureSkewSeconds: 10, maxSpeedKmh: 250 };
  const now = iso('2026-06-01T09:30:00Z');
  const at = (meters: number, extra: Partial<{ accuracyMeters: number; capturedAt: Date; isMocked: boolean }> = {}) => ({
    ...offsetCoordinates(branch, meters, 45),
    accuracyMeters: 15,
    capturedAt: now,
    ...extra,
  });

  it('accepts 150 m and rejects 250 m from the branch', () => {
    expect(evaluateLocation(at(150), branch, policy, now)).toMatchObject({ ok: true, failure: null });
    const far = evaluateLocation(at(250), branch, policy, now);
    expect(far).toMatchObject({ ok: false, failure: 'LOCATION_OUT_OF_RANGE', suspicious: false });
    expect(far.distanceMeters).toBeGreaterThan(249);
    expect(far.distanceMeters).toBeLessThan(251);
  });

  it('is exact at the 200 m boundary', () => {
    expect(evaluateLocation(at(199.5), branch, policy, now).ok).toBe(true);
    expect(evaluateLocation(at(200.5), branch, policy, now).ok).toBe(false);
  });

  it.each([
    [{ isMocked: true }, 'LOCATION_MOCKED', true],
    [{ accuracyMeters: 0 }, 'LOCATION_ACCURACY_INVALID', true],
    [{ accuracyMeters: 500 }, 'LOCATION_ACCURACY_TOO_LOW', false],
    [{ capturedAt: iso('2026-06-01T09:28:00Z') }, 'LOCATION_STALE', false],
    [{ capturedAt: iso('2026-06-01T09:31:00Z') }, 'LOCATION_TIMESTAMP_IN_FUTURE', true],
  ])('rejects %o as %s', (extra, failure, suspicious) => {
    expect(evaluateLocation(at(50, extra), branch, policy, now)).toMatchObject({ ok: false, failure, suspicious });
  });

  it('flags impossible travel since the previous fix', () => {
    const previous = { ...offsetCoordinates(branch, 50_000, 0), at: iso('2026-06-01T09:20:00Z') }; // 50 km in 10 min
    expect(evaluateLocation(at(50), branch, policy, now, previous)).toMatchObject({ failure: 'LOCATION_IMPOSSIBLE_TRAVEL', suspicious: true });
    const plausible = { ...offsetCoordinates(branch, 5_000, 0), at: iso('2026-06-01T09:00:00Z') }; // 5 km in 30 min
    expect(evaluateLocation(at(50), branch, policy, now, plausible).ok).toBe(true);
  });
});

describe('promo codes', () => {
  const now = iso('2026-06-01T09:00:00Z');
  const plan = { id: 'plan-1', price: '100.00', currency: 'USD' };
  const promo: PromoRules = {
    discountType: 'PERCENTAGE',
    discountValue: '15',
    currency: null,
    minPurchaseAmount: null,
    startsAt: iso('2026-01-01T00:00:00Z'),
    expiresAt: iso('2027-01-01T00:00:00Z'),
    isActive: true,
    deletedAt: null,
    maxTotalUsage: 10,
    usageCount: 0,
    perUserLimit: 1,
    planIds: [],
  };

  it('computes percentage and fixed discounts, capped at the price', () => {
    expect(evaluatePromo(promo, plan, 0, now)).toMatchObject({ valid: true });
    const pct = evaluatePromo(promo, plan, 0, now);
    expect(pct.valid && pct.discountAmount.toFixed(2)).toBe('15.00');
    const fixed = evaluatePromo({ ...promo, discountType: 'FIXED_AMOUNT', discountValue: '150', currency: 'USD' }, plan, 0, now);
    expect(fixed.valid && fixed.finalPrice.toFixed(2)).toBe('0.00');
    const odd = evaluatePromo({ ...promo, discountValue: '33.33' }, { ...plan, price: '10.01' }, 0, now);
    expect(odd.valid && odd.discountAmount.toFixed(2)).toBe('3.34');
  });

  it.each([
    [{ isActive: false }, 0, 'PROMO_INACTIVE'],
    [{ startsAt: iso('2026-07-01T00:00:00Z') }, 0, 'PROMO_NOT_STARTED'],
    [{ expiresAt: now }, 0, 'PROMO_EXPIRED'],
    [{ planIds: ['other'] }, 0, 'PROMO_NOT_APPLICABLE_TO_PLAN'],
    [{ currency: 'EUR', discountType: 'FIXED_AMOUNT' as const }, 0, 'PROMO_CURRENCY_MISMATCH'],
    [{ minPurchaseAmount: '150.00', currency: 'USD' }, 0, 'PROMO_MIN_PURCHASE_NOT_MET'],
    [{ usageCount: 10 }, 0, 'PROMO_USAGE_LIMIT_REACHED'],
    [{}, 1, 'PROMO_USER_LIMIT_REACHED'],
  ])('rejects %o', (override, usages, reason) => {
    expect(evaluatePromo({ ...promo, ...override }, plan, usages, now)).toEqual({ valid: false, reason });
  });
});

describe('B2B payment allocation', () => {
  it.each([
    ['USER_PAYS_100', '120.00', '120.00', '0.00'],
    ['COMPANY_PAYS_100', '120.00', '0.00', '120.00'],
    ['SPLIT_50_50', '120.00', '60.00', '60.00'],
    ['SPLIT_50_50', '10.01', '5.00', '5.01'],
    ['SPLIT_50_50', '0.00', '0.00', '0.00'],
  ] as const)('%s of %s → user %s / company %s', (type, total, user, company) => {
    const allocation = allocatePayment(total, type);
    expect(allocation.userContribution.toFixed(2)).toBe(user);
    expect(allocation.companyContribution.toFixed(2)).toBe(company);
    expect(allocation.userContribution.plus(allocation.companyContribution).equals(money(total))).toBe(true);
  });
});

describe('settlement calculation', () => {
  it('sums payout snapshots per currency and ignores cancelled redemptions', () => {
    const totals = calculateSettlementTotals([
      { status: 'COMPLETED', currency: 'USD', restaurantPayoutAmountSnapshot: '7.50' },
      { status: 'COMPLETED', currency: 'USD', restaurantPayoutAmountSnapshot: '7.25' },
      { status: 'CANCELLED', currency: 'USD', restaurantPayoutAmountSnapshot: '100.00' },
      { status: 'COMPLETED', currency: 'EUR', restaurantPayoutAmountSnapshot: '9.99' },
    ]);
    expect(totals.map((t) => [t.currency, t.redemptionCount, t.totalPayoutAmount.toFixed(2)])).toEqual([
      ['EUR', 1, '9.99'],
      ['USD', 2, '14.75'],
    ]);
  });

  it('snapshots payout and price from the menu', () => {
    const snapshot = payoutSnapshot({ restaurantPayoutAmount: '8.00', regularPrice: '12.00', currency: 'USD', name: 'Chef lunch' });
    expect(snapshot.restaurantPayoutAmountSnapshot.toFixed(2)).toBe('8.00');
    expect(snapshot.menuNameSnapshot).toBe('Chef lunch');
  });
});
