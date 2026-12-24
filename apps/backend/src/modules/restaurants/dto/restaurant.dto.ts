import { PartialType } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { IsEmail, IsEnum, IsIn, IsNumber, IsOptional, IsString, IsUrl, Max, MaxLength, Min, MinLength, ValidateIf } from 'class-validator';
import { RestaurantStatus } from '../../../generated/prisma/enums.js';
import { PaginationQueryDto } from '../../../common/pagination/pagination.js';
import { IsPhone, ToBoolean, Trim } from '../../../common/validation/validators.js';

export class CreateRestaurantDto {
  @Trim() @IsString() @MinLength(2) @MaxLength(200)
  name!: string;

  @IsOptional() @Trim() @IsString() @MaxLength(255)
  legalName?: string;

  @IsOptional() @Trim() @IsString() @MaxLength(64)
  taxId?: string;

  @IsOptional() @Trim() @IsString() @MaxLength(4000)
  description?: string;

  @IsOptional() @IsUrl({ protocols: ['https'], require_protocol: true }) @MaxLength(2000)
  logoUrl?: string;

  @IsOptional() @Trim(true) @IsEmail() @MaxLength(320)
  contactEmail?: string;

  @IsOptional() @IsPhone()
  contactPhone?: string;

  @IsOptional() @IsUrl({ require_protocol: true }) @MaxLength(500)
  website?: string;

  @IsOptional() @IsEnum(RestaurantStatus)
  status?: RestaurantStatus;
}

export class UpdateRestaurantDto extends PartialType(CreateRestaurantDto) {}

export class SetRestaurantStatusDto {
  @IsEnum(RestaurantStatus)
  status!: RestaurantStatus;
}

export class RestaurantQueryDto extends PaginationQueryDto {
  @IsOptional() @IsEnum(RestaurantStatus)
  status?: RestaurantStatus;

  /** Restaurants with at least one branch in this city. */
  @IsOptional() @Trim() @IsString() @MaxLength(120)
  city?: string;

  @IsOptional() @IsIn(['createdAt', 'name', 'status'])
  sortBy: 'createdAt' | 'name' | 'status' = 'createdAt';
}

/** Subscriber restaurant search. */
export class DiscoveryQueryDto extends PaginationQueryDto {
  /** Your position (required for radius filtering and distance sorting). */
  @ValidateIf((q: DiscoveryQueryDto) => q.longitude !== undefined || q.latitude !== undefined)
  @Type(() => Number) @IsNumber() @Min(-90) @Max(90)
  latitude?: number;

  @ValidateIf((q: DiscoveryQueryDto) => q.latitude !== undefined || q.longitude !== undefined)
  @Type(() => Number) @IsNumber() @Min(-180) @Max(180)
  longitude?: number;

  /** Search radius around latitude/longitude, km (default 5). */
  @IsOptional() @Type(() => Number) @IsNumber() @Min(0.1) @Max(50)
  radiusKm?: number;

  @IsOptional() @Trim() @IsString() @MaxLength(120)
  city?: string;

  @IsOptional() @Trim() @IsString() @MaxLength(120)
  district?: string;

  /** Selected map area (all four bounds required together). */
  @ValidateIf((q: DiscoveryQueryDto) => [q.minLatitude, q.maxLatitude, q.minLongitude, q.maxLongitude].some((v) => v !== undefined))
  @Type(() => Number) @IsNumber() @Min(-90) @Max(90)
  minLatitude?: number;

  @ValidateIf((q: DiscoveryQueryDto) => [q.minLatitude, q.maxLatitude, q.minLongitude, q.maxLongitude].some((v) => v !== undefined))
  @Type(() => Number) @IsNumber() @Min(-90) @Max(90)
  maxLatitude?: number;

  @ValidateIf((q: DiscoveryQueryDto) => [q.minLatitude, q.maxLatitude, q.minLongitude, q.maxLongitude].some((v) => v !== undefined))
  @Type(() => Number) @IsNumber() @Min(-180) @Max(180)
  minLongitude?: number;

  @ValidateIf((q: DiscoveryQueryDto) => [q.minLatitude, q.maxLatitude, q.minLongitude, q.maxLongitude].some((v) => v !== undefined))
  @Type(() => Number) @IsNumber() @Min(-180) @Max(180)
  maxLongitude?: number;

  /** Only restaurants with menus included in your active plan. */
  @IsOptional() @ToBoolean()
  eligibleOnly?: boolean;

  /** Only restaurants serving lunch right now. */
  @IsOptional() @ToBoolean()
  availableNow?: boolean;

  /** `distance` requires latitude/longitude. */
  @IsOptional() @IsIn(['distance', 'name'])
  sortBy?: 'distance' | 'name';
}
