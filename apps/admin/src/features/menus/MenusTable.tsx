import { PlusOutlined } from '@ant-design/icons';
import { useQuery } from '@tanstack/react-query';
import { Button, Popconfirm, Select, Space, Tooltip, Typography } from 'antd';
import type { ColumnsType } from 'antd/es/table';
import { useState } from 'react';
import { Link } from 'react-router';
import { type Branch, menusApi, type MenuSearchRow } from '../../api/catalog';
import { useAuth } from '../../auth/AuthContext';
import { P } from '../../auth/permissions';
import { DataTable } from '../../components/DataTable';
import { FilterBar } from '../../components/FilterBar';
import { ImageThumb } from '../../components/ImagePreview';
import { Money } from '../../components/Money';
import { StatusTag } from '../../components/StatusTag';
import { formatWeekdays } from '../../lib/format';
import { MENU_STATUSES } from '../../lib/options';
import { useApiMutation } from '../../lib/useApiMutation';
import { useListParams } from '../../lib/useListParams';
import { MenuFormModal } from './MenuFormModal';
import { MenuStatusButton } from './MenuStatusButton';

/** Lunch menus via GET /admin/menus, optionally scoped to a restaurant or a branch. */
export function MenusTable({ restaurantId, branchId, branches = [], prefix = 'menus' }: { restaurantId?: string; branchId?: string; branches?: Pick<Branch, 'id' | 'name'>[]; prefix?: string }) {
  const { can } = useAuth();
  const { params, update, reset } = useListParams({ sortBy: 'name', sortOrder: 'asc' }, prefix);
  const scoped = { ...params, ...(restaurantId ? { restaurantId } : {}), ...(branchId ? { branchId } : {}) };
  const query = useQuery({ queryKey: ['menus', 'search', scoped], queryFn: () => menusApi.search(scoped) });
  const [editing, setEditing] = useState<MenuSearchRow | null | undefined>(undefined);
  const remove = useApiMutation({ mutationFn: (id: string) => menusApi.remove(id), success: 'Menu deleted', invalidate: [['menus']] });
  const canWrite = can(P.MENUS_WRITE);

  const columns: ColumnsType<MenuSearchRow> = [
    {
      title: 'Menu',
      key: 'name',
      sorter: true,
      render: (_, m) => (
        <Space>
          <ImageThumb src={m.imageUrl} size={40} />
          <div>
            <Link to={`/menus/${m.id}`}><Typography.Text strong>{m.name}</Typography.Text></Link>
            {!branchId && <div style={{ fontSize: 12, color: '#888' }}>{restaurantId ? m.branch.name : `${m.branch.restaurant.name} · ${m.branch.name}`}</div>}
          </div>
        </Space>
      ),
    },
    { title: <Tooltip title="Customer-facing price">Regular price</Tooltip>, key: 'regularPrice', sorter: true, align: 'right', render: (_, m) => <Money value={m.regularPrice} currency={m.currency} /> },
    { title: <Tooltip title="Agreed payout to the restaurant per redemption">Restaurant payout</Tooltip>, key: 'restaurantPayoutAmount', sorter: true, align: 'right', render: (_, m) => <Money value={m.restaurantPayoutAmount} currency={m.currency} /> },
    { title: 'Served', key: 'served', render: (_, m) => <span style={{ fontSize: 13 }}>{formatWeekdays(m.availableDays)}<br /><Typography.Text type="secondary">{m.startTime}–{m.endTime}</Typography.Text></span> },
    { title: 'Status', key: 'status', render: (_, m) => <StatusTag status={m.status} /> },
    { title: 'Plans', key: 'plans', align: 'right', render: (_, m) => m._count?.plans ?? 0 },
    ...(canWrite
      ? [{
          title: 'Actions',
          key: 'actions',
          fixed: 'right' as const,
          render: (_: unknown, m: MenuSearchRow) => (
            <Space>
              <Button size="small" onClick={() => setEditing(m)}>Edit</Button>
              <MenuStatusButton menu={m} size="small" />
              <Popconfirm title="Delete this menu?" description="It is archived and removed from every plan. Redemption history is kept." okButtonProps={{ danger: true }} onConfirm={() => remove.mutateAsync(m.id)}>
                <Button size="small" danger>Delete</Button>
              </Popconfirm>
            </Space>
          ),
        }]
      : []),
  ];

  const branchOptions = editing ? [{ id: editing.branch.id, name: editing.branch.name }] : branches;

  return (
    <>
      <FilterBar search={params.search as string | undefined} onSearch={(search) => update({ search })} placeholder={restaurantId || branchId ? 'Search menus' : 'Search menu, branch or restaurant'} onReset={reset}>
        <Select allowClear placeholder="Status" style={{ width: 150 }} value={params.status} onChange={(status) => update({ status })} options={MENU_STATUSES} />
        {restaurantId && !branchId && branches.length > 0 && <Select allowClear placeholder="Branch" style={{ width: 200 }} value={params.branchId} onChange={(v) => update({ branchId: v })} options={branches.map((b) => ({ value: b.id, label: b.name }))} />}
        {canWrite && (restaurantId || branchId) && (
          <Button type="primary" icon={<PlusOutlined />} onClick={() => setEditing(null)} disabled={branches.length === 0 && !branchId}>New menu</Button>
        )}
      </FilterBar>
      <DataTable<MenuSearchRow> rowKey="id" query={query} params={params} onParamsChange={update} columns={columns} emptyText="No lunch menus" />
      <MenuFormModal open={editing !== undefined} menu={editing ?? null} branches={branchOptions} defaultBranchId={branchId} onClose={() => setEditing(undefined)} />
    </>
  );
}
