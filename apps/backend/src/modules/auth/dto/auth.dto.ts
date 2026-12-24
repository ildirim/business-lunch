import { IsEmail, IsEnum, IsIn, IsOptional, IsString, Matches, MaxLength, MinLength, ValidateIf } from 'class-validator';
import { VerificationChannel } from '../../../generated/prisma/enums.js';
import { IsPhone, IsStrongPassword, Trim } from '../../../common/validation/validators.js';

export class RegisterDto {
  @Trim() @IsString() @MinLength(2) @MaxLength(200)
  fullName!: string;

  @Trim(true) @IsEmail() @MaxLength(320)
  email!: string;

  @IsPhone()
  phone!: string;

  @IsStrongPassword()
  password!: string;

  /** B2B accounts must present the invitation code their company sent to `email`. */
  @IsOptional() @IsIn(['B2C', 'B2B'])
  accountType?: 'B2C' | 'B2B';

  @ValidateIf((dto: RegisterDto) => dto.accountType === 'B2B' || dto.invitationCode !== undefined)
  @Trim()
  @Matches(/^[A-Z0-9]{10}$/i, { message: 'invitationCode must be the 10-character code from the invitation email' })
  invitationCode?: string;
}

export class LoginDto {
  /** Email address or E.164 phone number. */
  @Trim(true) @IsString() @MinLength(3) @MaxLength(320)
  login!: string;

  @IsString() @MinLength(1) @MaxLength(1024)
  password!: string;

  /** Installation id. When it matches the account's bound device, the new session is bound to it. */
  @IsOptional() @Trim() @IsString() @MinLength(8) @MaxLength(200)
  deviceId?: string;
}

export class PartnerLoginDto {
  /** Email address or E.164 phone number. */
  @Trim(true) @IsString() @MinLength(3) @MaxLength(320)
  login!: string;

  @IsString() @MinLength(1) @MaxLength(1024)
  password!: string;

  /** Scanner device installation id. Scans must come from this device (`X-Device-Id`). */
  @Trim() @IsString() @MinLength(8) @MaxLength(200)
  deviceId!: string;
}

export class ForgotPasswordDto {
  /** Email address (or phone for users and staff). */
  @Trim(true) @IsString() @MinLength(3) @MaxLength(320)
  login!: string;
}

export class AdminForgotPasswordDto {
  @Trim(true) @IsEmail() @MaxLength(320)
  email!: string;
}

export class ResetPasswordDto {
  @Trim() @IsString() @MinLength(20) @MaxLength(256)
  token!: string;

  @IsStrongPassword()
  newPassword!: string;
}

export class SendVerificationDto {
  @IsEnum(VerificationChannel)
  channel!: VerificationChannel;
}

export class ConfirmVerificationDto {
  @IsEnum(VerificationChannel)
  channel!: VerificationChannel;

  @Matches(/^\d{6}$/, { message: 'code must be 6 digits' })
  code!: string;
}

export class LogoutDto {
  @IsString() @MinLength(20) @MaxLength(256)
  refreshToken!: string;
}

