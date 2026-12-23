import { Button, Drawer, Typography } from 'antd';
import { useState } from 'react';
import { useAuth } from '../auth/AuthContext';
import { ActionButton } from '../components/ActionButton';
import { FormModal } from '../components/FormModal';
import { ResourceTable } from '../components/ResourceTable';
import { StatusTag } from '../components/StatusTag';
import { api } from '../lib/api';
import { employeeSchema } from '../lib/schemas';
import type { Company, Employee } from '../lib/types';

export function CompaniesPage() {
  const { can } = useAuth();
  const [selected, setSelected] = useState<Company | null>(null);
  const setStatus = (company: Company, status: Company['status']) => () =>
    api.send('patch', `/admin/companies/${company.id}/status`, { status });

  return (
    <>
      <ResourceTable<Company>
        title="Companies"
        path="/admin/companies"
        searchable
        columns={[
          { title: 'Name', dataIndex: 'name' },
          { title: 'Tax ID', dataIndex: 'taxId' },
          { title: 'Contact', render: (_, c) => `${c.contactName}, ${c.contactEmail}` },
          { title: 'Status', render: (_, c) => <StatusTag status={c.status} /> },
          {
            title: 'Join code',
            render: (_, c) =>
              c.status === 'ACTIVE' && <Typography.Text copyable>{c.joinCode}</Typography.Text>,
          },
          {
            title: 'Employees',
            render: (_, c) => (
              <Button size="small" onClick={() => setSelected(c)}>
                {c._count.employees} employees
              </Button>
            ),
          },
          {
            title: '',
            render: (_, c) =>
              can('companies:manage') &&
              (c.status === 'ACTIVE' ? (
                <ActionButton
                  label="Suspend"
                  danger
                  confirm="Suspend? New subscriptions of its employees will not be company-funded."
                  run={setStatus(c, 'SUSPENDED')}
                />
              ) : (
                <ActionButton
                  label="Approve"
                  confirm="Approve this company? Employees can then join with its code."
                  run={setStatus(c, 'ACTIVE')}
                />
              )),
          },
        ]}
      />
      {selected && <EmployeesDrawer company={selected} onClose={() => setSelected(null)} />}
    </>
  );
}

function EmployeesDrawer({ company, onClose }: { company: Company; onClose: () => void }) {
  const { can } = useAuth();
  const [editing, setEditing] = useState<Employee | null>(null);
  return (
    <Drawer open size="large" title={company.name} onClose={onClose}>
      <ResourceTable<Employee>
        title="Employees"
        path={`/admin/companies/${company.id}/employees`}
        columns={[
          { title: 'Name', dataIndex: ['user', 'fullName'] },
          { title: 'E-mail', dataIndex: ['user', 'email'] },
          { title: 'Status', render: (_, e) => <StatusTag status={e.status} /> },
          { title: 'Company pays', render: (_, e) => `${e.companyShareBps / 100}%` },
          {
            title: '',
            render: (_, e) =>
              can('companies:manage') && (
                <Button size="small" onClick={() => setEditing(e)}>
                  Edit
                </Button>
              ),
          },
        ]}
      />
      {editing && (
        <FormModal
          title={editing.user.fullName}
          schema={employeeSchema}
          defaults={{
            status: editing.status === 'PENDING' ? 'ACTIVE' : editing.status,
            fundingType: editing.fundingType,
            sharePercent: editing.fundingType === 'SHARED' ? editing.companyShareBps / 100 : null,
          }}
          fields={[
            {
              name: 'status',
              label: 'Membership',
              kind: 'select',
              options: [
                { value: 'ACTIVE', label: 'Approved' },
                { value: 'REJECTED', label: 'Rejected' },
                { value: 'REMOVED', label: 'Removed' },
              ],
            },
            {
              name: 'fundingType',
              label: 'Who pays',
              kind: 'select',
              options: [
                { value: 'SELF', label: 'Employee pays everything' },
                { value: 'COMPANY', label: 'Company pays everything' },
                { value: 'SHARED', label: 'Shared' },
              ],
            },
            {
              name: 'sharePercent',
              label: 'Company share in % (only for shared)',
              kind: 'number',
            },
          ]}
          submit={(values) => api.send('patch', `/admin/company-employees/${editing.id}`, values)}
          onClose={() => setEditing(null)}
        />
      )}
    </Drawer>
  );
}
