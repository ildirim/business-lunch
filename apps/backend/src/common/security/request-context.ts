import { AsyncLocalStorage } from 'node:async_hooks';
import type { NextFunction, Request, Response } from 'express';
import type { Principal } from './principal';

interface Context {
  requestId: string;
  ipAddress?: string;
  userAgent?: string;
  principal?: Principal;
}

/** The id the logger gave the request; also returned in X-Request-Id. */
export const requestIdOf = (req: { id?: unknown }): string =>
  typeof req.id === 'string' ? req.id : 'unknown';

const storage = new AsyncLocalStorage<Context>();

/** Makes request id, address and actor available to the audit log without passing them around. */
export const requestContext = {
  middleware(this: void, req: Request, _res: Response, next: NextFunction): void {
    storage.run(
      {
        requestId: requestIdOf(req),
        ipAddress: req.ip,
        userAgent: req.get('user-agent')?.slice(0, 300),
      },
      next,
    );
  },
  get: (): Partial<Context> => storage.getStore() ?? {},
  setPrincipal(principal: Principal): void {
    const store = storage.getStore();
    if (store) store.principal = principal;
  },
};
