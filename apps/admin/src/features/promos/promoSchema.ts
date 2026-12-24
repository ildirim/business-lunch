import type { PromoInput } from '../../api/commerce';
import { z } from 'zod';
import { optionalText } from '../../lib/forms';

export const promoSchema = z
  .object({
    code: z.string().trim().toUpperCase().regex(/^[A-Z0-9_-]{3,64}$/, '3–64 characters: A–Z, 0–9, "_" or "-"'),
    description: optionalText(500),
    discountType: z.enum(['PERCENTAGE', 'FIXED_AMOUNT']),
    discountValue: z.number({ message: 'Enter the discount' }).gt(0, 'Must be greater than 0'),
    currency: z.string().nullable(),
    minPurchaseAmount: z.number().min(0).nullable(),
    maxTotalUsage: z.number().int().min(1).nullable(),
    perUserLimit: z.number({ message: 'Required' }).int().min(1).max(1000),
    startsAt: z.string({ message: 'Required' }).min(1, 'Required'),
    expiresAt: z.string({ message: 'Required' }).min(1, 'Required'),
    isActive: z.boolean(),
    planIds: z.array(z.string()),
  })
  .refine((v) => v.discountType !== 'PERCENTAGE' || v.discountValue <= 100, { path: ['discountValue'], message: 'A percentage cannot exceed 100' })
  .refine((v) => (v.discountType !== 'FIXED_AMOUNT' && v.minPurchaseAmount === null) || Boolean(v.currency), { path: ['currency'], message: 'Required for fixed discounts and minimum purchase' })
  .refine((v) => !v.startsAt || !v.expiresAt || new Date(v.startsAt) < new Date(v.expiresAt), { path: ['expiresAt'], message: 'Must be after the start date' });
export type PromoValues = z.infer<typeof promoSchema>;

/** Request body for POST /admin/promo-codes (create, includes the code) or PATCH (edit: cleared fields become null). */
export function toPromoBody(v: PromoValues, mode: 'create' | 'edit'): PromoInput {
  const edit = mode === 'edit';
  const body = {
    description: v.description || (edit ? null : undefined),
    discountType: v.discountType,
    discountValue: v.discountValue.toFixed(2),
    currency: v.currency ?? (edit ? null : undefined),
    minPurchaseAmount: v.minPurchaseAmount === null ? (edit ? null : undefined) : v.minPurchaseAmount.toFixed(2),
    maxTotalUsage: v.maxTotalUsage ?? (edit ? null : undefined),
    perUserLimit: v.perUserLimit,
    startsAt: v.startsAt,
    expiresAt: v.expiresAt,
    isActive: v.isActive,
    planIds: v.planIds,
  } as PromoInput;
  return edit ? body : { ...body, code: v.code };
}
