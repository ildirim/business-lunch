import { PlusOutlined } from '@ant-design/icons';
import { zodResolver } from '@hookform/resolvers/zod';
import { useQuery } from '@tanstack/react-query';
import { Button, Popconfirm, Select, Space, Tag } from 'antd';
import type { ColumnsType } from 'antd/es/table';
import { useEffect, useState } from 'react';
import { useForm } from 'react-hook-form';
import { type Branch, type Staff, staffApi } from '../../api/catalog';
import { useAuth } from '../../auth/AuthContext';
import { P } from '../../auth/permissions';
import { DataTable } from '../../components/DataTable';
import { staffSchema, type StaffValues, toStaffCreate } from './staffForm';
import { SelectField, TextField } from '../../components/form/fields';
import { FilterBar } from '../../components/FilterBar';
import { FormModal } from '../../components/FormModal';
import { StatusTag } from '../../components/StatusTag';
import { cleanBody, strongPassword } from '../../lib/forms';
import { formatDateTime } from '../../lib/format';
import { ACCOUNT_STATUSES, STAFF_ROLES } from '../../lib/options';
import { useApiMutation } from '../../lib/useApiMutation';
import { useListParams } from '../../lib/useListParams';

const schema = staffSchema;
type Values = StaffValues;

function StaffFormModal({ open, staff, branches, defaultBranchId, restaurantId, onClose }: { open: boolean; staff: Staff | null; branches: Pick<Branch, 'id' | 'name'>[]; defaultBranchId?: string; restaurantId: string; onClose: () => void }) {
  const { control, handleSubmit, reset, setError } = useForm<Values>({ resolver: zodResolver(schema) });
  useEffect(() => {
    if (open)
      reset({
        fullName: staff?.fullName ?? '',
        phone: staff?.phone ?? '',
        email: staff?.email ?? '',
        role: staff?.role ?? 'CASHIER',
        status: staff?.status ?? 'ACTIVE',
        branchIds: staff?.branches.map((b) => b.id) ?? (defaultBranchId ? [defaultBranchId] : []),
        password: '',
      });
  }, [open, staff, defaultBranchId, reset]);

  const mutation = useApiMutation({
    mutationFn: (v: Values) => {
      if (staff) {
        return staffApi.update(staff.id, { ...cleanBody({ fullName: v.fullName, phone: v.phone, email: v.email }, 'edit'), role: v.role, status: v.status, branchIds: v.branchIds, ...(v.password ? { password: v.password } : {}) } as Parameters<typeof staffApi.update>[1]);
      }
      const { branchId, body } = toStaffCreate(v);
      return staffApi.create(branchId, body);
    },
    success: staff ? 'Staff member updated' : 'Staff member created',
    invalidate: [['staff', restaurantId]],
    onSuccess: onClose,
  });

  const submit = handleSubmit((v) => {
    if (!staff && !strongPassword().safeParse(v.password).success) {
      setError('password', { message: 'At least 10 characters with letters and digits' });
      return;
    }
    if (staff && v.password && !strongPassword().safeParse(v.password).success) {
      setError('password', { message: 'At least 10 characters with letters and digits' });
      return;
    }
    mutation.mutate(v);
  });

  return (
    <FormModal open={open} title={staff ? `Edit ${staff.fullName}` : 'New staff member'} onCancel={onClose} onSubmit={() => void submit()} submitting={mutation.isPending}>
      <TextField control={control} name="fullName" label="Full name" required />
      <Space.Compact block style={{ gap: 16 }}>
        <div style={{ flex: 1 }}><TextField control={control} name="phone" label="Phone (sign-in)" placeholder="+994501234567" required /></div>
        <div style={{ flex: 1 }}><TextField control={control} name="email" label="Email (optional sign-in)" /></div>
      </Space.Compact>
      <SelectField control={control} name="role" label="Role" options={STAFF_ROLES} extra="Owners and managers see statistics; cashiers scan and redeem." />
      <SelectField control={control} name="branchIds" label="Branches this person may operate" mode="multiple" required options={branches.map((b) => ({ value: b.id, label: b.name }))} />
      {staff && <SelectField control={control} name="status" label="Status" options={ACCOUNT_STATUSES} />}
      <TextField control={control} name="password" label={staff ? 'New password' : 'Initial password'} type="password" autoComplete="new-password" required={!staff} extra={staff ? 'Leave empty to keep the current password. Changing it signs the person out.' : 'At least 10 characters with letters and digits.'} />
    </FormModal>
  );
}

/** Restaurant staff table with create/edit/delete, optionally limited to one branch. */
export function StaffSection({ restaurantId, branches, branchId }: { restaurantId: string; branches: Pick<Branch, 'id' | 'name'>[]; branchId?: string }) {
  const { can } = useAuth();
  const { params, update, reset } = useListParams({ sortBy: 'createdAt' }, 'staff');
  const effective = { ...params, ...(branchId ? { branchId } : {}) };
  const query = useQuery({ queryKey: ['staff', restaurantId, effective], queryFn: () => staffApi.list(restaurantId, effective) });
  const [editing, setEditing] = useState<Staff | null | undefined>(undefined);
  const remove = useApiMutation({ mutationFn: (id: string) => staffApi.remove(id), success: 'Staff member removed', invalidate: [['staff', restaurantId]] });
  const canWrite = can(P.STAFF_WRITE);

  const columns: ColumnsType<Staff> = [
    { title: 'Name', key: 'fullName', sorter: true, render: (_, s) => <><strong>{s.fullName}</strong><br /><span style={{ color: '#888' }}>{s.phone}{s.email ? ` · ${s.email}` : ''}</span></> },
    { title: 'Role', key: 'role', render: (_, s) => <Tag color={s.role === 'CASHIER' ? 'default' : 'blue'}>{s.role}</Tag> },
    { title: 'Branches', key: 'branches', render: (_, s) => s.branches.map((b) => <Tag key={b.id}>{b.name}</Tag>) },
    { title: 'Status', key: 'status', render: (_, s) => <StatusTag status={s.status} /> },
    { title: 'Last sign-in', key: 'lastLoginAt', sorter: true, render: (_, s) => formatDateTime(s.lastLoginAt) },
    ...(canWrite
      ? [{
          title: 'Actions',
          key: 'actions',
          render: (_: unknown, s: Staff) => (
            <Space>
              <Button size="small" onClick={() => setEditing(s)}>Edit</Button>
              <Popconfirm title="Remove this staff member?" description="They are signed out and can no longer redeem lunches." okButtonProps={{ danger: true }} onConfirm={() => remove.mutateAsync(s.id)}>
                <Button size="small" danger>Remove</Button>
              </Popconfirm>
            </Space>
          ),
        }]
      : []),
  ];

  return (
    <>
      <FilterBar search={params.search as string | undefined} onSearch={(search) => update({ search })} placeholder="Search name, phone, email" onReset={reset}>
        <Select allowClear placeholder="Role" style={{ width: 150 }} value={params.role} onChange={(role) => update({ role })} options={STAFF_ROLES} />
        {!branchId && <Select allowClear placeholder="Branch" style={{ width: 200 }} value={params.branchId} onChange={(v) => update({ branchId: v })} options={branches.map((b) => ({ value: b.id, label: b.name }))} />}
        {canWrite && <Button type="primary" icon={<PlusOutlined />} onClick={() => setEditing(null)} disabled={branches.length === 0}>Add staff</Button>}
      </FilterBar>
      <DataTable<Staff> rowKey="id" query={query} params={params} onParamsChange={update} columns={columns} emptyText={branches.length === 0 ? 'Create a branch before adding staff' : 'No staff yet'} />
      <StaffFormModal open={editing !== undefined} staff={editing ?? null} branches={branches} defaultBranchId={branchId} restaurantId={restaurantId} onClose={() => setEditing(undefined)} />
    </>
  );
}
