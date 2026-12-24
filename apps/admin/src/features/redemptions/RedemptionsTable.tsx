import { useQuery } from '@tanstack/react-query';
import { Button, DatePicker, Input, Modal, Select, Space, Tooltip, Typography } from 'antd';
import type { ColumnsType } from 'antd/es/table';
import dayjs from 'dayjs';
import { useState } from 'react';
import { Link } from 'react-router';
import { type Branch, restaurantsApi } from '../../api/catalog';
import { type Redemption, redemptionsApi } from '../../api/operations';
import { useAuth } from '../../auth/AuthContext';
import { P } from '../../auth/permissions';
import { DataTable } from '../../components/DataTable';
import { FilterBar } from '../../components/FilterBar';
import { Money } from '../../components/Money';
import { StatusTag } from '../../components/StatusTag';
import { formatDateOnly, formatDateTime } from '../../lib/format';
import { useApiMutation } from '../../lib/useApiMutation';
import { useListParams } from '../../lib/useListParams';

interface Scope {
  restaurantId?: string;
  branchId?: string;
  userId?: string;
}

/** Redemption list with filters; `scope` pins it to a restaurant, branch or user. */
export function RedemptionsTable({ scope = {}, branches, prefix = 'redemptions', showRestaurantFilter = false }: { scope?: Scope; branches?: Pick<Branch, 'id' | 'name'>[]; prefix?: string; showRestaurantFilter?: boolean }) {
  const { can } = useAuth();
  const { params, update, reset } = useListParams({ sortBy: 'redeemedAt' }, prefix);
  const effective = { ...params, ...scope };
  const query = useQuery({ queryKey: ['redemptions', effective], queryFn: () => redemptionsApi.list(effective) });
  const restaurants = useQuery({ queryKey: ['restaurants', 'options'], queryFn: () => restaurantsApi.list({ pageSize: 100, sortBy: 'name', sortOrder: 'asc' }), enabled: showRestaurantFilter });
  const restaurantDetail = useQuery({ queryKey: ['restaurant', params.restaurantId], queryFn: () => restaurantsApi.get(String(params.restaurantId)), enabled: showRestaurantFilter && Boolean(params.restaurantId) });
  const [cancelling, setCancelling] = useState<Redemption | null>(null);
  const [reason, setReason] = useState('');
  const cancel = useApiMutation({
    mutationFn: ({ id, why }: { id: string; why: string }) => redemptionsApi.cancel(id, why),
    success: 'Redemption cancelled; it is no longer payable',
    invalidate: [['redemptions'], ['redemption-stats'], ['reports']],
    onSuccess: () => setCancelling(null),
  });
  const branchOptions = branches ?? restaurantDetail.data?.branches;

  const columns: ColumnsType<Redemption> = [
    { title: 'Reference', key: 'transactionReference', render: (_, r) => <Typography.Text copyable={{ text: r.transactionReference }} style={{ fontFamily: 'monospace', fontSize: 12 }}>{r.transactionReference}</Typography.Text> },
    ...(!scope.userId ? [{ title: 'User', key: 'user', render: (_: unknown, r: Redemption) => (r.user ? <Link to={`/users/${r.user.id}`}>{r.user.fullName}</Link> : '—') }] : []),
    ...(!scope.restaurantId ? [{ title: 'Restaurant', key: 'restaurant', render: (_: unknown, r: Redemption) => <Link to={`/restaurants/${r.restaurant.id}`}>{r.restaurant.name}</Link> }] : []),
    ...(!scope.branchId ? [{ title: 'Branch', key: 'branch', render: (_: unknown, r: Redemption) => <Link to={`/branches/${r.branch.id}`}>{r.branch.name}</Link> }] : []),
    { title: 'Lunch menu', key: 'menu', render: (_, r) => <Link to={`/menus/${r.lunchMenuId}`}>{r.menuNameSnapshot}</Link> },
    { title: 'Date', key: 'redeemedAt', sorter: true, render: (_, r) => <Tooltip title={formatDateTime(r.redeemedAt)}>{formatDateOnly(r.redemptionDate)}</Tooltip> },
    { title: 'Staff', key: 'staff', render: (_, r) => r.staff?.fullName ?? '—' },
    { title: 'Status', key: 'status', render: (_, r) => <Tooltip title={r.cancellationReason}><StatusTag status={r.status} /></Tooltip> },
    { title: <Tooltip title="Payout recorded at redemption time">Restaurant payout</Tooltip>, key: 'restaurantPayoutAmountSnapshot', sorter: true, align: 'right', render: (_, r) => <Money value={r.restaurantPayoutAmountSnapshot} currency={r.currency} /> },
    { title: 'Settlement', key: 'settlement', render: (_, r) => (r.settlementId ? <Link to={`/settlements?settlement=${r.settlementId}`}>Settled</Link> : <Typography.Text type="secondary">Unsettled</Typography.Text>) },
    ...(can(P.REDEMPTIONS_CANCEL)
      ? [{
          title: 'Actions',
          key: 'actions',
          fixed: 'right' as const,
          render: (_: unknown, r: Redemption) =>
            r.status === 'COMPLETED' && !r.settlementId ? (
              <Button size="small" danger onClick={() => { setReason(''); setCancelling(r); }}>Cancel</Button>
            ) : null,
        }]
      : []),
  ];

  return (
    <>
      <FilterBar search={params.search as string | undefined} onSearch={(search) => update({ search })} placeholder="Reference or menu" onReset={reset}>
        <Select allowClear placeholder="Status" style={{ width: 150 }} value={params.status} onChange={(status) => update({ status })} options={[{ value: 'COMPLETED', label: 'Completed' }, { value: 'CANCELLED', label: 'Cancelled' }]} />
        {showRestaurantFilter && (
          <Select allowClear showSearch={{ optionFilterProp: 'label' }} placeholder="Restaurant" style={{ width: 220 }} value={params.restaurantId} onChange={(v) => update({ restaurantId: v, branchId: undefined })} options={restaurants.data?.items.map((r) => ({ value: r.id, label: r.name }))} loading={restaurants.isPending} />
        )}
        {!scope.branchId && branchOptions && (
          <Select allowClear placeholder="Branch" style={{ width: 200 }} value={params.branchId} onChange={(v) => update({ branchId: v })} options={branchOptions.map((b) => ({ value: b.id, label: b.name }))} disabled={showRestaurantFilter && !params.restaurantId} />
        )}
        <DatePicker.RangePicker
          value={params.from && params.to ? [dayjs(String(params.from)), dayjs(String(params.to))] : null}
          onChange={(range) => update({ from: range?.[0]?.format('YYYY-MM-DD'), to: range?.[1]?.format('YYYY-MM-DD') })}
          allowClear
        />
      </FilterBar>
      <DataTable<Redemption> rowKey="id" query={query} params={params} onParamsChange={update} columns={columns} emptyText="No redemptions" />
      <Modal
        open={cancelling !== null}
        title="Cancel redemption"
        okText="Cancel redemption"
        okButtonProps={{ danger: true, disabled: reason.trim().length < 3 }}
        confirmLoading={cancel.isPending}
        onOk={() => cancelling && cancel.mutate({ id: cancelling.id, why: reason.trim() })}
        onCancel={() => setCancelling(null)}
        destroyOnHidden
      >
        <Space orientation="vertical" style={{ width: '100%' }}>
          <Typography.Text>The record is kept for audit but stops being payable to the restaurant. This cannot be undone.</Typography.Text>
          <Input.TextArea rows={3} placeholder="Reason (required)" value={reason} onChange={(e) => setReason(e.target.value)} maxLength={500} aria-label="Cancellation reason" />
        </Space>
      </Modal>
    </>
  );
}
