import { zodResolver } from '@hookform/resolvers/zod';
import { useQuery } from '@tanstack/react-query';
import { Alert } from 'antd';
import { useEffect } from 'react';
import { useForm } from 'react-hook-form';
import { z } from 'zod';
import { type AdminUser, adminsApi, rolesApi } from '../../api/admin';
import { SelectField, TextField } from '../../components/form/fields';
import { FormModal } from '../../components/FormModal';
import { useApiMutation } from '../../lib/useApiMutation';

const PASSWORD = /^(?=.*[A-Za-z])(?=.*\d).{10,128}$/;
const schema = z.object({
  email: z.string().trim().email('Enter a valid email address'),
  fullName: z.string().trim().min(2, 'At least 2 characters').max(200),
  password: z.string().refine((v) => v === '' || PASSWORD.test(v), 'At least 10 characters with letters and digits'),
  roleIds: z.array(z.string()).min(1, 'Assign at least one role'),
  status: z.enum(['ACTIVE', 'SUSPENDED', 'DISABLED']),
});
type Values = z.infer<typeof schema>;

export function AdminFormModal({ open, admin, isSelf, onClose }: { open: boolean; admin: AdminUser | null; isSelf: boolean; onClose: () => void }) {
  const roles = useQuery({ queryKey: ['roles'], queryFn: rolesApi.list, enabled: open });
  const { control, handleSubmit, reset, setError } = useForm<Values>({ resolver: zodResolver(schema) });

  useEffect(() => {
    if (open) reset({ email: admin?.email ?? '', fullName: admin?.fullName ?? '', password: '', roleIds: admin?.roles.map((r) => r.id) ?? [], status: admin?.status ?? 'ACTIVE' });
  }, [open, admin, reset]);

  const mutation = useApiMutation({
    mutationFn: (values: Values) =>
      admin
        ? adminsApi.update(admin.id, { fullName: values.fullName, ...(isSelf ? {} : { roleIds: values.roleIds, status: values.status }), ...(values.password ? { password: values.password } : {}) })
        : adminsApi.create({ email: values.email, fullName: values.fullName, password: values.password, roleIds: values.roleIds }),
    success: admin ? 'Administrator updated' : 'Administrator created',
    invalidate: [['admins']],
    onSuccess: onClose,
  });

  const submit = handleSubmit((values) => {
    if (!admin && !values.password) {
      setError('password', { message: 'Password is required' });
      return;
    }
    mutation.mutate(values);
  });

  return (
    <FormModal open={open} title={admin ? `Edit ${admin.fullName}` : 'New administrator'} onCancel={onClose} onSubmit={() => void submit()} submitting={mutation.isPending}>
      <TextField control={control} name="email" label="Email" required disabled={Boolean(admin)} />
      <TextField control={control} name="fullName" label="Full name" required />
      <SelectField
        control={control}
        name="roleIds"
        label="Roles"
        mode="multiple"
        required
        disabled={isSelf}
        loading={roles.isPending}
        options={roles.data?.map((r) => ({ value: r.id, label: `${r.name} (${r.code})` }))}
        extra={isSelf ? 'You cannot change your own roles.' : undefined}
      />
      {admin && (
        <SelectField
          control={control}
          name="status"
          label="Status"
          disabled={isSelf}
          options={[
            { value: 'ACTIVE', label: 'Active' },
            { value: 'SUSPENDED', label: 'Suspended' },
            { value: 'DISABLED', label: 'Disabled' },
          ]}
        />
      )}
      <TextField control={control} name="password" label={admin ? 'New password' : 'Password'} type="password" autoComplete="new-password" required={!admin} extra={admin ? 'Leave empty to keep the current password. Setting one signs the administrator out everywhere.' : 'At least 10 characters with letters and digits.'} />
      {admin && !isSelf && <Alert type="info" showIcon title="Suspending or disabling signs the administrator out immediately." />}
    </FormModal>
  );
}
