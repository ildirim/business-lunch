export interface LunchLimits {
  dailyLunchLimit: number | null;
  monthlyLunchLimit: number | null;
  totalLunchLimit: number | null;
}

export interface LunchUsage {
  today: number;
  thisMonth: number;
  total: number;
}

export type LimitViolation = 'DAILY_LIMIT_REACHED' | 'MONTHLY_LIMIT_REACHED' | 'TOTAL_LIMIT_REACHED';

export interface LimitEvaluation {
  allowed: boolean;
  violation: LimitViolation | null;
  /** Remaining lunches per window; null = unlimited. */
  remaining: { today: number | null; thisMonth: number | null; total: number | null };
}

const remainingOf = (limit: number | null, used: number) => (limit == null ? null : Math.max(0, limit - used));

/** A null limit is unlimited. The most restrictive window is reported first (total, month, day). */
export function evaluateLunchLimits(limits: LunchLimits, usage: LunchUsage): LimitEvaluation {
  const remaining = {
    today: remainingOf(limits.dailyLunchLimit, usage.today),
    thisMonth: remainingOf(limits.monthlyLunchLimit, usage.thisMonth),
    total: remainingOf(limits.totalLunchLimit, usage.total),
  };
  const violation: LimitViolation | null =
    remaining.total === 0
      ? 'TOTAL_LIMIT_REACHED'
      : remaining.thisMonth === 0
        ? 'MONTHLY_LIMIT_REACHED'
        : remaining.today === 0
          ? 'DAILY_LIMIT_REACHED'
          : null;
  return { allowed: violation === null, violation, remaining };
}
