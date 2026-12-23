import { zodResolver } from '@hookform/resolvers/zod';
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { Alert, Checkbox, Form, Input, InputNumber, Modal, Select } from 'antd';
import {
  Controller,
  type DefaultValues,
  type FieldValues,
  type Path,
  useForm,
} from 'react-hook-form';
import type { z } from 'zod';

export interface FieldSpec<T extends FieldValues> {
  name: Path<T>;
  label: string;
  kind?: 'text' | 'password' | 'number' | 'date' | 'checkbox' | 'select' | 'multiselect';
  options?: { value: string | number; label: string }[];
  help?: string;
}

type FormSchema = z.ZodType<FieldValues, FieldValues>;

interface Props<S extends FormSchema> {
  title: string;
  /** Its input type is what the fields hold, its output type is what `submit` receives. */
  schema: S;
  fields: FieldSpec<z.input<S>>[];
  defaults: DefaultValues<z.input<S>>;
  submit: (values: z.output<S>) => Promise<unknown>;
  onClose: () => void;
}

/** One dialog for every create/edit form: React Hook Form holds the state, Zod checks it. */
export function FormModal<S extends FormSchema>(props: Props<S>) {
  const { title, schema, fields, defaults, submit, onClose } = props;
  const queryClient = useQueryClient();
  const { control, handleSubmit } = useForm<z.input<S>, unknown, z.output<S>>({
    resolver: zodResolver(schema),
    defaultValues: defaults,
  });
  const mutation = useMutation({
    mutationFn: submit,
    onSuccess: async () => {
      await queryClient.invalidateQueries();
      onClose();
    },
  });

  return (
    <Modal
      open
      title={title}
      okText="Save"
      confirmLoading={mutation.isPending}
      onOk={() => void handleSubmit((values) => mutation.mutate(values))()}
      onCancel={onClose}
    >
      {mutation.error && (
        <Alert type="error" title={mutation.error.message} style={{ marginBottom: 16 }} />
      )}
      <Form layout="vertical">
        {fields.map((spec) => (
          <Controller
            key={spec.name}
            name={spec.name}
            control={control}
            render={({ field, fieldState }) => (
              <Form.Item
                label={spec.kind === 'checkbox' ? undefined : spec.label}
                htmlFor={spec.name}
                help={fieldState.error?.message ?? spec.help}
                validateStatus={fieldState.error && 'error'}
              >
                <FieldInput spec={spec} field={field} />
              </Form.Item>
            )}
          />
        ))}
      </Form>
    </Modal>
  );
}

function FieldInput<T extends FieldValues>({
  spec,
  field,
}: {
  spec: FieldSpec<T>;
  field: { value: unknown; onChange: (value: unknown) => void; onBlur: () => void };
}) {
  const common = { id: spec.name, onBlur: field.onBlur };
  switch (spec.kind) {
    case 'checkbox':
      return (
        <Checkbox
          id={spec.name}
          checked={Boolean(field.value)}
          onChange={(e) => field.onChange(e.target.checked)}
        >
          {spec.label}
        </Checkbox>
      );
    case 'number':
      return (
        <InputNumber
          {...common}
          style={{ width: '100%' }}
          value={field.value as number | null}
          onChange={field.onChange}
        />
      );
    case 'select':
    case 'multiselect':
      return (
        <Select
          {...common}
          mode={spec.kind === 'multiselect' ? 'multiple' : undefined}
          showSearch={{ optionFilterProp: 'label' }}
          options={spec.options}
          value={field.value}
          onChange={field.onChange}
        />
      );
    default:
      return (
        <Input
          {...common}
          type={spec.kind ?? 'text'}
          autoComplete={spec.kind === 'password' ? 'new-password' : 'off'}
          value={field.value as string}
          onChange={(e) => field.onChange(e.target.value)}
        />
      );
  }
}
