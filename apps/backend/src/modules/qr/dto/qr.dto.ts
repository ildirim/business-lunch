import { Type } from 'class-transformer';
import { IsBoolean, IsDateString, IsDefined, IsNumber, IsObject, IsOptional, IsString, IsUUID, Max, MaxLength, Min, MinLength, ValidateNested } from 'class-validator';
import { IsDateOnly } from '../../../common/validation/validators.js';

export class LocationDto {
  @IsNumber() @Min(-90) @Max(90)
  latitude!: number;

  @IsNumber() @Min(-180) @Max(180)
  longitude!: number;

  /** Horizontal accuracy radius reported by the OS, meters. */
  @IsNumber() @Min(0) @Max(100_000)
  accuracyMeters!: number;

  /** When the fix was taken (ISO 8601, device clock). */
  @IsDateString({ strict: true })
  capturedAt!: string;

  /** Mock-location flag from the OS (Android `Location.isMock()`, iOS `sourceInformation.isSimulatedBySoftware`). */
  @IsOptional() @IsBoolean()
  isMocked?: boolean;
}

export class GenerateQrDto {
  @IsUUID()
  branchId!: string;

  @IsUUID()
  lunchMenuId!: string;

  @IsDefined() @IsObject() @ValidateNested() @Type(() => LocationDto)
  location!: LocationDto;
}

export class ScanQrDto {
  /** The full string encoded in the customer's QR code. */
  @IsString() @MinLength(20) @MaxLength(1024)
  qrPayload!: string;

  /** The branch where the scan happens (must be one of your branches). */
  @IsUUID()
  branchId!: string;

  /** Location of the scanning device. */
  @IsDefined() @IsObject() @ValidateNested() @Type(() => LocationDto)
  scannerLocation!: LocationDto;
}

export class ConfirmQrDto {
  @IsUUID()
  verificationId!: string;
}

/** Scan activity of the staff member's branches over branch-local dates (inclusive). */
export class ScanActivityQueryDto {
  @IsOptional() @IsDateOnly()
  from?: string;

  @IsOptional() @IsDateOnly()
  to?: string;

  @IsOptional() @IsUUID()
  branchId?: string;
}
