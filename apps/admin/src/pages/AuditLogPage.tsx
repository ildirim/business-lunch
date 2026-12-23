import { Typography } from 'antd';
import { ResourceTable } from '../components/ResourceTable';
import { formatDateTime } from '../lib/dates';
import type { AuditLog } from '../lib/types';

const Id = ({ value }: { value: string | null }) =>
  value && (
    <Typography.Text code copyable={{ text: value }}>
      {value.slice(-8)}
    </Typography.Text>
  );

export const AuditLogPage = () => (
  <ResourceTable<AuditLog>
    title="Audit log"
    path="/admin/audit-logs"
    columns={[
      { title: 'Time', render: (_, a) => formatDateTime(a.createdAt) },
      { title: 'Action', dataIndex: 'action' },
      {
        title: 'Actor',
        render: (_, a) => (
          <>
            {a.actorType?.toLowerCase() ?? 'anonymous'} <Id value={a.actorId} />
          </>
        ),
      },
      {
        title: 'Entity',
        render: (_, a) => (
          <>
            {a.entityType} <Id value={a.entityId} />
          </>
        ),
      },
      {
        title: 'Details',
        render: (_, a) => (
          <Typography.Text type="secondary" ellipsis style={{ maxWidth: 420 }}>
            {a.metadata ? JSON.stringify(a.metadata) : ''}
          </Typography.Text>
        ),
      },
    ]}
  />
);
