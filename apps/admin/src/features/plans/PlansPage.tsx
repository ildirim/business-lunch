import { PlusOutlined } from '@ant-design/icons';
import { useQuery } from '@tanstack/react-query';
import { Button, Popconfirm, Select, Space, Typography } from 'antd';
import type { ColumnsType } from 'antd/es/table';
import { useState } from 'react';
import { Link, useNavigate } from 'react-router';
import { type Plan, plansApi } from '../../api/commerce';
import { useAuth } from '../../auth/AuthContext';
import { Can } from '../../auth/Can';
import { P } from '../../auth/permissions';
import { DataTable } from '../../components/DataTable';
import { FilterBar } from '../../components/FilterBar';
import { Money } from '../../components/Money';
import { PageHeader } from '../../components/PageHeader';
import { BooleanTag } from '../../components/StatusTag';
import { formatLimit } from '../../lib/format';
import { useApiMutation } from '../../lib/useApiMutation';
import { useListParams } from '../../lib/useListParams';
import { PlanActivationSwitch } from './PlanActivationSwitch';
import { PlanFormModal } from './PlanFormModal';

export function PlansPage() {
  const navigate = useNavigate();
  const { can } = useAuth();
  const { params, update, reset } = useListParams({ sortBy: 'createdAt' });
  const query = useQuery({ queryKey: ['plans', params], queryFn: () => plansApi.list(params) });
  const [editing, setEditing] = useState<Plan | null | undefined>(undefined);
  const remove = useApiMutation({ mutationFn: (id: string) => plansApi.remove(id), success: 'Plan deleted', invalidate: [['plans']] });
  const canWrite = can(P.PLANS_WRITE);

  const columns: ColumnsType<Plan> = [
    { title: 'Plan', key: 'name', sorter: true, render: (_, p) => <Link to={`/plans/${p.id}`}><Typography.Text strong>{p.name}</Typography.Text></Link> },
    { title: 'Price', key: 'price', sorter: true, align: 'right', render: (_, p) => <Money value={p.price} currency={p.currency} strong /> },
    { title: 'Duration', key: 'durationMonths', sorter: true, render: (_, p) => `${p.durationMonths} month${p.durationMonths === 1 ? '' : 's'}` },
    { title: 'Lunch limits (day / month / total)', key: 'limits', render: (_, p) => `${formatLimit(p.dailyLunchLimit)} / ${formatLimit(p.monthlyLunchLimit)} / ${formatLimit(p.totalLunchLimit)}` },
    { title: 'Menus', key: 'menus', align: 'right', render: (_, p) => p._count?.menus ?? 0 },
    { title: 'Active subscriptions', key: 'subs', align: 'right', render: (_, p) => p._count?.subscriptions ?? 0 },
    { title: 'Status', key: 'isActive', render: (_, p) => (canWrite ? <PlanActivationSwitch plan={p} /> : <BooleanTag value={p.isActive} yes="On sale" no="Off sale" />) },
    {
      title: 'Actions',
      key: 'actions',
      fixed: 'right',
      render: (_, p) => (
        <Space>
          <Button size="small" onClick={() => navigate(`/plans/${p.id}`)}>Menus</Button>
          {canWrite && <Button size="small" onClick={() => setEditing(p)}>Edit</Button>}
          {canWrite && (
            <Popconfirm title="Delete this plan?" description="It can no longer be bought; existing subscriptions continue." okButtonProps={{ danger: true }} onConfirm={() => remove.mutateAsync(p.id)}>
              <Button size="small" danger>Delete</Button>
            </Popconfirm>
          )}
        </Space>
      ),
    },
  ];

  return (
    <>
      <PageHeader
        title="Subscription plans"
        subtitle="Price, duration, lunch limits and exactly which menus each plan allows"
        breadcrumbs={[{ title: 'Subscription plans' }]}
        extra={<Can all={P.PLANS_WRITE}><Button type="primary" icon={<PlusOutlined />} onClick={() => setEditing(null)}>New plan</Button></Can>}
      />
      <FilterBar search={params.search as string | undefined} onSearch={(search) => update({ search })} placeholder="Search plans" onReset={reset}>
        <Select allowClear placeholder="Availability" style={{ width: 170 }} value={params.isActive} onChange={(isActive) => update({ isActive })} options={[{ value: 'true', label: 'On sale' }, { value: 'false', label: 'Off sale' }]} />
      </FilterBar>
      <DataTable<Plan> rowKey="id" query={query} params={params} onParamsChange={update} columns={columns} emptyText="No plans yet" />
      <PlanFormModal open={editing !== undefined} plan={editing ?? null} onClose={() => setEditing(undefined)} onSaved={(p) => (editing === null ? navigate(`/plans/${p.id}`) : undefined)} />
    </>
  );
}
