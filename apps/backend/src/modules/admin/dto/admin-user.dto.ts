import { ArrayMaxSize, ArrayMinSize, ArrayUnique, IsArray, IsEmail, IsEnum, IsIn, IsOptional, IsString, IsUUID, MaxLength, MinLength } from 'class-validator';
import { AccountStatus } from '../../../generated/prisma/enums.js';
import { PaginationQueryDto } from '../../../common/pagination/pagination.js';
import { IsStrongPassword, Trim } from '../../../common/validation/validators.js';

export class CreateAdminUserDto {
  @Trim(true) @IsEmail() @MaxLength(320)
  email!: string;

  @Trim() @IsString() @MinLength(2) @MaxLength(200)
  fullName!: string;

  @IsStrongPassword()
  password!: string;

  @IsArray() @ArrayMinSize(1) @ArrayMaxSize(10) @ArrayUnique() @IsUUID('all', { each: true })
  roleIds!: string[];
}

export class UpdateAdminUserDto {
  @IsOptional() @Trim() @IsString() @MinLength(2) @MaxLength(200)
  fullName?: string;

  @IsOptional() @IsEnum(AccountStatus)
  status?: AccountStatus;

  @IsOptional() @IsArray() @ArrayMinSize(1) @ArrayMaxSize(10) @ArrayUnique() @IsUUID('all', { each: true })
  roleIds?: string[];

  /** Sets a new password and ends the admin's sessions. */
  @IsOptional() @IsStrongPassword()
  password?: string;
}

export class AdminUserQueryDto extends PaginationQueryDto {
  @IsOptional() @IsEnum(AccountStatus)
  status?: AccountStatus;

  @IsOptional() @IsUUID()
  roleId?: string;

  @IsOptional() @IsIn(['createdAt', 'email', 'fullName', 'lastLoginAt'])
  sortBy: 'createdAt' | 'email' | 'fullName' | 'lastLoginAt' = 'createdAt';
}
