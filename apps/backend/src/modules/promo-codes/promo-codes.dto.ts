import {
  IsDate,
  IsEnum,
  IsInt,
  IsISO4217CurrencyCode,
  IsOptional,
  Matches,
  Max,
  Min,
} from 'class-validator';
import { Type } from 'class-transformer';
import { TrimUpper } from '../../common/http/transforms';
import { DiscountType } from '../../generated/prisma/enums';

export class CreatePromoCodeDto {
  @TrimUpper()
  @Matches(/^[A-Z0-9_-]{3,40}$/)
  code: string;

  @IsEnum(DiscountType)
  discountType: DiscountType;

  /** PERCENT: basis points (1500 = 15%). FIXED: minor units. */
  @IsInt()
  @Min(1)
  @Max(2_000_000_000)
  discountValue: number;

  /** Required for FIXED, not allowed for PERCENT. */
  @TrimUpper()
  @IsISO4217CurrencyCode()
  @IsOptional()
  currency?: string;

  @IsInt()
  @Min(1)
  @Max(1_000_000)
  @IsOptional()
  maxRedemptions?: number;

  @Type(() => Date)
  @IsDate()
  validFrom: Date;

  @Type(() => Date)
  @IsDate()
  validUntil: Date;
}
