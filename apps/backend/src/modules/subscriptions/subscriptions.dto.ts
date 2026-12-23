import { IsEnum, IsOptional, IsString, IsUUID, Length } from 'class-validator';
import { PageQuery } from '../../common/http/pagination';
import { Trim, TrimUpper } from '../../common/http/transforms';
import { SubscriptionStatus } from '../../generated/prisma/enums';

export class ActivateSubscriptionDto {
  @IsUUID()
  userId: string;

  @IsUUID()
  planId: string;

  @TrimUpper()
  @IsString()
  @Length(3, 40)
  @IsOptional()
  promoCode?: string;

  /** Receipt or bank reference. Required unless the company or a discount covers everything. */
  @Trim()
  @IsString()
  @Length(3, 120)
  @IsOptional()
  paymentReference?: string;
}

export class SubscriptionQuery extends PageQuery {
  @IsUUID()
  @IsOptional()
  userId?: string;

  @IsEnum(SubscriptionStatus)
  @IsOptional()
  status?: SubscriptionStatus;
}
