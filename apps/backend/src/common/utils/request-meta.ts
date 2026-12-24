import type { Request } from 'express';

export interface RequestMeta {
  ipAddress?: string;
  userAgent?: string;
  requestId?: string;
}

export function requestMeta(request: Request): RequestMeta {
  return {
    ipAddress: request.ip,
    userAgent: request.header('user-agent')?.slice(0, 512),
    requestId: request.requestId,
  };
}
