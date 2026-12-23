import { useQuery } from '@tanstack/react-query';
import { Button, Space } from 'antd';
import { useState } from 'react';
import { useAuth } from '../auth/AuthContext';
import { ActionButton } from '../components/ActionButton';
import { FormModal } from '../components/FormModal';
import { ResourceTable } from '../components/ResourceTable';
import { StatusTag } from '../components/StatusTag';
import { api } from '../lib/api';
import { formatDateTime } from '../lib/dates';
import { formatMoney } from '../lib/money';
import { activationSchema } from '../lib/schemas';
import type { Plan, User } from '../lib/types';

export function UsersPage() {
  const { can } = useAuth();
  const [subscribing, setSubscribing] = useState<User | null>(null);
  const canSubscribe = can('subscriptions:manage') && can('plans:read');
  const plans = useQuery({
    queryKey: ['/admin/plans'],
    queryFn: () => api.get<Plan[]>('/admin/plans'),
    enabled: canSubscribe,
  });

  return (
    <>
      <ResourceTable<User>
        title="Users"
        path="/admin/users"
        searchable
        columns={[
          { title: 'Name', dataIndex: 'fullName' },
          { title: 'E-mail', dataIndex: 'email' },
          { title: 'Phone', dataIndex: 'phone' },
          { title: 'Company', dataIndex: ['employment', 'company', 'name'] },
          {
            title: 'Device',
            render: (_, u) => (u.devices[0] ? (u.devices[0].name ?? 'Unnamed') : 'None'),
          },
          { title: 'Registered', render: (_, u) => formatDateTime(u.createdAt) },
          { title: 'Status', render: (_, u) => <StatusTag status={u.status} /> },
          {
            title: '',
            render: (_, u) => (
              <Space>
                {canSubscribe && u.status === 'ACTIVE' && (
                  <Button size="small" onClick={() => setSubscribing(u)}>
                    Activate plan
                  </Button>
                )}
                {can('users:manage') && (
                  <>
                    {u.devices.length > 0 && (
                      <ActionButton
                        label="Reset device"
                        confirm="Sign the user out and let them use a new phone?"
                        run={() => api.send('post', `/admin/users/${u.id}/device-reset`)}
                      />
                    )}
                    <ActionButton
                      label={u.status === 'ACTIVE' ? 'Suspend' : 'Restore'}
                      danger={u.status === 'ACTIVE'}
                      confirm={u.status === 'ACTIVE' ? 'Suspend this user?' : 'Restore this user?'}
                      run={() =>
                        api.send('patch', `/admin/users/${u.id}/status`, {
                          status: u.status === 'ACTIVE' ? 'SUSPENDED' : 'ACTIVE',
                        })
                      }
                    />
                  </>
                )}
              </Space>
            ),
          },
        ]}
      />
      {subscribing && (
        <FormModal
          title={`Activate a plan for ${subscribing.fullName}`}
          schema={activationSchema}
          defaults={{ planId: '', promoCode: '', paymentReference: '' }}
          fields={[
            {
              name: 'planId',
              label: 'Plan',
              kind: 'select',
              options: plans.data
                ?.filter((p) => p.isActive)
                .map((p) => ({
                  value: p.id,
                  label: `${p.name}, ${formatMoney(p.priceMinor, p.currency)}`,
                })),
            },
            { name: 'promoCode', label: 'Promo code (optional)' },
            {
              name: 'paymentReference',
              label: 'Receipt or bank reference',
              help: 'Required when the user pays any part. Record only money already received.',
            },
          ]}
          submit={(values) =>
            api.send('post', '/admin/subscriptions', { ...values, userId: subscribing.id })
          }
          onClose={() => setSubscribing(null)}
        />
      )}
    </>
  );
}
