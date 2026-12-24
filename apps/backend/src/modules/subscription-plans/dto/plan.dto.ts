import { PartialType } from '@nestjs/swagger';
import { ArrayMaxSize, ArrayMinSize, ArrayUnique, IsArray, IsBoolean, IsIn, IsInt, IsOptional, IsString, IsUUID, Max, MaxLength, Min, MinLength } from 'class-validator';
import { PaginationQueryDto } from '../../../common/pagination/pagination.js';
import { IsCurrencyCode, IsMoneyString, ToBoolean, Trim } from '../../../common/validation/validators.js';

export class CreatePlanDto {
  @Trim() @IsString() @MinLength(2) @MaxLength(200)
  name!: string;

  @IsOptional() @Trim() @IsString() @MaxLength(4000)
  description?: string;

  @IsMoneyString()
  price!: string;

  @IsCurrencyCode()
  currency!: string;

  /** Any positive number of calendar months. */
  @IsInt() @Min(1) @Max(120)
  durationMonths!: number;

  /** Omit or null for unlimited. */
  @IsOptional() @IsInt() @Min(1) @Max(100_000)
  totalLunchLimit?: number | null;

  @IsOptional() @IsInt() @Min(1) @Max(10)
  dailyLunchLimit?: number | null;

  @IsOptional() @IsInt() @Min(1) @Max(1000)
  monthlyLunchLimit?: number | null;

  /** A plan can only be activated once at least one menu is attached. */
  @IsOptional() @IsBoolean()
  isActive?: boolean;
}

export class UpdatePlanDto extends PartialType(CreatePlanDto) {}

export class PlanQueryDto extends PaginationQueryDto {
  @IsOptional() @ToBoolean() @IsBoolean()
  isActive?: boolean;

  @IsOptional() @IsIn(['createdAt', 'name', 'price', 'durationMonths'])
  sortBy: 'createdAt' | 'name' | 'price' | 'durationMonths' = 'createdAt';
}

export class AttachMenusDto {
  @IsArray() @ArrayMinSize(1) @ArrayMaxSize(500) @ArrayUnique() @IsUUID('all', { each: true })
  menuIds!: string[];
}

export class PurchasablePlanQueryDto {
  @IsOptional() @IsUUID()
  menuId?: string;
}
