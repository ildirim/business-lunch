import { zodResolver } from '@hookform/resolvers/zod';
import { Col, Row } from 'antd';
import { useEffect } from 'react';
import { useForm, useWatch } from 'react-hook-form';
import { z } from 'zod';
import { type Restaurant, restaurantsApi } from '../../api/catalog';
import { SelectField, TextAreaField, TextField } from '../../components/form/fields';
import { FormModal } from '../../components/FormModal';
import { ImageThumb } from '../../components/ImagePreview';
import { RESTAURANT_STATUSES } from '../../lib/options';
import { useApiMutation } from '../../lib/useApiMutation';
import { restaurantSchema, toRestaurantBody } from './restaurantForm';

const schema = restaurantSchema;
type Values = z.infer<typeof schema>;

export function RestaurantFormModal({ open, restaurant, onClose, onSaved }: { open: boolean; restaurant: Restaurant | null; onClose: () => void; onSaved?: (r: Restaurant) => void }) {
  const { control, handleSubmit, reset } = useForm<Values>({ resolver: zodResolver(schema) });
  const logoUrl = useWatch({ control, name: 'logoUrl' });
  useEffect(() => {
    if (open) {
      reset({
        name: restaurant?.name ?? '',
        legalName: restaurant?.legalName ?? '',
        taxId: restaurant?.taxId ?? '',
        description: restaurant?.description ?? '',
        logoUrl: restaurant?.logoUrl ?? '',
        contactEmail: restaurant?.contactEmail ?? '',
        contactPhone: restaurant?.contactPhone ?? '',
        website: restaurant?.website ?? '',
        status: restaurant?.status ?? 'ONBOARDING',
      });
    }
  }, [open, restaurant, reset]);

  const mutation = useApiMutation({
    mutationFn: (values: Values) => {
      if (restaurant) {
        const { status: _status, ...rest } = values;
        return restaurantsApi.update(restaurant.id, toRestaurantBody(rest, 'edit'));
      }
      return restaurantsApi.create(toRestaurantBody(values, 'create'));
    },
    success: restaurant ? 'Restaurant updated' : 'Restaurant created',
    invalidate: [['restaurants']],
    onSuccess: (data) => {
      onSaved?.(data);
      onClose();
    },
  });

  return (
    <FormModal open={open} title={restaurant ? `Edit ${restaurant.name}` : 'New restaurant'} onCancel={onClose} onSubmit={() => void handleSubmit((v) => mutation.mutate(v))()} submitting={mutation.isPending} width={720}>
      <Row gutter={16}>
        <Col xs={24} md={12}><TextField control={control} name="name" label="Display name" required /></Col>
        <Col xs={24} md={12}><TextField control={control} name="legalName" label="Legal name" /></Col>
        <Col xs={24} md={12}><TextField control={control} name="taxId" label="Tax ID" /></Col>
        {!restaurant && <Col xs={24} md={12}><SelectField control={control} name="status" label="Initial status" options={RESTAURANT_STATUSES} /></Col>}
      </Row>
      <TextAreaField control={control} name="description" label="Description" rows={3} />
      <Row gutter={16} align="middle">
        <Col flex="auto"><TextField control={control} name="logoUrl" label="Logo URL" placeholder="https://…" /></Col>
        <Col><ImageThumb src={/^https:\/\//.test(logoUrl ?? '') ? logoUrl : null} size={56} /></Col>
      </Row>
      <Row gutter={16}>
        <Col xs={24} md={8}><TextField control={control} name="contactEmail" label="Contact email" /></Col>
        <Col xs={24} md={8}><TextField control={control} name="contactPhone" label="Contact phone" placeholder="+994501234567" /></Col>
        <Col xs={24} md={8}><TextField control={control} name="website" label="Website" placeholder="https://…" /></Col>
      </Row>
    </FormModal>
  );
}
