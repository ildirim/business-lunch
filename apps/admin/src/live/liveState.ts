import { readFileSync, writeFileSync } from 'node:fs';

/** Data handed between the admin, user-app and partner-app stages of the live scenario. */
export interface LiveState {
  runId: string;
  restaurantId: string;
  currency: string;
  branches: { id: string; name: string; latitude: number; longitude: number }[];
  menus: { id: string; branchId: string; name: string; tier: 'STANDARD' | 'PREMIUM'; regularPrice: string; payout: string }[];
  draftMenuId: string;
  standardPlanId: string;
  premiumPlanId: string;
  promoCode: string;
  staffPassword: string;
  staff: { branchId: string; phone: string }[];
  // Filled by later stages:
  [key: string]: unknown;
}

export const enabled = Boolean(process.env.LIVE_API_URL && process.env.LIVE_STATE);
const path = () => process.env.LIVE_STATE as string;

export const readState = (): LiveState => JSON.parse(readFileSync(path(), 'utf8')) as LiveState;
export const writeState = (state: LiveState): void => writeFileSync(path(), JSON.stringify(state, null, 2));
