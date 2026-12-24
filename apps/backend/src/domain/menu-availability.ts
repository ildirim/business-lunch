import { formatDateOnly, type LocalDateTime, toLocalDateTime } from '../common/time/local-time.js';

export interface AvailabilityMenu {
  status: string;
  deletedAt: Date | null;
  availableDays: number[];
  startTime: string;
  endTime: string;
  validFrom: Date | null;
  validUntil: Date | null;
}

export interface AvailabilityBranch {
  status: string;
  deletedAt: Date | null;
  isLunchAvailable: boolean;
  lunchStartTime: string;
  lunchEndTime: string;
  timezone: string;
}

export interface AvailabilityRestaurant {
  status: string;
  deletedAt: Date | null;
}

export type UnavailableReason =
  | 'RESTAURANT_INACTIVE'
  | 'BRANCH_INACTIVE'
  | 'LUNCH_NOT_OFFERED'
  | 'MENU_INACTIVE'
  | 'MENU_NOT_YET_VALID'
  | 'MENU_EXPIRED'
  | 'NOT_SERVED_TODAY'
  | 'OUTSIDE_SERVING_HOURS';

export interface AvailabilityResult {
  available: boolean;
  reasons: UnavailableReason[];
  local: LocalDateTime;
}

/**
 * Whether a menu can be served right now at its branch. All time rules are evaluated in the
 * branch's time zone: the weekday must be in `availableDays`, the local time inside both the menu
 * window and the branch lunch window (start inclusive, end exclusive), and the local date inside
 * the menu's validity range.
 */
export function checkMenuAvailability(
  menu: AvailabilityMenu,
  branch: AvailabilityBranch,
  restaurant: AvailabilityRestaurant,
  now: Date,
): AvailabilityResult {
  const local = toLocalDateTime(now, branch.timezone);
  const reasons: UnavailableReason[] = [];

  if (restaurant.status !== 'ACTIVE' || restaurant.deletedAt) reasons.push('RESTAURANT_INACTIVE');
  if (branch.status !== 'ACTIVE' || branch.deletedAt) reasons.push('BRANCH_INACTIVE');
  if (!branch.isLunchAvailable) reasons.push('LUNCH_NOT_OFFERED');
  if (menu.status !== 'ACTIVE' || menu.deletedAt) reasons.push('MENU_INACTIVE');
  if (menu.validFrom && local.date < formatDateOnly(menu.validFrom)) reasons.push('MENU_NOT_YET_VALID');
  if (menu.validUntil && local.date > formatDateOnly(menu.validUntil)) reasons.push('MENU_EXPIRED');
  if (!menu.availableDays.includes(local.isoWeekday)) reasons.push('NOT_SERVED_TODAY');
  const inMenuWindow = local.time >= menu.startTime && local.time < menu.endTime;
  const inBranchWindow = local.time >= branch.lunchStartTime && local.time < branch.lunchEndTime;
  if (!inMenuWindow || !inBranchWindow) reasons.push('OUTSIDE_SERVING_HOURS');

  return { available: reasons.length === 0, reasons, local };
}
