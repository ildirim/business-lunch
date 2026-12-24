import { ArrayMaxSize, ArrayMinSize, ArrayUnique, IsArray, IsEmail, IsEnum, IsIn, IsOptional, IsString, IsUUID, MaxLength, MinLength } from 'class-validator';
import { AccountStatus, StaffRole } from '../../../generated/prisma/enums.js';
import { PaginationQueryDto } from '../../../common/pagination/pagination.js';
import { IsPhone, IsStrongPassword, Trim } from '../../../common/validation/validators.js';

export class CreateStaffDto {
  @Trim() @IsString() @MinLength(2) @MaxLength(200)
  fullName!: string;

  @IsPhone()
  phone!: string;

  @IsOptional() @Trim(true) @IsEmail() @MaxLength(320)
  email?: string;

  @IsStrongPassword()
  password!: string;

  @IsEnum(StaffRole)
  role!: StaffRole;

  /** Extra branches of the same restaurant this person may operate (the path branch is always included). */
  @IsOptional() @IsArray() @ArrayMaxSize(100) @ArrayUnique() @IsUUID('all', { each: true })
  additionalBranchIds?: string[];
}

export class UpdateStaffDto {
  @IsOptional() @Trim() @IsString() @MinLength(2) @MaxLength(200)
  fullName?: string;

  @IsOptional() @IsPhone()
  phone?: string;

  @IsOptional() @Trim(true) @IsEmail() @MaxLength(320)
  email?: string;

  @IsOptional() @IsEnum(StaffRole)
  role?: StaffRole;

  @IsOptional() @IsEnum(AccountStatus)
  status?: AccountStatus;

  /** Replaces the branch assignments (all must belong to the staff member's restaurant). */
  @IsOptional() @IsArray() @ArrayMinSize(1) @ArrayMaxSize(100) @ArrayUnique() @IsUUID('all', { each: true })
  branchIds?: string[];

  /** Sets a new password and signs the staff member out everywhere. */
  @IsOptional() @IsStrongPassword()
  password?: string;
}

export class StaffQueryDto extends PaginationQueryDto {
  @IsOptional() @IsEnum(StaffRole)
  role?: StaffRole;

  @IsOptional() @IsEnum(AccountStatus)
  status?: AccountStatus;

  @IsOptional() @IsUUID()
  branchId?: string;

  @IsOptional() @IsIn(['createdAt', 'fullName', 'lastLoginAt'])
  sortBy: 'createdAt' | 'fullName' | 'lastLoginAt' = 'createdAt';
}
