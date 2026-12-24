import { useQuery } from '@tanstack/react-query';
import { Button, DatePicker, Select } from 'antd';
import type { ColumnsType } from 'antd/es/table';
import dayjs from 'dayjs';
import { Link } from 'react-router';
import { restaurantsApi } from '../../api/catalog';
import { type Settlement, settlementsApi } from '../../api/operations';
import { useAuth } from '../../auth/AuthContext';
import { P } from '../../auth/permissions';
import { DataTable } from '../../components/DataTable';
import { FilterBar } from '../../components/FilterBar';
import { Money } from '../../components/Money';
import { StatusTag } from '../../components/StatusTag';
import { formatDateOnly, formatDateTime } from '../../lib/format';
import { SETTLEMENT_STATUSES } from '../../lib/options';
import { useListParams } from '../../lib/useListParams';
import { SettlementActions } from './SettlementActions';

export function SettlementsTable({ restaurantId, prefix = 'settlements', onOpen }: { restaurantId?: string; prefix?: string; onOpen?: (id: string) => void }) {
  const { can } = useAuth();
  const { params, update, reset } = useListParams({ sortBy: 'createdAt' }, prefix);
  const effective = { ...params, ...(restaurantId ? { restaurantId } : {}) };
  const query = useQuery({ queryKey: ['settlements', effective], queryFn: () => settlementsApi.list(effective) });
  const restaurants = useQuery({ queryKey: ['restaurants', 'options'], queryFn: () => restaurantsApi.list({ pageSize: 100, sortBy: 'name', sortOrder: 'asc' }), enabled: !restaurantId });

  const columns: ColumnsType<Settlement> = [
    ...(!restaurantId ? [{ title: 'Restaurant', key: 'restaurant', render: (_: unknown, s: Settlement) => <Link to={`/restaurants/${s.restaurant.id}`}>{s.restaurant.name}</Link> }] : []),
    { title: 'Period', key: 'periodStart', sorter: true, render: (_, s) => `${formatDateOnly(s.periodStart)} – ${formatDateOnly(s.periodEnd)}` },
    { title: 'Redemptions', key: 'redemptionCount', align: 'right', render: (_, s) => s.redemptionCount },
    { title: 'Total payout', key: 'totalPayoutAmount', sorter: true, align: 'right', render: (_, s) => <Money value={s.totalPayoutAmount} currency={s.currency} strong /> },
    { title: 'Status', key: 'status', render: (_, s) => <StatusTag status={s.status} /> },
    { title: 'Paid', key: 'paidAt', render: (_, s) => (s.paidAt ? <span>{formatDateTime(s.paidAt)}<br /><small>{s.paymentReference}</small></span> : '—') },
    { title: 'Generated', key: 'createdAt', sorter: true, render: (_, s) => formatDateTime(s.createdAt) },
    {
      title: 'Actions',
      key: 'actions',
      fixed: 'right',
      render: (_, s) => (
        <span style={{ display: 'inline-flex', gap: 8 }}>
          {onOpen && <Button size="small" onClick={() => onOpen(s.id)}>Details</Button>}
          {can(P.SETTLEMENTS_WRITE) && <SettlementActions settlement={s} />}
        </span>
      ),
    },
  ];

  return (
    <>
      <FilterBar onReset={reset}>
        <Select allowClear placeholder="Status" style={{ width: 150 }} value={params.status} onChange={(status) => update({ status })} options={SETTLEMENT_STATUSES} />
        {!restaurantId && <Select allowClear showSearch={{ optionFilterProp: 'label' }} placeholder="Restaurant" style={{ width: 220 }} value={params.restaurantId} onChange={(v) => update({ restaurantId: v })} options={restaurants.data?.items.map((r) => ({ value: r.id, label: r.name }))} />}
        <DatePicker.RangePicker value={params.from && params.to ? [dayjs(String(params.from)), dayjs(String(params.to))] : null} onChange={(r) => update({ from: r?.[0]?.format('YYYY-MM-DD'), to: r?.[1]?.format('YYYY-MM-DD') })} />
      </FilterBar>
      <DataTable<Settlement> rowKey="id" query={query} params={params} onParamsChange={update} columns={columns} emptyText="No settlements" />
    </>
  );
}
