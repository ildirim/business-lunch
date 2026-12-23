import { describe, expect, it } from 'vitest';
import { formatMoney, toMinor } from './money';

describe('toMinor', () => {
  it.each([
    ['12.50', 'USD', 1250],
    ['12.5', 'USD', 1250],
    ['12', 'USD', 1200],
    // 19.99 * 100 is 1998.9999999999998 in floating point.
    ['19.99', 'USD', 1999],
    ['500', 'JPY', 500],
    ['1.234', 'KWD', 1234],
  ])('%s %s is %i', (amount, currency, minor) => expect(toMinor(amount, currency)).toBe(minor));

  it.each([
    ['12.505', 'USD'],
    ['1.5', 'JPY'],
    ['-1', 'USD'],
    ['', 'USD'],
    ['1,000', 'USD'],
  ])('rejects %s %s', (amount, currency) => expect(() => toMinor(amount, currency)).toThrow());
});

it('formats minor units', () => {
  expect(formatMoney(1250, 'USD')).toBe('$12.50');
  expect(formatMoney(500, 'JPY')).toBe('¥500');
});
