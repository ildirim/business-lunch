import { useQuery } from '@tanstack/react-query';
import { Button, DatePicker, Descriptions, Drawer, Select, Space, Table, Tag, Typography } from 'antd';
import type { ColumnsType } from 'antd/es/table';
import dayjs from 'dayjs';
import { useState } from 'react';
import { Link } from 'react-router';
import { type Payment, paymentsApi } from '../../api/commerce';
import { DataTable } from '../../components/DataTable';
import { FilterBar } from '../../components/FilterBar';
import { Money } from '../../components/Money';
import { QueryState } from '../../components/QueryState';
import { StatusTag } from '../../components/StatusTag';
import { formatDateTime } from '../../lib/format';
import { PAYMENT_STATUSES } from '../../lib/options';
import { useListParams } from '../../lib/useListParams';
import { SubscriptionDrawer } from '../subscriptions/SubscriptionsTable';

function PaymentDrawer({ id, onClose, onOpenSubscription }: { id: string | null; onClose: () => void; onOpenSubscription: (id: string) => void }) {
  const query = useQuery({ queryKey: ['payment', id], queryFn: () => paymentsApi.get(id!), enabled: Boolean(id) });
  return (
    <Drawer open={Boolean(id)} onClose={onClose} size="large" title="Payment">
      {id && (
        <QueryState query={query}>
          {(p) => (
            <Space orientation="vertical" size={16} style={{ width: '100%' }}>
              <Descriptions
                bordered
                size="small"
                column={1}
                items={[
                  { label: 'Transaction ID', children: <Typography.Text copyable style={{ fontFamily: 'monospace' }}>{p.providerReference ?? '—'}</Typography.Text> },
                  { label: 'Payment ID', children: <Typography.Text copyable style={{ fontFamily: 'monospace', fontSize: 12 }}>{p.id}</Typography.Text> },
                  { label: 'User', children: p.user ? <Link to={`/users/${p.user.id}`}>{p.user.fullName}</Link> : '—' },
                  { label: 'Method', children: p.provider },
                  { label: 'Amount', children: <Money value={p.amount} currency={p.currency} strong /> },
                  { label: 'Refunded', children: <Money value={p.refundedAmount} currency={p.currency} /> },
                  { label: 'Status', children: <StatusTag status={p.status} /> },
                  { label: 'Failure reason', children: p.failureReason ?? '—' },
                  { label: 'Paid at', children: formatDateTime(p.paidAt) },
                  { label: 'Created', children: formatDateTime(p.createdAt) },
                  { label: 'Subscription', children: p.subscription ? <Button type="link" style={{ padding: 0 }} onClick={() => onOpenSubscription(p.subscriptionId)}>{p.subscription.planName}</Button> : '—' },
                ]}
              />
              {p.allocations && (
                <Table size="small" rowKey="id" pagination={false} title={() => 'Allocations covered by this payment'} dataSource={p.allocations} columns={[{ title: 'Payer', dataIndex: 'payerType' }, { title: 'Amount', align: 'right', render: (_, a) => <Money value={a.amount} currency={a.currency} /> }, { title: 'Status', render: (_, a) => <StatusTag status={a.status} /> }]} />
              )}
            </Space>
          )}
        </QueryState>
      )}
    </Drawer>
  );
}

export function PaymentsTable({ scope = {}, prefix = 'payments' }: { scope?: { userId?: string }; prefix?: string }) {
  const { params, update, reset } = useListParams({ sortBy: 'createdAt' }, prefix);
  const effective = { ...params, ...scope };
  const query = useQuery({ queryKey: ['payments', effective], queryFn: () => paymentsApi.list(effective) });
  const [open, setOpen] = useState<string | null>(null);
  const [subscription, setSubscription] = useState<string | null>(null);

  const columns: ColumnsType<Payment> = [
    { title: 'Transaction ID', key: 'ref', render: (_, p) => <span style={{ fontFamily: 'monospace', fontSize: 12 }}>{p.providerReference ?? '—'}</span> },
    ...(!scope.userId ? [{ title: 'User', key: 'user', render: (_: unknown, p: Payment) => (p.user ? <Link to={`/users/${p.user.id}`}>{p.user.fullName}</Link> : '—') }] : []),
    { title: 'Plan', key: 'plan', render: (_, p) => p.subscription?.planName ?? '—' },
    { title: 'Amount', key: 'amount', sorter: true, align: 'right', render: (_, p) => <Money value={p.amount} currency={p.currency} strong /> },
    {
      title: 'Promo discount',
      key: 'discount',
      align: 'right',
      render: (_, p) => (p.subscription && Number(p.subscription.discountAmount) > 0 ? <Space size={4}><Money value={p.subscription.discountAmount} currency={p.currency} />{p.subscription.promoCode && <Tag>{p.subscription.promoCode.code}</Tag>}</Space> : '—'),
    },
    { title: 'Method', key: 'provider', render: (_, p) => <Tag>{p.provider}</Tag> },
    { title: 'Status', key: 'status', render: (_, p) => <StatusTag status={p.status} /> },
    { title: 'Created', key: 'createdAt', sorter: true, render: (_, p) => formatDateTime(p.createdAt) },
    { title: '', key: 'open', fixed: 'right', render: (_, p) => <Button size="small" onClick={() => setOpen(p.id)}>Details</Button> },
  ];

  return (
    <>
      <FilterBar search={!scope.userId ? (params.search as string | undefined) : undefined} onSearch={!scope.userId ? (search) => update({ search }) : undefined} placeholder="Transaction ID or user email" onReset={reset}>
        <Select allowClear placeholder="Status" style={{ width: 180 }} value={params.status} onChange={(status) => update({ status })} options={PAYMENT_STATUSES} />
        <Select allowClear placeholder="Method" style={{ width: 150 }} value={params.provider} onChange={(provider) => update({ provider })} options={[{ value: 'sandbox', label: 'sandbox' }]} />
        <DatePicker.RangePicker
          placeholder={['Created from', 'to']}
          value={params.from && params.to ? [dayjs(String(params.from)), dayjs(String(params.to)).subtract(1, 'day')] : null}
          onChange={(r) => update({ from: r?.[0]?.startOf('day').toISOString(), to: r?.[1]?.add(1, 'day').startOf('day').toISOString() })}
        />
      </FilterBar>
      <DataTable<Payment> rowKey="id" query={query} params={params} onParamsChange={update} columns={columns} emptyText="No payments" />
      <PaymentDrawer id={open} onClose={() => setOpen(null)} onOpenSubscription={(sid) => { setOpen(null); setSubscription(sid); }} />
      <SubscriptionDrawer id={subscription} onClose={() => setSubscription(null)} />
    </>
  );
}
