import { ArrayNotEmpty, ArrayUnique, IsIn, IsString, Length, Matches } from 'class-validator';
import { Trim, TrimUpper } from '../../common/http/transforms';
import { ALL_ADMIN_PERMISSIONS, type AdminPermission } from '../../common/security/permissions';

export class CreateRoleDto {
  @TrimUpper()
  @Matches(/^[A-Z][A-Z0-9_]{2,40}$/)
  code: string;

  @Trim()
  @IsString()
  @Length(2, 80)
  name: string;

  @ArrayNotEmpty()
  @ArrayUnique()
  @IsIn(ALL_ADMIN_PERMISSIONS, { each: true })
  permissions: AdminPermission[];
}
