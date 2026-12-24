import { IsOptional, IsUUID } from 'class-validator';
import { IsDateOnly } from '../../../common/validation/validators.js';

export class ReportRangeDto {
  /** Inclusive start date (YYYY-MM-DD). */
  @IsDateOnly()
  from!: string;

  /** Inclusive end date (YYYY-MM-DD). */
  @IsDateOnly()
  to!: string;

  @IsOptional() @IsUUID()
  restaurantId?: string;
}
