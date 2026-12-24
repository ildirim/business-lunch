import { useQuery } from '@tanstack/react-query';
import { Card, Col, DatePicker, Row, Statistic, Typography } from 'antd';
import dayjs, { type Dayjs } from 'dayjs';
import { useState } from 'react';
import { Bar, BarChart, CartesianGrid, ResponsiveContainer, Tooltip, XAxis, YAxis } from 'recharts';
import { redemptionsApi } from '../../api/operations';
import { CHART_COLORS } from '../../app/theme';
import { QueryState } from '../../components/QueryState';
import { formatMoney } from '../../lib/format';

/** Redemption totals and daily chart for a restaurant or branch over a date range. */
export function RedemptionStatsPanel({ restaurantId, branchId }: { restaurantId?: string; branchId?: string }) {
  const [range, setRange] = useState<[Dayjs, Dayjs]>([dayjs().subtract(29, 'day'), dayjs()]);
  const params = { restaurantId, branchId, from: range[0].format('YYYY-MM-DD'), to: range[1].format('YYYY-MM-DD') };
  const query = useQuery({ queryKey: ['redemption-stats', params], queryFn: () => redemptionsApi.statistics(params) });

  return (
    <Card title="Redemption statistics" extra={<DatePicker.RangePicker value={range} allowClear={false} onChange={(v) => v?.[0] && v[1] && setRange([v[0], v[1]])} />}>
      <QueryState query={query}>
        {(stats) => (
          <>
            <Row gutter={16} style={{ marginBottom: 16 }}>
              <Col xs={12} md={6}><Statistic title="Completed" value={stats.totals.completed} /></Col>
              <Col xs={12} md={6}><Statistic title="Cancelled" value={stats.totals.cancelled} /></Col>
              <Col xs={24} md={12}>
                <Typography.Text type="secondary">Restaurant payout</Typography.Text>
                <Typography.Title level={4} style={{ margin: 0 }}>
                  {stats.totals.payableByCurrency.length === 0 ? '—' : stats.totals.payableByCurrency.map((c) => formatMoney(c.payoutAmount, c.currency)).join(' · ')}
                </Typography.Title>
              </Col>
            </Row>
            <div style={{ height: 240 }}>
              <ResponsiveContainer>
                <BarChart data={stats.byDay.map((d) => ({ ...d, label: dayjs(d.date).format('DD MMM') }))}>
                  <CartesianGrid strokeDasharray="3 3" vertical={false} />
                  <XAxis dataKey="label" fontSize={12} />
                  <YAxis allowDecimals={false} fontSize={12} />
                  <Tooltip />
                  <Bar dataKey="count" name="Redemptions" fill={CHART_COLORS[0]} radius={[4, 4, 0, 0]} />
                </BarChart>
              </ResponsiveContainer>
            </div>
          </>
        )}
      </QueryState>
    </Card>
  );
}
