import { type Decimal, money, sumMoney } from '../common/money/money.js';

export interface PayableRedemption {
  status: 'COMPLETED' | 'CANCELLED';
  currency: string;
  restaurantPayoutAmountSnapshot: Decimal | string;
}

export interface SettlementTotals {
  currency: string;
  redemptionCount: number;
  totalPayoutAmount: Decimal;
}

/**
 * Restaurant payout per currency, from the payout snapshots taken at redemption time. Cancelled
 * redemptions are never payable.
 */
export function calculateSettlementTotals(redemptions: readonly PayableRedemption[]): SettlementTotals[] {
  const byCurrency = new Map<string, Decimal[]>();
  for (const redemption of redemptions) {
    if (redemption.status !== 'COMPLETED') continue;
    const list = byCurrency.get(redemption.currency) ?? [];
    list.push(money(redemption.restaurantPayoutAmountSnapshot));
    byCurrency.set(redemption.currency, list);
  }
  return [...byCurrency.entries()]
    .sort(([a], [b]) => a.localeCompare(b))
    .map(([currency, amounts]) => ({ currency, redemptionCount: amounts.length, totalPayoutAmount: sumMoney(amounts) }));
}

/** Snapshot taken when a lunch is redeemed: later menu price changes never alter it. */
export function payoutSnapshot(menu: { restaurantPayoutAmount: Decimal | string; regularPrice: Decimal | string; currency: string; name: string }) {
  return {
    restaurantPayoutAmountSnapshot: money(menu.restaurantPayoutAmount),
    regularPriceSnapshot: money(menu.regularPrice),
    currency: menu.currency,
    menuNameSnapshot: menu.name,
  };
}
