import { useQuery } from '@tanstack/react-query';
import { Button } from 'antd';
import { useState } from 'react';
import { useAuth } from '../auth/AuthContext';
import { FormModal } from '../components/FormModal';
import { ResourceTable } from '../components/ResourceTable';
import { StatusTag } from '../components/StatusTag';
import { api } from '../lib/api';
import { formatDay } from '../lib/dates';
import { formatMoney } from '../lib/money';
import { paidSchema, settlementSchema } from '../lib/schemas';
import type { Restaurant, Settlement } from '../lib/types';

export function SettlementsPage() {
  const { can } = useAuth();
  const canManage = can('settlements:manage');
  const [dialog, setDialog] = useState<'create' | Settlement | null>(null);
  const restaurants = useQuery({
    queryKey: ['/admin/restaurants', 'options'],
    queryFn: () => api.getPage<Restaurant>('/admin/restaurants', { pageSize: 100 }),
    enabled: canManage && can('restaurants:read'),
  });
  const close = () => setDialog(null);

  return (
    <>
      <ResourceTable<Settlement>
        title="Restaurant settlements"
        path="/admin/settlements"
        actions={
          canManage && (
            <Button type="primary" onClick={() => setDialog('create')}>
              Settle a period
            </Button>
          )
        }
        columns={[
          { title: 'Restaurant', dataIndex: ['restaurant', 'name'] },
          {
            title: 'Period',
            render: (_, s) => `${formatDay(s.periodStart)} to ${formatDay(s.periodEnd)}`,
          },
          { title: 'Lunches', dataIndex: 'redemptionCount' },
          { title: 'Total', render: (_, s) => formatMoney(s.totalMinor, s.currency) },
          { title: 'Status', render: (_, s) => <StatusTag status={s.status} /> },
          { title: 'Bank reference', dataIndex: 'paymentRef' },
          {
            title: '',
            render: (_, s) =>
              canManage &&
              s.status === 'PENDING' && (
                <Button size="small" onClick={() => setDialog(s)}>
                  Mark as paid
                </Button>
              ),
          },
        ]}
      />
      {dialog === 'create' && (
        <FormModal
          title="Settle a period"
          schema={settlementSchema}
          defaults={{ restaurantId: '', periodStart: '', periodEnd: '' }}
          fields={[
            {
              name: 'restaurantId',
              label: 'Restaurant',
              kind: 'select',
              options: restaurants.data?.items.map((r) => ({ value: r.id, label: r.name })),
            },
            { name: 'periodStart', label: 'First day', kind: 'date' },
            { name: 'periodEnd', label: 'Last day', kind: 'date', help: 'Only past days' },
          ]}
          submit={(values) => api.send('post', '/admin/settlements', values)}
          onClose={close}
        />
      )}
      {dialog && dialog !== 'create' && (
        <FormModal
          title={`Mark ${formatMoney(dialog.totalMinor, dialog.currency)} as paid`}
          schema={paidSchema}
          defaults={{ paymentRef: '' }}
          fields={[{ name: 'paymentRef', label: 'Bank transfer reference' }]}
          submit={(values) => api.send('post', `/admin/settlements/${dialog.id}/pay`, values)}
          onClose={close}
        />
      )}
    </>
  );
}
