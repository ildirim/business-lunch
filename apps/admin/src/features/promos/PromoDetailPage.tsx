import { EditOutlined } from '@ant-design/icons';
import { useQuery } from '@tanstack/react-query';
import { Button, Card, Col, Descriptions, Row, Statistic, Tag, Typography } from 'antd';
import type { ColumnsType } from 'antd/es/table';
import { useState } from 'react';
import { Link, useParams } from 'react-router';
import { plansApi, type PromoUsage, promosApi } from '../../api/commerce';
import { useAuth } from '../../auth/AuthContext';
import { P } from '../../auth/permissions';
import { DataTable } from '../../components/DataTable';
import { Money } from '../../components/Money';
import { PageHeader } from '../../components/PageHeader';
import { QueryState } from '../../components/QueryState';
import { StatusTag } from '../../components/StatusTag';
import { formatDateTime, formatMoney } from '../../lib/format';
import { useListParams } from '../../lib/useListParams';
import { PromoActiveSwitch } from './PromoActiveSwitch';
import { describeDiscount, promoState } from './promoUtils';
import { PromoFormModal } from './PromoFormModal';

export function PromoDetailPage() {
  const { id = '' } = useParams();
  const { can } = useAuth();
  const promo = useQuery({ queryKey: ['promo', id], queryFn: () => promosApi.get(id) });
  const plans = useQuery({ queryKey: ['plans', 'options'], queryFn: () => plansApi.list({ pageSize: 100, sortBy: 'name', sortOrder: 'asc' }) });
  const { params, update } = useListParams({}, 'usages');
  const usages = useQuery({ queryKey: ['promo', id, 'usages', params], queryFn: () => promosApi.usages(id, params) });
  const allUsages = useQuery({ queryKey: ['promo', id, 'usages', 'all'], queryFn: () => promosApi.usages(id, { pageSize: 100 }) });
  const [editing, setEditing] = useState(false);

  const stats = (allUsages.data?.items ?? []).reduce(
    (acc, u) => {
      acc[u.status] += 1;
      if (u.status !== 'RELEASED') acc.discount += Number(u.discountAmount);
      return acc;
    },
    { RESERVED: 0, CONFIRMED: 0, RELEASED: 0, discount: 0 },
  );
  const currency = allUsages.data?.items[0]?.subscription.currency ?? promo.data?.currency ?? null;

  const columns: ColumnsType<PromoUsage> = [
    { title: 'User', key: 'user', render: (_, u) => <Link to={`/users/${u.user.id}`}>{u.user.fullName}</Link> },
    { title: 'Email', key: 'email', render: (_, u) => u.user.email },
    { title: 'Plan', key: 'plan', render: (_, u) => u.subscription.planName },
    { title: 'Discount', key: 'discount', align: 'right', render: (_, u) => <Money value={u.discountAmount} currency={u.subscription.currency} /> },
    { title: 'Paid total', key: 'total', align: 'right', render: (_, u) => <Money value={u.subscription.totalPrice} currency={u.subscription.currency} /> },
    { title: 'Usage', key: 'status', render: (_, u) => <StatusTag status={u.status} /> },
    { title: 'Subscription', key: 'sub', render: (_, u) => <StatusTag status={u.subscription.status} /> },
    { title: 'When', key: 'createdAt', render: (_, u) => formatDateTime(u.createdAt) },
  ];

  return (
    <QueryState query={promo} rows={8}>
      {(p) => {
        const state = promoState(p);
        return (
          <>
            <PageHeader
              title={<span style={{ fontFamily: 'monospace' }}>{p.code}</span>}
              tags={<Tag color={state.color}>{state.label}</Tag>}
              subtitle={p.description ?? describeDiscount(p)}
              breadcrumbs={[{ title: 'Promo codes', to: '/promo-codes' }, { title: p.code }]}
              extra={can(P.PROMO_CODES_WRITE) && <><PromoActiveSwitch promo={p} /><Button icon={<EditOutlined />} onClick={() => setEditing(true)}>Edit</Button></>}
            />
            <Row gutter={[16, 16]} style={{ marginBottom: 16 }}>
              <Col xs={12} md={6}><Card size="small"><Statistic title="Uses (reserved + confirmed)" value={p.usageCount} suffix={p.maxTotalUsage ? `/ ${p.maxTotalUsage}` : ''} /></Card></Col>
              <Col xs={12} md={6}><Card size="small"><Statistic title="Confirmed (paid)" value={stats.CONFIRMED} /></Card></Col>
              <Col xs={12} md={6}><Card size="small"><Statistic title="Released (unpaid)" value={stats.RELEASED} /></Card></Col>
              <Col xs={12} md={6}><Card size="small"><Statistic title="Discount granted" value={formatMoney(stats.discount, currency)} /></Card></Col>
            </Row>
            {(allUsages.data?.total ?? 0) > 100 && <Typography.Paragraph type="secondary">Confirmed, released and discount totals are based on the latest 100 usages.</Typography.Paragraph>}
            <Card style={{ marginBottom: 16 }}>
              <Descriptions
                column={{ xs: 1, md: 3 }}
                items={[
                  { label: 'Discount', children: describeDiscount(p) },
                  { label: 'Minimum purchase', children: p.minPurchaseAmount ? formatMoney(p.minPurchaseAmount, p.currency) : '—' },
                  { label: 'Per-user limit', children: p.perUserLimit },
                  { label: 'Starts', children: formatDateTime(p.startsAt) },
                  { label: 'Expires', children: formatDateTime(p.expiresAt) },
                  { label: 'Maximum uses', children: p.maxTotalUsage ?? 'Unlimited' },
                  { label: 'Applicable plans', span: 3, children: p.planIds.length === 0 ? 'All plans' : p.planIds.map((pid) => <Tag key={pid}>{plans.data?.items.find((x) => x.id === pid)?.name ?? pid.slice(0, 8)}</Tag>) },
                ]}
              />
            </Card>
            <Card title="Usage history">
              <DataTable<PromoUsage> rowKey="id" query={usages} params={params} onParamsChange={update} columns={columns} emptyText="Not used yet" />
            </Card>
            <PromoFormModal open={editing} promo={p} onClose={() => setEditing(false)} />
          </>
        );
      }}
    </QueryState>
  );
}
