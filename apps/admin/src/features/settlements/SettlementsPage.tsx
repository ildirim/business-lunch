import { CalculatorOutlined } from '@ant-design/icons';
import { useQuery } from '@tanstack/react-query';
import { Alert, Button, Card, DatePicker, Descriptions, Drawer, Form, Modal, Select, Space, Table, Typography } from 'antd';
import dayjs, { type Dayjs } from 'dayjs';
import { useMemo, useState } from 'react';
import { Link, useSearchParams } from 'react-router';
import { restaurantsApi } from '../../api/catalog';
import { api } from '../../api/client';
import { settlementsApi } from '../../api/operations';
import { useAuth } from '../../auth/AuthContext';
import { Can } from '../../auth/Can';
import { P } from '../../auth/permissions';
import { Money } from '../../components/Money';
import { PageHeader } from '../../components/PageHeader';
import { QueryState } from '../../components/QueryState';
import { StatusTag } from '../../components/StatusTag';
import { formatDateOnly, formatDateTime, formatMoney } from '../../lib/format';
import { useApiMutation } from '../../lib/useApiMutation';
import { SettlementActions } from './SettlementActions';
import { SettlementsTable } from './SettlementsTable';

interface PayablesReport {
  from: string;
  to: string;
  rows: { restaurantId: string; restaurantName: string; currency: string; completedRedemptions: number; payableAmount: string; unsettledRedemptions: number; unsettledAmount: string; inPendingSettlements: string; inApprovedSettlements: string; paid: string }[];
}

function GenerateModal({ open, onClose }: { open: boolean; onClose: () => void }) {
  const [range, setRange] = useState<[Dayjs, Dayjs]>([dayjs().subtract(1, 'month').startOf('month'), dayjs().subtract(1, 'month').endOf('month')]);
  const [restaurantId, setRestaurantId] = useState<string | undefined>();
  const restaurants = useQuery({ queryKey: ['restaurants', 'options'], queryFn: () => restaurantsApi.list({ pageSize: 100, sortBy: 'name', sortOrder: 'asc' }), enabled: open });
  const mutation = useApiMutation({
    mutationFn: () => settlementsApi.generate({ periodStart: range[0].format('YYYY-MM-DD'), periodEnd: range[1].format('YYYY-MM-DD'), restaurantId }),
    success: (r) => (r.created === 0 ? 'Nothing to settle: no unsettled completed redemptions in this period' : `${r.created} settlement${r.created === 1 ? '' : 's'} generated`),
    invalidate: [['settlements'], ['reports'], ['redemptions']],
    onSuccess: onClose,
  });
  return (
    <Modal open={open} title="Generate settlements" okText="Generate" onOk={() => mutation.mutate()} confirmLoading={mutation.isPending} okButtonProps={{ disabled: mutation.isPending }} onCancel={onClose} destroyOnHidden>
      <Alert type="info" showIcon style={{ marginBottom: 16 }} title="One pending settlement is created per restaurant and currency from completed, not-yet-settled redemptions in the period. Running it again never settles a redemption twice." />
      <Form layout="vertical" component="div">
        <Form.Item label="Redemption dates (branch local)" required>
          <DatePicker.RangePicker value={range} allowClear={false} onChange={(v) => v?.[0] && v[1] && setRange([v[0], v[1]])} style={{ width: '100%' }} />
        </Form.Item>
        <Form.Item label="Restaurant" extra="Leave empty to settle every restaurant with payable redemptions.">
          <Select allowClear showSearch={{ optionFilterProp: 'label' }} placeholder="All restaurants" value={restaurantId} onChange={setRestaurantId} options={restaurants.data?.items.map((r) => ({ value: r.id, label: r.name }))} loading={restaurants.isPending} />
        </Form.Item>
      </Form>
    </Modal>
  );
}

function SettlementDrawer({ id, onClose }: { id: string | null; onClose: () => void }) {
  const query = useQuery({ queryKey: ['settlement', id], queryFn: () => settlementsApi.get(id!), enabled: Boolean(id) });
  const restaurant = useQuery({ queryKey: ['restaurant', query.data?.restaurantId], queryFn: () => restaurantsApi.get(query.data!.restaurantId), enabled: Boolean(query.data) });
  const { can } = useAuth();
  const byBranch = useMemo(() => {
    const totals = new Map<string, { count: number; amount: number }>();
    for (const r of query.data?.redemptions ?? []) {
      const t = totals.get(r.branchId) ?? { count: 0, amount: 0 };
      totals.set(r.branchId, { count: t.count + 1, amount: t.amount + Number(r.restaurantPayoutAmountSnapshot) });
    }
    return [...totals.entries()].map(([branchId, t]) => ({ branchId, name: restaurant.data?.branches.find((b) => b.id === branchId)?.name ?? branchId.slice(0, 8), ...t }));
  }, [query.data, restaurant.data]);

  return (
    <Drawer open={Boolean(id)} onClose={onClose} title="Settlement" size="large" extra={query.data && can(P.SETTLEMENTS_WRITE) && <SettlementActions settlement={query.data} size="middle" />}>
      {id && (
        <QueryState query={query}>
          {(s) => (
            <Space orientation="vertical" size={16} style={{ width: '100%' }}>
              <Descriptions
                bordered
                size="small"
                column={1}
                items={[
                  { label: 'Restaurant', children: <Link to={`/restaurants/${s.restaurantId}`}>{s.restaurant.name}</Link> },
                  { label: 'Legal entity / tax ID', children: `${s.restaurant.legalName ?? '—'} / ${s.restaurant.taxId ?? '—'}` },
                  { label: 'Period', children: `${formatDateOnly(s.periodStart)} – ${formatDateOnly(s.periodEnd)}` },
                  { label: 'Status', children: <StatusTag status={s.status} /> },
                  { label: 'Redemptions', children: s.redemptionCount },
                  { label: 'Total payout', children: <Money value={s.totalPayoutAmount} currency={s.currency} strong /> },
                  { label: 'Approved', children: formatDateTime(s.approvedAt) },
                  { label: 'Paid', children: s.paidAt ? `${formatDateTime(s.paidAt)} · ${s.paymentReference}` : '—' },
                ]}
              />
              <Card size="small" title="By branch">
                <Table size="small" rowKey="branchId" pagination={false} dataSource={byBranch} columns={[{ title: 'Branch', render: (_, b) => <Link to={`/branches/${b.branchId}`}>{b.name}</Link> }, { title: 'Redemptions', dataIndex: 'count', align: 'right' }, { title: 'Payout', align: 'right', render: (_, b) => formatMoney(b.amount, s.currency) }]} />
              </Card>
              <Card size="small" title={`Redemptions (${s.redemptions.length})`}>
                <Table
                  size="small"
                  rowKey="id"
                  pagination={{ pageSize: 20 }}
                  dataSource={s.redemptions}
                  columns={[
                    { title: 'Reference', dataIndex: 'transactionReference', render: (v: string) => <span style={{ fontFamily: 'monospace', fontSize: 12 }}>{v}</span> },
                    { title: 'Date', render: (_, r) => formatDateOnly(r.redemptionDate) },
                    { title: 'Menu', dataIndex: 'menuNameSnapshot' },
                    { title: 'Payout', align: 'right', render: (_, r) => formatMoney(r.restaurantPayoutAmountSnapshot, s.currency) },
                  ]}
                />
              </Card>
            </Space>
          )}
        </QueryState>
      )}
    </Drawer>
  );
}

function PayablesReportCard() {
  const [range, setRange] = useState<[Dayjs, Dayjs]>([dayjs().startOf('month'), dayjs()]);
  const params = { from: range[0].format('YYYY-MM-DD'), to: range[1].format('YYYY-MM-DD') };
  const query = useQuery({ queryKey: ['reports', 'settlements', params], queryFn: () => api.get<PayablesReport>('/admin/reports/settlements', params) });
  return (
    <Card title="Payables by restaurant" extra={<DatePicker.RangePicker value={range} allowClear={false} onChange={(v) => v?.[0] && v[1] && setRange([v[0], v[1]])} />} style={{ marginBottom: 16 }}>
      <QueryState query={query}>
        {(report) => (
          <Table
            size="small"
            rowKey={(r) => `${r.restaurantId}-${r.currency}`}
            dataSource={report.rows}
            pagination={false}
            scroll={{ x: 'max-content' }}
            locale={{ emptyText: 'No completed redemptions in this period' }}
            columns={[
              { title: 'Restaurant', render: (_, r) => <Link to={`/restaurants/${r.restaurantId}`}>{r.restaurantName}</Link> },
              { title: 'Redemptions', dataIndex: 'completedRedemptions', align: 'right' },
              { title: 'Payable', align: 'right', render: (_, r) => <Money value={r.payableAmount} currency={r.currency} strong /> },
              { title: 'Unsettled', align: 'right', render: (_, r) => <Money value={r.unsettledAmount} currency={r.currency} /> },
              { title: 'Pending', align: 'right', render: (_, r) => <Money value={r.inPendingSettlements} currency={r.currency} /> },
              { title: 'Approved', align: 'right', render: (_, r) => <Money value={r.inApprovedSettlements} currency={r.currency} /> },
              { title: 'Paid', align: 'right', render: (_, r) => <Money value={r.paid} currency={r.currency} /> },
            ]}
          />
        )}
      </QueryState>
    </Card>
  );
}

export function SettlementsPage() {
  const [searchParams, setSearchParams] = useSearchParams();
  const [generateOpen, setGenerateOpen] = useState(false);
  const openId = searchParams.get('settlement');
  const setOpenId = (id: string | null) =>
    setSearchParams((current) => {
      const next = new URLSearchParams(current);
      if (id) next.set('settlement', id);
      else next.delete('settlement');
      return next;
    });

  return (
    <>
      <PageHeader
        title="Restaurant settlements"
        subtitle="Pay restaurants the agreed payout for every completed redemption"
        breadcrumbs={[{ title: 'Settlements' }]}
        extra={<Can all={P.SETTLEMENTS_WRITE}><Button type="primary" icon={<CalculatorOutlined />} onClick={() => setGenerateOpen(true)}>Generate settlements</Button></Can>}
      />
      <PayablesReportCard />
      <Typography.Title level={5}>Settlements</Typography.Title>
      <SettlementsTable prefix="" onOpen={setOpenId} />
      <GenerateModal open={generateOpen} onClose={() => setGenerateOpen(false)} />
      <SettlementDrawer id={openId} onClose={() => setOpenId(null)} />
    </>
  );
}
