import type { DiscountType } from '../../../generated/prisma/enums';

/** Percent discounts round down, and no discount exceeds the price. */
export function discountFor(priceMinor: number, type: DiscountType, value: number): number {
  const discount =
    type === 'PERCENT' ? Number((BigInt(priceMinor) * BigInt(value)) / 10000n) : value;
  return Math.min(discount, priceMinor);
}
