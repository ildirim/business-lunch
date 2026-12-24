import { DeleteOutlined, EditOutlined, PlusOutlined } from '@ant-design/icons';
import { useQuery } from '@tanstack/react-query';
import { Button, Card, Descriptions, Popconfirm, Space, Table, Tabs, Typography } from 'antd';
import { useState } from 'react';
import { Link, useNavigate, useParams, useSearchParams } from 'react-router';
import { type Branch, restaurantsApi } from '../../api/catalog';
import { useAuth } from '../../auth/AuthContext';
import { P } from '../../auth/permissions';
import { LogoAvatar } from '../../components/ImagePreview';
import { PageHeader } from '../../components/PageHeader';
import { QueryState } from '../../components/QueryState';
import { StatusTag } from '../../components/StatusTag';
import { formatDate } from '../../lib/format';
import { useApiMutation } from '../../lib/useApiMutation';
import { BranchFormModal } from '../branches/BranchFormModal';
import { MenusTable } from '../menus/MenusTable';
import { RedemptionStatsPanel } from '../redemptions/RedemptionStatsPanel';
import { RedemptionsTable } from '../redemptions/RedemptionsTable';
import { SettlementsTable } from '../settlements/SettlementsTable';
import { StaffSection } from '../staff/StaffSection';
import { RestaurantFormModal } from './RestaurantFormModal';
import { RestaurantStatusActions } from './RestaurantStatusActions';

export function RestaurantDetailPage() {
  const { id = '' } = useParams();
  const navigate = useNavigate();
  const { can } = useAuth();
  const [searchParams, setSearchParams] = useSearchParams();
  const tab = searchParams.get('tab') ?? 'overview';
  const query = useQuery({ queryKey: ['restaurant', id], queryFn: () => restaurantsApi.get(id) });
  const [editing, setEditing] = useState(false);
  const [branchEditing, setBranchEditing] = useState<Branch | null | undefined>(undefined);
  const remove = useApiMutation({ mutationFn: () => restaurantsApi.remove(id), success: 'Restaurant deleted', invalidate: [['restaurants']], onSuccess: () => navigate('/restaurants') });

  return (
    <QueryState query={query} rows={8}>
      {(r) => (
        <>
          <PageHeader
            title={<Space><LogoAvatar src={r.logoUrl} name={r.name} size={36} />{r.name}</Space>}
            tags={<StatusTag status={r.status} />}
            breadcrumbs={[{ title: 'Restaurants', to: '/restaurants' }, { title: r.name }]}
            extra={
              can(P.RESTAURANTS_WRITE) && (
                <>
                  <Button icon={<EditOutlined />} onClick={() => setEditing(true)}>Edit</Button>
                  <RestaurantStatusActions restaurant={r} />
                  <Popconfirm title="Delete this restaurant?" description="Branches close, menus are archived and staff are signed out. History is kept." okButtonProps={{ danger: true }} onConfirm={() => remove.mutateAsync()}>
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
                  <Card>
                    <Descriptions
                      column={{ xs: 1, md: 2 }}
                      items={[
                        { label: 'Legal name', children: r.legalName ?? '—' },
                        { label: 'Tax ID', children: r.taxId ?? '—' },
                        { label: 'Contact email', children: r.contactEmail ?? '—' },
                        { label: 'Contact phone', children: r.contactPhone ?? '—' },
                        { label: 'Website', children: r.website ? <a href={r.website} target="_blank" rel="noreferrer">{r.website}</a> : '—' },
                        { label: 'Created', children: formatDate(r.createdAt) },
                        { label: 'Branches', children: r.branches.length },
                        { label: 'Staff', children: r._count?.staff ?? 0 },
                        { label: 'Description', span: 2, children: r.description ?? '—' },
                      ]}
                    />
                  </Card>
                ),
              },
              {
                key: 'branches',
                label: `Branches (${r.branches.length})`,
                children: (
                  <Card extra={can(P.RESTAURANTS_WRITE) && <Button type="primary" icon={<PlusOutlined />} onClick={() => setBranchEditing(null)}>New branch</Button>}>
                    <Table<Branch>
                      rowKey="id"
                      dataSource={r.branches}
                      pagination={false}
                      scroll={{ x: 'max-content' }}
                      locale={{ emptyText: 'No branches yet' }}
                      columns={[
                        { title: 'Branch', render: (_, b) => <Link to={`/branches/${b.id}`}><Typography.Text strong>{b.name}</Typography.Text></Link> },
                        { title: 'Address', render: (_, b) => `${b.addressLine}, ${b.city}` },
                        { title: 'Lunch', render: (_, b) => (b.isLunchAvailable ? `${b.lunchStartTime}–${b.lunchEndTime}` : 'Not serving') },
                        { title: 'Time zone', dataIndex: 'timezone' },
                        { title: 'Status', render: (_, b) => <StatusTag status={b.status} /> },
                        { title: 'Actions', render: (_, b) => <Space><Button size="small" onClick={() => navigate(`/branches/${b.id}`)}>View</Button>{can(P.RESTAURANTS_WRITE) && <Button size="small" onClick={() => setBranchEditing(b)}>Edit</Button>}</Space> },
                      ]}
                    />
                  </Card>
                ),
              },
              ...(can(P.STAFF_READ) ? [{ key: 'staff', label: 'Staff', children: <StaffSection restaurantId={r.id} branches={r.branches} /> }] : []),
              ...(can(P.MENUS_READ) ? [{ key: 'menus', label: 'Menus', children: <MenusTable restaurantId={r.id} branches={r.branches} prefix="menus" /> }] : []),
              ...(can(P.REDEMPTIONS_READ)
                ? [{ key: 'redemptions', label: 'Redemptions', children: <Space orientation="vertical" size={16} style={{ width: '100%' }}><RedemptionStatsPanel restaurantId={r.id} /><RedemptionsTable scope={{ restaurantId: r.id }} branches={r.branches} /></Space> }]
                : []),
              ...(can(P.SETTLEMENTS_READ) ? [{ key: 'settlements', label: 'Settlements', children: <SettlementsTable restaurantId={r.id} onOpen={(sid) => navigate(`/settlements?settlement=${sid}`)} /> }] : []),
            ]}
          />
          <RestaurantFormModal open={editing} restaurant={r} onClose={() => setEditing(false)} />
          <BranchFormModal open={branchEditing !== undefined} restaurantId={r.id} branch={branchEditing ?? null} onClose={() => setBranchEditing(undefined)} />
        </>
      )}
    </QueryState>
  );
}
