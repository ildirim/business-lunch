import { DeleteOutlined, EditOutlined, PlusOutlined } from '@ant-design/icons';
import { useQuery } from '@tanstack/react-query';
import { Alert, Button, Card, Col, Descriptions, Popconfirm, Row, Statistic, Table, Typography } from 'antd';
import { useMemo, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router';
import { type PlanMenu, plansApi } from '../../api/commerce';
import { useAuth } from '../../auth/AuthContext';
import { P } from '../../auth/permissions';
import { Money } from '../../components/Money';
import { PageHeader } from '../../components/PageHeader';
import { QueryState } from '../../components/QueryState';
import { BooleanTag, StatusTag } from '../../components/StatusTag';
import { formatDate, formatLimit } from '../../lib/format';
import { useApiMutation } from '../../lib/useApiMutation';
import { MenuSelectorDrawer } from './MenuSelectorDrawer';
import { PlanActivationSwitch } from './PlanActivationSwitch';
import { PlanFormModal } from './PlanFormModal';

export function PlanDetailPage() {
  const { id = '' } = useParams();
  const navigate = useNavigate();
  const { can } = useAuth();
  const plan = useQuery({ queryKey: ['plan', id], queryFn: () => plansApi.get(id) });
  const menus = useQuery({ queryKey: ['plan-menus', id], queryFn: () => plansApi.menus(id) });
  const [editing, setEditing] = useState(false);
  const [selecting, setSelecting] = useState(false);
  const assignedIds = useMemo(() => new Set(menus.data?.map((m) => m.id) ?? []), [menus.data]);
  const canWrite = can(P.PLANS_WRITE);

  const detach = useApiMutation({ mutationFn: (menuId: string) => plansApi.detach(id, menuId), success: 'Menu removed from the plan', invalidate: [['plan-menus', id], ['plan', id], ['plans'], ['menus']] });
  const remove = useApiMutation({ mutationFn: () => plansApi.remove(id), success: 'Plan deleted', invalidate: [['plans']], onSuccess: () => navigate('/plans') });

  return (
    <QueryState query={plan} rows={8}>
      {(p) => (
        <>
          <PageHeader
            title={p.name}
            tags={<BooleanTag value={p.isActive} yes="On sale" no="Off sale" />}
            breadcrumbs={[{ title: 'Subscription plans', to: '/plans' }, { title: p.name }]}
            extra={
              canWrite && (
                <>
                  <PlanActivationSwitch plan={p} />
                  <Button icon={<EditOutlined />} onClick={() => setEditing(true)}>Edit</Button>
                  <Popconfirm title="Delete this plan?" description="It can no longer be bought; existing subscriptions continue." okButtonProps={{ danger: true }} onConfirm={() => remove.mutateAsync()}>
                    <Button danger icon={<DeleteOutlined />}>Delete</Button>
                  </Popconfirm>
                </>
              )
            }
          />
          <Row gutter={[16, 16]} style={{ marginBottom: 16 }}>
            <Col xs={12} md={6}><Card size="small"><Statistic title="Price" value={Number(p.price)} precision={2} suffix={p.currency} /></Card></Col>
            <Col xs={12} md={6}><Card size="small"><Statistic title="Duration" value={p.durationMonths} suffix={p.durationMonths === 1 ? 'month' : 'months'} /></Card></Col>
            <Col xs={12} md={6}><Card size="small"><Statistic title="Assigned menus" value={menus.data?.length ?? 0} /></Card></Col>
            <Col xs={12} md={6}><Card size="small"><Statistic title="Active subscriptions" value={p._count?.subscriptions ?? 0} /></Card></Col>
          </Row>
          <Card style={{ marginBottom: 16 }}>
            <Descriptions
              column={{ xs: 1, md: 3 }}
              items={[
                { label: 'Daily lunch limit', children: formatLimit(p.dailyLunchLimit) },
                { label: 'Monthly lunch limit', children: formatLimit(p.monthlyLunchLimit) },
                { label: 'Total lunch limit', children: formatLimit(p.totalLunchLimit) },
                { label: 'Created', children: formatDate(p.createdAt) },
                { label: 'Description', span: 2, children: p.description ?? '—' },
              ]}
            />
          </Card>
          <Card
            title="Assigned menus"
            extra={canWrite && <Button type="primary" icon={<PlusOutlined />} onClick={() => setSelecting(true)}>Assign menus</Button>}
          >
            {!p.isActive && (menus.data?.length ?? 0) > 0 && <Alert type="warning" showIcon style={{ marginBottom: 12 }} title="This plan is off sale. Switch it on to let subscribers buy it." />}
            {(menus.data?.length ?? 0) === 0 && <Alert type="info" showIcon style={{ marginBottom: 12 }} title="No menus yet. Subscribers on this plan can only redeem menus assigned here; a plan needs at least one menu before it can be sold." />}
            <QueryState query={menus}>
              {(rows) => (
                <Table<PlanMenu>
                  rowKey="id"
                  dataSource={rows}
                  pagination={rows.length > 20 ? { pageSize: 20 } : false}
                  scroll={{ x: 'max-content' }}
                  locale={{ emptyText: 'No menus assigned' }}
                  columns={[
                    { title: 'Restaurant', render: (_, m) => <Link to={`/restaurants/${m.branch.restaurant.id}`}>{m.branch.restaurant.name}</Link>, sorter: (a, b) => a.branch.restaurant.name.localeCompare(b.branch.restaurant.name) },
                    { title: 'Branch', render: (_, m) => <Link to={`/branches/${m.branch.id}`}>{m.branch.name}</Link> },
                    { title: 'Lunch menu', render: (_, m) => <Link to={`/menus/${m.id}`}><Typography.Text strong>{m.name}</Typography.Text></Link> },
                    { title: 'Regular price', align: 'right', render: (_, m) => <Money value={m.regularPrice} currency={m.currency} /> },
                    { title: 'Restaurant payout', align: 'right', render: (_, m) => <Money value={m.restaurantPayoutAmount} currency={m.currency} /> },
                    { title: 'Status', render: (_, m) => <StatusTag status={m.status} /> },
                    { title: 'Assigned', render: (_, m) => formatDate(m.attachedAt) },
                    ...(canWrite
                      ? [{
                          title: 'Actions',
                          render: (_: unknown, m: PlanMenu) => (
                            <Popconfirm title="Remove this menu from the plan?" description="Subscribers on this plan will no longer be able to redeem it." onConfirm={() => detach.mutateAsync(m.id)}>
                              <Button size="small" danger>Remove</Button>
                            </Popconfirm>
                          ),
                        }]
                      : []),
                  ]}
                />
              )}
            </QueryState>
          </Card>
          <PlanFormModal open={editing} plan={{ ...p, _count: { menus: menus.data?.length ?? 0, subscriptions: p._count?.subscriptions ?? 0 } }} onClose={() => setEditing(false)} />
          <MenuSelectorDrawer open={selecting} plan={p} assignedIds={assignedIds} onClose={() => setSelecting(false)} />
        </>
      )}
    </QueryState>
  );
}
