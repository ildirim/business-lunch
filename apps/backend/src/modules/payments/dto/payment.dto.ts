import { IsDateString, IsEnum, IsIn, IsOptional, IsString, IsUUID, MaxLength } from 'class-validator';
import { PaymentStatus } from '../../../generated/prisma/enums.js';
import { PaginationQueryDto } from '../../../common/pagination/pagination.js';

export class PaymentQueryDto extends PaginationQueryDto {
  @IsOptional() @IsEnum(PaymentStatus)
  status?: PaymentStatus;

  @IsOptional() @IsString() @MaxLength(64)
  provider?: string;

  @IsOptional() @IsUUID()
  userId?: string;

  @IsOptional() @IsUUID()
  subscriptionId?: string;

  @IsOptional() @IsDateString()
  from?: string;

  @IsOptional() @IsDateString()
  to?: string;

  @IsOptional() @IsIn(['createdAt', 'amount', 'paidAt'])
  sortBy: 'createdAt' | 'amount' | 'paidAt' = 'createdAt';
}

export class SandboxCompleteDto {
  @IsIn(['succeeded', 'failed'])
  outcome!: 'succeeded' | 'failed';
}
