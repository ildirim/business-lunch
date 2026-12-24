import { ArrayMaxSize, ArrayUnique, IsArray, IsOptional, IsString, Matches, MaxLength, MinLength } from 'class-validator';
import { Trim } from '../../../common/validation/validators.js';

export class CreateRoleDto {
  @Trim() @Matches(/^[A-Z][A-Z0-9_]{2,63}$/, { message: 'code must be UPPER_SNAKE_CASE (3–64 characters)' })
  code!: string;

  @Trim() @IsString() @MinLength(2) @MaxLength(120)
  name!: string;

  @IsOptional() @Trim() @IsString() @MaxLength(500)
  description?: string;

  @IsArray() @ArrayUnique() @ArrayMaxSize(100) @IsString({ each: true })
  permissions!: string[];
}

export class UpdateRoleDto {
  @IsOptional() @Trim() @IsString() @MinLength(2) @MaxLength(120)
  name?: string;

  @IsOptional() @Trim() @IsString() @MaxLength(500)
  description?: string;

  /** Not allowed for system roles (managed by the seed). */
  @IsOptional() @IsArray() @ArrayUnique() @ArrayMaxSize(100) @IsString({ each: true })
  permissions?: string[];
}
