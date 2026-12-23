import { PartialType } from '@nestjs/swagger';
import {
  ArrayNotEmpty,
  ArrayUnique,
  IsEnum,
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
import { PartnerStatus } from '../../generated/prisma/enums';

const HH_MM = /^([01]\d|2[0-3]):[0-5]\d$/;

export class CreateMenuDto {
  @Trim()
  @IsString()
  @Length(2, 160)
  name: string;

  @Trim()
  @IsString()
  @MaxLength(2000)
  @IsOptional()
  description?: string;

  /** What the platform pays the restaurant per lunch, in minor units (1250 = 12.50). */
  @IsInt()
  @Min(1)
  @Max(100_000_000)
  payoutMinor: number;

  @TrimUpper()
  @IsISO4217CurrencyCode()
  currency: string;

  @IsInt()
  @Min(1)
  @Max(100)
  @OptionalNotNull()
  minTier?: number;

  /** ISO weekdays, 1 = Monday ... 7 = Sunday. */
  @ArrayNotEmpty()
  @ArrayUnique()
  @IsInt({ each: true })
  @Min(1, { each: true })
  @Max(7, { each: true })
  availableDays: number[];

  @Matches(HH_MM)
  availableFrom: string;

  @Matches(HH_MM)
  availableUntil: string;
}

export class UpdateMenuDto extends PartialType(CreateMenuDto, { skipNullProperties: false }) {
  @IsEnum(PartnerStatus)
  @OptionalNotNull()
  status?: PartnerStatus;
}
