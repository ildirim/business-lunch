import { PartialType } from '@nestjs/swagger';
import {
  IsBoolean,
  IsInt,
  IsISO4217CurrencyCode,
  IsOptional,
  IsString,
  Length,
  Matches,
  Max,
  MaxLength,
  Min,
} from 'class-validator';
import { OptionalNotNull } from '../../common/http/optional-not-null';
import { Trim, TrimUpper } from '../../common/http/transforms';

export class CreatePlanDto {
  @TrimUpper()
  @Matches(/^[A-Z][A-Z0-9_]{1,40}$/)
  code: string;

  @Trim()
  @IsString()
  @Length(2, 120)
  name: string;

  @Trim()
  @IsString()
  @MaxLength(2000)
  @IsOptional()
  description?: string;

  /** Higher tier = more expensive plan. */
  @IsInt()
  @Min(1)
  @Max(100)
  tier: number;

  @IsInt()
  @Min(1)
  @Max(36)
  durationMonths: number;

  /** Minor units (9900 = 99.00). */
  @IsInt()
  @Min(0)
  @Max(2_000_000_000)
  priceMinor: number;

  @TrimUpper()
  @IsISO4217CurrencyCode()
  currency: string;

  @IsInt()
  @Min(1)
  @Max(10)
  @OptionalNotNull()
  maxLunchesDaily?: number;

  /** Leave out for no cap. */
  @IsInt()
  @Min(1)
  @Max(10000)
  @IsOptional()
  maxLunchesTotal?: number;
}

export class UpdatePlanDto extends PartialType(CreatePlanDto, { skipNullProperties: false }) {
  @IsBoolean()
  @OptionalNotNull()
  isActive?: boolean;
}
