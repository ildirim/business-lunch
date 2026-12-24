import dayjs from 'dayjs';

export const WEEKDAYS = [
  { value: 1, short: 'Mon', label: 'Monday' },
  { value: 2, short: 'Tue', label: 'Tuesday' },
  { value: 3, short: 'Wed', label: 'Wednesday' },
  { value: 4, short: 'Thu', label: 'Thursday' },
  { value: 5, short: 'Fri', label: 'Friday' },
  { value: 6, short: 'Sat', label: 'Saturday' },
  { value: 7, short: 'Sun', label: 'Sunday' },
] as const;

export function formatMoney(value: string | number | null | undefined, currency?: string | null): string {
  if (value === null || value === undefined || value === '') return '—';
  const amount = Number(value);
  if (!Number.isFinite(amount)) return String(value);
  if (!currency) return amount.toFixed(2);
  try {
    return new Intl.NumberFormat(undefined, { style: 'currency', currency }).format(amount);
  } catch {
    return `${amount.toFixed(2)} ${currency}`;
  }
}

export const formatDate = (value: string | null | undefined) => (value ? dayjs(value).format('DD MMM YYYY') : '—');

/** Dates stored as `date` (UTC midnight) must not shift with the viewer's time zone. */
export const formatDateOnly = (value: string | null | undefined) => (value ? dayjs(value.slice(0, 10)).format('DD MMM YYYY') : '—');

export const formatDateTime = (value: string | null | undefined) => (value ? dayjs(value).format('DD MMM YYYY HH:mm') : '—');

export const formatWeekdays = (days: number[]) =>
  days.length === 7 ? 'Every day' : WEEKDAYS.filter((d) => days.includes(d.value)).map((d) => d.short).join(', ');

export const formatLimit = (value: number | null | undefined) => (value === null || value === undefined ? 'Unlimited' : String(value));

export const pluralize = (count: number, word: string) => `${count} ${word}${count === 1 ? '' : 's'}`;

export const ALLOCATION_LABELS = {
  USER_PAYS_100: '100% employee',
  SPLIT_50_50: '50% employee / 50% company',
  COMPANY_PAYS_100: '100% company',
} as const;
