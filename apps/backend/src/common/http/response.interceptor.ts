import {
  CallHandler,
  ExecutionContext,
  Injectable,
  NestInterceptor,
  SetMetadata,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import type { Request } from 'express';
import { map, Observable } from 'rxjs';
import { requestIdOf } from '../security/request-context';
import { Page } from './pagination';

const RAW_RESPONSE = 'rawResponse';
/** Opts out of the envelope. Only for health probes, whose format is set by their consumers. */
export const RawResponse = () => SetMetadata(RAW_RESPONSE, true);

/** Wraps every success as { success, data, meta?, requestId, timestamp }. */
@Injectable()
export class ResponseInterceptor implements NestInterceptor {
  constructor(private readonly reflector: Reflector) {}

  intercept(context: ExecutionContext, next: CallHandler): Observable<unknown> {
    if (
      this.reflector.getAllAndOverride<boolean>(RAW_RESPONSE, [
        context.getHandler(),
        context.getClass(),
      ])
    ) {
      return next.handle();
    }
    const request = context.switchToHttp().getRequest<Request>();
    return next.handle().pipe(
      map((result: unknown) => ({
        success: true,
        ...(result instanceof Page
          ? { data: result.items as unknown[], meta: result.meta }
          : { data: result ?? null }),
        requestId: requestIdOf(request),
        timestamp: new Date().toISOString(),
      })),
    );
  }
}
