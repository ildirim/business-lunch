import { Checkbox, DatePicker, Form, Input, InputNumber, Select, Switch, TimePicker } from 'antd';
import type { SelectProps } from 'antd';
import dayjs from 'dayjs';
import type { ReactNode } from 'react';
import { type Control, type FieldPath, type FieldValues, useController } from 'react-hook-form';
import { WEEKDAYS } from '../../lib/format';

/**
 * React Hook Form ↔ Ant Design bindings. Validation lives in the zod schema passed to useForm;
 * these components only render the field and its error.
 */
interface BaseProps<T extends FieldValues> {
  control: Control<T>;
  name: FieldPath<T>;
  label?: ReactNode;
  extra?: ReactNode;
  required?: boolean;
  disabled?: boolean;
}

function useField<T extends FieldValues>({ control, name }: BaseProps<T>) {
  const { field, fieldState } = useController({ control, name });
  return { field, status: fieldState.error ? ('error' as const) : undefined, help: fieldState.error?.message };
}

export function TextField<T extends FieldValues>(props: BaseProps<T> & { placeholder?: string; type?: string; autoComplete?: string; prefix?: ReactNode }) {
  const { field, status, help } = useField(props);
  const InputComponent = props.type === 'password' ? Input.Password : Input;
  return (
    <Form.Item label={props.label} required={props.required} validateStatus={status} help={help} extra={props.extra} htmlFor={props.name}>
      <InputComponent
        id={props.name}
        {...field}
        value={(field.value as string | undefined) ?? ''}
        type={props.type === 'password' ? undefined : props.type}
        placeholder={props.placeholder}
        autoComplete={props.autoComplete}
        disabled={props.disabled}
        prefix={props.prefix}
      />
    </Form.Item>
  );
}

export function TextAreaField<T extends FieldValues>(props: BaseProps<T> & { rows?: number; placeholder?: string }) {
  const { field, status, help } = useField(props);
  return (
    <Form.Item label={props.label} required={props.required} validateStatus={status} help={help} extra={props.extra} htmlFor={props.name}>
      <Input.TextArea id={props.name} {...field} value={(field.value as string | undefined) ?? ''} rows={props.rows ?? 3} placeholder={props.placeholder} disabled={props.disabled} />
    </Form.Item>
  );
}

export function NumberField<T extends FieldValues>(props: BaseProps<T> & { min?: number; max?: number; step?: number; precision?: number; addonAfter?: ReactNode; placeholder?: string; stringMode?: boolean }) {
  const { field, status, help } = useField(props);
  return (
    <Form.Item label={props.label} required={props.required} validateStatus={status} help={help} extra={props.extra} htmlFor={props.name}>
      <InputNumber
        id={props.name}
        value={field.value as number | string | null}
        onChange={(v) => field.onChange(v === null ? null : v)}
        onBlur={field.onBlur}
        min={props.min}
        max={props.max}
        step={props.step}
        precision={props.precision}
        stringMode={props.stringMode}
        suffix={props.addonAfter}
        placeholder={props.placeholder}
        disabled={props.disabled}
        style={{ width: '100%' }}
      />
    </Form.Item>
  );
}

export function SelectField<T extends FieldValues>(props: BaseProps<T> & { options: SelectProps['options']; mode?: 'multiple'; placeholder?: string; allowClear?: boolean; showSearch?: boolean; loading?: boolean }) {
  const { field, status, help } = useField(props);
  return (
    <Form.Item label={props.label} required={props.required} validateStatus={status} help={help} extra={props.extra} htmlFor={props.name}>
      <Select
        id={props.name}
        value={field.value as unknown}
        onChange={(v) => field.onChange(v ?? null)}
        onBlur={field.onBlur}
        options={props.options}
        mode={props.mode}
        placeholder={props.placeholder}
        allowClear={props.allowClear}
        showSearch={props.showSearch ? { optionFilterProp: 'label' } : false}
        loading={props.loading}
        disabled={props.disabled}
      />
    </Form.Item>
  );
}

export function SwitchField<T extends FieldValues>(props: BaseProps<T> & { checkedLabel?: string; uncheckedLabel?: string }) {
  const { field, status, help } = useField(props);
  return (
    <Form.Item label={props.label} validateStatus={status} help={help} extra={props.extra}>
      <Switch checked={Boolean(field.value)} onChange={field.onChange} checkedChildren={props.checkedLabel} unCheckedChildren={props.uncheckedLabel} disabled={props.disabled} aria-label={typeof props.label === 'string' ? props.label : props.name} />
    </Form.Item>
  );
}

/** Value: "HH:mm" string. */
export function TimeField<T extends FieldValues>(props: BaseProps<T>) {
  const { field, status, help } = useField(props);
  const value = typeof field.value === 'string' && field.value ? dayjs(`2000-01-01T${field.value}`) : null;
  return (
    <Form.Item label={props.label} required={props.required} validateStatus={status} help={help} extra={props.extra}>
      <TimePicker value={value} format="HH:mm" minuteStep={5} needConfirm={false} onChange={(v) => field.onChange(v ? v.format('HH:mm') : '')} disabled={props.disabled} style={{ width: '100%' }} />
    </Form.Item>
  );
}

/** Value: "YYYY-MM-DD" (date) or ISO string (withTime). */
export function DateField<T extends FieldValues>(props: BaseProps<T> & { withTime?: boolean; allowClear?: boolean }) {
  const { field, status, help } = useField(props);
  const value = typeof field.value === 'string' && field.value ? dayjs(field.value) : null;
  return (
    <Form.Item label={props.label} required={props.required} validateStatus={status} help={help} extra={props.extra}>
      <DatePicker
        value={value}
        showTime={props.withTime ? { format: 'HH:mm' } : false}
        format={props.withTime ? 'DD MMM YYYY HH:mm' : 'DD MMM YYYY'}
        allowClear={props.allowClear ?? true}
        onChange={(v) => field.onChange(v ? (props.withTime ? v.toISOString() : v.format('YYYY-MM-DD')) : null)}
        disabled={props.disabled}
        style={{ width: '100%' }}
      />
    </Form.Item>
  );
}

export function WeekdaysField<T extends FieldValues>(props: BaseProps<T>) {
  const { field, status, help } = useField(props);
  return (
    <Form.Item label={props.label} required={props.required} validateStatus={status} help={help} extra={props.extra}>
      <Checkbox.Group
        value={(field.value as number[] | undefined) ?? []}
        onChange={(v) => field.onChange([...v].sort((a, b) => Number(a) - Number(b)))}
        options={WEEKDAYS.map((d) => ({ value: d.value, label: d.short }))}
        disabled={props.disabled}
      />
    </Form.Item>
  );
}
