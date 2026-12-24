import { Transform } from 'class-transformer';
import { Matches, ValidateBy, type ValidationOptions } from 'class-validator';
import { isValidTimeZone } from '../time/local-time.js';

export const HHMM_PATTERN = /^([01]\d|2[0-3]):[0-5]\d$/;
export const MONEY_PATTERN = /^\d{1,10}(\.\d{1,2})?$/;
export const DATE_ONLY_PATTERN = /^\d{4}-\d{2}-\d{2}$/;
export const CURRENCY_PATTERN = /^[A-Z]{3}$/;

export const IsHHmm = (options?: ValidationOptions) =>
  Matches(HHMM_PATTERN, { message: '$property must be a 24h time "HH:mm"', ...options });

/** Non-negative decimal string with up to 2 fraction digits, e.g. "12.50". */
export const IsMoneyString = (options?: ValidationOptions) =>
  Matches(MONEY_PATTERN, { message: '$property must be a decimal string with up to 2 decimals, e.g. "12.50"', ...options });

export const IsDateOnly = (options?: ValidationOptions) =>
  Matches(DATE_ONLY_PATTERN, { message: '$property must be a date "YYYY-MM-DD"', ...options });

export const IsCurrencyCode = (options?: ValidationOptions) =>
  Matches(CURRENCY_PATTERN, { message: '$property must be an uppercase ISO-4217 code, e.g. "USD"', ...options });

export const IsTimeZone = (options?: ValidationOptions) =>
  ValidateBy(
    {
      name: 'isTimeZone',
      validator: {
        validate: (value: unknown) => typeof value === 'string' && isValidTimeZone(value),
        defaultMessage: () => '$property must be an IANA time zone, e.g. "Europe/Istanbul"',
      },
    },
    options,
  );

/** Converts "true"/"false" query strings to booleans. */
export const ToBoolean = () =>
  Transform(({ value }: { value: unknown }) => {
    if (value === 'true' || value === true) return true;
    if (value === 'false' || value === false) return false;
    return value;
  });

/** Trims strings; lower-cases when requested (emails). */
export const Trim = (lowercase = false) =>
  Transform(({ value }: { value: unknown }) =>
    typeof value === 'string' ? (lowercase ? value.trim().toLowerCase() : value.trim()) : value,
  );

/** 10–128 characters with at least one letter and one digit. */
export const PASSWORD_PATTERN = /^(?=.*[A-Za-z])(?=.*\d).{10,128}$/;

export const IsStrongPassword = (options?: ValidationOptions) =>
  Matches(PASSWORD_PATTERN, {
    message: '$property must be 10–128 characters and contain at least one letter and one digit',
    ...options,
  });

/** E.164-style phone number: "+" followed by 8–15 digits. */
export const PHONE_PATTERN = /^\+[1-9]\d{7,14}$/;

export const IsPhone = (options?: ValidationOptions) =>
  Matches(PHONE_PATTERN, { message: '$property must be an E.164 phone number, e.g. "+994501234567"', ...options });
