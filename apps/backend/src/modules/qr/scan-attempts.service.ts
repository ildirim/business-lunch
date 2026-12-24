import { Injectable, Logger } from '@nestjs/common';
import type { QrScanOutcome } from '../../generated/prisma/client.js';
import { AppError } from '../../common/errors/app-error.js';
import { Clock } from '../../common/clock/clock.js';
import { dateOnly, toLocalDateTime } from '../../common/time/local-time.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { AppConfigService } from '../../config/app-config.service.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';

/** Rejected scans by one staff member within the window that trigger a suspicious-activity audit entry. */
export const SUSPICIOUS_REJECTIONS = 5;
export const SUSPICIOUS_WINDOW_MS = 5 * 60_000;

export interface AttemptInput {
  principal: AuthenticatedPrincipal;
  branchId: string;
  outcome: QrScanOutcome;
  qrTokenId?: string | null;
  errorCode?: string | null;
  request: RequestMeta;
}

/**
 * Records every partner scan and confirmation attempt. Recording never blocks or fails a scan:
 * errors are logged and swallowed. Repeated rejections by the same staff member are flagged in
 * the audit log for review.
 */
@Injectable()
export class ScanAttemptsService {
  private readonly logger = new Logger(ScanAttemptsService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditLogService,
    private readonly config: AppConfigService,
    private readonly clock: Clock,
  ) {}

  async record(input: AttemptInput): Promise<void> {
    const { principal, branchId } = input;
    // Attempts are only recorded for the staff member's own branches (others are rejected earlier).
    if (principal.type !== 'RESTAURANT_STAFF' || !principal.restaurantId || !principal.branchIds?.includes(branchId)) return;
    try {
      const branch = await this.prisma.restaurantBranch.findFirst({ where: { id: branchId, restaurantId: principal.restaurantId }, select: { timezone: true } });
      if (!branch) return;
      const now = this.clock.now();
      await this.prisma.qrScanAttempt.create({
        data: {
          restaurantId: principal.restaurantId,
          branchId,
          staffId: principal.id,
          qrTokenId: input.qrTokenId ?? null,
          outcome: input.outcome,
          errorCode: input.outcome === 'REJECTED' || input.outcome === 'CONFIRM_REJECTED' ? (input.errorCode ?? 'UNKNOWN') : null,
          localDate: dateOnly(toLocalDateTime(now, branch.timezone).date),
          createdAt: now,
        },
      });
      if (input.outcome === 'REJECTED') await this.flagIfSuspicious(principal, branchId, now, input.request);
    } catch (error) {
      this.logger.warn({ message: 'could not record scan attempt', error: (error as Error).message });
    }
  }

  private async flagIfSuspicious(principal: AuthenticatedPrincipal, branchId: string, now: Date, request: RequestMeta): Promise<void> {
    const since = new Date(now.getTime() - SUSPICIOUS_WINDOW_MS);
    const rejected = await this.prisma.qrScanAttempt.count({ where: { staffId: principal.id, outcome: 'REJECTED', createdAt: { gte: since } } });
    // Exactly at the threshold, so one burst produces one entry.
    if (rejected !== SUSPICIOUS_REJECTIONS) return;
    await this.audit.record({
      actorType: 'RESTAURANT_STAFF',
      actorId: principal.id,
      action: 'qr.suspicious_scan_activity',
      entityType: 'RestaurantBranch',
      entityId: branchId,
      metadata: { rejectedScans: rejected, windowMinutes: SUSPICIOUS_WINDOW_MS / 60_000 },
      request,
    });
  }

  /** Scan outcomes for the staff member's branches over branch-local dates, plus codes awaiting confirmation now. */
  async activity(principal: AuthenticatedPrincipal, query: { from?: string; to?: string; branchId?: string }) {
    const branchIds = [...(principal.branchIds ?? [])];
    if (query.branchId && !branchIds.includes(query.branchId)) throw AppError.notFound('Branch not found', 'BRANCH_NOT_FOUND');
    const scope = { restaurantId: principal.restaurantId, branchId: query.branchId ? query.branchId : { in: branchIds } };
    const dates =
      query.from || query.to ? { localDate: { ...(query.from ? { gte: dateOnly(query.from) } : {}), ...(query.to ? { lte: dateOnly(query.to) } : {}) } } : {};
    const verificationWindow = new Date(this.clock.now().getTime() - this.config.get('QR_VERIFICATION_TTL_SECONDS') * 1000);
    const [byOutcome, byCode, pending] = await Promise.all([
      this.prisma.qrScanAttempt.groupBy({ by: ['outcome'], where: { ...scope, ...dates }, _count: { _all: true } }),
      this.prisma.qrScanAttempt.groupBy({
        by: ['errorCode'],
        where: { ...scope, ...dates, outcome: { in: ['REJECTED', 'CONFIRM_REJECTED'] } },
        _count: { _all: true },
        orderBy: { _count: { errorCode: 'desc' } },
      }),
      this.prisma.qrToken.count({ where: { branchId: scope.branchId, branch: { restaurantId: principal.restaurantId }, status: 'SCANNED', scannedAt: { gte: verificationWindow } } }),
    ]);
    const count = (outcome: QrScanOutcome) => byOutcome.find((o) => o.outcome === outcome)?._count._all ?? 0;
    return {
      scans: {
        verified: count('VERIFIED'),
        rejected: count('REJECTED'),
        confirmed: count('CONFIRMED'),
        confirmRejected: count('CONFIRM_REJECTED'),
      },
      failedByCode: byCode.map((c) => ({ code: c.errorCode ?? 'UNKNOWN', count: c._count._all })),
      pendingConfirmations: pending,
    };
  }
}
