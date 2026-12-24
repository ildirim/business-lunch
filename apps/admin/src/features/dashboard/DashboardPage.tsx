import { BankOutlined, CreditCardOutlined, QrcodeOutlined, ShopOutlined, TeamOutlined, UserOutlined } from '@ant-design/icons';
import { useQuery } from '@tanstack/react-query';
import { Card, Col, Empty, Result, Row, Segmented, Space, Statistic, Table, Tooltip as AntTooltip, Typography } from 'antd';
import dayjs from 'dayjs';
import { type ReactNode, useMemo, useState } from 'react';
import { Area, AreaChart, Bar, BarChart, CartesianGrid, Cell, Legend, Pie, PieChart, ResponsiveContainer, Tooltip, XAxis, YAxis } from 'recharts';
import { reportsApi } from '../../api/operations';
import { CHART_COLORS } from '../../app/theme';
import { useAuth } from '../../auth/AuthContext';
import { P } from '../../auth/permissions';
import { PageHeader } from '../../components/PageHeader';
import { QueryState } from '../../components/QueryState';
import { formatMoney } from '../../lib/format';

function Kpi({ title, value, icon, hint }: { title: string; value: ReactNode; icon: ReactNode; hint?: ReactNode }) {
  return (
    <Card size="small" style={{ height: '100%' }}>
      <Space align="start" size={12}>
        <div style={{ fontSize: 22, color: CHART_COLORS[0], paddingTop: 4 }}>{icon}</div>
        <div>
          <Statistic title={title} value={value as number} />
          {hint && <Typography.Text type="secondary" style={{ fontSize: 12 }}>{hint}</Typography.Text>}
        </div>
      </Space>
    </Card>
  );
}

function ChartCard({ title, children, extra, empty }: { title: string; children: ReactNode; extra?: ReactNode; empty?: boolean }) {
  return (
    <Card title={title} extra={extra} style={{ height: '100%' }}>
      {empty ? <Empty image={Empty.PRESENTED_IMAGE_SIMPLE} description="No data yet" style={{ height: 260, display: 'grid', placeContent: 'center' }} /> : <div style={{ height: 280 }}>{children}</div>}
    </Card>
  );
}

const moneyList = (rows: { currency: string; value: string }[]) =>
  rows.length === 0 ? formatMoney(0, null) : rows.map((r) => formatMoney(r.value, r.currency)).join(' · ');

export function DashboardPage() {
  const { can, admin } = useAuth();
  const allowed = can(P.REPORTS_READ);
  const query = useQuery({ queryKey: ['reports', 'dashboard'], queryFn: reportsApi.dashboard, enabled: allowed, refetchInterval: 60_000 });
  const [currency, setCurrency] = useState<string | null>(null);

  const currencies = useMemo(() => [...new Set(query.data?.charts.monthlyRevenue.map((r) => r.currency) ?? [])], [query.data]);
  const activeCurrency = currency ?? currencies[0] ?? null;

  if (!allowed) {
    return (
      <>
        <PageHeader title={`Welcome, ${admin?.fullName.split(' ')[0] ?? ''}`} />
        <Result status="info" title="Reports are not part of your role" subTitle="Use the navigation to reach the sections you manage." />
      </>
    );
  }

  return (
    <>
      <PageHeader title="Dashboard" subtitle="Live platform metrics" />
      <QueryState query={query} rows={10}>
        {(data) => {
          const revenueSeries = Array.from({ length: 12 }, (_, i) => dayjs(data.generatedAt).subtract(11 - i, 'month').format('YYYY-MM')).map((month) => ({
            month: dayjs(`${month}-01`).format('MMM YY'),
            net: Number(data.charts.monthlyRevenue.find((r) => r.month === month && r.currency === activeCurrency)?.net ?? 0),
          }));
          return (
            <Space orientation="vertical" size={16} style={{ width: '100%' }}>
              <Row gutter={[16, 16]}>
                <Col xs={24} sm={12} xl={6}><Kpi title="Total users" value={data.totals.users} icon={<UserOutlined />} hint={`${data.totals.activeUsers} active accounts`} /></Col>
                <Col xs={24} sm={12} xl={6}><Kpi title="Active subscribers" value={data.totals.activeSubscribers} icon={<TeamOutlined />} /></Col>
                <Col xs={12} sm={12} xl={6}><Kpi title="B2C users" value={data.totals.b2cUsers} icon={<UserOutlined />} /></Col>
                <Col xs={12} sm={12} xl={6}><Kpi title="B2B users" value={data.totals.b2bUsers} icon={<BankOutlined />} /></Col>
                <Col xs={12} sm={12} xl={6}><Kpi title="Restaurants" value={data.totals.restaurants} icon={<ShopOutlined />} hint={`${data.totals.activeRestaurants} active`} /></Col>
                <Col xs={12} sm={12} xl={6}><Kpi title="Branches" value={data.totals.branches} icon={<ShopOutlined />} /></Col>
                <Col xs={12} sm={12} xl={6}><Kpi title="Active lunch menus" value={data.totals.activeMenus} icon={<ShopOutlined />} /></Col>
                <Col xs={12} sm={12} xl={6}><Kpi title="Total redemptions" value={data.totals.redemptions} icon={<QrcodeOutlined />} /></Col>
              </Row>
              <Row gutter={[16, 16]}>
                <Col xs={24} lg={12}>
                  <Card size="small" style={{ height: '100%' }}>
                    <Space align="start" size={12}>
                      <CreditCardOutlined style={{ fontSize: 22, color: CHART_COLORS[0], paddingTop: 4 }} />
                      <div>
                        <Typography.Text type="secondary">Subscription revenue · {dayjs(`${data.currentMonth.month}-01`).format('MMMM YYYY')}</Typography.Text>
                        <Typography.Title level={3} style={{ margin: '4px 0' }}>
                          {moneyList(data.currentMonth.revenue.map((r) => ({ currency: r.currency, value: r.net })))}
                        </Typography.Title>
                        <Typography.Text type="secondary" style={{ fontSize: 12 }}>
                          Collected payments net of refunds · Company contributions committed: {moneyList(data.currentMonth.companyCommitted.map((c) => ({ currency: c.currency, value: c.amount })))}
                        </Typography.Text>
                      </div>
                    </Space>
                  </Card>
                </Col>
                <Col xs={24} lg={12}>
                  <Card size="small" style={{ height: '100%' }}>
                    <Space align="start" size={12}>
                      <ShopOutlined style={{ fontSize: 22, color: CHART_COLORS[1], paddingTop: 4 }} />
                      <div>
                        <Typography.Text type="secondary">Restaurant payout liabilities</Typography.Text>
                        <Typography.Title level={3} style={{ margin: '4px 0' }}>
                          {moneyList(data.payoutLiabilities.map((l) => ({ currency: l.currency, value: l.total })))}
                        </Typography.Title>
                        <Typography.Text type="secondary" style={{ fontSize: 12 }}>
                          {data.payoutLiabilities.length === 0
                            ? 'Nothing owed to restaurants'
                            : data.payoutLiabilities.map((l) => `${l.currency}: ${formatMoney(l.unsettled, l.currency)} unsettled, ${formatMoney(l.inPendingSettlements, l.currency)} pending, ${formatMoney(l.inApprovedSettlements, l.currency)} approved`).join(' · ')}
                        </Typography.Text>
                      </div>
                    </Space>
                  </Card>
                </Col>
              </Row>
              <Row gutter={[16, 16]}>
                <Col xs={24} xl={14}>
                  <ChartCard
                    title="Monthly revenue"
                    empty={currencies.length === 0}
                    extra={currencies.length > 1 && <Segmented size="small" options={currencies} value={activeCurrency ?? undefined} onChange={(v) => setCurrency(String(v))} />}
                  >
                    <ResponsiveContainer>
                      <BarChart data={revenueSeries}>
                        <CartesianGrid strokeDasharray="3 3" vertical={false} />
                        <XAxis dataKey="month" fontSize={12} />
                        <YAxis fontSize={12} />
                        <Tooltip formatter={(v) => formatMoney(Number(v), activeCurrency)} />
                        <Bar dataKey="net" name="Net revenue" fill={CHART_COLORS[0]} radius={[4, 4, 0, 0]} />
                      </BarChart>
                    </ResponsiveContainer>
                  </ChartCard>
                </Col>
                <Col xs={24} xl={10}>
                  <ChartCard title="Daily lunch redemptions · last 30 days" empty={data.charts.dailyRedemptions.every((d) => d.count === 0)}>
                    <ResponsiveContainer>
                      <AreaChart data={data.charts.dailyRedemptions.map((d) => ({ ...d, label: dayjs(d.date).format('DD MMM') }))}>
                        <CartesianGrid strokeDasharray="3 3" vertical={false} />
                        <XAxis dataKey="label" fontSize={12} interval={4} />
                        <YAxis allowDecimals={false} fontSize={12} />
                        <Tooltip />
                        <Area type="monotone" dataKey="count" name="Redemptions" stroke={CHART_COLORS[1]} fill={CHART_COLORS[1]} fillOpacity={0.2} />
                      </AreaChart>
                    </ResponsiveContainer>
                  </ChartCard>
                </Col>
                <Col xs={24} md={12} xl={8}>
                  <ChartCard title="Active subscriptions by plan" empty={data.charts.subscriptionsByPlan.length === 0}>
                    <ResponsiveContainer>
                      <PieChart>
                        <Pie data={data.charts.subscriptionsByPlan} dataKey="active" nameKey="planName" innerRadius={60} outerRadius={95} paddingAngle={2}>
                          {data.charts.subscriptionsByPlan.map((p, i) => <Cell key={p.planId} fill={CHART_COLORS[i % CHART_COLORS.length]} />)}
                        </Pie>
                        <Tooltip />
                        <Legend />
                      </PieChart>
                    </ResponsiveContainer>
                  </ChartCard>
                </Col>
                <Col xs={24} md={12} xl={8}>
                  <ChartCard title="B2C vs B2B users" empty={data.totals.users === 0}>
                    <ResponsiveContainer>
                      <PieChart>
                        <Pie data={data.charts.accountTypes} dataKey="users" nameKey="accountType" innerRadius={60} outerRadius={95} paddingAngle={2}>
                          {data.charts.accountTypes.map((a, i) => <Cell key={a.accountType} fill={CHART_COLORS[i]} />)}
                        </Pie>
                        <Tooltip />
                        <Legend />
                      </PieChart>
                    </ResponsiveContainer>
                  </ChartCard>
                </Col>
                <Col xs={24} xl={8}>
                  <ChartCard title="Restaurant performance · last 30 days" empty={data.charts.restaurantPerformance.length === 0}>
                    <ResponsiveContainer>
                      <BarChart layout="vertical" data={data.charts.restaurantPerformance.map((r) => ({ name: r.restaurantName ?? '—', redemptions: r.redemptions }))} margin={{ left: 24 }}>
                        <CartesianGrid strokeDasharray="3 3" horizontal={false} />
                        <XAxis type="number" allowDecimals={false} fontSize={12} />
                        <YAxis type="category" dataKey="name" width={110} fontSize={12} />
                        <Tooltip />
                        <Bar dataKey="redemptions" name="Redemptions" fill={CHART_COLORS[2]} radius={[0, 4, 4, 0]} />
                      </BarChart>
                    </ResponsiveContainer>
                  </ChartCard>
                </Col>
              </Row>
              {data.charts.restaurantPerformance.length > 0 && (
                <Card title="Top restaurants · last 30 days">
                  <Table
                    size="small"
                    rowKey={(r) => `${r.restaurantId}-${r.currency}`}
                    pagination={false}
                    dataSource={data.charts.restaurantPerformance}
                    columns={[
                      { title: 'Restaurant', dataIndex: 'restaurantName' },
                      { title: 'Redemptions', dataIndex: 'redemptions', align: 'right' },
                      { title: <AntTooltip title="Sum of payout snapshots for completed redemptions">Payout</AntTooltip>, align: 'right', render: (_, r) => formatMoney(r.payout, r.currency) },
                    ]}
                  />
                </Card>
              )}
            </Space>
          );
        }}
      </QueryState>
    </>
  );
}
