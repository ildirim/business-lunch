import { addCalendarMonths } from '../common/time/local-time.js';

export interface SubscriptionPeriod {
  startsAt: Date;
  endsAt: Date;
}

/** Subscription period using calendar-month arithmetic (Jan 31 + 1 month = Feb 28/29), in UTC. */
export function computeSubscriptionPeriod(startsAt: Date, durationMonths: number): SubscriptionPeriod {
  if (!Number.isInteger(durationMonths) || durationMonths < 1) {
    throw new Error('durationMonths must be a positive integer');
  }
  return { startsAt, endsAt: addCalendarMonths(startsAt, durationMonths) };
}

export function isWithinPeriod(period: { startsAt: Date | null; endsAt: Date | null }, now: Date): boolean {
  return Boolean(period.startsAt && period.endsAt && period.startsAt <= now && now < period.endsAt);
}

/**
 * The subscription "month" containing `now`: [startsAt + k months, startsAt + (k+1) months).
 * Monthly lunch limits are counted inside this window, so every subscription month has the same
 * allowance regardless of the calendar month it starts in.
 */
export function subscriptionMonthWindow(startsAt: Date, now: Date): { from: Date; to: Date } {
  let k = (now.getUTCFullYear() - startsAt.getUTCFullYear()) * 12 + (now.getUTCMonth() - startsAt.getUTCMonth());
  if (k < 0) k = 0;
  let from = addCalendarMonths(startsAt, k);
  if (from > now && k > 0) {
    k -= 1;
    from = addCalendarMonths(startsAt, k);
  }
  return { from, to: addCalendarMonths(startsAt, k + 1) };
}
