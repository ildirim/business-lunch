import { useQuery } from '@tanstack/react-query';
import { Alert, Card, Col, Row, Statistic, Typography } from 'antd';
import { api } from '../lib/api';
import { formatDay } from '../lib/dates';
import { formatMoney } from '../lib/money';
import type { Overview } from '../lib/types';

export function DashboardPage() {
  const { data, error, isPending } = useQuery({
    queryKey: ['overview'],
    queryFn: () => api.get<Overview>('/admin/reports/overview'),
    refetchInterval: 60_000,
  });
  if (error) return <Alert type="error" title={error.message} />;

  const tiles = [
    { title: 'Lunches today', value: data?.lunchesToday },
    { title: 'Active subscriptions', value: data?.activeSubscriptions },
    { title: 'Users', value: data?.users },
    { title: 'Active restaurants', value: data?.activeRestaurants },
    { title: 'Companies waiting for approval', value: data?.pendingCompanies },
    {
      title: 'Owed to restaurants',
      value:
        data?.unsettledPayouts.map((p) => formatMoney(p.amountMinor, p.currency)).join(' + ') ||
        'Nothing',
    },
  ];
  return (
    <>
      <Typography.Title level={3} style={{ marginTop: 0 }}>
        Dashboard
      </Typography.Title>
      {data && (
        <Typography.Paragraph type="secondary">{formatDay(data.businessDate)}</Typography.Paragraph>
      )}
      <Row gutter={[16, 16]}>
        {tiles.map((tile) => (
          <Col key={tile.title} xs={24} sm={12} lg={8}>
            <Card>
              <Statistic title={tile.title} value={tile.value} loading={isPending} />
            </Card>
          </Col>
        ))}
      </Row>
    </>
  );
}
