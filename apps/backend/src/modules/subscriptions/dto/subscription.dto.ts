import { IsDateString, IsEnum, IsIn, IsOptional, IsString, IsUUID, MaxLength } from 'class-validator';
import { Transform } from 'class-transformer';
import { SubscriptionStatus } from '../../../generated/prisma/enums.js';
import { PaginationQueryDto } from '../../../common/pagination/pagination.js';

export class PurchaseSubscriptionDto {
  @IsUUID()
  planId!: string;

  @IsOptional()
  @Transform(({ value }: { value: unknown }) => (typeof value === 'string' ? value.trim().toUpperCase() : value))
  @IsString()
  @MaxLength(64)
  promoCode?: string;
}

export class SubscriptionHistoryQueryDto extends PaginationQueryDto {
  @IsOptional() @IsEnum(SubscriptionStatus)
  status?: SubscriptionStatus;
}

export class AdminSubscriptionQueryDto extends PaginationQueryDto {
  @IsOptional() @IsEnum(SubscriptionStatus)
  status?: SubscriptionStatus;

  @IsOptional() @IsUUID()
  userId?: string;

  @IsOptional() @IsUUID()
  planId?: string;

  @IsOptional() @IsUUID()
  companyId?: string;

  @IsOptional() @IsDateString()
  from?: string;

  @IsOptional() @IsDateString()
  to?: string;

  @IsOptional() @IsIn(['createdAt', 'endsAt', 'totalPrice'])
  sortBy: 'createdAt' | 'endsAt' | 'totalPrice' = 'createdAt';
}
