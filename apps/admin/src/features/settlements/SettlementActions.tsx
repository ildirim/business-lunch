import { Button, Input, Modal, Popconfirm, Space, Typography } from 'antd';
import { useState } from 'react';
import { type Settlement, settlementsApi } from '../../api/operations';
import { useApiMutation } from '../../lib/useApiMutation';

/**
 * Workflow buttons for one settlement: PENDING → Approve / Cancel; APPROVED → Mark as paid / Cancel.
 * Buttons only appear for valid transitions and are disabled while a request is in flight, so an
 * action cannot be submitted twice; the API rejects invalid or concurrent transitions as well.
 */
export function SettlementActions({ settlement, size = 'small' }: { settlement: Settlement; size?: 'small' | 'middle' }) {
  const [payOpen, setPayOpen] = useState(false);
  const [reference, setReference] = useState('');
  const mutation = useApiMutation({
    mutationFn: (body: Parameters<typeof settlementsApi.setStatus>[1]) => settlementsApi.setStatus(settlement.id, body),
    success: (_, body) => ({ APPROVED: 'Settlement approved', PAID: 'Settlement marked as paid', CANCELLED: 'Settlement cancelled' })[body.status],
    invalidate: [['settlements'], ['settlement', settlement.id], ['reports'], ['redemptions']],
    onSuccess: () => setPayOpen(false),
  });
  const busy = mutation.isPending;

  if (settlement.status === 'PAID' || settlement.status === 'CANCELLED') return <Typography.Text type="secondary">—</Typography.Text>;
  return (
    <Space>
      {settlement.status === 'PENDING' && (
        <Popconfirm title="Approve this settlement?" description={`${settlement.redemptionCount} redemptions`} onConfirm={() => mutation.mutateAsync({ status: 'APPROVED' })} disabled={busy}>
          <Button size={size} type="primary" disabled={busy}>Approve</Button>
        </Popconfirm>
      )}
      {settlement.status === 'APPROVED' && (
        <Button size={size} type="primary" disabled={busy} onClick={() => { setReference(''); setPayOpen(true); }}>Mark as paid</Button>
      )}
      <Popconfirm title="Cancel this settlement?" description="Its redemptions become available for a new settlement." okButtonProps={{ danger: true }} onConfirm={() => mutation.mutateAsync({ status: 'CANCELLED' })} disabled={busy}>
        <Button size={size} danger disabled={busy}>Cancel</Button>
      </Popconfirm>
      <Modal
        open={payOpen}
        title="Mark settlement as paid"
        okText="Mark as paid"
        okButtonProps={{ disabled: reference.trim().length === 0 || busy }}
        confirmLoading={busy}
        onOk={() => mutation.mutate({ status: 'PAID', paymentReference: reference.trim() })}
        onCancel={() => setPayOpen(false)}
        destroyOnHidden
      >
        <Typography.Paragraph>Enter the bank transfer reference used to pay {settlement.restaurant.name}. This is final.</Typography.Paragraph>
        <Input placeholder="Payment reference" value={reference} onChange={(e) => setReference(e.target.value)} maxLength={255} aria-label="Payment reference" />
      </Modal>
    </Space>
  );
}
