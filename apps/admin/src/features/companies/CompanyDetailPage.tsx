import { DeleteOutlined, EditOutlined, SafetyCertificateOutlined, UserAddOutlined } from '@ant-design/icons';
import { zodResolver } from '@hookform/resolvers/zod';
import { useQuery } from '@tanstack/react-query';
import { Alert, Button, Card, Col, Descriptions, Popconfirm, Row, Segmented, Select, Space, Tabs, Tag, Typography } from 'antd';
import type { ColumnsType } from 'antd/es/table';
import { useEffect, useState } from 'react';
import { useForm } from 'react-hook-form';
import { Link, useNavigate, useParams, useSearchParams } from 'react-router';
import { z } from 'zod';
import type { AllocationType } from '../../api/commerce';
import { type Company, companiesApi, type Employee } from '../../api/people';
import { useAuth } from '../../auth/AuthContext';
import { P } from '../../auth/permissions';
import { DataTable } from '../../components/DataTable';
import { NumberField, SelectField, SwitchField, TextAreaField, TextField } from '../../components/form/fields';
import { FilterBar } from '../../components/FilterBar';
import { FormModal } from '../../components/FormModal';
import { PageHeader } from '../../components/PageHeader';
import { QueryState } from '../../components/QueryState';
import { StatusTag } from '../../components/StatusTag';
import { cleanBody, optionalText } from '../../lib/forms';
import { ALLOCATION_LABELS, formatDate, formatDateTime } from '../../lib/format';
import { ALLOCATION_OPTIONS } from '../../lib/options';
import { useApiMutation } from '../../lib/useApiMutation';
import { useListParams } from '../../lib/useListParams';
import { SubscriptionsTable } from '../subscriptions/SubscriptionsTable';
import { CompanyFormModal } from './CompanyFormModal';

const billingSchema = z.object({
  billingEmail: z.string().trim().email('Enter a valid email address'),
  billingAddress: optionalText(500),
  paymentTermsDays: z.number().int().min(0).max(180),
  isActive: z.boolean(),
});
type BillingValues = z.infer<typeof billingSchema>;

function BillingCard({ company, canWrite }: { company: Company; canWrite: boolean }) {
  const account = company.billingAccount;
  const { control, handleSubmit, reset, formState } = useForm<BillingValues>({ resolver: zodResolver(billingSchema) });
  useEffect(() => {
    reset({ billingEmail: account?.billingEmail ?? company.contactEmail, billingAddress: account?.billingAddress ?? company.address ?? '', paymentTermsDays: account?.paymentTermsDays ?? 30, isActive: account?.isActive ?? true });
  }, [account, company, reset]);
  const mutation = useApiMutation({
    mutationFn: (v: BillingValues) => companiesApi.saveBilling(company.id, { ...cleanBody(v, 'edit'), paymentTermsDays: v.paymentTermsDays, isActive: v.isActive } as Parameters<typeof companiesApi.saveBilling>[1]),
    success: 'Billing account saved',
    invalidate: [['company', company.id]],
  });
  return (
    <Card title="Corporate billing account" extra={account && <Tag color="blue">{account.billingReference}</Tag>}>
      {!account && <Alert type="warning" showIcon style={{ marginBottom: 16 }} title="No billing account yet. Employees on 50/50 or company-paid allocation cannot subscribe until one exists." />}
      <form onSubmit={(e) => void handleSubmit((v) => mutation.mutate(v))(e)}>
        <div className="ant-form ant-form-vertical">
          <Row gutter={16}>
            <Col xs={24} md={12}><TextField control={control} name="billingEmail" label="Invoice email" required disabled={!canWrite} /></Col>
            <Col xs={12} md={6}><NumberField control={control} name="paymentTermsDays" label="Payment terms (days)" min={0} max={180} precision={0} disabled={!canWrite} /></Col>
            <Col xs={12} md={6}><SwitchField control={control} name="isActive" label="Active" disabled={!canWrite} /></Col>
          </Row>
          <TextAreaField control={control} name="billingAddress" label="Billing address" rows={2} disabled={!canWrite} />
          {canWrite && <Button type="primary" htmlType="submit" loading={mutation.isPending} disabled={!formState.isDirty && Boolean(account)}>{account ? 'Save billing account' : 'Create billing account'}</Button>}
          <Typography.Paragraph type="secondary" style={{ marginTop: 12, marginBottom: 0 }}>
            Company contributions are recorded against this account (status “Invoice pending”) for corporate invoicing.
          </Typography.Paragraph>
        </div>
      </form>
    </Card>
  );
}

const inviteSchema = z.object({
  email: z.string().trim().email('Enter a valid email address'),
  employeeNumber: optionalText(64),
  allocationType: z.enum(['USER_PAYS_100', 'SPLIT_50_50', 'COMPANY_PAYS_100']).nullable(),
});
type InviteValues = z.infer<typeof inviteSchema>;

function InviteModal({ open, company, onClose }: { open: boolean; company: Company; onClose: () => void }) {
  const { control, handleSubmit, reset } = useForm<InviteValues>({ resolver: zodResolver(inviteSchema) });
  useEffect(() => {
    if (open) reset({ email: '', employeeNumber: '', allocationType: null });
  }, [open, reset]);
  const mutation = useApiMutation({
    mutationFn: (v: InviteValues) => companiesApi.invite(company.id, { email: v.email, employeeNumber: v.employeeNumber || undefined, allocationType: v.allocationType ?? undefined }),
    success: (_, v) => `Invitation sent to ${v.email}`,
    invalidate: [['employees', company.id], ['company', company.id]],
    onSuccess: onClose,
  });
  return (
    <FormModal open={open} title="Invite employee" okText="Send invitation" onCancel={onClose} onSubmit={() => void handleSubmit((v) => mutation.mutate(v))()} submitting={mutation.isPending}>
      <Alert type="info" showIcon style={{ marginBottom: 16 }} title="A one-time code is emailed to this address. Only a user registering or signing in with the same email can join the company." />
      <TextField control={control} name="email" label="Work email" required />
      <TextField control={control} name="employeeNumber" label="Employee number" />
      <SelectField control={control} name="allocationType" label="Payment allocation" allowClear placeholder={`Company default (${ALLOCATION_LABELS[company.defaultAllocationType]})`} options={ALLOCATION_OPTIONS} />
    </FormModal>
  );
}

function EmployeesSection({ company, canWrite }: { company: Company; canWrite: boolean }) {
  const { params, update, reset } = useListParams({ sortBy: 'createdAt' }, 'employees');
  const query = useQuery({ queryKey: ['employees', company.id, params], queryFn: () => companiesApi.employees(company.id, params) });
  const [inviting, setInviting] = useState(false);
  const invalidate = [['employees', company.id], ['company', company.id]];
  const setAllocation = useApiMutation({ mutationFn: ({ id, allocationType }: { id: string; allocationType: AllocationType | null }) => companiesApi.updateEmployee(id, { allocationType }), success: 'Payment allocation updated', invalidate });
  const resend = useApiMutation({ mutationFn: (id: string) => companiesApi.resendInvitation(id), success: 'Invitation resent with a new code', invalidate });
  const remove = useApiMutation({ mutationFn: (id: string) => companiesApi.removeEmployee(id), success: 'Employee removed; the user continues as B2C', invalidate });

  const columns: ColumnsType<Employee> = [
    { title: 'Employee', key: 'invitedEmail', sorter: true, render: (_, e) => (e.user ? <><Link to={`/users/${e.user.id}`}>{e.user.fullName}</Link><br /><Typography.Text type="secondary" style={{ fontSize: 12 }}>{e.invitedEmail}</Typography.Text></> : e.invitedEmail) },
    { title: 'No.', key: 'employeeNumber', render: (_, e) => e.employeeNumber ?? '—' },
    { title: 'Membership', key: 'status', render: (_, e) => <StatusTag status={e.status} /> },
    {
      title: 'Payment allocation',
      key: 'allocation',
      render: (_, e) =>
        canWrite && e.status !== 'REMOVED' ? (
          <Select
            size="small"
            style={{ width: 240 }}
            value={e.allocationType ?? 'DEFAULT'}
            onChange={(v) => setAllocation.mutate({ id: e.id, allocationType: v === 'DEFAULT' ? null : (v as AllocationType) })}
            options={[{ value: 'DEFAULT', label: `Company default (${ALLOCATION_LABELS[company.defaultAllocationType]})` }, ...ALLOCATION_OPTIONS]}
            aria-label="Payment allocation"
          />
        ) : (
          e.allocationType ? ALLOCATION_LABELS[e.allocationType] : 'Company default'
        ),
    },
    { title: 'Invitation', key: 'invite', render: (_, e) => (e.status === 'INVITED' ? `Expires ${formatDateTime(e.invitationExpiresAt)}` : e.joinedAt ? `Joined ${formatDate(e.joinedAt)}` : '—') },
    ...(canWrite
      ? [{
          title: 'Actions',
          key: 'actions',
          render: (_: unknown, e: Employee) => (
            <Space>
              {e.status === 'INVITED' && <Button size="small" onClick={() => resend.mutate(e.id)} loading={resend.isPending && resend.variables === e.id}>Resend</Button>}
              {e.status !== 'REMOVED' && (
                <Popconfirm title={e.status === 'INVITED' ? 'Revoke this invitation?' : 'Remove this employee?'} description="Existing subscriptions keep their recorded split." okButtonProps={{ danger: true }} onConfirm={() => remove.mutateAsync(e.id)}>
                  <Button size="small" danger>{e.status === 'INVITED' ? 'Revoke' : 'Remove'}</Button>
                </Popconfirm>
              )}
            </Space>
          ),
        }]
      : []),
  ];

  return (
    <>
      <FilterBar search={params.search as string | undefined} onSearch={(search) => update({ search })} placeholder="Search email, name or number" onReset={reset}>
        <Segmented value={(params.status as string | undefined) ?? 'ALL'} onChange={(v) => update({ status: v === 'ALL' ? undefined : String(v) })} options={[{ value: 'ALL', label: 'All' }, { value: 'ACTIVE', label: 'Members' }, { value: 'INVITED', label: 'Invitations' }, { value: 'REMOVED', label: 'Removed' }]} />
        {canWrite && <Button type="primary" icon={<UserAddOutlined />} onClick={() => setInviting(true)} disabled={company.status !== 'ACTIVE'}>Invite employee</Button>}
      </FilterBar>
      {company.status !== 'ACTIVE' && <Alert type="warning" showIcon style={{ marginBottom: 16 }} title="Verify the company before inviting employees." />}
      <DataTable<Employee> rowKey="id" query={query} params={params} onParamsChange={update} columns={columns} emptyText="No employees or invitations" />
      <InviteModal open={inviting} company={company} onClose={() => setInviting(false)} />
    </>
  );
}

export function CompanyDetailPage() {
  const { id = '' } = useParams();
  const navigate = useNavigate();
  const { can } = useAuth();
  const [searchParams, setSearchParams] = useSearchParams();
  const tab = searchParams.get('tab') ?? 'overview';
  const query = useQuery({ queryKey: ['company', id], queryFn: () => companiesApi.get(id) });
  const [editing, setEditing] = useState(false);
  const verify = useApiMutation({ mutationFn: () => companiesApi.verify(id), success: 'Company verified', invalidate: [['company', id], ['companies']] });
  const remove = useApiMutation({ mutationFn: () => companiesApi.remove(id), success: 'Company deleted', invalidate: [['companies']], onSuccess: () => navigate('/companies') });
  const canWrite = can(P.COMPANIES_WRITE);

  return (
    <QueryState query={query} rows={8}>
      {(c) => (
        <>
          <PageHeader
            title={c.displayName}
            tags={<StatusTag status={c.status} />}
            subtitle={c.legalName}
            breadcrumbs={[{ title: 'Companies', to: '/companies' }, { title: c.displayName }]}
            extra={
              canWrite && (
                <>
                  {c.status !== 'ACTIVE' && c.status !== 'TERMINATED' && (
                    <Popconfirm title="Verify this company?" description="Verified companies can invite employees and fund subscriptions." onConfirm={() => verify.mutateAsync()}>
                      <Button type="primary" icon={<SafetyCertificateOutlined />}>Verify</Button>
                    </Popconfirm>
                  )}
                  <Button icon={<EditOutlined />} onClick={() => setEditing(true)}>Edit</Button>
                  <Popconfirm title="Delete this company?" description="It is terminated and hidden. History is kept." okButtonProps={{ danger: true }} onConfirm={() => remove.mutateAsync()}>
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
                    <Col xs={24} xl={12}>
                      <Card title="Company">
                        <Descriptions
                          column={1}
                          items={[
                            { label: 'Tax ID', children: c.taxId },
                            { label: 'Contact', children: [c.contactEmail, c.contactPhone].filter(Boolean).join(' · ') },
                            { label: 'Address', children: c.address ?? '—' },
                            { label: 'Default allocation', children: ALLOCATION_LABELS[c.defaultAllocationType] },
                            { label: 'Verified', children: c.verifiedAt ? formatDate(c.verifiedAt) : 'Not verified' },
                            { label: 'Active employees', children: c._count?.employees ?? 0 },
                            { label: 'Subscriptions', children: c._count?.subscriptions ?? 0 },
                          ]}
                        />
                      </Card>
                    </Col>
                    <Col xs={24} xl={12}>
                      <BillingCard company={c} canWrite={canWrite} />
                    </Col>
                  </Row>
                ),
              },
              { key: 'employees', label: 'Employees & invitations', children: <EmployeesSection company={c} canWrite={canWrite} /> },
              ...(can(P.SUBSCRIPTIONS_READ) ? [{ key: 'subscriptions', label: 'Subscriptions & contributions', children: <SubscriptionsTable scope={{ companyId: c.id }} showContributions /> }] : []),
            ]}
          />
          <CompanyFormModal open={editing} company={c} onClose={() => setEditing(false)} />
        </>
      )}
    </QueryState>
  );
}
