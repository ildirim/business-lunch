import type { AuthenticatedPrincipal } from './principal.js';

declare module 'express-serve-static-core' {
  interface Request {
    requestId?: string;
    principal?: AuthenticatedPrincipal;
  }
}
