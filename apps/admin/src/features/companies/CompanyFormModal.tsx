import { zodResolver } from '@hookform/resolvers/zod';
import { Col, Row } from 'antd';
import { useEffect } from 'react';
import { useForm } from 'react-hook-form';
import { z } from 'zod';
import { type Company, companiesApi } from '../../api/people';
import { SelectField, TextAreaField, TextField } from '../../components/form/fields';
import { FormModal } from '../../components/FormModal';
import { cleanBody, optionalPhone, optionalText } from '../../lib/forms';
import { ALLOCATION_OPTIONS } from '../../lib/options';
import { useApiMutation } from '../../lib/useApiMutation';

const schema = z.object({
  legalName: z.string().trim().min(2).max(255),
  displayName: z.string().trim().min(2).max(255),
  taxId: z.string().trim().min(2).max(64),
  contactEmail: z.string().trim().email('Enter a valid email address'),
  contactPhone: optionalPhone(),
  address: optionalText(500),
  defaultAllocationType: z.enum(['USER_PAYS_100', 'SPLIT_50_50', 'COMPANY_PAYS_100']),
});
type Values = z.infer<typeof schema>;

export function CompanyFormModal({ open, company, onClose, onSaved }: { open: boolean; company: Company | null; onClose: () => void; onSaved?: (c: Company) => void }) {
  const { control, handleSubmit, reset } = useForm<Values>({ resolver: zodResolver(schema) });
  useEffect(() => {
    if (open)
      reset({
        legalName: company?.legalName ?? '',
        displayName: company?.displayName ?? '',
        taxId: company?.taxId ?? '',
        contactEmail: company?.contactEmail ?? '',
        contactPhone: company?.contactPhone ?? '',
        address: company?.address ?? '',
        defaultAllocationType: company?.defaultAllocationType ?? 'COMPANY_PAYS_100',
      });
  }, [open, company, reset]);
  const mutation = useApiMutation({
    mutationFn: (v: Values) => (company ? companiesApi.update(company.id, cleanBody(v, 'edit')) : companiesApi.create(cleanBody(v, 'create'))),
    success: company ? 'Company updated' : 'Company created. Verify it before inviting employees.',
    invalidate: [['companies'], ['company', company?.id]],
    onSuccess: (c) => {
      onSaved?.(c);
      onClose();
    },
  });
  return (
    <FormModal open={open} width={720} title={company ? `Edit ${company.displayName}` : 'New company'} onCancel={onClose} onSubmit={() => void handleSubmit((v) => mutation.mutate(v))()} submitting={mutation.isPending}>
      <Row gutter={16}>
        <Col xs={24} md={12}><TextField control={control} name="displayName" label="Display name" required /></Col>
        <Col xs={24} md={12}><TextField control={control} name="legalName" label="Legal name" required /></Col>
        <Col xs={24} md={12}><TextField control={control} name="taxId" label="Tax ID" required /></Col>
        <Col xs={24} md={12}><TextField control={control} name="contactEmail" label="Contact email" required /></Col>
        <Col xs={24} md={12}><TextField control={control} name="contactPhone" label="Contact phone" placeholder="+994501234567" /></Col>
        <Col xs={24} md={12}><SelectField control={control} name="defaultAllocationType" label="Default payment allocation" options={ALLOCATION_OPTIONS} extra="Can be overridden per employee" /></Col>
      </Row>
      <TextAreaField control={control} name="address" label="Address" rows={2} />
    </FormModal>
  );
}
