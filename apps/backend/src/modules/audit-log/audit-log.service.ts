import { Injectable, Logger } from '@nestjs/common';
import type { Prisma } from '../../generated/prisma/client.js';
import type { PrincipalType } from '../../generated/prisma/enums.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import {
  PrismaService,
  type TransactionClient,
} from '../../infrastructure/database/prisma.service.js';

export interface AuditEntry {
  actorType: PrincipalType;
  actorId?: string | null;
  action: string;
  entityType: string;
  entityId?: string | null;
  before?: Prisma.InputJsonValue;
  after?: Prisma.InputJsonValue;
  metadata?: Prisma.InputJsonValue;
  request?: RequestMeta;
}

/**
 * Append-only audit trail. Pass the transaction client when the audited change is written
 * in a transaction, so the audit row commits (or rolls back) together with it.
 */
@Injectable()
export class AuditLogService {
  private readonly logger = new Logger(AuditLogService.name);

  constructor(private readonly prisma: PrismaService) {}

  async record(entry: AuditEntry, tx?: TransactionClient): Promise<void> {
    const client = tx ?? this.prisma;
    await client.auditLog.create({
      data: {
        actorType: entry.actorType,
        actorId: entry.actorId ?? null,
        action: entry.action,
        entityType: entry.entityType,
        entityId: entry.entityId ?? null,
        before: entry.before,
        after: entry.after,
        metadata: entry.metadata,
        ipAddress: entry.request?.ipAddress,
        userAgent: entry.request?.userAgent,
        requestId: entry.request?.requestId,
      },
    });
    this.logger.log({
      message: 'audit',
      action: entry.action,
      entityType: entry.entityType,
      entityId: entry.entityId,
      actorType: entry.actorType,
      actorId: entry.actorId,
      requestId: entry.request?.requestId,
    });
  }
}
