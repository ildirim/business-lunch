import { PartialType } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { ArrayMaxSize, IsArray, IsBoolean, IsEnum, IsIn, IsInt, IsNumber, IsOptional, IsString, Max, MaxLength, Min, MinLength, ValidateNested } from 'class-validator';
import { BranchStatus } from '../../../generated/prisma/enums.js';
import { PaginationQueryDto } from '../../../common/pagination/pagination.js';
import { IsHHmm, IsPhone, IsTimeZone, Trim } from '../../../common/validation/validators.js';

export class OpeningHoursDto {
  /** ISO weekday, 1 = Monday … 7 = Sunday. */
  @IsInt() @Min(1) @Max(7)
  day!: number;

  @IsHHmm()
  open!: string;

  @IsHHmm()
  close!: string;
}

export class CreateBranchDto {
  @Trim() @IsString() @MinLength(2) @MaxLength(200)
  name!: string;

  @Trim() @IsString() @MinLength(3) @MaxLength(500)
  addressLine!: string;

  @Trim() @IsString() @MinLength(2) @MaxLength(120)
  city!: string;

  @IsOptional() @Trim() @IsString() @MaxLength(120)
  district?: string;

  @IsOptional() @Trim() @IsString() @MaxLength(20)
  postalCode?: string;

  @IsNumber({ maxDecimalPlaces: 6 }) @Min(-90) @Max(90)
  latitude!: number;

  @IsNumber({ maxDecimalPlaces: 6 }) @Min(-180) @Max(180)
  longitude!: number;

  @IsOptional() @IsPhone()
  phone?: string;

  /** IANA time zone used for lunch windows and daily limits, e.g. "Europe/Istanbul". */
  @IsTimeZone()
  timezone!: string;

  @IsArray() @ArrayMaxSize(21) @ValidateNested({ each: true }) @Type(() => OpeningHoursDto)
  openingHours!: OpeningHoursDto[];

  @IsOptional() @IsBoolean()
  isLunchAvailable?: boolean;

  @IsHHmm()
  lunchStartTime!: string;

  @IsHHmm()
  lunchEndTime!: string;

  @IsOptional() @IsEnum(BranchStatus)
  status?: BranchStatus;
}

export class UpdateBranchDto extends PartialType(CreateBranchDto) {}

export class SetBranchStatusDto {
  @IsEnum(BranchStatus)
  status!: BranchStatus;
}

export class BranchQueryDto extends PaginationQueryDto {
  @IsOptional() @IsEnum(BranchStatus)
  status?: BranchStatus;

  @IsOptional() @Trim() @IsString() @MaxLength(120)
  city?: string;

  @IsOptional() @IsIn(['createdAt', 'name', 'city'])
  sortBy: 'createdAt' | 'name' | 'city' = 'createdAt';
}

export class SetLunchAvailabilityDto {
  @IsBoolean()
  isLunchAvailable!: boolean;
}
