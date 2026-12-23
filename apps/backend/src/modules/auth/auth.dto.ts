import {
  IsEmail,
  IsJWT,
  IsOptional,
  IsString,
  Length,
  Matches,
  MaxLength,
  MinLength,
} from 'class-validator';
import { Trim, TrimLower, TrimUpper } from '../../common/http/transforms';

export class LoginDto {
  @TrimLower()
  @IsEmail()
  @MaxLength(254)
  email: string;

  @IsString()
  @MaxLength(128)
  password: string;
}

export class DeviceDto {
  /** Random identifier the app creates on first launch and keeps in secure storage. */
  @Matches(/^[A-Za-z0-9-]{16,64}$/)
  deviceId: string;

  @Trim()
  @IsString()
  @MaxLength(100)
  @IsOptional()
  deviceName?: string;
}

export class UserLoginDto extends DeviceDto {
  @TrimLower()
  @IsEmail()
  @MaxLength(254)
  email: string;

  @IsString()
  @MaxLength(128)
  password: string;
}

export class RegisterUserDto extends DeviceDto {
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

  /** E.164, e.g. +15551234567 */
  @Matches(/^\+[1-9]\d{6,14}$/)
  @IsOptional()
  phone?: string;

  /** Join code from the employer. Creates a membership request that an administrator approves. */
  @TrimUpper()
  @IsString()
  @Length(8, 8)
  @IsOptional()
  companyJoinCode?: string;
}

export class RefreshDto {
  @IsJWT()
  @MaxLength(2000)
  refreshToken: string;
}
