import { IsEnum, IsIn, IsOptional, IsString, IsUUID, MaxLength, MinLength } from 'class-validator';
import { RedemptionStatus } from '../../../generated/prisma/enums.js';
import { PaginationQueryDto } from '../../../common/pagination/pagination.js';
import { IsDateOnly, Trim } from '../../../common/validation/validators.js';

export class RedemptionQueryDto extends PaginationQueryDto {
  @IsOptional() @IsEnum(RedemptionStatus)
  status?: RedemptionStatus;

  @IsOptional() @IsUUID()
  restaurantId?: string;

  @IsOptional() @IsUUID()
  branchId?: string;

  @IsOptional() @IsUUID()
  userId?: string;

  @IsOptional() @IsUUID()
  subscriptionId?: string;

  /** Inclusive branch-local date range, YYYY-MM-DD. */
  @IsOptional() @IsDateOnly()
  from?: string;

  @IsOptional() @IsDateOnly()
  to?: string;

  @IsOptional() @IsIn(['redeemedAt', 'restaurantPayoutAmountSnapshot'])
  sortBy: 'redeemedAt' | 'restaurantPayoutAmountSnapshot' = 'redeemedAt';
}

export class PartnerRedemptionQueryDto extends PaginationQueryDto {
  @IsOptional() @IsUUID()
  branchId?: string;

  @IsOptional() @IsUUID()
  lunchMenuId?: string;

  @IsOptional() @IsEnum(RedemptionStatus)
  status?: RedemptionStatus;

  @IsOptional() @IsDateOnly()
  from?: string;

  @IsOptional() @IsDateOnly()
  to?: string;
}

export class StatisticsQueryDto {
  @IsOptional() @IsDateOnly()
  from?: string;

  @IsOptional() @IsDateOnly()
  to?: string;

  @IsOptional() @IsUUID()
  restaurantId?: string;

  @IsOptional() @IsUUID()
  branchId?: string;
}

export class CancelRedemptionDto {
  @Trim() @IsString() @MinLength(3) @MaxLength(500)
  reason!: string;
}

/** A subscriber's own history. Dates are branch-local redemption dates (inclusive). */
export class UserRedemptionQueryDto extends PaginationQueryDto {
  @IsOptional() @IsDateOnly()
  from?: string;

  @IsOptional() @IsDateOnly()
  to?: string;

  @IsOptional() @IsUUID()
  restaurantId?: string;

  @IsOptional() @IsEnum(RedemptionStatus)
  status?: RedemptionStatus;
}
