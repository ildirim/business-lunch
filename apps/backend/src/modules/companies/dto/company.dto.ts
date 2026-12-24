import { PartialType } from '@nestjs/swagger';
import { IsEmail, IsEnum, IsIn, IsInt, IsBoolean, IsOptional, IsString, Max, MaxLength, Min, MinLength } from 'class-validator';
import { CompanyStatus, PaymentAllocationType } from '../../../generated/prisma/enums.js';
import { PaginationQueryDto } from '../../../common/pagination/pagination.js';
import { IsPhone, Trim } from '../../../common/validation/validators.js';

export class CreateCompanyDto {
  @Trim() @IsString() @MinLength(2) @MaxLength(255)
  legalName!: string;

  @Trim() @IsString() @MinLength(2) @MaxLength(255)
  displayName!: string;

  @Trim() @IsString() @MinLength(2) @MaxLength(64)
  taxId!: string;

  @Trim(true) @IsEmail() @MaxLength(320)
  contactEmail!: string;

  @IsOptional() @IsPhone()
  contactPhone?: string;

  @IsOptional() @Trim() @IsString() @MaxLength(500)
  address?: string;

  /** How employee subscriptions are paid unless overridden per employee. */
  @IsOptional() @IsEnum(PaymentAllocationType)
  defaultAllocationType?: PaymentAllocationType;
}

export class UpdateCompanyDto extends PartialType(CreateCompanyDto) {
  @IsOptional() @IsEnum(CompanyStatus)
  status?: CompanyStatus;
}

export class CompanyQueryDto extends PaginationQueryDto {
  @IsOptional() @IsEnum(CompanyStatus)
  status?: CompanyStatus;

  @IsOptional() @IsIn(['createdAt', 'displayName', 'legalName'])
  sortBy: 'createdAt' | 'displayName' | 'legalName' = 'createdAt';
}

export class UpsertBillingAccountDto {
  @Trim(true) @IsEmail() @MaxLength(320)
  billingEmail!: string;

  @IsOptional() @Trim() @IsString() @MaxLength(500)
  billingAddress?: string;

  @IsOptional() @IsInt() @Min(0) @Max(180)
  paymentTermsDays?: number;

  @IsOptional() @IsBoolean()
  isActive?: boolean;
}
