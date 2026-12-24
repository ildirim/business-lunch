import type { PrincipalType } from '../../generated/prisma/enums.js';

export type AuthPrincipalType = Exclude<PrincipalType, 'SYSTEM'>;

/** The authenticated caller, attached to the request by the JWT guard. */
export interface AuthenticatedPrincipal {
  type: AuthPrincipalType;
  id: string;
  /** Refresh-token family of the current sign-in. */
  sessionId: string;
  /** Device the session is bound to (UserDevice.id for users, scanner device id for staff). */
  sessionDeviceId: string | null;
  permissions: ReadonlySet<string>;
  /** Restaurant staff: their restaurant. */
  restaurantId?: string;
  /** Restaurant staff: branches they may operate. Never empty for an active staff principal. */
  branchIds?: readonly string[];
}
