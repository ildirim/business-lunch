import { PartialType } from '@nestjs/swagger';
import { ArrayMaxSize, ArrayMinSize, ArrayUnique, IsArray, IsEnum, IsIn, IsInt, IsOptional, IsString, IsUrl, IsUUID, Max, MaxLength, Min, MinLength } from 'class-validator';
import { MenuStatus } from '../../../generated/prisma/enums.js';
import { PaginationQueryDto } from '../../../common/pagination/pagination.js';
import { IsCurrencyCode, IsDateOnly, IsHHmm, IsMoneyString, ToBoolean, Trim } from '../../../common/validation/validators.js';

export class CreateLunchMenuDto {
  @Trim() @IsString() @MinLength(2) @MaxLength(200)
  name!: string;

  @IsOptional() @Trim() @IsString() @MaxLength(2000)
  description?: string;

  @IsOptional() @IsUrl({ protocols: ['https'], require_protocol: true }) @MaxLength(2000)
  imageUrl?: string;

  /** Public reference price, e.g. "14.90". */
  @IsMoneyString()
  regularPrice!: string;

  /** Fixed amount paid to the restaurant per redeemed lunch, e.g. "9.50". */
  @IsMoneyString()
  restaurantPayoutAmount!: string;

  @IsCurrencyCode()
  currency!: string;

  /** ISO weekdays, 1 = Monday … 7 = Sunday. */
  @IsArray() @ArrayMinSize(1) @ArrayMaxSize(7) @ArrayUnique() @IsInt({ each: true }) @Min(1, { each: true }) @Max(7, { each: true })
  availableDays!: number[];

  /** Branch-local "HH:mm", inclusive. */
  @IsHHmm()
  startTime!: string;

  /** Branch-local "HH:mm", exclusive. */
  @IsHHmm()
  endTime!: string;

  @IsOptional() @IsEnum(MenuStatus)
  status?: MenuStatus;

  @IsOptional() @IsDateOnly()
  validFrom?: string;

  @IsOptional() @IsDateOnly()
  validUntil?: string;
}

export class UpdateLunchMenuDto extends PartialType(CreateLunchMenuDto) {}

export class SetMenuStatusDto {
  @IsIn(['DRAFT', 'ACTIVE', 'INACTIVE'])
  status!: 'DRAFT' | 'ACTIVE' | 'INACTIVE';
}

export class MenuQueryDto extends PaginationQueryDto {
  @IsOptional() @IsEnum(MenuStatus)
  status?: MenuStatus;

  @IsOptional() @IsIn(['createdAt', 'name', 'regularPrice', 'restaurantPayoutAmount'])
  sortBy: 'createdAt' | 'name' | 'regularPrice' | 'restaurantPayoutAmount' = 'createdAt';
}

export class PublicMenuQueryDto {
  /** Only menus included in your active subscription plan. */
  @IsOptional() @ToBoolean()
  eligibleOnly?: boolean;

  /** Only menus that can be redeemed right now. */
  @IsOptional() @ToBoolean()
  availableNow?: boolean;
}


/** Cross-restaurant menu search (Restaurant → Branch → Menu), e.g. for plan menu assignment. */
export class AdminMenuSearchDto extends PaginationQueryDto {
  @IsOptional() @IsUUID()
  restaurantId?: string;

  @IsOptional() @IsUUID()
  branchId?: string;

  @IsOptional() @IsEnum(MenuStatus)
  status?: MenuStatus;

  @IsOptional() @IsCurrencyCode()
  currency?: string;

  /** Only menus that can be assigned to a plan (active menu, branch and restaurant). */
  @IsOptional() @ToBoolean()
  assignableOnly?: boolean;

  @IsOptional() @IsIn(['name', 'regularPrice', 'restaurantPayoutAmount', 'createdAt'])
  sortBy: 'name' | 'regularPrice' | 'restaurantPayoutAmount' | 'createdAt' = 'name';
}
