export interface Allocation {
  userMinor: number;
  companyMinor: number;
}

/**
 * Splits an amount between employee and company. The company part is rounded down and the user
 * pays the rest, so the two always add up to the amount.
 */
export function allocate(amountMinor: number, companyShareBps: number): Allocation {
  if (!Number.isSafeInteger(amountMinor) || amountMinor < 0) {
    throw new RangeError('amountMinor must be a non-negative integer');
  }
  if (!Number.isInteger(companyShareBps) || companyShareBps < 0 || companyShareBps > 10000) {
    throw new RangeError('companyShareBps must be between 0 and 10000');
  }
  const companyMinor = Number((BigInt(amountMinor) * BigInt(companyShareBps)) / 10000n);
  return { companyMinor, userMinor: amountMinor - companyMinor };
}
