import { useQueries, useQuery } from '@tanstack/react-query';
import { Alert, Button, Drawer, Flex, Table, Typography } from 'antd';
import { useState } from 'react';
import { useAuth } from '../auth/AuthContext';
import { ActionButton } from '../components/ActionButton';
import { FormModal } from '../components/FormModal';
import { StatusTag } from '../components/StatusTag';
import { api } from '../lib/api';
import { formatMoney } from '../lib/money';
import { planMenuSchema, planSchema } from '../lib/schemas';
import type { Plan, PlanMenu, Restaurant, RestaurantDetail } from '../lib/types';

export function PlansPage() {
  const { can } = useAuth();
  const [creating, setCreating] = useState(false);
  const [selected, setSelected] = useState<Plan | null>(null);
  const plans = useQuery({
    queryKey: ['/admin/plans'],
    queryFn: () => api.get<Plan[]>('/admin/plans'),
  });

  return (
    <>
      <Flex justify="space-between" align="center" style={{ marginBottom: 16 }}>
        <Typography.Title level={3} style={{ margin: 0 }}>
          Subscription plans
        </Typography.Title>
        {can('plans:manage') && (
          <Button type="primary" onClick={() => setCreating(true)}>
            Add plan
          </Button>
        )}
      </Flex>
      {plans.error && <Alert type="error" title={plans.error.message} />}
      <Table<Plan>
        rowKey="id"
        loading={plans.isPending}
        dataSource={plans.data}
        pagination={false}
        scroll={{ x: 'max-content' }}
        columns={[
          { title: 'Name', dataIndex: 'name' },
          { title: 'Code', dataIndex: 'code' },
          { title: 'Tier', dataIndex: 'tier' },
          { title: 'Months', dataIndex: 'durationMonths' },
          { title: 'Price', render: (_, p) => formatMoney(p.priceMinor, p.currency) },
          {
            title: 'Lunches',
            render: (_, p) => `${p.maxLunchesDaily} a day, ${p.maxLunchesTotal ?? 'no'} total cap`,
          },
          {
            title: 'On sale',
            render: (_, p) => <StatusTag status={p.isActive ? 'ACTIVE' : 'INACTIVE'} />,
          },
          {
            title: 'Menus',
            render: (_, p) => (
              <Button size="small" onClick={() => setSelected(p)}>
                {p._count.menus} menus
              </Button>
            ),
          },
        ]}
      />
      {creating && (
        <FormModal
          title="Add plan"
          schema={planSchema}
          defaults={{
            code: '',
            name: '',
            tier: 1,
            durationMonths: 1,
            amount: '',
            currency: '',
            maxLunchesDaily: 1,
            maxLunchesTotal: null,
          }}
          fields={[
            { name: 'name', label: 'Name' },
            { name: 'code', label: 'Code', help: 'For example BASIC_1M' },
            { name: 'tier', label: 'Tier (higher = more expensive)', kind: 'number' },
            { name: 'durationMonths', label: 'Duration in months', kind: 'number' },
            { name: 'amount', label: 'Price' },
            { name: 'currency', label: 'Currency', help: 'Three-letter code, e.g. USD' },
            { name: 'maxLunchesDaily', label: 'Lunches per day', kind: 'number' },
            {
              name: 'maxLunchesTotal',
              label: 'Lunches in total',
              kind: 'number',
              help: 'Leave empty for no cap',
            },
          ]}
          submit={(values) => api.send('post', '/admin/plans', values)}
          onClose={() => setCreating(false)}
        />
      )}
      {selected && <PlanMenusDrawer plan={selected} onClose={() => setSelected(null)} />}
    </>
  );
}

function PlanMenusDrawer({ plan, onClose }: { plan: Plan; onClose: () => void }) {
  const { can } = useAuth();
  const canManage = can('plans:manage');
  const [adding, setAdding] = useState(false);
  const path = `/admin/plans/${plan.id}/menus`;
  const menus = useQuery({ queryKey: [path], queryFn: () => api.get<PlanMenu[]>(path) });

  return (
    <Drawer
      open
      size="large"
      title={`Menus in ${plan.name}`}
      onClose={onClose}
      extra={
        canManage &&
        can('restaurants:read') && <Button onClick={() => setAdding(true)}>Add menu</Button>
      }
    >
      {menus.error && <Alert type="error" title={menus.error.message} />}
      <Table<PlanMenu>
        rowKey="menuId"
        size="small"
        loading={menus.isPending}
        dataSource={menus.data}
        pagination={false}
        columns={[
          { title: 'Menu', dataIndex: ['menu', 'name'] },
          {
            title: 'Where',
            render: (_, m) => `${m.menu.branch.restaurant.name}, ${m.menu.branch.name}`,
          },
          {
            title: 'Tier',
            render: (_, m) => (m.tierOverride ? `${m.menu.minTier} (override)` : m.menu.minTier),
          },
          {
            title: '',
            render: (_, m) =>
              canManage && (
                <ActionButton
                  label="Remove"
                  danger
                  confirm="Remove this menu? Current subscribers lose it at once."
                  run={() => api.send('delete', `${path}/${m.menuId}`)}
                />
              ),
          },
        ]}
      />
      {adding && <AddMenuModal path={path} onClose={() => setAdding(false)} />}
    </Drawer>
  );
}

function AddMenuModal({ path, onClose }: { path: string; onClose: () => void }) {
  const restaurants = useQuery({
    queryKey: ['/admin/restaurants', 'options'],
    queryFn: () => api.getPage<Restaurant>('/admin/restaurants', { pageSize: 100 }),
  });
  const details = useQueries({
    queries: (restaurants.data?.items ?? []).map(({ id }) => ({
      queryKey: [`/admin/restaurants/${id}`],
      queryFn: () => api.get<RestaurantDetail>(`/admin/restaurants/${id}`),
    })),
  });
  const options = details.flatMap(({ data }) =>
    (data?.branches ?? []).flatMap((branch) =>
      branch.menus.map((menu) => ({
        value: menu.id,
        label: `${data?.name}, ${branch.name}: ${menu.name} (tier ${menu.minTier})`,
      })),
    ),
  );
  return (
    <FormModal
      title="Add menu to plan"
      schema={planMenuSchema}
      defaults={{ menuId: '', tierOverride: false }}
      fields={[
        { name: 'menuId', label: 'Menu', kind: 'select', options },
        {
          name: 'tierOverride',
          label: 'Include it even if it belongs to a higher tier',
          kind: 'checkbox',
        },
      ]}
      submit={({ menuId, tierOverride }) => api.send('put', `${path}/${menuId}`, { tierOverride })}
      onClose={onClose}
    />
  );
}
