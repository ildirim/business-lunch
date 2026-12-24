import { type ExecutionContext, SetMetadata } from '@nestjs/common';

export const SENSITIVE_RATE_LIMIT_KEY = 'rateLimit:sensitive';

/**
 * Applies the stricter per-IP "auth" throttler in addition to the default one.
 * Use on sign-in, token refresh and other credential-guessing targets.
 */
export const SensitiveRateLimit = () =>
  SetMetadata(SENSITIVE_RATE_LIMIT_KEY, true);

export function isSensitiveRoute(context: ExecutionContext): boolean {
  return (
    Reflect.getMetadata(SENSITIVE_RATE_LIMIT_KEY, context.getHandler()) ===
      true ||
    Reflect.getMetadata(SENSITIVE_RATE_LIMIT_KEY, context.getClass()) === true
  );
}
