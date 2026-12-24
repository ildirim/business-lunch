import { zodResolver } from '@hookform/resolvers/zod';
import { Alert, Button, Checkbox, Col, Form, InputNumber, Row, Space } from 'antd';
import { useEffect } from 'react';
import { Controller, type Control, useForm } from 'react-hook-form';
import { type Plan, plansApi } from '../../api/commerce';
import { NumberField, SelectField, TextAreaField, TextField } from '../../components/form/fields';
import { FormModal } from '../../components/FormModal';
import { CURRENCIES } from '../../lib/options';
import { useApiMutation } from '../../lib/useApiMutation';
import { planSchema, type PlanValues, toPlanBody } from './planSchema';


const DURATION_PRESETS = [1, 2, 3, 6, 12];

function LimitField({ control, name, label, max, extra }: { control: Control<PlanValues>; name: 'dailyLunchLimit' | 'monthlyLunchLimit' | 'totalLunchLimit'; label: string; max: number; extra: string }) {
  return (
    <Controller
      control={control}
      name={name}
      render={({ field, fieldState }) => (
        <Form.Item label={label} extra={extra} validateStatus={fieldState.error ? 'error' : undefined} help={fieldState.error?.message}>
          <Space.Compact block>
            <InputNumber aria-label={label} value={field.value} min={1} max={max} precision={0} disabled={field.value === null} onChange={(v) => field.onChange(v ?? 1)} style={{ width: '100%' }} placeholder="Unlimited" />
          </Space.Compact>
          <Checkbox checked={field.value === null} onChange={(e) => field.onChange(e.target.checked ? null : 1)} style={{ marginTop: 6 }}>
            Unlimited
          </Checkbox>
        </Form.Item>
      )}
    />
  );
}

export function PlanFormModal({ open, plan, onClose, onSaved }: { open: boolean; plan: Plan | null; onClose: () => void; onSaved?: (plan: Plan) => void }) {
  const { control, handleSubmit, reset, setValue } = useForm<PlanValues>({ resolver: zodResolver(planSchema) });
  useEffect(() => {
    if (open)
      reset({
        name: plan?.name ?? '',
        description: plan?.description ?? '',
        price: plan ? Number(plan.price) : (undefined as unknown as number),
        currency: plan?.currency ?? 'USD',
        durationMonths: plan?.durationMonths ?? 1,
        dailyLunchLimit: plan ? plan.dailyLunchLimit : 1,
        monthlyLunchLimit: plan ? plan.monthlyLunchLimit : null,
        totalLunchLimit: plan ? plan.totalLunchLimit : null,
      });
  }, [open, plan, reset]);

  const mutation = useApiMutation({
    mutationFn: (v: PlanValues) => {
      const body = toPlanBody(v, plan ? 'edit' : 'create');
      return plan ? plansApi.update(plan.id, body) : plansApi.create(body);
    },
    success: plan ? 'Plan updated' : 'Plan created. Assign menus, then activate it.',
    invalidate: [['plans'], ['plan', plan?.id]],
    onSuccess: (saved) => {
      onSaved?.(saved);
      onClose();
    },
  });

  return (
    <FormModal open={open} width={720} title={plan ? `Edit ${plan.name}` : 'New subscription plan'} onCancel={onClose} onSubmit={() => void handleSubmit((v) => mutation.mutate(v))()} submitting={mutation.isPending}>
      <TextField control={control} name="name" label="Plan name" required />
      <TextAreaField control={control} name="description" label="Description (shown to subscribers)" rows={2} />
      <Row gutter={16}>
        <Col xs={24} md={8}><NumberField control={control} name="price" label="Price" min={0} precision={2} step={1} required /></Col>
        <Col xs={24} md={6}><SelectField control={control} name="currency" label="Currency" options={CURRENCIES} disabled={Boolean(plan?._count?.menus)} extra={plan?._count?.menus ? 'Detach menus to change' : undefined} /></Col>
        <Col xs={24} md={10}>
          <NumberField control={control} name="durationMonths" label="Duration (months)" min={1} max={120} precision={0} required extra="Any whole number of calendar months." />
          <Space size={4} wrap style={{ marginTop: -16, marginBottom: 16 }}>
            {DURATION_PRESETS.map((m) => (
              <Button key={m} size="small" onClick={() => setValue('durationMonths', m, { shouldValidate: true, shouldDirty: true })}>{m} mo</Button>
            ))}
          </Space>
        </Col>
      </Row>
      <Row gutter={16}>
        <Col xs={24} md={8}><LimitField control={control} name="dailyLunchLimit" label="Daily lunch limit" max={10} extra="Per branch-local day" /></Col>
        <Col xs={24} md={8}><LimitField control={control} name="monthlyLunchLimit" label="Monthly lunch limit" max={1000} extra="Per subscription month" /></Col>
        <Col xs={24} md={8}><LimitField control={control} name="totalLunchLimit" label="Total lunch limit" max={100000} extra="Whole subscription" /></Col>
      </Row>
      {plan && <Alert type="info" showIcon title="Changes apply to new purchases only. Existing subscriptions keep the price, duration and limits they were bought with." />}
    </FormModal>
  );
}
