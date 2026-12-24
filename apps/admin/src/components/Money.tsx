import { Typography } from 'antd';
import { formatMoney } from '../lib/format';

export function Money({ value, currency, strong }: { value: string | number | null | undefined; currency?: string | null; strong?: boolean }) {
  return <Typography.Text strong={strong} style={{ whiteSpace: 'nowrap' }}>{formatMoney(value, currency)}</Typography.Text>;
}
