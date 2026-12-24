import { Tag } from 'antd';
import { humanize } from '../lib/humanize';

const COLORS: Record<string, string> = {
  ACTIVE: 'green',
  COMPLETED: 'green',
  SUCCEEDED: 'green',
  PAID: 'green',
  CONFIRMED: 'green',
  VERIFIED: 'green',
  PENDING: 'gold',
  PENDING_PAYMENT: 'gold',
  PENDING_VERIFICATION: 'gold',
  INVITED: 'gold',
  ONBOARDING: 'blue',
  DRAFT: 'default',
  APPROVED: 'blue',
  RESERVED: 'blue',
  INVOICE_PENDING: 'blue',
  TEMPORARILY_CLOSED: 'orange',
  PAUSED: 'orange',
  SUSPENDED: 'orange',
  INACTIVE: 'default',
  PARTIALLY_REFUNDED: 'purple',
  REFUNDED: 'purple',
  EXPIRED: 'default',
  RELEASED: 'default',
  REMOVED: 'default',
  ARCHIVED: 'default',
  CANCELLED: 'red',
  FAILED: 'red',
  DISABLED: 'red',
  TERMINATED: 'red',
  CLOSED: 'red',
};


export function StatusTag({ status }: { status: string | null | undefined }) {
  if (!status) return <Tag>—</Tag>;
  return <Tag color={COLORS[status] ?? 'default'}>{humanize(status)}</Tag>;
}

export function BooleanTag({ value, yes = 'Active', no = 'Inactive' }: { value: boolean; yes?: string; no?: string }) {
  return <Tag color={value ? 'green' : 'default'}>{value ? yes : no}</Tag>;
}
