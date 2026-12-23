import {
  IsEmail,
  IsEnum,
  IsOptional,
  IsString,
  IsUUID,
  Length,
  MaxLength,
  MinLength,
} from 'class-validator';
import { Trim, TrimLower } from '../../common/http/transforms';
import { StaffRole } from '../../generated/prisma/enums';

export class CreateStaffDto {
  @TrimLower()
  @IsEmail()
  @MaxLength(254)
  email: string;

  @IsString()
  @MinLength(10)
  @MaxLength(128)
  password: string;

  @Trim()
  @IsString()
  @Length(2, 120)
  fullName: string;

  @IsEnum(StaffRole)
  role: StaffRole;

  /** Required for a cashier. A manager without a branch covers the whole restaurant. */
  @IsUUID()
  @IsOptional()
  branchId?: string;
}
