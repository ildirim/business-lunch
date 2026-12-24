import { zodResolver } from '@hookform/resolvers/zod';
import { Alert, Card, Checkbox, Col, Divider, Row, Typography } from 'antd';
import { useEffect, useState } from 'react';
import { useForm, useWatch } from 'react-hook-form';
import { type Branch, type LunchMenu, menusApi } from '../../api/catalog';
import { DateField, NumberField, SelectField, TextAreaField, TextField, TimeField, WeekdaysField } from '../../components/form/fields';
import { FormModal } from '../../components/FormModal';
import { ImageThumb } from '../../components/ImagePreview';
import { formatMoney } from '../../lib/format';
import { CURRENCIES, MENU_STATUSES } from '../../lib/options';
import { useApiMutation } from '../../lib/useApiMutation';
import { menuSchema, type MenuValues, toMenuBody } from './menuSchema';


/**
 * Create / edit a lunch menu. The customer-facing regular price and the platform's restaurant
 * payout are shown as separate, labelled sections; changing either on an existing menu requires an
 * explicit acknowledgement that only future redemptions are affected (past ones keep snapshots).
 */
export function MenuFormModal({ open, menu, branches, defaultBranchId, onClose }: { open: boolean; menu: (LunchMenu & { branchId: string }) | null; branches: Pick<Branch, 'id' | 'name'>[]; defaultBranchId?: string; onClose: () => void }) {
  const { control, handleSubmit, reset } = useForm<MenuValues>({ resolver: zodResolver(menuSchema) });
  const [acknowledged, setAcknowledged] = useState(false);
  const [regularPrice, payout, currency, imageUrl] = useWatch({ control, name: ['regularPrice', 'restaurantPayoutAmount', 'currency', 'imageUrl'] });

  const [wasOpen, setWasOpen] = useState(open);
  if (open !== wasOpen) {
    setWasOpen(open);
    if (open) setAcknowledged(false);
  }

  useEffect(() => {
    if (!open) return;
    reset({
      branchId: menu?.branchId ?? defaultBranchId ?? branches[0]?.id ?? '',
      name: menu?.name ?? '',
      description: menu?.description ?? '',
      imageUrl: menu?.imageUrl ?? '',
      regularPrice: menu ? Number(menu.regularPrice) : (undefined as unknown as number),
      restaurantPayoutAmount: menu ? Number(menu.restaurantPayoutAmount) : (undefined as unknown as number),
      currency: menu?.currency ?? 'USD',
      availableDays: menu?.availableDays ?? [1, 2, 3, 4, 5],
      startTime: menu?.startTime ?? '11:30',
      endTime: menu?.endTime ?? '15:00',
      status: menu?.status === 'ARCHIVED' ? 'INACTIVE' : (menu?.status ?? 'DRAFT'),
      validFrom: menu?.validFrom?.slice(0, 10) ?? null,
      validUntil: menu?.validUntil?.slice(0, 10) ?? null,
    });
  }, [open, menu, defaultBranchId, branches, reset]);

  const priceChanged = Boolean(menu) && (Number(menu?.regularPrice) !== regularPrice || Number(menu?.restaurantPayoutAmount) !== payout);
  const margin = typeof regularPrice === 'number' && typeof payout === 'number' ? regularPrice - payout : null;

  const mutation = useApiMutation({
    mutationFn: (v: MenuValues) => {
      const { branchId, body } = toMenuBody(v, menu ? 'edit' : 'create');
      return menu ? menusApi.update(menu.id, body) : menusApi.create(branchId, body);
    },
    success: menu ? 'Menu updated' : 'Menu created',
    invalidate: [['menus'], ['menu', menu?.id]],
    onSuccess: onClose,
  });

  const submit = handleSubmit((v) => {
    if (priceChanged && !acknowledged) return;
    mutation.mutate(v);
  });

  return (
    <FormModal open={open} width={860} title={menu ? `Edit ${menu.name}` : 'New lunch menu'} onCancel={onClose} onSubmit={() => void submit()} submitting={mutation.isPending} okDisabled={priceChanged && !acknowledged} okText={menu ? 'Save changes' : 'Create menu'}>
      <Row gutter={16}>
        <Col xs={24} md={12}><SelectField control={control} name="branchId" label="Branch" required disabled={Boolean(menu) || Boolean(defaultBranchId)} options={branches.map((b) => ({ value: b.id, label: b.name }))} /></Col>
        <Col xs={24} md={12}><TextField control={control} name="name" label="Menu name" required /></Col>
      </Row>
      <TextAreaField control={control} name="description" label="Description (shown to subscribers)" rows={2} />
      <Row gutter={16} align="middle">
        <Col flex="auto"><TextField control={control} name="imageUrl" label="Image URL" placeholder="https://…" /></Col>
        <Col><ImageThumb src={/^https:\/\//.test(imageUrl ?? '') ? imageUrl : null} size={56} /></Col>
      </Row>

      <Row gutter={16}>
        <Col xs={24} md={12}>
          <Card size="small" title="Customer-facing price" style={{ borderColor: '#91caff' }}>
            <NumberField control={control} name="regularPrice" label="Regular price" min={0} precision={2} step={0.5} required extra="What the lunch is worth to the subscriber. Shown in the apps." />
          </Card>
        </Col>
        <Col xs={24} md={12}>
          <Card size="small" title="Restaurant payout (internal)" style={{ borderColor: '#ffd591' }}>
            <NumberField control={control} name="restaurantPayoutAmount" label="Agreed payout per redeemed lunch" min={0} precision={2} step={0.5} required extra="Paid by the platform to the restaurant. Never shown to subscribers." />
          </Card>
        </Col>
        <Col xs={24} md={8} style={{ marginTop: 12 }}><SelectField control={control} name="currency" label="Currency" options={CURRENCIES} required disabled={Boolean(menu?._count?.plans)} extra={menu?._count?.plans ? 'Detach from plans to change' : undefined} /></Col>
        <Col xs={24} md={16} style={{ marginTop: 12 }}>
          {margin !== null && <Typography.Text type="secondary">Regular price minus payout: <strong>{formatMoney(margin, currency)}</strong></Typography.Text>}
        </Col>
      </Row>
      {priceChanged && (
        <Alert
          type="warning"
          showIcon
          style={{ marginBottom: 16 }}
          title="Price or payout change"
          description={
            <>
              <div>Past redemptions keep the payout and price recorded when they happened; settlements are never recalculated. The new values apply to lunches redeemed from now on.</div>
              <Checkbox checked={acknowledged} onChange={(e) => setAcknowledged(e.target.checked)} style={{ marginTop: 8 }}>
                I understand this only affects future redemptions
              </Checkbox>
            </>
          }
        />
      )}

      <Divider titlePlacement="start" plain>Availability (branch local time)</Divider>
      <WeekdaysField control={control} name="availableDays" label="Served on" required />
      <Row gutter={16}>
        <Col xs={12} md={6}><TimeField control={control} name="startTime" label="From" required /></Col>
        <Col xs={12} md={6}><TimeField control={control} name="endTime" label="Until" required /></Col>
        <Col xs={12} md={6}><DateField control={control} name="validFrom" label="Valid from" /></Col>
        <Col xs={12} md={6}><DateField control={control} name="validUntil" label="Valid until" /></Col>
      </Row>
      {!menu && <SelectField control={control} name="status" label="Initial status" options={MENU_STATUSES} extra="Only active menus can be assigned to plans and redeemed." />}
    </FormModal>
  );
}
