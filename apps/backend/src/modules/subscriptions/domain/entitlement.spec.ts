import { EntitlementFacts, findDenial } from './entitlement';

const facts = (): EntitlementFacts & {
  subscription: NonNullable<EntitlementFacts['subscription']>;
} => ({
  now: new Date('2026-06-10T09:00:00Z'),
  local: { date: '2026-06-10', weekday: 3, time: '13:00' },
  subscription: {
    status: 'ACTIVE',
    startsAt: new Date('2026-06-01T00:00:00Z'),
    endsAt: new Date('2026-07-01T00:00:00Z'),
    maxLunchesDaily: 1,
    maxLunchesTotal: 20,
  },
  planTier: 1,
  assignment: { tierOverride: false },
  menu: {
    minTier: 1,
    isOffered: true,
    availableDays: [1, 2, 3, 4, 5],
    availableFrom: '12:00',
    availableUntil: '15:00',
  },
  redeemedToday: 0,
  redeemedTotal: 0,
});

describe('findDenial', () => {
  it('allows an eligible lunch', () => expect(findDenial(facts())).toBeNull());

  it('needs a subscription', () => {
    expect(findDenial({ ...facts(), subscription: null })).toBe('NO_ACTIVE_SUBSCRIPTION');
  });

  it('refuses at the exact end of the subscription', () => {
    const f = facts();
    expect(findDenial({ ...f, now: f.subscription.endsAt })).toBe('NO_ACTIVE_SUBSCRIPTION');
  });

  it('refuses a menu that is not assigned to the plan, whatever its tier', () => {
    expect(findDenial({ ...facts(), planTier: 9, assignment: null })).toBe('MENU_NOT_IN_PLAN');
  });

  it('refuses a higher-tier menu unless it was assigned deliberately', () => {
    const f = facts();
    f.menu.minTier = 2;
    expect(findDenial(f)).toBe('MENU_TIER_TOO_HIGH');
    expect(findDenial({ ...f, assignment: { tierOverride: true } })).toBeNull();
  });

  it('refuses a withdrawn menu', () => {
    const f = facts();
    f.menu.isOffered = false;
    expect(findDenial(f)).toBe('MENU_UNAVAILABLE');
  });

  it.each([
    { weekday: 6, time: '13:00' },
    { weekday: 3, time: '11:59' },
    { weekday: 3, time: '15:00' },
  ])('refuses outside serving hours: %p', (moment) => {
    expect(findDenial({ ...facts(), local: { date: '2026-06-10', ...moment } })).toBe(
      'MENU_NOT_SERVED_NOW',
    );
  });

  it('enforces the daily and total limits', () => {
    expect(findDenial({ ...facts(), redeemedToday: 1 })).toBe('DAILY_LIMIT_REACHED');
    expect(findDenial({ ...facts(), redeemedTotal: 20 })).toBe('TOTAL_LIMIT_REACHED');
    const uncapped = facts();
    uncapped.subscription.maxLunchesTotal = null;
    expect(findDenial({ ...uncapped, redeemedTotal: 500 })).toBeNull();
  });
});
