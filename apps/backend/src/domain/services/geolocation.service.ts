import { Injectable } from '@nestjs/common';
import type { PrincipalType } from '../../generated/prisma/enums.js';
import { AppError } from '../../common/errors/app-error.js';
import type { Coordinates } from '../../common/geo/haversine.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { AppConfigService } from '../../config/app-config.service.js';
import { RedisService } from '../../infrastructure/redis/redis.service.js';
import { AuditLogService } from '../../modules/audit-log/audit-log.service.js';
import { evaluateLocation, type GeofencePolicy, type LocationEvaluation, type LocationFailure, type PreviousFix, type ReportedLocation } from '../geolocation.js';

const MESSAGES: Record<LocationFailure, string> = {
  LOCATION_MOCKED: 'Mock locations are not allowed. Turn off location spoofing and try again.',
  LOCATION_ACCURACY_INVALID: 'The reported location accuracy is invalid.',
  LOCATION_ACCURACY_TOO_LOW: 'Your location is not precise enough. Move to an open area and try again.',
  LOCATION_STALE: 'Your location is outdated. Refresh your location and try again.',
  LOCATION_TIMESTAMP_IN_FUTURE: 'The location timestamp is invalid. Check your device clock.',
  LOCATION_IMPOSSIBLE_TRAVEL: 'Your location changed implausibly fast and was rejected.',
  LOCATION_OUT_OF_RANGE: 'You must be at the restaurant to use this lunch.',
};

const LAST_FIX_TTL_SECONDS = 6 * 3600;

/** Geofence verification with audit of suspicious attempts. */
@Injectable()
export class GeolocationService {
  constructor(
    private readonly config: AppConfigService,
    private readonly redis: RedisService,
    private readonly audit: AuditLogService,
  ) {}

  get policy(): GeofencePolicy {
    return {
      maxDistanceMeters: this.config.get('GEOFENCE_RADIUS_METERS'),
      maxAccuracyMeters: this.config.get('GEO_MAX_ACCURACY_METERS'),
      maxLocationAgeSeconds: this.config.get('GEO_MAX_LOCATION_AGE_SECONDS'),
      maxFutureSkewSeconds: 10,
      maxSpeedKmh: this.config.get('GEO_MAX_SPEED_KMH'),
    };
  }

  /**
   * Verifies `reported` is within the geofence of `target`. Throws a 422 with the failure code (and
   * distance details) when it is not; suspicious failures are written to the audit log.
   */
  async verify(input: {
    principalType: PrincipalType;
    principalId: string;
    reported: ReportedLocation;
    target: Coordinates;
    targetId: string;
    now: Date;
    purpose: string;
    request?: RequestMeta;
  }): Promise<LocationEvaluation> {
    const key = `geo:last:${input.principalType}:${input.principalId}`;
    const previous = this.parsePrevious(await this.redis.client.get(key));
    const evaluation = evaluateLocation(input.reported, input.target, this.policy, input.now, previous);

    if (evaluation.suspicious) {
      await this.audit.record({
        actorType: input.principalType,
        actorId: input.principalId,
        action: 'geo.suspicious_location',
        entityType: 'RestaurantBranch',
        entityId: input.targetId,
        metadata: {
          purpose: input.purpose,
          failure: evaluation.failure,
          distanceMeters: evaluation.distanceMeters,
          accuracyMeters: input.reported.accuracyMeters,
          capturedAt: input.reported.capturedAt.toISOString(),
          isMocked: input.reported.isMocked ?? null,
        },
        request: input.request,
      });
    }
    if (!evaluation.ok && evaluation.failure) {
      throw AppError.unprocessable(MESSAGES[evaluation.failure], evaluation.failure, {
        distanceMeters: evaluation.distanceMeters,
        maxDistanceMeters: this.policy.maxDistanceMeters,
        accuracyMeters: input.reported.accuracyMeters,
      });
    }

    await this.redis.client.set(
      key,
      JSON.stringify({ latitude: input.reported.latitude, longitude: input.reported.longitude, at: input.reported.capturedAt.toISOString() }),
      'EX',
      LAST_FIX_TTL_SECONDS,
    );
    return evaluation;
  }

  private parsePrevious(raw: string | null): PreviousFix | null {
    if (!raw) return null;
    try {
      const value = JSON.parse(raw) as { latitude: number; longitude: number; at: string };
      return { latitude: value.latitude, longitude: value.longitude, at: new Date(value.at) };
    } catch {
      return null;
    }
  }
}
