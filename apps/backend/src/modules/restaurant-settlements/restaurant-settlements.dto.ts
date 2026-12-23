import { IsString, IsUUID, Length, Matches } from 'class-validator';
import { Trim } from '../../common/http/transforms';

const DATE = /^\d{4}-(0[1-9]|1[0-2])-(0[1-9]|[12]\d|3[01])$/;

export class CreateSettlementDto {
  @IsUUID()
  restaurantId: string;

  /** First day, YYYY-MM-DD. */
  @Matches(DATE)
  periodStart: string;

  /** Last day (inclusive), YYYY-MM-DD. Must be over. */
  @Matches(DATE)
  periodEnd: string;
}

export class MarkPaidDto {
  /** Bank transfer reference. */
  @Trim()
  @IsString()
  @Length(3, 120)
  paymentRef: string;
}
