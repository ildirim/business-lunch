import { LockOutlined, PlusOutlined } from '@ant-design/icons';
import { zodResolver } from '@hookform/resolvers/zod';
import { useQuery } from '@tanstack/react-query';
import { Alert, Button, Card, Checkbox, Col, Collapse, Form, Row, Space, Table, Tag, Tooltip, Typography } from 'antd';
import { useEffect, useMemo, useState } from 'react';
import { useController, useForm } from 'react-hook-form';
import { z } from 'zod';
import { type PermissionDef, type Role, rolesApi } from '../../api/admin';
import { Can } from '../../auth/Can';
import { P } from '../../auth/permissions';
import { TextAreaField, TextField } from '../../components/form/fields';
import { FormModal } from '../../components/FormModal';
import { PageHeader } from '../../components/PageHeader';
import { QueryState } from '../../components/QueryState';
import { humanize } from '../../lib/humanize';
import { useApiMutation } from '../../lib/useApiMutation';
import { groupPermissions } from './groupPermissions';


const schema = z.object({
  code: z.string().trim().regex(/^[A-Z][A-Z0-9_]{2,63}$/, 'UPPER_SNAKE_CASE, 3–64 characters'),
  name: z.string().trim().min(2).max(120),
  description: z.string().trim().max(500),
  permissions: z.array(z.string()),
});
type Values = z.infer<typeof schema>;

function RoleFormModal({ open, role, permissions, onClose }: { open: boolean; role: Role | null; permissions: PermissionDef[]; onClose: () => void }) {
  const { control, handleSubmit, reset } = useForm<Values>({ resolver: zodResolver(schema) });
  const { field } = useController({ control, name: 'permissions' });
  useEffect(() => {
    if (open) reset({ code: role?.code ?? '', name: role?.name ?? '', description: role?.description ?? '', permissions: role?.permissions ?? [] });
  }, [open, role, reset]);
  const locked = role?.isSystem ?? false;
  const mutation = useApiMutation({
    mutationFn: (v: Values) =>
      role
        ? rolesApi.update(role.id, { name: v.name, description: v.description, ...(locked ? {} : { permissions: v.permissions }) })
        : rolesApi.create({ code: v.code, name: v.name, description: v.description || undefined, permissions: v.permissions }),
    success: role ? 'Role updated' : 'Role created',
    invalidate: [['roles']],
    onSuccess: onClose,
  });
  const selected = (field.value as string[] | undefined) ?? [];

  return (
    <FormModal open={open} width={760} title={role ? `Edit role ${role.code}` : 'New role'} onCancel={onClose} onSubmit={() => void handleSubmit((v) => mutation.mutate(v))()} submitting={mutation.isPending}>
      <Row gutter={16}>
        <Col span={12}><TextField control={control} name="code" label="Code" required disabled={Boolean(role)} /></Col>
        <Col span={12}><TextField control={control} name="name" label="Name" required /></Col>
      </Row>
      <TextAreaField control={control} name="description" label="Description" rows={2} />
      {locked && <Alert type="info" showIcon icon={<LockOutlined />} title="System role permissions are managed by the platform and cannot be changed." style={{ marginBottom: 12 }} />}
      <Form.Item label={`Permissions (${selected.length})`}>
        <Row gutter={[12, 12]}>
          {groupPermissions(permissions).map(([resource, codes]) => (
            <Col xs={24} sm={12} key={resource}>
              <Card size="small" title={humanize(resource.replaceAll('-', '_'))}>
                <Checkbox.Group
                  disabled={locked}
                  value={selected.filter((c) => codes.includes(c))}
                  onChange={(values) => field.onChange([...selected.filter((c) => !codes.includes(c)), ...(values as string[])])}
                  options={codes.map((c) => ({ value: c, label: c.split(':')[1] }))}
                />
              </Card>
            </Col>
          ))}
        </Row>
      </Form.Item>
    </FormModal>
  );
}

export function RolesPage() {
  const roles = useQuery({ queryKey: ['roles'], queryFn: rolesApi.list });
  const permissions = useQuery({ queryKey: ['permissions'], queryFn: rolesApi.permissions });
  const [editing, setEditing] = useState<Role | null | undefined>(undefined);
  const allCodes = useMemo(() => permissions.data?.map((p) => p.code) ?? [], [permissions.data]);

  return (
    <>
      <PageHeader
        title="Roles & permissions"
        subtitle="System roles: SUPER_ADMIN, ADMIN, RESTAURANT_MANAGER, SUPPORT. Create custom roles from the permission catalogue."
        breadcrumbs={[{ title: 'Roles & permissions' }]}
        extra={<Can all={P.ROLES_WRITE}><Button type="primary" icon={<PlusOutlined />} onClick={() => setEditing(null)} disabled={!permissions.data}>New role</Button></Can>}
      />
      <QueryState query={roles}>
        {(data) => (
          <Card>
            <Table<Role>
              rowKey="id"
              dataSource={data}
              pagination={false}
              scroll={{ x: 'max-content' }}
              columns={[
                { title: 'Role', render: (_, r) => <Space><Typography.Text strong>{r.name}</Typography.Text><Tag>{r.code}</Tag>{r.isSystem && <Tooltip title="Managed by the platform"><Tag icon={<LockOutlined />} color="gold">System</Tag></Tooltip>}</Space> },
                { title: 'Description', dataIndex: 'description', render: (v: string | null) => v ?? '—' },
                { title: 'Administrators', dataIndex: 'adminCount', align: 'right' },
                {
                  title: 'Permissions',
                  render: (_, r) => (
                    <Collapse
                      ghost
                      size="small"
                      items={[{ key: 'p', label: `${r.permissions.length} of ${allCodes.length}`, children: <Space wrap size={4}>{r.permissions.map((p) => <Tag key={p}>{p}</Tag>)}</Space> }]}
                    />
                  ),
                },
                { title: 'Actions', render: (_, r) => <Can all={P.ROLES_WRITE}><Button size="small" onClick={() => setEditing(r)}>Edit</Button></Can> },
              ]}
            />
          </Card>
        )}
      </QueryState>
      <RoleFormModal open={editing !== undefined} role={editing ?? null} permissions={permissions.data ?? []} onClose={() => setEditing(undefined)} />
    </>
  );
}
