import { PlusOutlined } from '@ant-design/icons';
import { useQuery } from '@tanstack/react-query';
import { Button, Select, Typography } from 'antd';
import type { ColumnsType } from 'antd/es/table';
import { useState } from 'react';
import { Link, useNavigate } from 'react-router';
import { type Company, companiesApi } from '../../api/people';
import { Can } from '../../auth/Can';
import { P } from '../../auth/permissions';
import { DataTable } from '../../components/DataTable';
import { FilterBar } from '../../components/FilterBar';
import { PageHeader } from '../../components/PageHeader';
import { StatusTag } from '../../components/StatusTag';
import { ALLOCATION_LABELS, formatDate } from '../../lib/format';
import { COMPANY_STATUSES } from '../../lib/options';
import { useListParams } from '../../lib/useListParams';
import { CompanyFormModal } from './CompanyFormModal';

export function CompaniesPage() {
  const navigate = useNavigate();
  const { params, update, reset } = useListParams({ sortBy: 'createdAt' });
  const query = useQuery({ queryKey: ['companies', params], queryFn: () => companiesApi.list(params) });
  const [creating, setCreating] = useState(false);

  const columns: ColumnsType<Company> = [
    { title: 'Company', key: 'displayName', sorter: true, render: (_, c) => <Link to={`/companies/${c.id}`}><Typography.Text strong>{c.displayName}</Typography.Text><br /><Typography.Text type="secondary" style={{ fontSize: 12 }}>{c.legalName}</Typography.Text></Link> },
    { title: 'Tax ID', key: 'taxId', render: (_, c) => c.taxId },
    { title: 'Contact', key: 'contact', render: (_, c) => c.contactEmail },
    { title: 'Default allocation', key: 'alloc', render: (_, c) => ALLOCATION_LABELS[c.defaultAllocationType] },
    { title: 'Active employees', key: 'employees', align: 'right', render: (_, c) => c._count?.employees ?? 0 },
    { title: 'Status', key: 'status', render: (_, c) => <StatusTag status={c.status} /> },
    { title: 'Created', key: 'createdAt', sorter: true, render: (_, c) => formatDate(c.createdAt) },
  ];

  return (
    <>
      <PageHeader
        title="Companies"
        subtitle="Corporate customers, their employees and payment allocation"
        breadcrumbs={[{ title: 'Companies' }]}
        extra={<Can all={P.COMPANIES_WRITE}><Button type="primary" icon={<PlusOutlined />} onClick={() => setCreating(true)}>New company</Button></Can>}
      />
      <FilterBar search={params.search as string | undefined} onSearch={(search) => update({ search })} placeholder="Search name or tax ID" onReset={reset}>
        <Select allowClear placeholder="Status" style={{ width: 200 }} value={params.status} onChange={(status) => update({ status })} options={COMPANY_STATUSES} />
      </FilterBar>
      <DataTable<Company> rowKey="id" query={query} params={params} onParamsChange={update} columns={columns} onRow={(c) => ({ onDoubleClick: () => navigate(`/companies/${c.id}`) })} emptyText="No companies yet" />
      <CompanyFormModal open={creating} company={null} onClose={() => setCreating(false)} onSaved={(c) => navigate(`/companies/${c.id}`)} />
    </>
  );
}
