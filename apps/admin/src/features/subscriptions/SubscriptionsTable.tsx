import { useQuery } from '@tanstack/react-query';
import { Button, DatePicker, Drawer, Select, Space, Table, Tag, Typography } from 'antd';
import type { ColumnsType } from 'antd/es/table';
import dayjs from 'dayjs';
import { Descriptions } from 'antd';
import { useState } from 'react';
import { Link } from 'react-router';
import { plansApi, type SubscriptionRow, subscriptionsApi } from '../../api/commerce';
import { DataTable } from '../../components/DataTable';
import { FilterBar } from '../../components/FilterBar';
import { Money } from '../../components/Money';
import { QueryState } from '../../components/QueryState';
import { StatusTag } from '../../components/StatusTag';
import { ALLOCATION_LABELS, formatDate, formatDateTime, formatLimit } from '../../lib/format';
import { SUBSCRIPTION_STATUSES } from '../../lib/options';
import { useListParams } from '../../lib/useListParams';

export function SubscriptionDrawer({ id, onClose }: { id: string | null; onClose: () => void }) {
  const query = useQuery({ queryKey: ['subscription', id], queryFn: () => subscriptionsApi.get(id!), enabled: Boolean(id) });
  return (
    <Drawer open={Boolean(id)} onClose={onClose} size="large" title="Subscription">
      {id && (
        <QueryState query={query}>
          {(s) => (
            <Space orientation="vertical" size={16} style={{ width: '100%' }}>
              <Descriptions
                bordered
                size="small"
                column={1}
                items={[
                  { label: 'Subscriber', children: <Link to={`/users/${s.user.id}`}>{s.user.fullName}</Link> },
                  { label: 'Plan', children: `${s.planName} · ${s.durationMonths} month${s.durationMonths === 1 ? '' : 's'}` },
                  { label: 'Status', children: <Space><StatusTag status={s.status} />{s.cancellationReason && <Typography.Text type="secondary">{s.cancellationReason}</Typography.Text>}</Space> },
                  { label: 'Period', children: s.startsAt ? `${formatDateTime(s.startsAt)} → ${formatDateTime(s.endsAt)}` : 'Not started' },
                  { label: 'Limits (day / month / total)', children: `${formatLimit(s.dailyLunchLimit)} / ${formatLimit(s.monthlyLunchLimit)} / ${formatLimit(s.totalLunchLimit)}` },
                  { label: 'Lunches redeemed', children: s._count.redemptions },
                  { label: 'List price', children: <Money value={s.listPrice} currency={s.currency} /> },
                  { label: 'Promo discount', children: s.promoUsage ? <Space><Money value={s.discountAmount} currency={s.currency} /><Tag>{s.promoUsage.promoCode.code}</Tag></Space> : '—' },
                  { label: 'Total price', children: <Money value={s.totalPrice} currency={s.currency} strong /> },
                  { label: 'Allocation', children: ALLOCATION_LABELS[s.allocationType] },
                  { label: 'Employee contribution', children: <Money value={s.userContribution} currency={s.currency} /> },
                  { label: 'Company contribution', children: s.company ? <Space><Money value={s.companyContribution} currency={s.currency} /><Link to={`/companies/${s.company.id}`}>{s.company.displayName}</Link></Space> : '—' },
                  { label: 'Billing reference', children: s.billingReference ?? '—' },
                  { label: 'Payment status', children: <StatusTag status={s.paymentStatus} /> },
                ]}
              />
              <Table
                size="small"
                rowKey="id"
                pagination={false}
                title={() => 'Allocations'}
                dataSource={s.allocations}
                columns={[
                  { title: 'Payer', dataIndex: 'payerType' },
                  { title: 'Amount', align: 'right', render: (_, a) => <Money value={a.amount} currency={a.currency} /> },
                  { title: 'Status', render: (_, a) => <StatusTag status={a.status} /> },
                  { title: 'Billing ref.', render: (_, a) => a.billingReference ?? '—' },
                ]}
              />
              <Table
                size="small"
                rowKey="id"
                pagination={false}
                title={() => 'Payments'}
                dataSource={s.payments}
                locale={{ emptyText: 'No payment needed' }}
                columns={[
                  { title: 'Transaction', render: (_, p) => <span style={{ fontFamily: 'monospace', fontSize: 12 }}>{p.providerReference ?? '—'}</span> },
                  { title: 'Method', dataIndex: 'provider' },
                  { title: 'Amount', align: 'right', render: (_, p) => <Money value={p.amount} currency={p.currency} /> },
                  { title: 'Status', render: (_, p) => <StatusTag status={p.status} /> },
                  { title: 'Created', render: (_, p) => formatDateTime(p.createdAt) },
                ]}
              />
            </Space>
          )}
        </QueryState>
      )}
    </Drawer>
  );
}

/** Subscription list with filters; `scope` pins it to a user or company. */
export function SubscriptionsTable({ scope = {}, prefix = 'subscriptions', showContributions = false }: { scope?: { userId?: string; companyId?: string }; prefix?: string; showContributions?: boolean }) {
  const { params, update, reset } = useListParams({ sortBy: 'createdAt' }, prefix);
  const effective = { ...params, ...scope };
  const query = useQuery({ queryKey: ['subscriptions', effective], queryFn: () => subscriptionsApi.list(effective) });
  const plans = useQuery({ queryKey: ['plans', 'options'], queryFn: () => plansApi.list({ pageSize: 100, sortBy: 'name', sortOrder: 'asc' }) });
  const [open, setOpen] = useState<string | null>(null);

  const columns: ColumnsType<SubscriptionRow> = [
    ...(!scope.userId ? [{ title: 'User', key: 'user', render: (_: unknown, s: SubscriptionRow) => (s.user ? <Link to={`/users/${s.user.id}`}>{s.user.fullName}</Link> : '—') }] : []),
    { title: 'Plan', key: 'plan', render: (_, s) => s.planName },
    { title: 'Start', key: 'startsAt', render: (_, s) => formatDate(s.startsAt) },
    { title: 'Expires', key: 'endsAt', sorter: true, render: (_, s) => formatDate(s.endsAt) },
    { title: 'Status', key: 'status', render: (_, s) => <StatusTag status={s.status} /> },
    { title: 'Payment', key: 'paymentStatus', render: (_, s) => <StatusTag status={s.paymentStatus} /> },
    { title: 'Total', key: 'totalPrice', sorter: true, align: 'right', render: (_, s) => <Money value={s.totalPrice} currency={s.currency} /> },
    ...(showContributions
      ? [
          { title: 'Employee pays', key: 'user', align: 'right' as const, render: (_: unknown, s: SubscriptionRow) => <Money value={s.userContribution} currency={s.currency} /> },
          { title: 'Company pays', key: 'company', align: 'right' as const, render: (_: unknown, s: SubscriptionRow) => <Money value={s.companyContribution} currency={s.currency} /> },
          { title: 'Allocation', key: 'alloc', render: (_: unknown, s: SubscriptionRow) => ALLOCATION_LABELS[s.allocationType] },
        ]
      : [{ title: 'Type', key: 'type', render: (_: unknown, s: SubscriptionRow) => (s.company ? <Tag color="blue">B2B · {s.company.displayName}</Tag> : <Tag>B2C</Tag>) }]),
    { title: 'Created', key: 'createdAt', sorter: true, render: (_, s) => formatDate(s.createdAt) },
    { title: '', key: 'open', fixed: 'right', render: (_, s) => <Button size="small" onClick={() => setOpen(s.id)}>Details</Button> },
  ];

  return (
    <>
      <FilterBar search={!scope.userId ? (params.search as string | undefined) : undefined} onSearch={!scope.userId ? (search) => update({ search }) : undefined} placeholder="Plan or user email" onReset={reset}>
        <Select allowClear placeholder="Status" style={{ width: 170 }} value={params.status} onChange={(status) => update({ status })} options={SUBSCRIPTION_STATUSES} />
        <Select allowClear showSearch={{ optionFilterProp: 'label' }} placeholder="Plan" style={{ width: 200 }} value={params.planId} onChange={(planId) => update({ planId })} options={plans.data?.items.map((p) => ({ value: p.id, label: p.name }))} />
        <DatePicker.RangePicker
          placeholder={['Created from', 'to']}
          value={params.from && params.to ? [dayjs(String(params.from)), dayjs(String(params.to)).subtract(1, 'day')] : null}
          onChange={(r) => update({ from: r?.[0]?.startOf('day').toISOString(), to: r?.[1]?.add(1, 'day').startOf('day').toISOString() })}
        />
      </FilterBar>
      <DataTable<SubscriptionRow> rowKey="id" query={query} params={params} onParamsChange={update} columns={columns} emptyText="No subscriptions" />
      <SubscriptionDrawer id={open} onClose={() => setOpen(null)} />
    </>
  );
}
