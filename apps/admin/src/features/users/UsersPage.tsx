import { useQuery } from '@tanstack/react-query';
import { Select, Tag, Tooltip, Typography } from 'antd';
import type { ColumnsType } from 'antd/es/table';
import { Link, useNavigate } from 'react-router';
import { type AppUser, usersApi } from '../../api/people';
import { DataTable } from '../../components/DataTable';
import { FilterBar } from '../../components/FilterBar';
import { PageHeader } from '../../components/PageHeader';
import { StatusTag } from '../../components/StatusTag';
import { formatDate } from '../../lib/format';
import { ACCOUNT_STATUSES } from '../../lib/options';
import { useListParams } from '../../lib/useListParams';

export function UsersPage() {
  const navigate = useNavigate();
  const { params, update, reset } = useListParams({ sortBy: 'createdAt' });
  const query = useQuery({ queryKey: ['users', params], queryFn: () => usersApi.list(params) });

  const columns: ColumnsType<AppUser> = [
    { title: 'Name', key: 'fullName', sorter: true, render: (_, u) => <Link to={`/users/${u.id}`}><Typography.Text strong>{u.fullName}</Typography.Text></Link> },
    { title: 'Email', key: 'email', sorter: true, render: (_, u) => <span>{u.email} {u.emailVerifiedAt && <Tooltip title="Verified"><Tag color="green">✓</Tag></Tooltip>}</span> },
    { title: 'Phone', key: 'phone', render: (_, u) => <span>{u.phone} {u.phoneVerifiedAt && <Tooltip title="Verified"><Tag color="green">✓</Tag></Tooltip>}</span> },
    { title: 'Type', key: 'accountType', render: (_, u) => (u.accountType === 'B2B' ? <Tag color="blue">B2B · {u.company?.displayName ?? '—'}</Tag> : <Tag>B2C</Tag>) },
    { title: 'Status', key: 'status', render: (_, u) => <StatusTag status={u.status} /> },
    { title: 'Registered', key: 'createdAt', sorter: true, render: (_, u) => formatDate(u.createdAt) },
  ];

  return (
    <>
      <PageHeader title="Users" subtitle="Subscribers of the user app" breadcrumbs={[{ title: 'Users' }]} />
      <FilterBar search={params.search as string | undefined} onSearch={(search) => update({ search })} placeholder="Search name, email or phone" onReset={reset}>
        <Select allowClear placeholder="Account type" style={{ width: 150 }} value={params.accountType} onChange={(accountType) => update({ accountType })} options={[{ value: 'B2C', label: 'B2C' }, { value: 'B2B', label: 'B2B' }]} />
        <Select allowClear placeholder="Status" style={{ width: 150 }} value={params.status} onChange={(status) => update({ status })} options={ACCOUNT_STATUSES} />
      </FilterBar>
      <DataTable<AppUser> rowKey="id" query={query} params={params} onParamsChange={update} columns={columns} onRow={(u) => ({ onDoubleClick: () => navigate(`/users/${u.id}`) })} emptyText="No users match" />
    </>
  );
}
