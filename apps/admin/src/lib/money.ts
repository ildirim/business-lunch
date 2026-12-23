const formatter = (currency: string) =>
  new Intl.NumberFormat('en', { style: 'currency', currency });

/** How many decimals the currency has: 2 for USD, 0 for JPY, 3 for KWD. */
export const currencyDigits = (currency: string): number =>
  formatter(currency).resolvedOptions().maximumFractionDigits ?? 2;

export const formatMoney = (minor: number, currency: string): string =>
  formatter(currency).format(minor / 10 ** currencyDigits(currency));

/** "12.50" and USD gives 1250. Works on the text, so there is no floating-point error. */
export function toMinor(amount: string, currency: string): number {
  const digits = currencyDigits(currency);
  const match = /^(\d+)(?:\.(\d+))?$/.exec(amount.trim());
  const fraction = match?.[2] ?? '';
  if (!match || fraction.length > digits) {
    throw new RangeError(`Enter an amount with at most ${digits} decimals`);
  }
  return Number(`${match[1]}${fraction.padEnd(digits, '0')}`);
}
