import { IsEmail, IsEnum, IsString, Length, Matches, MaxLength } from 'class-validator';
import { Trim, TrimLower } from '../../common/http/transforms';
import { CompanyStatus } from '../../generated/prisma/enums';

export class RegisterCompanyDto {
  @Trim()
  @IsString()
  @Length(2, 160)
  name: string;

  @Trim()
  @Matches(/^[A-Za-z0-9-]{4,32}$/)
  taxId: string;

  @Trim()
  @IsString()
  @Length(2, 120)
  contactName: string;

  @TrimLower()
  @IsEmail()
  @MaxLength(254)
  contactEmail: string;

  @Matches(/^\+[1-9]\d{6,14}$/)
  contactPhone: string;
}

export class CompanyStatusDto {
  @IsEnum(CompanyStatus)
  status: CompanyStatus;
}
