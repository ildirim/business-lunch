import { SetMetadata } from '@nestjs/common';
import { IS_PUBLIC_KEY } from '../constants.js';

/** Opens a route (or controller) to unauthenticated callers. */
export const Public = () => SetMetadata(IS_PUBLIC_KEY, true);
