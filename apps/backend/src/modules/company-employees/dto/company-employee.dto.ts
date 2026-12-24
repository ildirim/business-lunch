import { IsEmail, IsEnum, IsIn, IsOptional, IsString, Matches, MaxLength } from 'class-validator';
import { EmploymentStatus, PaymentAllocationType } from '../../../generated/prisma/enums.js';
import { PaginationQueryDto } from '../../../common/pagination/pagination.js';
import { Trim } from '../../../common/validation/validators.js';

export class InviteEmployeeDto {
  @Trim(true) @IsEmail() @MaxLength(320)
  email!: string;

  @IsOptional() @Trim() @IsString() @MaxLength(64)
  employeeNumber?: string;

  /** Overrides the company default allocation for this employee. */
  @IsOptional() @IsEnum(PaymentAllocationType)
  allocationType?: PaymentAllocationType;
}

export class UpdateEmployeeDto {
  @IsOptional() @Trim() @IsString() @MaxLength(64)
  employeeNumber?: string;

  /** `null` clears the override (company default applies). */
  @IsOptional() @IsEnum(PaymentAllocationType)
  allocationType?: PaymentAllocationType | null;
}

export class EmployeeQueryDto extends PaginationQueryDto {
  @IsOptional() @IsEnum(EmploymentStatus)
  status?: EmploymentStatus;

  @IsOptional() @IsIn(['createdAt', 'invitedEmail', 'joinedAt'])
  sortBy: 'createdAt' | 'invitedEmail' | 'joinedAt' = 'createdAt';
}

export class AcceptInvitationDto {
  @Trim() @IsString() @Matches(/^[A-Z0-9]{10}$/i, { message: 'invitationCode must be a 10-character code' })
  invitationCode!: string;
}
