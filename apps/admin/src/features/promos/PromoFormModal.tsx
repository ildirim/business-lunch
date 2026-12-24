import { zodResolver } from '@hookform/resolvers/zod';
import { useQuery } from '@tanstack/react-query';
import { Alert, Col, Row } from 'antd';
import { useEffect } from 'react';
import { useForm, useWatch } from 'react-hook-form';
import { plansApi, type PromoCode, promosApi } from '../../api/commerce';
import { DateField, NumberField, SelectField, SwitchField, TextAreaField, TextField } from '../../components/form/fields';
import { FormModal } from '../../components/FormModal';
import { CURRENCIES } from '../../lib/options';
import { useApiMutation } from '../../lib/useApiMutation';
import { promoSchema, type PromoValues, toPromoBody } from './promoSchema';


export function PromoFormModal({ open, promo, onClose }: { open: boolean; promo: PromoCode | null; onClose: () => void }) {
  const plans = useQuery({ queryKey: ['plans', 'options'], queryFn: () => plansApi.list({ pageSize: 100, sortBy: 'name', sortOrder: 'asc' }), enabled: open });
  const { control, handleSubmit, reset } = useForm<PromoValues>({ resolver: zodResolver(promoSchema) });
  const discountType = useWatch({ control, name: 'discountType' });

  useEffect(() => {
    if (!open) return;
    const now = new Date();
    reset({
      code: promo?.code ?? '',
      description: promo?.description ?? '',
      discountType: promo?.discountType ?? 'PERCENTAGE',
      discountValue: promo ? Number(promo.discountValue) : (undefined as unknown as number),
      currency: promo?.currency ?? null,
      minPurchaseAmount: promo?.minPurchaseAmount ? Number(promo.minPurchaseAmount) : null,
      maxTotalUsage: promo?.maxTotalUsage ?? null,
      perUserLimit: promo?.perUserLimit ?? 1,
      startsAt: promo?.startsAt ?? now.toISOString(),
      expiresAt: promo?.expiresAt ?? new Date(now.getTime() + 30 * 86_400_000).toISOString(),
      isActive: promo?.isActive ?? true,
      planIds: promo?.planIds ?? [],
    });
  }, [open, promo, reset]);

  const mutation = useApiMutation({
    mutationFn: (v: PromoValues) => (promo ? promosApi.update(promo.id, toPromoBody(v, 'edit')) : promosApi.create(toPromoBody(v, 'create'))),
    success: promo ? 'Promo code updated' : 'Promo code created',
    invalidate: [['promos'], ['promo', promo?.id]],
    onSuccess: onClose,
  });

  return (
    <FormModal open={open} width={760} title={promo ? `Edit ${promo.code}` : 'New promo code'} onCancel={onClose} onSubmit={() => void handleSubmit((v) => mutation.mutate(v))()} submitting={mutation.isPending}>
      <Row gutter={16}>
        <Col xs={24} md={12}><TextField control={control} name="code" label="Code" required disabled={Boolean(promo)} placeholder="WELCOME10" /></Col>
        <Col xs={24} md={12}><SwitchField control={control} name="isActive" label="Active" checkedLabel="On" uncheckedLabel="Off" /></Col>
      </Row>
      <TextAreaField control={control} name="description" label="Internal description" rows={2} />
      <Row gutter={16}>
        <Col xs={24} md={8}>
          <SelectField control={control} name="discountType" label="Discount type" options={[{ value: 'PERCENTAGE', label: 'Percentage' }, { value: 'FIXED_AMOUNT', label: 'Fixed amount' }]} />
        </Col>
        <Col xs={24} md={8}><NumberField control={control} name="discountValue" label={discountType === 'PERCENTAGE' ? 'Discount (%)' : 'Discount amount'} min={0} max={discountType === 'PERCENTAGE' ? 100 : undefined} precision={2} required /></Col>
        <Col xs={24} md={8}><SelectField control={control} name="currency" label="Currency" allowClear options={CURRENCIES} extra="Required for fixed discounts and minimum purchase" /></Col>
      </Row>
      <Row gutter={16}>
        <Col xs={24} md={12}><DateField control={control} name="startsAt" label="Starts" withTime allowClear={false} required /></Col>
        <Col xs={24} md={12}><DateField control={control} name="expiresAt" label="Expires" withTime allowClear={false} required /></Col>
      </Row>
      <Row gutter={16}>
        <Col xs={24} md={8}><NumberField control={control} name="maxTotalUsage" label="Maximum total uses" min={1} precision={0} placeholder="Unlimited" extra={promo ? `${promo.usageCount} used so far` : 'Empty = unlimited'} /></Col>
        <Col xs={24} md={8}><NumberField control={control} name="perUserLimit" label="Uses per user" min={1} max={1000} precision={0} required /></Col>
        <Col xs={24} md={8}><NumberField control={control} name="minPurchaseAmount" label="Minimum purchase" min={0} precision={2} placeholder="None" /></Col>
      </Row>
      <SelectField control={control} name="planIds" label="Applicable plans" mode="multiple" showSearch loading={plans.isPending} options={plans.data?.items.map((p) => ({ value: p.id, label: `${p.name} (${p.currency})` }))} placeholder="All plans" extra="Leave empty to allow every plan." />
      <Alert type="info" showIcon title="Codes are validated and reserved on the server at purchase; concurrent purchases can never exceed the usage limits." />
    </FormModal>
  );
}
