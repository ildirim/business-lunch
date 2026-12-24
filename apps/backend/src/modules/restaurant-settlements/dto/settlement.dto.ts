import { IsEnum, IsIn, IsOptional, IsString, IsUUID, MaxLength } from 'class-validator';
import { SettlementStatus } from '../../../generated/prisma/enums.js';
import { PaginationQueryDto } from '../../../common/pagination/pagination.js';
import { IsDateOnly, Trim } from '../../../common/validation/validators.js';

export class GenerateSettlementsDto {
  /** Inclusive, branch-local redemption dates (YYYY-MM-DD). */
  @IsDateOnly()
  periodStart!: string;

  @IsDateOnly()
  periodEnd!: string;

  /** Omit to settle every restaurant with payable redemptions in the period. */
  @IsOptional() @IsUUID()
  restaurantId?: string;
}

export class UpdateSettlementStatusDto {
  @IsIn(['APPROVED', 'PAID', 'CANCELLED'])
  status!: 'APPROVED' | 'PAID' | 'CANCELLED';

  /** Required when marking as PAID (bank transfer reference). */
  @IsOptional() @Trim() @IsString() @MaxLength(255)
  paymentReference?: string;

  @IsOptional() @Trim() @IsString() @MaxLength(2000)
  notes?: string;
}

export class SettlementQueryDto extends PaginationQueryDto {
  @IsOptional() @IsEnum(SettlementStatus)
  status?: SettlementStatus;

  @IsOptional() @IsUUID()
  restaurantId?: string;

  @IsOptional() @IsDateOnly()
  from?: string;

  @IsOptional() @IsDateOnly()
  to?: string;

  @IsOptional() @IsIn(['createdAt', 'periodStart', 'totalPayoutAmount'])
  sortBy: 'createdAt' | 'periodStart' | 'totalPayoutAmount' = 'createdAt';
}
