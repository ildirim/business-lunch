import { DeleteOutlined, PlusOutlined } from '@ant-design/icons';
import { zodResolver } from '@hookform/resolvers/zod';
import { Alert, Button, Col, Divider, Form, Row, Select, Space, TimePicker, Typography } from 'antd';
import dayjs from 'dayjs';
import { useEffect } from 'react';
import { Controller, useFieldArray, useForm, useWatch } from 'react-hook-form';
import { z } from 'zod';
import { type Branch, branchesApi } from '../../api/catalog';
import { NumberField, SelectField, SwitchField, TextField, TimeField } from '../../components/form/fields';
import { FormModal } from '../../components/FormModal';
import { MapPicker } from '../../components/MapPicker';
import { WEEKDAYS } from '../../lib/format';
import { BRANCH_STATUSES, TIME_ZONES } from '../../lib/options';
import { useApiMutation } from '../../lib/useApiMutation';
import { branchSchema, toBranchBody } from './branchForm';

const schema = branchSchema;
type Values = z.infer<typeof schema>;

const DEFAULT_HOURS = [1, 2, 3, 4, 5].map((day) => ({ day, open: '09:00', close: '22:00' }));
const browserZone = Intl.DateTimeFormat().resolvedOptions().timeZone;

export function BranchFormModal({ open, restaurantId, branch, onClose }: { open: boolean; restaurantId: string; branch: Branch | null; onClose: () => void }) {
  const { control, handleSubmit, reset, setValue, formState } = useForm<Values>({ resolver: zodResolver(schema) });
  const hours = useFieldArray({ control, name: 'openingHours' });
  const [latitude, longitude] = useWatch({ control, name: ['latitude', 'longitude'] });

  useEffect(() => {
    if (!open) return;
    reset({
      name: branch?.name ?? '',
      addressLine: branch?.addressLine ?? '',
      city: branch?.city ?? '',
      district: branch?.district ?? '',
      postalCode: branch?.postalCode ?? '',
      phone: branch?.phone ?? '',
      latitude: branch?.latitude as number,
      longitude: branch?.longitude as number,
      timezone: branch?.timezone ?? browserZone,
      openingHours: branch?.openingHours ?? DEFAULT_HOURS,
      isLunchAvailable: branch?.isLunchAvailable ?? true,
      lunchStartTime: branch?.lunchStartTime ?? '11:30',
      lunchEndTime: branch?.lunchEndTime ?? '15:00',
      status: branch?.status ?? 'ACTIVE',
    });
  }, [open, branch, reset]);

  const mutation = useApiMutation({
    mutationFn: (values: Values) => (branch ? branchesApi.update(branch.id, toBranchBody(values, 'edit')) : branchesApi.create(restaurantId, toBranchBody(values, 'create'))),
    success: branch ? 'Branch updated' : 'Branch created',
    invalidate: [['restaurant', restaurantId], ['branches'], ['branch', branch?.id]],
    onSuccess: onClose,
  });

  const position = typeof latitude === 'number' && typeof longitude === 'number' ? { latitude, longitude } : null;
  const hoursError = (formState.errors.openingHours as { message?: string } | undefined)?.message;

  return (
    <FormModal open={open} width={900} title={branch ? `Edit ${branch.name}` : 'New branch'} onCancel={onClose} onSubmit={() => void handleSubmit((v) => mutation.mutate(v))()} submitting={mutation.isPending}>
      <Row gutter={16}>
        <Col xs={24} md={12}><TextField control={control} name="name" label="Branch name" required /></Col>
        <Col xs={24} md={12}><TextField control={control} name="phone" label="Phone" placeholder="+994501234567" /></Col>
        <Col xs={24}><TextField control={control} name="addressLine" label="Street address" required /></Col>
        <Col xs={24} md={8}><TextField control={control} name="city" label="City" required /></Col>
        <Col xs={24} md={8}><TextField control={control} name="district" label="District" /></Col>
        <Col xs={24} md={8}><TextField control={control} name="postalCode" label="Postal code" /></Col>
      </Row>

      <Divider titlePlacement="start" plain>Location</Divider>
      <Typography.Paragraph type="secondary">Click the map to place the branch. The shaded circle is the 200 m redemption geofence.</Typography.Paragraph>
      <MapPicker
        value={position}
        onChange={(p) => {
          setValue('latitude', p.latitude, { shouldValidate: true, shouldDirty: true });
          setValue('longitude', p.longitude, { shouldValidate: true, shouldDirty: true });
        }}
      />
      <Row gutter={16} style={{ marginTop: 12 }}>
        <Col xs={12} md={8}><NumberField control={control} name="latitude" label="Latitude" min={-90} max={90} step={0.000001} precision={6} required /></Col>
        <Col xs={12} md={8}><NumberField control={control} name="longitude" label="Longitude" min={-180} max={180} step={0.000001} precision={6} required /></Col>
        <Col xs={24} md={8}><SelectField control={control} name="timezone" label="Time zone" options={TIME_ZONES} showSearch required /></Col>
      </Row>

      <Divider titlePlacement="start" plain>Opening hours</Divider>
      {hoursError && <Alert type="error" showIcon title={hoursError} style={{ marginBottom: 12 }} />}
      <Space orientation="vertical" style={{ width: '100%' }}>
        {hours.fields.map((slot, index) => (
          <Space key={slot.id} wrap>
            <Controller control={control} name={`openingHours.${index}.day`} render={({ field }) => <Select style={{ width: 140 }} value={field.value} onChange={field.onChange} options={WEEKDAYS.map((d) => ({ value: d.value, label: d.label }))} aria-label="Day" />} />
            <Controller control={control} name={`openingHours.${index}.open`} render={({ field }) => <TimePicker format="HH:mm" minuteStep={5} needConfirm={false} value={field.value ? dayjs(`2000-01-01T${field.value}`) : null} onChange={(v) => field.onChange(v ? v.format('HH:mm') : '')} aria-label="Opens" />} />
            <Typography.Text type="secondary">to</Typography.Text>
            <Controller control={control} name={`openingHours.${index}.close`} render={({ field }) => <TimePicker format="HH:mm" minuteStep={5} needConfirm={false} value={field.value ? dayjs(`2000-01-01T${field.value}`) : null} onChange={(v) => field.onChange(v ? v.format('HH:mm') : '')} aria-label="Closes" />} />
            <Button icon={<DeleteOutlined />} onClick={() => hours.remove(index)} aria-label="Remove slot" />
          </Space>
        ))}
        <Button icon={<PlusOutlined />} onClick={() => hours.append({ day: 1, open: '09:00', close: '18:00' })} disabled={hours.fields.length >= 21}>Add opening slot</Button>
      </Space>

      <Divider titlePlacement="start" plain>Lunch availability</Divider>
      <Row gutter={16}>
        <Col xs={24} md={6}><SwitchField control={control} name="isLunchAvailable" label="Serving lunch" checkedLabel="Yes" uncheckedLabel="No" /></Col>
        <Col xs={12} md={6}><TimeField control={control} name="lunchStartTime" label="Lunch from" required /></Col>
        <Col xs={12} md={6}><TimeField control={control} name="lunchEndTime" label="Lunch until" required /></Col>
        <Col xs={24} md={6}><SelectField control={control} name="status" label="Status" options={BRANCH_STATUSES} /></Col>
      </Row>
      <Form.Item>
        <Typography.Text type="secondary">Times are local to the branch time zone. Menus can be redeemed only inside both the branch lunch window and the menu's own hours.</Typography.Text>
      </Form.Item>
    </FormModal>
  );
}
