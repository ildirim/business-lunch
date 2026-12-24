import { PartialType } from '@nestjs/swagger';
import { IsInt, IsOptional, IsString, IsUrl, Max, MaxLength, Min, MinLength } from 'class-validator';
import { Trim } from '../../../common/validation/validators.js';

export class CreateMenuItemDto {
  @Trim() @IsString() @MinLength(1) @MaxLength(200)
  name!: string;

  @IsOptional() @Trim() @IsString() @MaxLength(2000)
  description?: string;

  @IsOptional() @IsUrl({ protocols: ['https'], require_protocol: true }) @MaxLength(2000)
  imageUrl?: string;

  @IsOptional() @IsInt() @Min(0) @Max(1000)
  displayOrder?: number;
}

export class UpdateMenuItemDto extends PartialType(CreateMenuItemDto) {}
