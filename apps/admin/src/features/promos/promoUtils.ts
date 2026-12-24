import dayjs from 'dayjs';
import type { PromoCode } from '../../api/commerce';
import { formatMoney } from '../../lib/format';

export const describeDiscount = (p: Pick<PromoCode, 'discountType' | 'discountValue' | 'currency'>) =>
  p.discountType === 'PERCENTAGE' ? `${Number(p.discountValue)}% off` : `${formatMoney(p.discountValue, p.currency)} off`;

export function promoState(p: PromoCode): { label: string; color: string } {
  const now = dayjs();
  if (!p.isActive) return { label: 'Inactive', color: 'default' };
  if (now.isBefore(p.startsAt)) return { label: 'Scheduled', color: 'blue' };
  if (!now.isBefore(p.expiresAt)) return { label: 'Expired', color: 'default' };
  if (p.maxTotalUsage !== null && p.usageCount >= p.maxTotalUsage) return { label: 'Used up', color: 'orange' };
  return { label: 'Live', color: 'green' };
}
