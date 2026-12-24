import { type Decimal, minMoney, money, roundMoney } from '../common/money/money.js';

export interface PromoRules {
  discountType: 'PERCENTAGE' | 'FIXED_AMOUNT';
  discountValue: Decimal | string;
  currency: string | null;
  minPurchaseAmount: Decimal | string | null;
  startsAt: Date;
  expiresAt: Date;
  isActive: boolean;
  deletedAt: Date | null;
  maxTotalUsage: number | null;
  usageCount: number;
  perUserLimit: number;
  /** Empty = all plans. */
  planIds: string[];
}

export type PromoRejection =
  | 'PROMO_INACTIVE'
  | 'PROMO_NOT_STARTED'
  | 'PROMO_EXPIRED'
  | 'PROMO_NOT_APPLICABLE_TO_PLAN'
  | 'PROMO_CURRENCY_MISMATCH'
  | 'PROMO_MIN_PURCHASE_NOT_MET'
  | 'PROMO_USAGE_LIMIT_REACHED'
  | 'PROMO_USER_LIMIT_REACHED';

export type PromoEvaluation =
  | { valid: true; discountAmount: Decimal; finalPrice: Decimal }
  | { valid: false; reason: PromoRejection };

/**
 * Validates a promo code for a plan purchase and computes the discount (rounded to cents, never
 * more than the price). `userUsages` counts the user's reserved + confirmed usages.
 */
export function evaluatePromo(
  promo: PromoRules,
  plan: { id: string; price: Decimal | string; currency: string },
  userUsages: number,
  now: Date,
): PromoEvaluation {
  if (!promo.isActive || promo.deletedAt) return { valid: false, reason: 'PROMO_INACTIVE' };
  if (now < promo.startsAt) return { valid: false, reason: 'PROMO_NOT_STARTED' };
  if (now >= promo.expiresAt) return { valid: false, reason: 'PROMO_EXPIRED' };
  if (promo.planIds.length > 0 && !promo.planIds.includes(plan.id)) return { valid: false, reason: 'PROMO_NOT_APPLICABLE_TO_PLAN' };
  if (promo.currency && promo.currency !== plan.currency) return { valid: false, reason: 'PROMO_CURRENCY_MISMATCH' };

  const price = money(plan.price);
  if (promo.minPurchaseAmount && price.lessThan(promo.minPurchaseAmount)) return { valid: false, reason: 'PROMO_MIN_PURCHASE_NOT_MET' };
  if (promo.maxTotalUsage != null && promo.usageCount >= promo.maxTotalUsage) return { valid: false, reason: 'PROMO_USAGE_LIMIT_REACHED' };
  if (userUsages >= promo.perUserLimit) return { valid: false, reason: 'PROMO_USER_LIMIT_REACHED' };

  const raw = promo.discountType === 'PERCENTAGE' ? price.times(promo.discountValue).dividedBy(100) : money(promo.discountValue);
  const discountAmount = minMoney(roundMoney(raw), price);
  return { valid: true, discountAmount, finalPrice: price.minus(discountAmount) };
}
