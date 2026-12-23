import { IsEnum, IsIn, IsInt, Max, Min } from 'class-validator';
import { OptionalNotNull } from '../../common/http/optional-not-null';
import { EmployeeStatus, FundingType } from '../../generated/prisma/enums';

export class UpdateEmployeeDto {
  @IsIn([EmployeeStatus.ACTIVE, EmployeeStatus.REJECTED, EmployeeStatus.REMOVED])
  status: EmployeeStatus;

  @IsEnum(FundingType)
  @OptionalNotNull()
  fundingType: FundingType = FundingType.SELF;

  /** Company share in basis points (5000 = 50%). Required for SHARED, ignored otherwise. */
  @IsInt()
  @Min(1)
  @Max(9999)
  @OptionalNotNull()
  companyShareBps?: number;
}
