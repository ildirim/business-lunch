import { PlusOutlined } from '@ant-design/icons';
import { useQuery } from '@tanstack/react-query';
import { Button, Input, Select, Space, Typography } from 'antd';
import type { ColumnsType } from 'antd/es/table';
import { useState } from 'react';
import { Link, useNavigate } from 'react-router';
import { type Restaurant, restaurantsApi } from '../../api/catalog';
import { Can } from '../../auth/Can';
import { P } from '../../auth/permissions';
import { DataTable } from '../../components/DataTable';
import { FilterBar } from '../../components/FilterBar';
import { LogoAvatar } from '../../components/ImagePreview';
import { PageHeader } from '../../components/PageHeader';
import { StatusTag } from '../../components/StatusTag';
import { formatDate } from '../../lib/format';
import { RESTAURANT_STATUSES } from '../../lib/options';
import { useListParams } from '../../lib/useListParams';
import { RestaurantFormModal } from './RestaurantFormModal';
import { RestaurantStatusActions } from './RestaurantStatusActions';

export function RestaurantsPage() {
  const navigate = useNavigate();
  const { params, update, reset } = useListParams({ sortBy: 'createdAt' });
  const query = useQuery({ queryKey: ['restaurants', params], queryFn: () => restaurantsApi.list(params) });
  const [editing, setEditing] = useState<Restaurant | null | undefined>(undefined);

  const columns: ColumnsType<Restaurant> = [
    {
      title: 'Restaurant',
      key: 'name',
      sorter: true,
      render: (_, r) => (
        <Space>
          <LogoAvatar src={r.logoUrl} name={r.name} />
          <div>
            <Link to={`/restaurants/${r.id}`}><Typography.Text strong>{r.name}</Typography.Text></Link>
            <br />
            <Typography.Text type="secondary" style={{ fontSize: 12 }}>{r.legalName ?? '—'}</Typography.Text>
          </div>
        </Space>
      ),
    },
    {
      title: 'Contact',
      key: 'contact',
      render: (_, r) => (
        <div style={{ fontSize: 13 }}>
          <div>{r.contactEmail ?? '—'}</div>
          <Typography.Text type="secondary">{r.contactPhone ?? ''}</Typography.Text>
        </div>
      ),
    },
    { title: 'Branches', key: 'branches', align: 'right', render: (_, r) => r._count?.branches ?? 0 },
    { title: 'Status', key: 'status', sorter: true, render: (_, r) => <StatusTag status={r.status} /> },
    { title: 'Created', key: 'createdAt', sorter: true, render: (_, r) => formatDate(r.createdAt) },
    {
      title: 'Actions',
      key: 'actions',
      fixed: 'right',
      render: (_, r) => (
        <Space onClick={(e) => e.stopPropagation()}>
          <Button size="small" onClick={() => navigate(`/restaurants/${r.id}`)}>View</Button>
          <Can all={P.RESTAURANTS_WRITE}>
            <Button size="small" onClick={() => setEditing(r)}>Edit</Button>
            <RestaurantStatusActions restaurant={r} size="small" />
          </Can>
        </Space>
      ),
    },
  ];

  return (
    <>
      <PageHeader
        title="Restaurants"
        subtitle="Partner restaurants and their onboarding status"
        breadcrumbs={[{ title: 'Restaurants' }]}
        extra={<Can all={P.RESTAURANTS_WRITE}><Button type="primary" icon={<PlusOutlined />} onClick={() => setEditing(null)}>New restaurant</Button></Can>}
      />
      <FilterBar search={params.search as string | undefined} onSearch={(search) => update({ search })} placeholder="Search name, legal name or tax ID" onReset={reset}>
        <Select allowClear placeholder="Status" style={{ width: 170 }} value={params.status} onChange={(status) => update({ status })} options={RESTAURANT_STATUSES} />
        <Input allowClear placeholder="City (any branch)" style={{ width: 180 }} defaultValue={params.city as string | undefined} onPressEnter={(e) => update({ city: (e.target as HTMLInputElement).value || undefined })} onBlur={(e) => update({ city: e.target.value || undefined })} />
      </FilterBar>
      <DataTable<Restaurant> rowKey="id" query={query} params={params} onParamsChange={update} columns={columns} onRow={(r) => ({ onDoubleClick: () => navigate(`/restaurants/${r.id}`) })} emptyText="No restaurants match the filters" />
      <RestaurantFormModal open={editing !== undefined} restaurant={editing ?? null} onClose={() => setEditing(undefined)} onSaved={(r) => (editing === null ? navigate(`/restaurants/${r.id}`) : undefined)} />
    </>
  );
}
