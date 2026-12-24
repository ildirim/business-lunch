import { type ExecutionContext, Injectable } from '@nestjs/common';
import { ThrottlerGuard, type ThrottlerLimitDetail } from '@nestjs/throttler';
import type { Request, Response } from 'express';

/**
 * Rate limits per authenticated principal, falling back to client IP for anonymous calls.
 * Registered after the JWT guard so `request.principal` is already populated.
 */
@Injectable()
export class PrincipalThrottlerGuard extends ThrottlerGuard {
  protected override async getTracker(
    request: Record<string, unknown>,
  ): Promise<string> {
    const req = request as unknown as Request;
    return req.principal
      ? `${req.principal.type}:${req.principal.id}`
      : `ip:${req.ip ?? 'unknown'}`;
  }

  /**
   * Named throttlers (e.g. the sign-in "auth" bucket) only emit `Retry-After-<name>`; clients and
   * proxies understand the standard `Retry-After`, so it is always set as well.
   */
  protected override async throwThrottlingException(context: ExecutionContext, detail: ThrottlerLimitDetail): Promise<void> {
    const response = context.switchToHttp().getResponse<Response>();
    response.header('Retry-After', String(Math.max(1, Math.ceil(detail.timeToBlockExpire))));
    return super.throwThrottlingException(context, detail);
  }
}
