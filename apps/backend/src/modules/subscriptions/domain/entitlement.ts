import type { LocalMoment } from '../../../common/business-clock';

export type DenialCode =
  | 'NO_ACTIVE_SUBSCRIPTION'
  | 'MENU_NOT_IN_PLAN'
  | 'MENU_TIER_TOO_HIGH'
  | 'MENU_UNAVAILABLE'
  | 'MENU_NOT_SERVED_NOW'
  | 'DAILY_LIMIT_REACHED'
  | 'TOTAL_LIMIT_REACHED';

export const DENIAL_MESSAGES: Record<DenialCode, string> = {
  NO_ACTIVE_SUBSCRIPTION: 'There is no active subscription',
  MENU_NOT_IN_PLAN: 'This menu is not part of the subscription plan',
  MENU_TIER_TOO_HIGH: 'This menu needs a higher subscription plan',
  MENU_UNAVAILABLE: 'This menu is not offered at the moment',
  MENU_NOT_SERVED_NOW: 'This menu is not served at this time',
  DAILY_LIMIT_REACHED: 'The lunch limit for today is used up',
  TOTAL_LIMIT_REACHED: 'The lunch limit of this subscription is used up',
};

export interface EntitlementFacts {
  now: Date;
  local: LocalMoment;
  subscription: {
    status: string;
    startsAt: Date;
    endsAt: Date;
    maxLunchesDaily: number;
    maxLunchesTotal: number | null;
  } | null;
  planTier: number;
  /** The explicit plan-menu row, or null when the menu was never assigned to the plan. */
  assignment: { tierOverride: boolean } | null;
  menu: {
    minTier: number;
    /** Menu, branch and restaurant are all active. */
    isOffered: boolean;
    availableDays: number[];
    availableFrom: string;
    availableUntil: string;
  };
  redeemedToday: number;
  redeemedTotal: number;
}

/**
 * The one definition of "may this subscriber have this lunch now". Used when the QR code is
 * created and again when it is scanned, because anything may change in between.
 */
export function findDenial(facts: EntitlementFacts): DenialCode | null {
  const { subscription, menu, local, now } = facts;
  if (
    !subscription ||
    subscription.status !== 'ACTIVE' ||
    now < subscription.startsAt ||
    now >= subscription.endsAt
  ) {
    return 'NO_ACTIVE_SUBSCRIPTION';
  }
  if (!facts.assignment) return 'MENU_NOT_IN_PLAN';
  if (menu.minTier > facts.planTier && !facts.assignment.tierOverride) return 'MENU_TIER_TOO_HIGH';
  if (!menu.isOffered) return 'MENU_UNAVAILABLE';
  if (
    !menu.availableDays.includes(local.weekday) ||
    local.time < menu.availableFrom ||
    local.time >= menu.availableUntil
  ) {
    return 'MENU_NOT_SERVED_NOW';
  }
  if (
    subscription.maxLunchesTotal !== null &&
    facts.redeemedTotal >= subscription.maxLunchesTotal
  ) {
    return 'TOTAL_LIMIT_REACHED';
  }
  if (facts.redeemedToday >= subscription.maxLunchesDaily) return 'DAILY_LIMIT_REACHED';
  return null;
}
