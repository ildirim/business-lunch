import { type Coordinates, distanceMeters } from '../common/geo/haversine.js';

export interface ReportedLocation extends Coordinates {
  /** Horizontal accuracy radius reported by the device, meters. */
  accuracyMeters: number;
  /** When the fix was taken (device clock, ISO 8601). */
  capturedAt: Date;
  /** OS-level mock-location flag (Android `isMock`, iOS simulated location), when available. */
  isMocked?: boolean;
}

export interface GeofencePolicy {
  maxDistanceMeters: number;
  maxAccuracyMeters: number;
  maxLocationAgeSeconds: number;
  /** Tolerated device clock drift into the future. */
  maxFutureSkewSeconds: number;
  maxSpeedKmh: number;
}

export type LocationFailure =
  | 'LOCATION_MOCKED'
  | 'LOCATION_ACCURACY_INVALID'
  | 'LOCATION_ACCURACY_TOO_LOW'
  | 'LOCATION_STALE'
  | 'LOCATION_TIMESTAMP_IN_FUTURE'
  | 'LOCATION_IMPOSSIBLE_TRAVEL'
  | 'LOCATION_OUT_OF_RANGE';

export interface PreviousFix extends Coordinates {
  at: Date;
}

export interface LocationEvaluation {
  ok: boolean;
  failure: LocationFailure | null;
  distanceMeters: number;
  /** Failures that indicate tampering rather than an honest mistake; these are audited. */
  suspicious: boolean;
}

const SUSPICIOUS: ReadonlySet<LocationFailure> = new Set([
  'LOCATION_MOCKED',
  'LOCATION_ACCURACY_INVALID',
  'LOCATION_TIMESTAMP_IN_FUTURE',
  'LOCATION_IMPOSSIBLE_TRAVEL',
]);

/**
 * Server-side geofence check (haversine distance) plus anti-spoofing heuristics. GPS can be
 * spoofed; this is a risk control, not proof of presence.
 */
export function evaluateLocation(
  reported: ReportedLocation,
  target: Coordinates,
  policy: GeofencePolicy,
  now: Date,
  previous?: PreviousFix | null,
): LocationEvaluation {
  const distance = distanceMeters(reported, target);
  const result = (failure: LocationFailure | null): LocationEvaluation => ({
    ok: failure === null,
    failure,
    distanceMeters: Math.round(distance * 100) / 100,
    suspicious: failure !== null && SUSPICIOUS.has(failure),
  });

  if (reported.isMocked) return result('LOCATION_MOCKED');
  // A perfect (0 m) or non-finite accuracy is not produced by real GNSS receivers.
  if (!Number.isFinite(reported.accuracyMeters) || reported.accuracyMeters <= 0) return result('LOCATION_ACCURACY_INVALID');
  if (reported.accuracyMeters > policy.maxAccuracyMeters) return result('LOCATION_ACCURACY_TOO_LOW');

  const ageSeconds = (now.getTime() - reported.capturedAt.getTime()) / 1000;
  if (ageSeconds < -policy.maxFutureSkewSeconds) return result('LOCATION_TIMESTAMP_IN_FUTURE');
  if (ageSeconds > policy.maxLocationAgeSeconds) return result('LOCATION_STALE');

  if (previous) {
    const elapsedHours = (reported.capturedAt.getTime() - previous.at.getTime()) / 3_600_000;
    const travelledKm = distanceMeters(previous, reported) / 1000;
    // Ignore jitter below 1 km; flag jumps that need an implausible speed.
    if (travelledKm > 1 && (elapsedHours <= 0 || travelledKm / elapsedHours > policy.maxSpeedKmh)) {
      return result('LOCATION_IMPOSSIBLE_TRAVEL');
    }
  }

  if (distance > policy.maxDistanceMeters) return result('LOCATION_OUT_OF_RANGE');
  return result(null);
}
