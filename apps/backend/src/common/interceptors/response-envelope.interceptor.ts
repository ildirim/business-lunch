import {
  type CallHandler,
  type ExecutionContext,
  Injectable,
  type NestInterceptor,
  StreamableFile,
} from '@nestjs/common';
import type { Request } from 'express';
import { map, type Observable } from 'rxjs';

export interface ApiSuccessBody<T> {
  success: true;
  data: T;
  requestId?: string;
  timestamp: string;
}

/** Wraps every JSON success response in `{ success, data, requestId, timestamp }`. */
@Injectable()
export class ResponseEnvelopeInterceptor<T> implements NestInterceptor<
  T,
  ApiSuccessBody<T> | T
> {
  intercept(
    context: ExecutionContext,
    next: CallHandler<T>,
  ): Observable<ApiSuccessBody<T> | T> {
    if (context.getType() !== 'http') {
      return next.handle();
    }
    const request = context.switchToHttp().getRequest<Request>();
    return next.handle().pipe(
      map((data) => {
        if (data instanceof StreamableFile) {
          return data;
        }
        return {
          success: true as const,
          data: (data ?? null) as T,
          requestId: request.requestId,
          timestamp: new Date().toISOString(),
        };
      }),
    );
  }
}
