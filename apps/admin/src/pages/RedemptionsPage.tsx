import { ResourceTable } from '../components/ResourceTable';
import { StatusTag } from '../components/StatusTag';
import { formatDateTime } from '../lib/dates';
import { formatMoney } from '../lib/money';
import type { Redemption } from '../lib/types';

export const RedemptionsPage = () => (
  <ResourceTable<Redemption>
    title="Lunch redemptions"
    path="/admin/redemptions"
    columns={[
      { title: 'Time', render: (_, r) => formatDateTime(r.redeemedAt) },
      { title: 'User', dataIndex: ['user', 'fullName'] },
      { title: 'Restaurant', render: (_, r) => `${r.restaurant.name}, ${r.branch.name}` },
      { title: 'Menu', dataIndex: ['menu', 'name'] },
      { title: 'Scanned by', dataIndex: ['staff', 'fullName'] },
      { title: 'Payout', render: (_, r) => formatMoney(r.payoutMinor, r.currency) },
      {
        title: 'Settled',
        render: (_, r) => <StatusTag status={r.settlementId ? 'SETTLED' : 'PENDING'} />,
      },
    ]}
  />
);
