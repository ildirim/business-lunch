import { Transform } from 'class-transformer';

const onString = (fn: (value: string) => string) =>
  Transform(({ value }: { value: unknown }) => (typeof value === 'string' ? fn(value) : value));

export const Trim = () => onString((v) => v.trim());
export const TrimLower = () => onString((v) => v.trim().toLowerCase());
export const TrimUpper = () => onString((v) => v.trim().toUpperCase());
