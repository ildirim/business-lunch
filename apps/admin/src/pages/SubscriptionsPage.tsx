import { useAuth } from '../auth/AuthContext';
import { ActionButton } from '../components/ActionButton';
import { ResourceTable } from '../components/ResourceTable';
import { StatusTag } from '../components/StatusTag';
import { api } from '../lib/api';
import { formatDateTime } from '../lib/dates';
import { formatMoney } from '../lib/money';
import type { Subscription } from '../lib/types';

export function SubscriptionsPage() {
  const { can } = useAuth();
  const paidBy = ({ payment }: Subscription, payer: 'USER' | 'COMPANY') => {
    const part = payment?.allocations.find((a) => a.payerType === payer);
    return payment && part ? formatMoney(part.amountMinor, payment.currency) : '';
  };
  return (
    <ResourceTable<Subscription>
      title="Subscriptions"
      path="/admin/subscriptions"
      columns={[
        { title: 'User', dataIndex: ['user', 'fullName'] },
        { title: 'Plan', dataIndex: ['plan', 'name'] },
        { title: 'From', render: (_, s) => formatDateTime(s.startsAt) },
        { title: 'Until', render: (_, s) => formatDateTime(s.endsAt) },
        { title: 'User pays', render: (_, s) => paidBy(s, 'USER') },
        { title: 'Company pays', render: (_, s) => paidBy(s, 'COMPANY') },
        {
          title: 'Status',
          render: (_, s) => (
            <StatusTag
              status={
                s.status === 'ACTIVE' && new Date(s.endsAt) <= new Date() ? 'EXPIRED' : s.status
              }
            />
          ),
        },
        {
          title: '',
          render: (_, s) =>
            can('subscriptions:manage') &&
            s.status === 'ACTIVE' && (
              <ActionButton
                label="Cancel"
                danger
                confirm="Cancel now? The user can no longer redeem. No money is returned."
                run={() => api.send('post', `/admin/subscriptions/${s.id}/cancel`)}
              />
            ),
        },
      ]}
    />
  );
}
