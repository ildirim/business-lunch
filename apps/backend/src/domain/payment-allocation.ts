import { type Decimal, money, roundMoney } from '../common/money/money.js';

export type AllocationType = 'USER_PAYS_100' | 'SPLIT_50_50' | 'COMPANY_PAYS_100';

export interface Allocation {
  totalPrice: Decimal;
  userContribution: Decimal;
  companyContribution: Decimal;
}

/**
 * Splits the final subscription price between the user and their company. For 50/50 splits of an
 * odd number of cents, the extra cent goes to the company. The parts always add up exactly.
 */
export function allocatePayment(totalPrice: Decimal | string, type: AllocationType): Allocation {
  const total = roundMoney(totalPrice);
  if (total.isNegative()) throw new Error('totalPrice cannot be negative');
  let company: Decimal;
  switch (type) {
    case 'USER_PAYS_100':
      company = money(0);
      break;
    case 'COMPANY_PAYS_100':
      company = total;
      break;
    case 'SPLIT_50_50':
      company = roundMoney(total.dividedBy(2));
      break;
  }
  const allocation = { totalPrice: total, userContribution: total.minus(company), companyContribution: company };
  assertAllocation(allocation);
  return allocation;
}

export function assertAllocation(allocation: Allocation): void {
  if (!allocation.userContribution.plus(allocation.companyContribution).equals(allocation.totalPrice)) {
    throw new Error('userContribution + companyContribution must equal totalPrice');
  }
  if (allocation.userContribution.isNegative() || allocation.companyContribution.isNegative()) {
    throw new Error('Contributions cannot be negative');
  }
}
