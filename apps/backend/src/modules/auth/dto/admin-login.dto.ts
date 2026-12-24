import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import { IsEmail, IsIn, IsOptional, IsString, MaxLength, MinLength } from 'class-validator';

export class AdminLoginDto {
  @ApiProperty({ example: 'admin@example.com' })
  @Transform(({ value }: { value: unknown }) =>
    typeof value === 'string' ? value.trim().toLowerCase() : value,
  )
  @IsEmail()
  @MaxLength(320)
  email!: string;

  @ApiProperty({ minLength: 1, maxLength: 1024 })
  @IsString()
  @MinLength(1)
  @MaxLength(1024)
  password!: string;
}

/**
 * `cookie`: the refresh token is delivered only in an httpOnly, SameSite=Strict cookie scoped to
 * /auth/admin and omitted from the JSON body (used by the admin dashboard). `body` (default): the
 * token is returned in the response body (API clients and scripts).
 */
export type AdminSessionMode = 'cookie' | 'body';

export class AdminSessionOptionDto {
  @ApiPropertyOptional({ enum: ['cookie', 'body'], default: 'body' })
  @IsOptional()
  @IsIn(['cookie', 'body'])
  session?: AdminSessionMode;
}

export class AdminLoginWithSessionDto extends AdminLoginDto {
  @ApiPropertyOptional({ enum: ['cookie', 'body'], default: 'body' })
  @IsOptional()
  @IsIn(['cookie', 'body'])
  session?: AdminSessionMode;
}

export class AdminRefreshDto extends AdminSessionOptionDto {
  /** Omit when the refresh token travels in the session cookie. */
  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  @MinLength(20)
  @MaxLength(256)
  refreshToken?: string;
}
