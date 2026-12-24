import { humanize } from './humanize';

const toOptions = (values: readonly string[]) => values.map((value) => ({ value, label: humanize(value) }));

export const RESTAURANT_STATUSES = toOptions(['ONBOARDING', 'ACTIVE', 'PAUSED', 'TERMINATED']);
export const BRANCH_STATUSES = toOptions(['ACTIVE', 'TEMPORARILY_CLOSED', 'CLOSED']);
export const MENU_STATUSES = toOptions(['DRAFT', 'ACTIVE', 'INACTIVE']);
export const STAFF_ROLES = toOptions(['OWNER', 'MANAGER', 'CASHIER']);
export const ACCOUNT_STATUSES = toOptions(['ACTIVE', 'SUSPENDED', 'DISABLED']);
export const SUBSCRIPTION_STATUSES = toOptions(['PENDING_PAYMENT', 'ACTIVE', 'SUSPENDED', 'EXPIRED', 'CANCELLED']);
export const PAYMENT_STATUSES = toOptions(['PENDING', 'SUCCEEDED', 'FAILED', 'CANCELLED', 'PARTIALLY_REFUNDED', 'REFUNDED']);
export const SETTLEMENT_STATUSES = toOptions(['PENDING', 'APPROVED', 'PAID', 'CANCELLED']);
export const COMPANY_STATUSES = toOptions(['PENDING_VERIFICATION', 'ACTIVE', 'SUSPENDED', 'TERMINATED']);
export const ALLOCATION_OPTIONS = [
  { value: 'USER_PAYS_100', label: '100% employee' },
  { value: 'SPLIT_50_50', label: '50% employee / 50% company' },
  { value: 'COMPANY_PAYS_100', label: '100% company' },
];
export const CURRENCIES = ['USD', 'EUR', 'TRY', 'AZN', 'GBP'].map((value) => ({ value, label: value }));

/** IANA time zones supported by the browser (falls back to a short list). */
export const TIME_ZONES = (() => {
  try {
    return (Intl as unknown as { supportedValuesOf: (k: string) => string[] }).supportedValuesOf('timeZone').map((value) => ({ value, label: value }));
  } catch {
    return ['UTC', 'Europe/Istanbul', 'Asia/Baku', 'Europe/London', 'Europe/Berlin'].map((value) => ({ value, label: value }));
  }
})();
