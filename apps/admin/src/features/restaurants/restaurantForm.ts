import { z } from 'zod';
import type { RestaurantInput } from '../../api/catalog';
import { cleanBody, optionalEmail, optionalHttps, optionalPhone, optionalText, optionalUrl } from '../../lib/forms';

export const restaurantSchema = z.object({
  name: z.string().trim().min(2, 'At least 2 characters').max(200),
  legalName: optionalText(255),
  taxId: optionalText(64),
  description: optionalText(4000),
  logoUrl: optionalHttps(),
  contactEmail: optionalEmail(),
  contactPhone: optionalPhone(),
  website: optionalUrl(),
  status: z.enum(['ONBOARDING', 'ACTIVE', 'PAUSED', 'TERMINATED']),
});
export type RestaurantValues = z.infer<typeof restaurantSchema>;

/** Request body for POST /admin/restaurants (create) or PATCH (edit: cleared fields become null). */
export function toRestaurantBody(values: Partial<RestaurantValues>, mode: 'create' | 'edit'): RestaurantInput {
  return cleanBody(values as Record<string, unknown>, mode) as RestaurantInput;
}
