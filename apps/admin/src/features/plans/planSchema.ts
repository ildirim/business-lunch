import type { PlanInput } from '../../api/commerce';
import { z } from 'zod';
import { optionalText } from '../../lib/forms';

const limit = (max: number) => z.number().int().min(1, 'At least 1').max(max).nullable();

export const planSchema = z.object({
  name: z.string().trim().min(2).max(200),
  description: optionalText(4000),
  price: z.number({ message: 'Price is required' }).min(0).max(9_999_999_999),
  currency: z.string().regex(/^[A-Z]{3}$/),
  durationMonths: z.number({ message: 'Enter the duration' }).int('Whole months only').min(1, 'At least 1 month').max(120, 'At most 120 months'),
  dailyLunchLimit: limit(10),
  monthlyLunchLimit: limit(1000),
  totalLunchLimit: limit(100_000),
});
export type PlanValues = z.infer<typeof planSchema>;

/** Request body for POST /admin/subscription-plans (create) or PATCH (edit: an empty description is cleared). */
export function toPlanBody(v: PlanValues, mode: 'create' | 'edit'): PlanInput {
  return { ...v, description: v.description || (mode === 'edit' ? null : undefined), price: v.price.toFixed(2) } as PlanInput;
}
