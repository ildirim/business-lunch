import { IsBoolean } from 'class-validator';
import { OptionalNotNull } from '../../common/http/optional-not-null';

export class AssignMenuDto {
  /** Confirms that a menu above the plan's tier is meant to be included. */
  @IsBoolean()
  @OptionalNotNull()
  tierOverride: boolean = false;
}
