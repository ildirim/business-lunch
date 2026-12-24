import { useQuery } from '@tanstack/react-query';
import { Alert, Button, Drawer, Input, Select, Space, Switch, Table, Tag, Tooltip, Typography } from 'antd';
import type { ColumnsType } from 'antd/es/table';
import { useEffect, useMemo, useState } from 'react';
import { menusApi, type MenuSearchRow, restaurantsApi } from '../../api/catalog';
import type { Plan } from '../../api/commerce';
import { plansApi } from '../../api/commerce';
import { Money } from '../../components/Money';
import { StatusTag } from '../../components/StatusTag';
import { formatWeekdays } from '../../lib/format';
import { MENU_STATUSES } from '../../lib/options';
import { useApiMutation } from '../../lib/useApiMutation';
import { ASSIGN_BLOCK_LABELS, assignBlock } from './assignability';

/**
 * Restaurant → Branch → Lunch menu selector for a plan. Filters narrow by restaurant and branch;
 * rows that cannot be assigned (inactive, other currency, already included) are not selectable
 * and say why. Selections persist across pages and filters.
 */
export function MenuSelectorDrawer({ open, plan, assignedIds, onClose }: { open: boolean; plan: Plan; assignedIds: ReadonlySet<string>; onClose: () => void }) {
  const [search, setSearch] = useState('');
  const [debounced, setDebounced] = useState('');
  const [restaurantId, setRestaurantId] = useState<string | undefined>();
  const [branchId, setBranchId] = useState<string | undefined>();
  const [status, setStatus] = useState<string | undefined>();
  const [onlyAssignable, setOnlyAssignable] = useState(true);
  const [page, setPage] = useState(1);
  const [selected, setSelected] = useState<string[]>([]);

  useEffect(() => {
    const t = setTimeout(() => setDebounced(search.trim()), 300);
    return () => clearTimeout(t);
  }, [search]);
  // Any filter change returns to the first page; closing the drawer clears the selection.
  const filterKey = [debounced, restaurantId, branchId, status, onlyAssignable].join('|');
  const [lastFilterKey, setLastFilterKey] = useState(filterKey);
  if (filterKey !== lastFilterKey) {
    setLastFilterKey(filterKey);
    setPage(1);
  }
  const [wasOpen, setWasOpen] = useState(open);
  if (open !== wasOpen) {
    setWasOpen(open);
    if (!open) setSelected([]);
  }

  const params = { search: debounced || undefined, restaurantId, branchId, status, currency: onlyAssignable ? plan.currency : undefined, assignableOnly: onlyAssignable || undefined, page, pageSize: 20, sortBy: 'name', sortOrder: 'asc' as const };
  const menus = useQuery({ queryKey: ['menus', 'selector', params], queryFn: () => menusApi.search(params), enabled: open });
  const restaurants = useQuery({ queryKey: ['restaurants', 'options'], queryFn: () => restaurantsApi.list({ pageSize: 100, sortBy: 'name', sortOrder: 'asc' }), enabled: open });
  const restaurant = useQuery({ queryKey: ['restaurant', restaurantId], queryFn: () => restaurantsApi.get(restaurantId!), enabled: open && Boolean(restaurantId) });

  const attach = useApiMutation({
    mutationFn: (ids: string[]) => plansApi.attach(plan.id, ids),
    success: (_, ids) => `${ids.length} menu${ids.length === 1 ? '' : 's'} assigned to ${plan.name}`,
    invalidate: [['plan-menus', plan.id], ['plan', plan.id], ['plans'], ['menus']],
    onSuccess: onClose,
  });

  const columns: ColumnsType<MenuSearchRow> = useMemo(
    () => [
      { title: 'Restaurant', key: 'restaurant', render: (_, m) => <Space size={4}>{m.branch.restaurant.name}{m.branch.restaurant.status !== 'ACTIVE' && <StatusTag status={m.branch.restaurant.status} />}</Space> },
      { title: 'Branch', key: 'branch', render: (_, m) => <span>{m.branch.name}<br /><Typography.Text type="secondary" style={{ fontSize: 12 }}>{m.branch.city}</Typography.Text></span> },
      { title: 'Lunch menu', key: 'menu', render: (_, m) => <Typography.Text strong>{m.name}</Typography.Text> },
      { title: 'Regular price', key: 'regularPrice', align: 'right', render: (_, m) => <Money value={m.regularPrice} currency={m.currency} /> },
      { title: 'Restaurant payout', key: 'payout', align: 'right', render: (_, m) => <Money value={m.restaurantPayoutAmount} currency={m.currency} /> },
      {
        title: 'Lunch availability',
        key: 'availability',
        render: (_, m) =>
          m.branch.isLunchAvailable ? (
            <span style={{ fontSize: 12 }}>{formatWeekdays(m.availableDays)} · {m.startTime}–{m.endTime}<br /><Typography.Text type="secondary">Branch {m.branch.lunchStartTime}–{m.branch.lunchEndTime}</Typography.Text></span>
          ) : (
            <Tag color="orange">Branch not serving lunch</Tag>
          ),
      },
      { title: 'Status', key: 'status', render: (_, m) => <Space size={4}><StatusTag status={m.status} />{m.branch.status !== 'ACTIVE' && <Tooltip title="Branch status"><StatusTag status={m.branch.status} /></Tooltip>}</Space> },
      {
        title: 'Eligibility',
        key: 'eligibility',
        render: (_, m) => {
          const block = assignBlock(m, plan.currency, assignedIds);
          return block ? <Tag color={block === 'ASSIGNED' ? 'green' : 'default'}>{ASSIGN_BLOCK_LABELS[block]}</Tag> : <Tag color="blue">Can be assigned</Tag>;
        },
      },
    ],
    [plan.currency, assignedIds],
  );

  return (
    <Drawer
      open={open}
      onClose={onClose}
      size={1100}
      title={`Assign menus to ${plan.name}`}
      extra={
        <Space>
          <Typography.Text type="secondary">{selected.length} selected</Typography.Text>
          <Button type="primary" disabled={selected.length === 0} loading={attach.isPending} onClick={() => attach.mutate(selected)}>
            Assign {selected.length || ''} menu{selected.length === 1 ? '' : 's'}
          </Button>
        </Space>
      }
    >
      <Alert type="info" showIcon style={{ marginBottom: 16 }} title={`Subscribers on this plan can redeem exactly the menus assigned here. Only active menus of active branches and restaurants priced in ${plan.currency} can be assigned.`} />
      <Space wrap style={{ marginBottom: 16 }}>
        <Input.Search allowClear placeholder="Restaurant, branch or menu" value={search} onChange={(e) => setSearch(e.target.value)} style={{ width: 260 }} aria-label="Search menus" />
        <Select allowClear showSearch={{ optionFilterProp: 'label' }} placeholder="Restaurant" style={{ width: 220 }} value={restaurantId} onChange={(v) => { setRestaurantId(v); setBranchId(undefined); }} options={restaurants.data?.items.map((r) => ({ value: r.id, label: r.name }))} loading={restaurants.isPending} />
        <Select allowClear placeholder={restaurantId ? 'Branch' : 'Pick a restaurant first'} disabled={!restaurantId} style={{ width: 220 }} value={branchId} onChange={setBranchId} options={restaurant.data?.branches.map((b) => ({ value: b.id, label: b.name }))} />
        <Select allowClear placeholder="Menu status" style={{ width: 150 }} value={status} onChange={setStatus} options={MENU_STATUSES} disabled={onlyAssignable} />
        <Space>
          <Switch checked={onlyAssignable} onChange={setOnlyAssignable} aria-label="Only assignable menus" />
          <span>Only assignable</span>
        </Space>
      </Space>
      <Table<MenuSearchRow>
        rowKey="id"
        size="small"
        columns={columns}
        dataSource={menus.data?.items ?? []}
        loading={menus.isFetching}
        scroll={{ x: 'max-content' }}
        locale={{ emptyText: menus.isError ? 'Could not load menus' : 'No menus match' }}
        rowSelection={{
          selectedRowKeys: selected,
          preserveSelectedRowKeys: true,
          onChange: (keys) => setSelected(keys as string[]),
          getCheckboxProps: (m) => ({ disabled: assignBlock(m, plan.currency, assignedIds) !== null, name: m.name }),
        }}
        pagination={{ current: page, pageSize: 20, total: menus.data?.total ?? 0, onChange: setPage, showSizeChanger: false }}
      />
    </Drawer>
  );
}
