import { useQuery } from '@tanstack/react-query';
import { Button, Card, Col, Descriptions, Empty, Popconfirm, Row, Space, Table, Tabs, Tag } from 'antd';
import { Link, useParams, useSearchParams } from 'react-router';
import { type AccountStatus, usersApi } from '../../api/people';
import { useAuth } from '../../auth/AuthContext';
import { P } from '../../auth/permissions';
import { Money } from '../../components/Money';
import { PageHeader } from '../../components/PageHeader';
import { QueryState } from '../../components/QueryState';
import { StatusTag } from '../../components/StatusTag';
import { ALLOCATION_LABELS, formatDate, formatDateTime, formatLimit } from '../../lib/format';
import { useApiMutation } from '../../lib/useApiMutation';
import { PaymentsTable } from '../payments/PaymentsTable';
import { RedemptionsTable } from '../redemptions/RedemptionsTable';
import { SubscriptionsTable } from '../subscriptions/SubscriptionsTable';

function StatusActions({ userId, status }: { userId: string; status: AccountStatus }) {
  const mutation = useApiMutation({
    mutationFn: (next: AccountStatus) => usersApi.setStatus(userId, next),
    success: (_, next) => (next === 'ACTIVE' ? 'Account reactivated' : `Account ${next.toLowerCase()}`),
    invalidate: [['user', userId], ['users']],
  });
  return (
    <Space>
      {status !== 'ACTIVE' && (
        <Popconfirm title="Reactivate this account?" onConfirm={() => mutation.mutateAsync('ACTIVE')}>
          <Button type="primary" ghost loading={mutation.isPending}>Activate</Button>
        </Popconfirm>
      )}
      {status === 'ACTIVE' && (
        <Popconfirm title="Suspend this account?" description="The user is signed out on every device and cannot redeem lunches." onConfirm={() => mutation.mutateAsync('SUSPENDED')}>
          <Button loading={mutation.isPending}>Suspend</Button>
        </Popconfirm>
      )}
      {status !== 'DISABLED' && (
        <Popconfirm title="Disable this account?" description="Use for closed or abusive accounts. The user is signed out everywhere." okButtonProps={{ danger: true }} onConfirm={() => mutation.mutateAsync('DISABLED')}>
          <Button danger loading={mutation.isPending}>Disable</Button>
        </Popconfirm>
      )}
    </Space>
  );
}

export function UserDetailPage() {
  const { id = '' } = useParams();
  const { can } = useAuth();
  const [searchParams, setSearchParams] = useSearchParams();
  const tab = searchParams.get('tab') ?? 'subscriptions';
  const query = useQuery({ queryKey: ['user', id], queryFn: () => usersApi.get(id) });

  return (
    <QueryState query={query} rows={8}>
      {(u) => (
        <>
          <PageHeader
            title={u.fullName}
            tags={<><StatusTag status={u.status} />{u.accountType === 'B2B' ? <Tag color="blue">B2B</Tag> : <Tag>B2C</Tag>}</>}
            subtitle={`${u.email} · ${u.phone}`}
            breadcrumbs={[{ title: 'Users', to: '/users' }, { title: u.fullName }]}
            extra={can(P.USERS_WRITE) && <StatusActions userId={u.id} status={u.status} />}
          />
          <Row gutter={[16, 16]} style={{ marginBottom: 16 }}>
            <Col xs={24} lg={12}>
              <Card title="Account" style={{ height: '100%' }}>
                <Descriptions
                  column={1}
                  size="small"
                  items={[
                    { label: 'Email', children: <Space>{u.email}{u.emailVerifiedAt ? <Tag color="green">Verified</Tag> : <Tag>Unverified</Tag>}</Space> },
                    { label: 'Phone', children: <Space>{u.phone}{u.phoneVerifiedAt ? <Tag color="green">Verified</Tag> : <Tag>Unverified</Tag>}</Space> },
                    { label: 'Registered', children: formatDate(u.createdAt) },
                    { label: 'Company', children: u.company ? <Link to={`/companies/${u.company.id}`}>{u.company.displayName}</Link> : '—' },
                    { label: 'Payment allocation', children: u.companyEmployee?.allocationType ? ALLOCATION_LABELS[u.companyEmployee.allocationType] : u.company ? 'Company default' : '100% user (B2C)' },
                  ]}
                />
              </Card>
            </Col>
            <Col xs={24} lg={12}>
              <Card title="Active subscription" style={{ height: '100%' }}>
                {u.activeSubscription ? (
                  <Descriptions
                    column={1}
                    size="small"
                    items={[
                      { label: 'Plan', children: u.activeSubscription.planName },
                      { label: 'Valid', children: `${formatDate(u.activeSubscription.startsAt)} → ${formatDate(u.activeSubscription.endsAt)}` },
                      { label: 'Limits (day / month / total)', children: `${formatLimit(u.activeSubscription.dailyLunchLimit)} / ${formatLimit(u.activeSubscription.monthlyLunchLimit)} / ${formatLimit(u.activeSubscription.totalLunchLimit)}` },
                      { label: 'Price', children: <Money value={u.activeSubscription.totalPrice} currency={u.activeSubscription.currency} /> },
                    ]}
                  />
                ) : (
                  <Empty image={Empty.PRESENTED_IMAGE_SIMPLE} description="No active subscription" />
                )}
              </Card>
            </Col>
          </Row>
          <Tabs
            activeKey={tab}
            onChange={(key) => setSearchParams({ tab: key })}
            destroyOnHidden
            items={[
              ...(can(P.SUBSCRIPTIONS_READ) ? [{ key: 'subscriptions', label: 'Subscription history', children: <SubscriptionsTable scope={{ userId: u.id }} /> }] : []),
              ...(can(P.PAYMENTS_READ) ? [{ key: 'payments', label: 'Payment history', children: <PaymentsTable scope={{ userId: u.id }} /> }] : []),
              ...(can(P.REDEMPTIONS_READ) ? [{ key: 'redemptions', label: 'Redemption history', children: <RedemptionsTable scope={{ userId: u.id }} /> }] : []),
              {
                key: 'devices',
                label: 'Devices',
                children: (
                  <Card>
                    <Table
                      rowKey="id"
                      size="small"
                      dataSource={u.devices}
                      pagination={false}
                      locale={{ emptyText: 'No device registered' }}
                      columns={[
                        { title: 'Device ID', dataIndex: 'deviceId', render: (v: string) => <span style={{ fontFamily: 'monospace', fontSize: 12 }}>{v}</span> },
                        { title: 'Platform', dataIndex: 'platform' },
                        { title: 'Model', dataIndex: 'model', render: (v: string | null) => v ?? '—' },
                        { title: 'Bound', render: (_, d) => formatDateTime(d.boundAt) },
                        { title: 'Last seen', render: (_, d) => formatDateTime(d.lastSeenAt) },
                        { title: 'State', render: (_, d) => (d.revokedAt ? <Tag>Revoked {formatDate(d.revokedAt)}</Tag> : <Tag color="green">Active device</Tag>) },
                      ]}
                    />
                  </Card>
                ),
              },
            ]}
          />
        </>
      )}
    </QueryState>
  );
}
