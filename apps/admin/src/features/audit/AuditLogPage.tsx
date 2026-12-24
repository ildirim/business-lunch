import { useQuery } from '@tanstack/react-query';
import { Button, DatePicker, Descriptions, Drawer, Input, Select, Space, Tag, Typography } from 'antd';
import type { ColumnsType } from 'antd/es/table';
import dayjs from 'dayjs';
import { useState } from 'react';
import { type ActorType, type AuditLogEntry, auditApi } from '../../api/admin';
import { DataTable } from '../../components/DataTable';
import { FilterBar } from '../../components/FilterBar';
import { PageHeader } from '../../components/PageHeader';
import { QueryState } from '../../components/QueryState';
import { formatDateTime } from '../../lib/format';
import { useListParams } from '../../lib/useListParams';

const ACTOR_TYPES: { value: ActorType; label: string }[] = [
  { value: 'ADMIN', label: 'Administrator' },
  { value: 'USER', label: 'Subscriber' },
  { value: 'RESTAURANT_STAFF', label: 'Restaurant staff' },
  { value: 'SYSTEM', label: 'System' },
];

/** Shortcuts to the events worth reviewing; "qr." etc. are prefixes the API understands. */
const AUDIT_PRESETS: { value: string; label: string }[] = [
  { value: 'qr.', label: 'QR fraud signals (forged, wrong branch, suspicious bursts)' },
  { value: 'geo.', label: 'Suspicious locations (mocked, impossible travel)' },
  { value: 'admin.', label: 'Administrator sign-ins and failures' },
  { value: 'staff.', label: 'Staff sign-ins and failures' },
  { value: 'redemption.', label: 'Redemptions and cancellations' },
  { value: 'settlement.', label: 'Settlements' },
  { value: 'payment.', label: 'Payments (incl. webhook amount mismatches)' },
  { value: 'branch.', label: 'Branch changes' },
];

const SECURITY_ACTIONS = /(failed|forged|wrong_branch|suspicious|mismatch|unknown_account)/;

function Json({ value }: { value: unknown }) {
  if (value === null || value === undefined) return <>—</>;
  // Rendered as text: audit data may contain user-supplied strings.
  return <pre style={{ margin: 0, whiteSpace: 'pre-wrap', wordBreak: 'break-word', fontSize: 12 }}>{JSON.stringify(value, null, 2)}</pre>;
}

function AuditDrawer({ id, onClose }: { id: string | null; onClose: () => void }) {
  const query = useQuery({ queryKey: ['audit-log', id], queryFn: () => auditApi.get(id!), enabled: Boolean(id) });
  return (
    <Drawer open={Boolean(id)} onClose={onClose} size="large" title="Audit entry">
      {id && (
        <QueryState query={query}>
          {(e) => (
            <Descriptions
              bordered
              size="small"
              column={1}
              items={[
                { label: 'When', children: formatDateTime(e.createdAt) },
                { label: 'Action', children: <Tag color={SECURITY_ACTIONS.test(e.action) ? 'red' : undefined}>{e.action}</Tag> },
                { label: 'Actor', children: `${e.actorType}${e.actorId ? ` · ${e.actorId}` : ''}` },
                { label: 'Entity', children: `${e.entityType}${e.entityId ? ` · ${e.entityId}` : ''}` },
                { label: 'Before', children: <Json value={e.before} /> },
                { label: 'After', children: <Json value={e.after} /> },
                { label: 'Details', children: <Json value={e.metadata} /> },
                { label: 'IP address', children: e.ipAddress ?? '—' },
                { label: 'User agent', children: <Typography.Text style={{ fontSize: 12 }}>{e.userAgent ?? '—'}</Typography.Text> },
                { label: 'Request ID', children: e.requestId ? <Typography.Text copyable style={{ fontFamily: 'monospace', fontSize: 12 }}>{e.requestId}</Typography.Text> : '—' },
              ]}
            />
          )}
        </QueryState>
      )}
    </Drawer>
  );
}

/** Read-only view of the append-only audit trail, including QR fraud signals. */
export function AuditLogPage() {
  const { params, update, reset } = useListParams({ sortBy: 'createdAt' });
  const query = useQuery({ queryKey: ['audit-logs', params], queryFn: () => auditApi.list(params) });
  const [open, setOpen] = useState<string | null>(null);

  const columns: ColumnsType<AuditLogEntry> = [
    { title: 'When', key: 'createdAt', render: (_, e) => formatDateTime(e.createdAt) },
    { title: 'Action', key: 'action', render: (_, e) => <Tag color={SECURITY_ACTIONS.test(e.action) ? 'red' : undefined}>{e.action}</Tag> },
    { title: 'Actor', key: 'actor', render: (_, e) => <Space size={4}><Tag>{e.actorType}</Tag><span style={{ fontFamily: 'monospace', fontSize: 12 }}>{e.actorId?.slice(0, 8) ?? ''}</span></Space> },
    { title: 'Entity', key: 'entity', render: (_, e) => `${e.entityType}${e.entityId ? ` · ${e.entityId.slice(0, 8)}` : ''}` },
    { title: 'IP', key: 'ip', render: (_, e) => e.ipAddress ?? '—' },
    { title: '', key: 'open', fixed: 'right', render: (_, e) => <Button size="small" onClick={() => setOpen(e.id)}>Details</Button> },
  ];

  return (
    <>
      <PageHeader title="Audit log" subtitle="Append-only record of sign-ins, changes, redemptions and fraud signals" breadcrumbs={[{ title: 'Audit log' }]} />
      <FilterBar onReset={reset}>
        <Select
          allowClear
          placeholder="Event group"
          style={{ width: 330 }}
          value={AUDIT_PRESETS.some((p) => p.value === params.action) ? (params.action as string) : undefined}
          onChange={(action) => update({ action })}
          options={AUDIT_PRESETS}
          aria-label="Event group"
        />
        <Input.Search allowClear placeholder="Exact action, e.g. qr.suspicious_scan_activity" style={{ width: 300 }} defaultValue={params.action as string | undefined} onSearch={(action) => update({ action: action.trim() || undefined })} />
        <Select allowClear placeholder="Actor type" style={{ width: 170 }} value={params.actorType} onChange={(actorType) => update({ actorType })} options={ACTOR_TYPES} />
        <Input.Search allowClear placeholder="Entity ID" style={{ width: 240 }} defaultValue={params.entityId as string | undefined} onSearch={(entityId) => update({ entityId: entityId.trim() || undefined })} />
        <DatePicker.RangePicker
          placeholder={['From', 'to']}
          value={params.from && params.to ? [dayjs(String(params.from)), dayjs(String(params.to)).subtract(1, 'day')] : null}
          onChange={(r) => update({ from: r?.[0]?.startOf('day').toISOString(), to: r?.[1]?.add(1, 'day').startOf('day').toISOString() })}
        />
      </FilterBar>
      <DataTable<AuditLogEntry> rowKey="id" query={query} params={params} onParamsChange={update} columns={columns} emptyText="No audit entries" />
      <AuditDrawer id={open} onClose={() => setOpen(null)} />
    </>
  );
}
