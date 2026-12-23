import { PartialType } from '@nestjs/swagger';
import { IsEnum, IsOptional, IsString, Length, Matches, MaxLength } from 'class-validator';
import { OptionalNotNull } from '../../common/http/optional-not-null';
import { Trim } from '../../common/http/transforms';
import { PartnerStatus } from '../../generated/prisma/enums';

export class CreateRestaurantDto {
  @Trim()
  @IsString()
  @Length(2, 160)
  name: string;

  @Trim()
  @IsString()
  @Length(2, 200)
  legalName: string;

  @Trim()
  @Matches(/^[A-Za-z0-9-]{4,32}$/)
  taxId: string;

  @Trim()
  @IsString()
  @MaxLength(2000)
  @IsOptional()
  description?: string;
}

export class UpdateRestaurantDto extends PartialType(CreateRestaurantDto, {
  skipNullProperties: false,
}) {
  @IsEnum(PartnerStatus)
  @OptionalNotNull()
  status?: PartnerStatus;
}
