import { DeleteOutlined, EditOutlined } from '@ant-design/icons';
import { useQuery } from '@tanstack/react-query';
import { Button, Card, Col, Descriptions, Popconfirm, Row, Space, Table, Tabs } from 'antd';
import { useState } from 'react';
import { useNavigate, useParams, useSearchParams } from 'react-router';
import { type BranchStatus, branchesApi, restaurantsApi } from '../../api/catalog';
import { useAuth } from '../../auth/AuthContext';
import { P } from '../../auth/permissions';
import { MapPicker } from '../../components/MapPicker';
import { PageHeader } from '../../components/PageHeader';
import { QueryState } from '../../components/QueryState';
import { StatusTag } from '../../components/StatusTag';
import { WEEKDAYS } from '../../lib/format';
import { useApiMutation } from '../../lib/useApiMutation';
import { MenusTable } from '../menus/MenusTable';
import { RedemptionStatsPanel } from '../redemptions/RedemptionStatsPanel';
import { RedemptionsTable } from '../redemptions/RedemptionsTable';
import { StaffSection } from '../staff/StaffSection';
import { BranchFormModal } from './BranchFormModal';

export function BranchDetailPage() {
  const { id = '' } = useParams();
  const navigate = useNavigate();
  const { can } = useAuth();
  const [searchParams, setSearchParams] = useSearchParams();
  const tab = searchParams.get('tab') ?? 'overview';
  const query = useQuery({ queryKey: ['branch', id], queryFn: () => branchesApi.get(id) });
  const restaurant = useQuery({ queryKey: ['restaurant', query.data?.restaurantId], queryFn: () => restaurantsApi.get(query.data!.restaurantId), enabled: Boolean(query.data) });
  const [editing, setEditing] = useState(false);
  const setStatus = useApiMutation({
    mutationFn: (status: BranchStatus) => branchesApi.setStatus(id, status),
    success: (_, s) => (s === 'ACTIVE' ? 'Branch activated' : 'Branch deactivated'),
    invalidate: [['branch', id], ['restaurant']],
  });
  const remove = useApiMutation({ mutationFn: () => branchesApi.remove(id), success: 'Branch deleted', invalidate: [['restaurant']], onSuccess: () => navigate(query.data ? `/restaurants/${query.data.restaurantId}?tab=branches` : '/restaurants') });
  const canWrite = can(P.RESTAURANTS_WRITE);

  return (
    <QueryState query={query} rows={8}>
      {(b) => {
        const branchRef = [{ id: b.id, name: b.name }];
        return (
          <>
            <PageHeader
              title={b.name}
              tags={<StatusTag status={b.status} />}
              subtitle={`${b.addressLine}, ${b.city}`}
              breadcrumbs={[{ title: 'Restaurants', to: '/restaurants' }, { title: b.restaurant?.name ?? 'Restaurant', to: `/restaurants/${b.restaurantId}?tab=branches` }, { title: b.name }]}
              extra={
                canWrite && (
                  <>
                    <Button icon={<EditOutlined />} onClick={() => setEditing(true)}>Edit</Button>
                    {b.status === 'ACTIVE' ? (
                      <Popconfirm title="Deactivate this branch?" description="It is marked temporarily closed; lunches cannot be redeemed here." onConfirm={() => setStatus.mutateAsync('TEMPORARILY_CLOSED')}>
                        <Button>Deactivate</Button>
                      </Popconfirm>
                    ) : (
                      <Popconfirm title="Activate this branch?" onConfirm={() => setStatus.mutateAsync('ACTIVE')}>
                        <Button type="primary" ghost>Activate</Button>
                      </Popconfirm>
                    )}
                    <Popconfirm title="Delete this branch?" description="Its menus are archived and removed from plans. History is kept." okButtonProps={{ danger: true }} onConfirm={() => remove.mutateAsync()}>
                      <Button danger icon={<DeleteOutlined />}>Delete</Button>
                    </Popconfirm>
                  </>
                )
              }
            />
            <Tabs
              activeKey={tab}
              onChange={(key) => setSearchParams({ tab: key })}
              destroyOnHidden
              items={[
                {
                  key: 'overview',
                  label: 'General',
                  children: (
                    <Row gutter={[16, 16]}>
                      <Col xs={24} lg={12}>
                        <Card title="Details">
                          <Descriptions
                            column={1}
                            items={[
                              { label: 'Address', children: [b.addressLine, b.district, b.city, b.postalCode].filter(Boolean).join(', ') },
                              { label: 'Phone', children: b.phone ?? '—' },
                              { label: 'Time zone', children: b.timezone },
                              { label: 'Lunch', children: b.isLunchAvailable ? `Served ${b.lunchStartTime}–${b.lunchEndTime}` : 'Not serving lunch' },
                              { label: 'Menus', children: b._count?.menus ?? 0 },
                              { label: 'Staff assigned', children: b._count?.staff ?? 0 },
                            ]}
                          />
                        </Card>
                      </Col>
                      <Col xs={24} lg={12}>
                        <Card title="Opening hours">
                          <Table
                            size="small"
                            rowKey={(h) => `${h.day}-${h.open}`}
                            pagination={false}
                            dataSource={[...b.openingHours].sort((x, y) => x.day - y.day || x.open.localeCompare(y.open))}
                            locale={{ emptyText: 'No opening hours configured' }}
                            columns={[
                              { title: 'Day', render: (_, h) => WEEKDAYS.find((d) => d.value === h.day)?.label },
                              { title: 'Hours', render: (_, h) => `${h.open}–${h.close}` },
                            ]}
                          />
                        </Card>
                      </Col>
                    </Row>
                  ),
                },
                {
                  key: 'location',
                  label: 'Location',
                  children: (
                    <Card extra={<Space><span>{b.latitude.toFixed(6)}, {b.longitude.toFixed(6)}</span><a href={`https://www.openstreetmap.org/?mlat=${b.latitude}&mlon=${b.longitude}#map=17/${b.latitude}/${b.longitude}`} target="_blank" rel="noreferrer">Open in OpenStreetMap</a></Space>}>
                      <MapPicker value={{ latitude: b.latitude, longitude: b.longitude }} readOnly height={420} />
                    </Card>
                  ),
                },
                ...(can(P.MENUS_READ) ? [{ key: 'menus', label: 'Menus', children: <MenusTable branchId={b.id} branches={branchRef} prefix="menus" /> }] : []),
                ...(can(P.STAFF_READ) ? [{ key: 'staff', label: 'Staff', children: <StaffSection restaurantId={b.restaurantId} branches={restaurant.data?.branches ?? branchRef} branchId={b.id} /> }] : []),
                ...(can(P.REDEMPTIONS_READ)
                  ? [{ key: 'redemptions', label: 'Redemptions', children: <Space orientation="vertical" size={16} style={{ width: '100%' }}><RedemptionStatsPanel branchId={b.id} /><RedemptionsTable scope={{ branchId: b.id }} /></Space> }]
                  : []),
              ]}
            />
            <BranchFormModal open={editing} restaurantId={b.restaurantId} branch={b} onClose={() => setEditing(false)} />
          </>
        );
      }}
    </QueryState>
  );
}
