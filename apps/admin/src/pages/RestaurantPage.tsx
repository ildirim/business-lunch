import { useQuery } from '@tanstack/react-query';
import { Alert, Button, Card, Flex, Spin, Table, Typography } from 'antd';
import { useState } from 'react';
import { useParams } from 'react-router';
import { useAuth } from '../auth/AuthContext';
import { ActionButton } from '../components/ActionButton';
import { FormModal } from '../components/FormModal';
import { StatusTag } from '../components/StatusTag';
import { api } from '../lib/api';
import { formatMoney } from '../lib/money';
import { branchSchema, menuSchema, staffSchema } from '../lib/schemas';
import type { Branch, Menu, RestaurantDetail, Staff } from '../lib/types';

const DAYS = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

type Dialog = { kind: 'branch' } | { kind: 'staff' } | { kind: 'menu'; branch: Branch } | null;

export function RestaurantPage() {
  const { id = '' } = useParams();
  const { can } = useAuth();
  const canManage = can('restaurants:manage');
  const [dialog, setDialog] = useState<Dialog>(null);
  const close = () => setDialog(null);

  const base = `/admin/restaurants/${id}`;
  const restaurant = useQuery({
    queryKey: [base],
    queryFn: () => api.get<RestaurantDetail>(base),
  });
  const staff = useQuery({
    queryKey: [base, 'staff'],
    queryFn: () => api.get<Staff[]>(`${base}/staff`),
  });
  const error = restaurant.error ?? staff.error;
  if (error) return <Alert type="error" title={error.message} />;
  if (!restaurant.data) return <Spin />;
  const { name, status, branches } = restaurant.data;

  return (
    <Flex vertical gap={16}>
      <Flex justify="space-between" align="center" wrap gap={8}>
        <Typography.Title level={3} style={{ margin: 0 }}>
          {name} <StatusTag status={status} />
        </Typography.Title>
        {canManage && (
          <Flex gap={8}>
            <ActionButton
              label={status === 'ACTIVE' ? 'Deactivate' : 'Activate'}
              danger={status === 'ACTIVE'}
              confirm={
                status === 'ACTIVE'
                  ? 'Stop this restaurant? Its staff is signed out and no lunches can be redeemed.'
                  : 'Activate this restaurant?'
              }
              run={() =>
                api.send('patch', base, { status: status === 'ACTIVE' ? 'INACTIVE' : 'ACTIVE' })
              }
            />
            <Button onClick={() => setDialog({ kind: 'staff' })}>Add staff</Button>
            <Button type="primary" onClick={() => setDialog({ kind: 'branch' })}>
              Add branch
            </Button>
          </Flex>
        )}
      </Flex>

      {branches.map((branch) => (
        <Card
          key={branch.id}
          title={branch.name}
          extra={
            canManage && (
              <Button size="small" onClick={() => setDialog({ kind: 'menu', branch })}>
                Add menu
              </Button>
            )
          }
        >
          <Typography.Paragraph type="secondary">
            {branch.address}, {branch.city} ({branch.latitude}, {branch.longitude})
          </Typography.Paragraph>
          <Table<Menu>
            rowKey="id"
            size="small"
            pagination={false}
            dataSource={branch.menus}
            scroll={{ x: 'max-content' }}
            columns={[
              { title: 'Menu', dataIndex: 'name' },
              { title: 'Payout', render: (_, m) => formatMoney(m.payoutMinor, m.currency) },
              { title: 'Lowest tier', dataIndex: 'minTier' },
              {
                title: 'Served',
                render: (_, m) =>
                  `${m.availableDays.map((d) => DAYS[d - 1]).join(', ')} ${m.availableFrom}-${m.availableUntil}`,
              },
              { title: 'Status', render: (_, m) => <StatusTag status={m.status} /> },
            ]}
          />
        </Card>
      ))}
      {branches.length === 0 && <Alert type="info" title="This restaurant has no branches yet." />}

      <Card title="Staff">
        <Table<Staff>
          rowKey="id"
          size="small"
          pagination={false}
          loading={staff.isPending}
          dataSource={staff.data}
          scroll={{ x: 'max-content' }}
          columns={[
            { title: 'Name', dataIndex: 'fullName' },
            { title: 'E-mail', dataIndex: 'email' },
            { title: 'Role', render: (_, s) => s.role.toLowerCase() },
            { title: 'Branch', render: (_, s) => s.branch?.name ?? 'All branches' },
            { title: 'Status', render: (_, s) => <StatusTag status={s.status} /> },
          ]}
        />
      </Card>

      {dialog?.kind === 'branch' && (
        <FormModal
          title="Add branch"
          schema={branchSchema}
          defaults={{ name: '', address: '', city: '' }}
          fields={[
            { name: 'name', label: 'Name' },
            { name: 'address', label: 'Address' },
            { name: 'city', label: 'City' },
            { name: 'latitude', label: 'Latitude', kind: 'number' },
            { name: 'longitude', label: 'Longitude', kind: 'number' },
          ]}
          submit={(values) => api.send('post', `${base}/branches`, values)}
          onClose={close}
        />
      )}
      {dialog?.kind === 'menu' && (
        <FormModal
          title={`Add menu to ${dialog.branch.name}`}
          schema={menuSchema}
          defaults={{
            name: '',
            amount: '',
            currency: '',
            minTier: 1,
            availableDays: [1, 2, 3, 4, 5],
            availableFrom: '12:00',
            availableUntil: '15:00',
          }}
          fields={[
            { name: 'name', label: 'Name' },
            { name: 'amount', label: 'Payout to the restaurant per lunch' },
            { name: 'currency', label: 'Currency', help: 'Three-letter code, e.g. USD' },
            { name: 'minTier', label: 'Lowest plan tier', kind: 'number' },
            {
              name: 'availableDays',
              label: 'Days',
              kind: 'multiselect',
              options: DAYS.map((label, i) => ({ label, value: i + 1 })),
            },
            { name: 'availableFrom', label: 'Served from' },
            { name: 'availableUntil', label: 'Served until' },
          ]}
          submit={(values) => api.send('post', `/admin/branches/${dialog.branch.id}/menus`, values)}
          onClose={close}
        />
      )}
      {dialog?.kind === 'staff' && (
        <FormModal
          title="Add staff"
          schema={staffSchema}
          defaults={{ fullName: '', email: '', password: '', role: 'CASHIER' }}
          fields={[
            { name: 'fullName', label: 'Name' },
            { name: 'email', label: 'E-mail' },
            { name: 'password', label: 'Initial password', kind: 'password' },
            {
              name: 'role',
              label: 'Role',
              kind: 'select',
              options: [
                { value: 'CASHIER', label: 'Cashier' },
                { value: 'MANAGER', label: 'Manager' },
              ],
            },
            {
              name: 'branchId',
              label: 'Branch',
              kind: 'select',
              options: branches.map((b) => ({ value: b.id, label: b.name })),
              help: 'A manager without a branch covers all branches',
            },
          ]}
          submit={(values) => api.send('post', `${base}/staff`, values)}
          onClose={close}
        />
      )}
    </Flex>
  );
}
