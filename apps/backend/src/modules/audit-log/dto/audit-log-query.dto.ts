import { IsDateString, IsEnum, IsOptional, IsString, IsUUID, MaxLength } from 'class-validator';
import { PrincipalType } from '../../../generated/prisma/enums.js';
import { PaginationQueryDto } from '../../../common/pagination/pagination.js';

export class AuditLogQueryDto extends PaginationQueryDto {
  @IsOptional() @IsEnum(PrincipalType)
  actorType?: PrincipalType;

  @IsOptional() @IsUUID()
  actorId?: string;

  /** Exact action, or a prefix ending in "." (e.g. "qr."). */
  @IsOptional() @IsString() @MaxLength(100)
  action?: string;

  @IsOptional() @IsString() @MaxLength(100)
  entityType?: string;

  @IsOptional() @IsString() @MaxLength(100)
  entityId?: string;

  @IsOptional() @IsDateString()
  from?: string;

  @IsOptional() @IsDateString()
  to?: string;
}
