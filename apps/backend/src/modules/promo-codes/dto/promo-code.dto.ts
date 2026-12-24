import { PartialType, OmitType } from '@nestjs/swagger';
import { ArrayMaxSize, ArrayUnique, IsArray, IsBoolean, IsDateString, IsEnum, IsIn, IsInt, IsOptional, IsString, IsUUID, Matches, Max, MaxLength, Min } from 'class-validator';
import { Transform } from 'class-transformer';
import { DiscountType } from '../../../generated/prisma/enums.js';
import { PaginationQueryDto } from '../../../common/pagination/pagination.js';
import { IsCurrencyCode, IsMoneyString, ToBoolean, Trim } from '../../../common/validation/validators.js';

const upper = () => Transform(({ value }: { value: unknown }) => (typeof value === 'string' ? value.trim().toUpperCase() : value));

export class CreatePromoCodeDto {
  @upper() @Matches(/^[A-Z0-9_-]{3,64}$/, { message: 'code must be 3–64 characters: A–Z, 0–9, "_" or "-"' })
  code!: string;

  @IsOptional() @Trim() @IsString() @MaxLength(500)
  description?: string;

  @IsEnum(DiscountType)
  discountType!: DiscountType;

  /** Percent (0–100] for PERCENTAGE, amount for FIXED_AMOUNT. */
  @IsMoneyString()
  discountValue!: string;

  /** Required for FIXED_AMOUNT discounts and minimum purchase amounts. */
  @IsOptional() @IsCurrencyCode()
  currency?: string;

  @IsOptional() @IsMoneyString()
  minPurchaseAmount?: string;

  /** Omit for unlimited. */
  @IsOptional() @IsInt() @Min(1) @Max(10_000_000)
  maxTotalUsage?: number;

  @IsOptional() @IsInt() @Min(1) @Max(1000)
  perUserLimit?: number;

  @IsDateString({ strict: true })
  startsAt!: string;

  @IsDateString({ strict: true })
  expiresAt!: string;

  @IsOptional() @IsBoolean()
  isActive?: boolean;

  /** Empty or omitted = valid for every plan. */
  @IsOptional() @IsArray() @ArrayMaxSize(100) @ArrayUnique() @IsUUID('all', { each: true })
  planIds?: string[];
}

export class UpdatePromoCodeDto extends PartialType(OmitType(CreatePromoCodeDto, ['code'] as const)) {}

export class PromoCodeQueryDto extends PaginationQueryDto {
  @IsOptional() @ToBoolean() @IsBoolean()
  isActive?: boolean;

  @IsOptional() @IsIn(['createdAt', 'code', 'expiresAt', 'usageCount'])
  sortBy: 'createdAt' | 'code' | 'expiresAt' | 'usageCount' = 'createdAt';
}

export class ValidatePromoCodeDto {
  @upper() @IsString() @MaxLength(64)
  code!: string;

  @IsUUID()
  planId!: string;
}
