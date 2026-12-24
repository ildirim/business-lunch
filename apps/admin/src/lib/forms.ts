import { z } from 'zod';

/** Optional text input: empty string is allowed in the form and becomes null/undefined on submit. */
export const optionalText = (max: number) => z.string().trim().max(max);
export const optionalEmail = () => z.string().trim().refine((v) => v === '' || z.string().email().safeParse(v).success, 'Enter a valid email address');
export const optionalHttps = () => z.string().trim().refine((v) => v === '' || /^https:\/\/\S+$/.test(v), 'Must be an https:// URL');
export const optionalUrl = () => z.string().trim().refine((v) => v === '' || /^https?:\/\/\S+$/.test(v), 'Must be a URL starting with http(s)://');
export const optionalPhone = () => z.string().trim().refine((v) => v === '' || /^\+[1-9]\d{7,14}$/.test(v), 'E.164 format, e.g. +994501234567');
export const phone = () => z.string().trim().regex(/^\+[1-9]\d{7,14}$/, 'E.164 format, e.g. +994501234567');
export const money = (label = 'Amount') => z.string().trim().regex(/^\d{1,10}(\.\d{1,2})?$/, `${label} must be a number with up to 2 decimals`);
export const strongPassword = () => z.string().regex(/^(?=.*[A-Za-z])(?=.*\d).{10,128}$/, 'At least 10 characters with letters and digits');

/**
 * Converts empty strings to `null` (edit: clears the field) or drops them (create).
 */
export function cleanBody<T extends Record<string, unknown>>(values: T, mode: 'create' | 'edit'): Partial<T> {
  const result: Record<string, unknown> = {};
  for (const [key, value] of Object.entries(values)) {
    if (value === '' || value === undefined) {
      if (mode === 'edit') result[key] = null;
    } else {
      result[key] = value;
    }
  }
  return result as Partial<T>;
}

/** InputNumber gives numbers; the API wants decimal strings for money. */
export const toMoneyString = (value: unknown) => (value === null || value === undefined || value === '' ? '' : String(value));
