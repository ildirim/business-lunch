import {
  ArrayNotEmpty,
  ArrayUnique,
  IsEmail,
  IsEnum,
  IsString,
  Length,
  MaxLength,
  MinLength,
} from 'class-validator';
import { Trim, TrimLower } from '../../common/http/transforms';
import { AccountStatus } from '../../generated/prisma/enums';

export class CreateAdminDto {
  @TrimLower()
  @IsEmail()
  @MaxLength(254)
  email: string;

  @IsString()
  @MinLength(12)
  @MaxLength(128)
  password: string;

  @Trim()
  @IsString()
  @Length(2, 120)
  fullName: string;

  @ArrayNotEmpty()
  @ArrayUnique()
  @IsString({ each: true })
  roles: string[];
}

export class AccountStatusDto {
  @IsEnum(AccountStatus)
  status: AccountStatus;
}
