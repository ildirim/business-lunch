import { z } from 'zod';
import { currencyDigits, toMinor } from './money';

const text = (min: number, max: number) => z.string().trim().min(min).max(max);
/** An empty input means "not given". */
const optionalText = (max: number) =>
  z
    .string()
    .trim()
    .max(max)
    .transform((value) => value || undefined);

const taxId = z
  .string()
  .trim()
  .regex(/^[A-Za-z0-9-]{4,32}$/, '4-32 letters, digits or -');
const time = z.string().regex(/^([01]\d|2[0-3]):[0-5]\d$/, 'Use HH:mm');
const currency = z
  .string()
  .trim()
  .toUpperCase()
  .regex(/^[A-Z]{3}$/, 'Three-letter code, e.g. USD');

/** Turns a typed amount and its currency into the minor units the API expects. */
const withMinor = <T extends { amount: string; currency: string }>(
  value: T,
  context: z.RefinementCtx,
): number => {
  try {
    return toMinor(value.amount, value.currency);
  } catch {
    context.addIssue({
      code: 'custom',
      path: ['amount'],
      message: `Enter an amount with at most ${currencyDigits(value.currency)} decimals`,
    });
    return z.NEVER;
  }
};

export const restaurantSchema = z.object({
  name: text(2, 160),
  legalName: text(2, 200),
  taxId,
  description: optionalText(2000),
});

export const branchSchema = z.object({
  name: text(2, 160),
  address: text(3, 300),
  city: text(2, 100),
  latitude: z.number().min(-90).max(90),
  longitude: z.number().min(-180).max(180),
});

export const menuSchema = z
  .object({
    name: text(2, 160),
    amount: z.string(),
    currency,
    minTier: z.number().int().min(1).max(100),
    availableDays: z.array(z.number()).min(1, 'Choose at least one day'),
    availableFrom: time,
    availableUntil: time,
  })
  .refine((v) => v.availableFrom < v.availableUntil, {
    path: ['availableUntil'],
    message: 'Must be later than the start',
  })
  .transform(({ amount, ...rest }, context) => ({
    ...rest,
    payoutMinor: withMinor({ amount, currency: rest.currency }, context),
  }));

export const staffSchema = z
  .object({
    fullName: text(2, 120),
    email: z.email(),
    password: z.string().min(10).max(128),
    role: z.enum(['CASHIER', 'MANAGER']),
    branchId: z.string().optional(),
  })
  .refine((v) => v.role === 'MANAGER' || v.branchId, {
    path: ['branchId'],
    message: 'A cashier must belong to a branch',
  });

export const planSchema = z
  .object({
    code: z
      .string()
      .trim()
      .toUpperCase()
      .regex(/^[A-Z][A-Z0-9_]{1,40}$/, 'Letters, digits and _'),
    name: text(2, 120),
    tier: z.number().int().min(1).max(100),
    durationMonths: z.number().int().min(1).max(36),
    amount: z.string(),
    currency,
    maxLunchesDaily: z.number().int().min(1).max(10),
    maxLunchesTotal: z
      .number()
      .int()
      .min(1)
      .nullable()
      .transform((value) => value ?? undefined),
  })
  .transform(({ amount, ...rest }, context) => ({
    ...rest,
    priceMinor: withMinor({ amount, currency: rest.currency }, context),
  }));

export const activationSchema = z.object({
  planId: z.string().min(1, 'Choose a plan'),
  promoCode: optionalText(40),
  paymentReference: optionalText(120),
});

export const employeeSchema = z
  .object({
    status: z.enum(['ACTIVE', 'REJECTED', 'REMOVED']),
    fundingType: z.enum(['SELF', 'COMPANY', 'SHARED']),
    sharePercent: z.number().min(0.01).max(99.99).nullable(),
  })
  .refine((v) => v.fundingType !== 'SHARED' || v.sharePercent !== null, {
    path: ['sharePercent'],
    message: 'Enter the company share',
  })
  .transform(({ sharePercent, ...rest }) => ({
    ...rest,
    companyShareBps:
      rest.fundingType === 'SHARED' && sharePercent ? Math.round(sharePercent * 100) : undefined,
  }));

export const settlementSchema = z
  .object({
    restaurantId: z.string().min(1, 'Choose a restaurant'),
    periodStart: z.iso.date('Choose a date'),
    periodEnd: z.iso.date('Choose a date'),
  })
  .refine((v) => v.periodStart <= v.periodEnd, {
    path: ['periodEnd'],
    message: 'Must not be before the first day',
  });

export const paidSchema = z.object({ paymentRef: text(3, 120) });

export const planMenuSchema = z.object({
  menuId: z.string().min(1, 'Choose a menu'),
  tierOverride: z.boolean(),
});
