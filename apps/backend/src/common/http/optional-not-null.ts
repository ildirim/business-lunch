import { ValidateIf } from 'class-validator';

/** May be left out, but not sent as null. Use IsOptional for columns that accept null. */
export const OptionalNotNull = () => ValidateIf((_object, value) => value !== undefined);
