import { z } from 'zod';
import type { MenuInput } from '../../api/catalog';
import { cleanBody, optionalHttps, optionalText } from '../../lib/forms';

const hhmm = z.string().regex(/^([01]\d|2[0-3]):[0-5]\d$/, 'Pick a time');
const amount = (label: string) => z.number({ message: `${label} is required` }).min(0, `${label} cannot be negative`).max(9_999_999_999);

export const menuSchema = z
  .object({
    branchId: z.string().min(1, 'Select a branch'),
    name: z.string().trim().min(2).max(200),
    description: optionalText(2000),
    imageUrl: optionalHttps(),
    regularPrice: amount('Regular price'),
    restaurantPayoutAmount: amount('Payout amount'),
    currency: z.string().regex(/^[A-Z]{3}$/, 'Select a currency'),
    availableDays: z.array(z.number()).min(1, 'Select at least one weekday'),
    startTime: hhmm,
    endTime: hhmm,
    status: z.enum(['DRAFT', 'ACTIVE', 'INACTIVE']),
    validFrom: z.string().nullable(),
    validUntil: z.string().nullable(),
  })
  .refine((v) => v.startTime < v.endTime, { path: ['endTime'], message: 'End time must be after start time' })
  .refine((v) => !v.validFrom || !v.validUntil || v.validFrom <= v.validUntil, { path: ['validUntil'], message: 'Must be on or after "valid from"' });
export type MenuValues = z.infer<typeof menuSchema>;

/** Request body for POST /admin/branches/:id/menus (create) or PATCH /admin/menus/:id (edit; status changes separately). */
export function toMenuBody(v: MenuValues, mode: 'create' | 'edit'): { branchId: string; body: MenuInput } {
  const { branchId, ...rest } = v;
  const body = {
    ...cleanBody({ ...rest, validFrom: rest.validFrom ?? '', validUntil: rest.validUntil ?? '' }, mode),
    regularPrice: v.regularPrice.toFixed(2),
    restaurantPayoutAmount: v.restaurantPayoutAmount.toFixed(2),
  } as MenuInput & { status?: string };
  if (mode === 'edit') {
    const { status: _status, ...update } = body;
    return { branchId, body: update as MenuInput };
  }
  return { branchId, body };
}

export const menuItemSchema = z.object({
  name: z.string().trim().min(1, 'Name is required').max(200),
  description: optionalText(2000),
  imageUrl: optionalHttps(),
  displayOrder: z.number().int().min(0).max(1000),
});
export type MenuItemValues = z.infer<typeof menuItemSchema>;
