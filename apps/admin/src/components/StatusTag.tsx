import { Tag } from 'antd';

const COLORS: Record<string, string> = {
  ACTIVE: 'green',
  PAID: 'green',
  PENDING: 'gold',
  AWAITING_INVOICE: 'gold',
  SUSPENDED: 'red',
  REJECTED: 'red',
  CANCELLED: 'red',
};

export const StatusTag = ({ status }: { status: string }) => (
  <Tag color={COLORS[status]}>{status.toLowerCase().replaceAll('_', ' ')}</Tag>
);
