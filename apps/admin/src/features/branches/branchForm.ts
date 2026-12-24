import { z } from 'zod';
import type { BranchInput } from '../../api/catalog';
import { cleanBody, optionalPhone, optionalText } from '../../lib/forms';

const hhmm = z.string().regex(/^([01]\d|2[0-3]):[0-5]\d$/, 'Pick a time');

export const branchSchema = z
  .object({
    name: z.string().trim().min(2).max(200),
    addressLine: z.string().trim().min(3, 'Enter the street address').max(500),
    city: z.string().trim().min(2).max(120),
    district: optionalText(120),
    postalCode: optionalText(20),
    phone: optionalPhone(),
    latitude: z.number({ message: 'Pick the location on the map' }).min(-90).max(90),
    longitude: z.number({ message: 'Pick the location on the map' }).min(-180).max(180),
    timezone: z.string().min(1, 'Select the time zone'),
    openingHours: z.array(z.object({ day: z.number().int().min(1).max(7), open: hhmm, close: hhmm })).max(21),
    isLunchAvailable: z.boolean(),
    lunchStartTime: hhmm,
    lunchEndTime: hhmm,
    status: z.enum(['ACTIVE', 'TEMPORARILY_CLOSED', 'CLOSED']),
  })
  .refine((v) => v.lunchStartTime < v.lunchEndTime, { path: ['lunchEndTime'], message: 'Lunch must end after it starts' })
  .refine((v) => v.openingHours.every((h) => h.open < h.close), { path: ['openingHours'], message: 'Each opening slot must close after it opens' });
export type BranchValues = z.infer<typeof branchSchema>;

/** Request body for POST /admin/restaurants/:id/branches (create) or PATCH /admin/branches/:id (edit). */
export function toBranchBody(values: BranchValues, mode: 'create' | 'edit'): BranchInput {
  return cleanBody(values as Record<string, unknown>, mode) as BranchInput;
}
