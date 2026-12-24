import { PlusOutlined } from '@ant-design/icons';
import { useQuery } from '@tanstack/react-query';
import { Button, Popconfirm, Select, Space, Tag, Typography } from 'antd';
import type { ColumnsType } from 'antd/es/table';
import { useState } from 'react';
import { type AdminUser, adminsApi, rolesApi } from '../../api/admin';
import { useAuth } from '../../auth/AuthContext';
import { Can } from '../../auth/Can';
import { P } from '../../auth/permissions';
import { DataTable } from '../../components/DataTable';
import { FilterBar } from '../../components/FilterBar';
import { PageHeader } from '../../components/PageHeader';
import { StatusTag } from '../../components/StatusTag';
import { formatDate, formatDateTime } from '../../lib/format';
import { useApiMutation } from '../../lib/useApiMutation';
import { useListParams } from '../../lib/useListParams';
import { AdminFormModal } from './AdminFormModal';

export function AdminsPage() {
  const { admin: me, can } = useAuth();
  const { params, update, reset } = useListParams({ sortBy: 'createdAt' });
  const query = useQuery({ queryKey: ['admins', params], queryFn: () => adminsApi.list(params) });
  const roles = useQuery({ queryKey: ['roles'], queryFn: rolesApi.list });
  const [editing, setEditing] = useState<AdminUser | null | undefined>(undefined);

  const setStatus = useApiMutation({
    mutationFn: ({ id, status }: { id: string; status: AdminUser['status'] }) => adminsApi.update(id, { status }),
    success: (_, v) => (v.status === 'ACTIVE' ? 'Administrator activated' : 'Administrator deactivated'),
    invalidate: [['admins']],
  });
  const remove = useApiMutation({ mutationFn: (id: string) => adminsApi.remove(id), success: 'Administrator deleted', invalidate: [['admins']] });
  const canWrite = can(P.ADMIN_USERS_WRITE);

  const columns: ColumnsType<AdminUser> = [
    {
      title: 'Administrator',
      key: 'fullName',
      sorter: true,
      render: (_, a) => (
        <div>
          <Typography.Text strong>{a.fullName}</Typography.Text> {a.id === me?.id && <Tag>You</Tag>}
          <br />
          <Typography.Text type="secondary">{a.email}</Typography.Text>
        </div>
      ),
    },
    { title: 'Roles', key: 'roles', render: (_, a) => a.roles.map((r) => <Tag key={r.id} color={r.code === 'SUPER_ADMIN' ? 'gold' : 'blue'}>{r.code}</Tag>) },
    { title: 'Status', key: 'status', render: (_, a) => <StatusTag status={a.status} /> },
    { title: 'Last sign-in', key: 'lastLoginAt', sorter: true, render: (_, a) => formatDateTime(a.lastLoginAt) },
    { title: 'Created', key: 'createdAt', sorter: true, render: (_, a) => formatDate(a.createdAt) },
    ...(canWrite
      ? [
          {
            title: 'Actions',
            key: 'actions',
            fixed: 'right' as const,
            render: (_: unknown, a: AdminUser) => {
              const self = a.id === me?.id;
              const active = a.status === 'ACTIVE';
              return (
                <Space>
                  <Button size="small" onClick={() => setEditing(a)}>Edit</Button>
                  <Popconfirm
                    title={active ? 'Deactivate this administrator?' : 'Activate this administrator?'}
                    description={active ? 'They are signed out immediately.' : undefined}
                    onConfirm={() => setStatus.mutateAsync({ id: a.id, status: active ? 'DISABLED' : 'ACTIVE' })}
                    disabled={self}
                  >
                    <Button size="small" disabled={self}>{active ? 'Deactivate' : 'Activate'}</Button>
                  </Popconfirm>
                  <Popconfirm title="Delete this administrator?" description="The account is disabled and hidden; audit history keeps it." okButtonProps={{ danger: true }} onConfirm={() => remove.mutateAsync(a.id)} disabled={self}>
                    <Button size="small" danger disabled={self}>Delete</Button>
                  </Popconfirm>
                </Space>
              );
            },
          },
        ]
      : []),
  ];

  return (
    <>
      <PageHeader
        title="Administrators"
        subtitle="Platform staff with access to this dashboard"
        breadcrumbs={[{ title: 'Administrators' }]}
        extra={
          <Can all={P.ADMIN_USERS_WRITE}>
            <Button type="primary" icon={<PlusOutlined />} onClick={() => setEditing(null)}>New administrator</Button>
          </Can>
        }
      />
      <FilterBar search={params.search as string | undefined} onSearch={(search) => update({ search })} placeholder="Search name or email" onReset={reset}>
        <Select allowClear placeholder="Status" style={{ width: 160 }} value={params.status} onChange={(status) => update({ status })} options={['ACTIVE', 'SUSPENDED', 'DISABLED'].map((s) => ({ value: s, label: s.charAt(0) + s.slice(1).toLowerCase() }))} />
        <Select allowClear placeholder="Role" style={{ width: 220 }} value={params.roleId} onChange={(roleId) => update({ roleId })} options={roles.data?.map((r) => ({ value: r.id, label: r.name }))} loading={roles.isPending} />
      </FilterBar>
      <DataTable<AdminUser> rowKey="id" query={query} params={params} onParamsChange={update} columns={columns} emptyText="No administrators match" />
      <AdminFormModal open={editing !== undefined} admin={editing ?? null} isSelf={editing?.id === me?.id} onClose={() => setEditing(undefined)} />
    </>
  );
}
