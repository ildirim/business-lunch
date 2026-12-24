import { PlusOutlined } from '@ant-design/icons';
import { useQuery } from '@tanstack/react-query';
import { Button, Popconfirm, Progress, Select, Space, Tag, Typography } from 'antd';
import type { ColumnsType } from 'antd/es/table';
import { useState } from 'react';
import { Link } from 'react-router';
import { type PromoCode, promosApi } from '../../api/commerce';
import { useAuth } from '../../auth/AuthContext';
import { Can } from '../../auth/Can';
import { P } from '../../auth/permissions';
import { DataTable } from '../../components/DataTable';
import { FilterBar } from '../../components/FilterBar';
import { PageHeader } from '../../components/PageHeader';
import { formatDateTime, formatMoney } from '../../lib/format';
import { useApiMutation } from '../../lib/useApiMutation';
import { useListParams } from '../../lib/useListParams';
import { PromoActiveSwitch } from './PromoActiveSwitch';
import { PromoFormModal } from './PromoFormModal';
import { describeDiscount, promoState } from './promoUtils';

export function PromoCodesPage() {
  const { can } = useAuth();
  const { params, update, reset } = useListParams({ sortBy: 'createdAt' });
  const query = useQuery({ queryKey: ['promos', params], queryFn: () => promosApi.list(params) });
  const [editing, setEditing] = useState<PromoCode | null | undefined>(undefined);
  const remove = useApiMutation({ mutationFn: (id: string) => promosApi.remove(id), success: 'Promo code deleted', invalidate: [['promos']] });
  const canWrite = can(P.PROMO_CODES_WRITE);

  const columns: ColumnsType<PromoCode> = [
    { title: 'Code', key: 'code', sorter: true, render: (_, p) => <Link to={`/promo-codes/${p.id}`}><Typography.Text strong style={{ fontFamily: 'monospace' }}>{p.code}</Typography.Text></Link> },
    { title: 'Discount', key: 'discount', render: (_, p) => describeDiscount(p) },
    { title: 'Valid', key: 'expiresAt', sorter: true, render: (_, p) => <span style={{ fontSize: 13 }}>{formatDateTime(p.startsAt)}<br />→ {formatDateTime(p.expiresAt)}</span> },
    {
      title: 'Usage',
      key: 'usageCount',
      sorter: true,
      render: (_, p) =>
        p.maxTotalUsage ? (
          <div style={{ minWidth: 120 }}><Progress size="small" percent={Math.round((p.usageCount / p.maxTotalUsage) * 100)} format={() => `${p.usageCount}/${p.maxTotalUsage}`} /></div>
        ) : (
          `${p.usageCount} / ∞`
        ),
    },
    { title: 'Per user', key: 'perUserLimit', align: 'right', render: (_, p) => p.perUserLimit },
    { title: 'Min. purchase', key: 'min', render: (_, p) => (p.minPurchaseAmount ? formatMoney(p.minPurchaseAmount, p.currency) : '—') },
    { title: 'Plans', key: 'plans', render: (_, p) => (p.planIds.length === 0 ? 'All' : `${p.planIds.length} plan${p.planIds.length === 1 ? '' : 's'}`) },
    { title: 'State', key: 'state', render: (_, p) => { const s = promoState(p); return <Tag color={s.color}>{s.label}</Tag>; } },
    ...(canWrite
      ? [{
          title: 'Active',
          key: 'isActive',
          render: (_: unknown, p: PromoCode) => <PromoActiveSwitch promo={p} />,
        },
        {
          title: 'Actions',
          key: 'actions',
          fixed: 'right' as const,
          render: (_: unknown, p: PromoCode) => (
            <Space>
              <Button size="small" onClick={() => setEditing(p)}>Edit</Button>
              <Popconfirm title="Delete this promo code?" description="It can no longer be used. Usage history is kept." okButtonProps={{ danger: true }} onConfirm={() => remove.mutateAsync(p.id)}>
                <Button size="small" danger>Delete</Button>
              </Popconfirm>
            </Space>
          ),
        }]
      : []),
  ];

  return (
    <>
      <PageHeader title="Promo codes" subtitle="Discounts applied at subscription purchase" breadcrumbs={[{ title: 'Promo codes' }]} extra={<Can all={P.PROMO_CODES_WRITE}><Button type="primary" icon={<PlusOutlined />} onClick={() => setEditing(null)}>New promo code</Button></Can>} />
      <FilterBar search={params.search as string | undefined} onSearch={(search) => update({ search })} placeholder="Search code or description" onReset={reset}>
        <Select allowClear placeholder="Active" style={{ width: 150 }} value={params.isActive} onChange={(isActive) => update({ isActive })} options={[{ value: 'true', label: 'Active' }, { value: 'false', label: 'Inactive' }]} />
      </FilterBar>
      <DataTable<PromoCode> rowKey="id" query={query} params={params} onParamsChange={update} columns={columns} emptyText="No promo codes" />
      <PromoFormModal open={editing !== undefined} promo={editing ?? null} onClose={() => setEditing(undefined)} />
    </>
  );
}
