import type { RestaurantBranch } from '../../generated/prisma/client.js';

/** Coordinates are exposed as numbers; everything else as stored. */
export function presentBranch<T extends Pick<RestaurantBranch, 'latitude' | 'longitude'>>(branch: T) {
  return { ...branch, latitude: Number(branch.latitude), longitude: Number(branch.longitude) };
}
