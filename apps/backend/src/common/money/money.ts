import { Prisma } from '../../generated/prisma/client.js';

export const Decimal = Prisma.Decimal;
export type Decimal = Prisma.Decimal;
export type MoneyInput = Decimal | string | number;

export function money(value: MoneyInput): Decimal {
  return new Decimal(value);
}

/** Rounds to cents, half away from zero. */
export function roundMoney(value: MoneyInput): Decimal {
  return money(value).toDecimalPlaces(2, Decimal.ROUND_HALF_UP);
}

export function sumMoney(values: readonly MoneyInput[]): Decimal {
  return values.reduce<Decimal>((total, value) => total.plus(value), money(0)).toDecimalPlaces(2, Decimal.ROUND_HALF_UP);
}

export function minMoney(a: MoneyInput, b: MoneyInput): Decimal {
  return Decimal.min(money(a), money(b));
}
