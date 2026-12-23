import { PartialType } from '@nestjs/swagger';
import { IsEnum, IsNumber, IsOptional, IsString, Length, Matches, Max, Min } from 'class-validator';
import { OptionalNotNull } from '../../common/http/optional-not-null';
import { Trim } from '../../common/http/transforms';
import { PartnerStatus } from '../../generated/prisma/enums';

export class CreateBranchDto {
  @Trim()
  @IsString()
  @Length(2, 160)
  name: string;

  @Trim()
  @IsString()
  @Length(3, 300)
  address: string;

  @Trim()
  @IsString()
  @Length(2, 100)
  city: string;

  @IsNumber({ maxDecimalPlaces: 6 })
  @Min(-90)
  @Max(90)
  latitude: number;

  @IsNumber({ maxDecimalPlaces: 6 })
  @Min(-180)
  @Max(180)
  longitude: number;

  @Matches(/^\+[1-9]\d{6,14}$/)
  @IsOptional()
  phone?: string;
}

export class UpdateBranchDto extends PartialType(CreateBranchDto, { skipNullProperties: false }) {
  @IsEnum(PartnerStatus)
  @OptionalNotNull()
  status?: PartnerStatus;
}
