import { Injectable } from '@nestjs/common';
import { requestContext } from '../../common/security/request-context';
import type { Prisma, PrincipalType } from '../../generated/prisma/client';
import type { Db } from '../../infrastructure/prisma/prisma.module';

export interface AuditEntry {
  action: string;
  entityType: string;
  entityId?: string;
  metadata?: Prisma.InputJsonObject;
  /** Only when nobody is signed in yet, e.g. during login. */
  actor?: { type: PrincipalType; id: string };
}

@Injectable()
export class AuditService {
  /** Pass the open transaction so that the change and its audit record succeed or fail together. */
  async record(db: Db, entry: AuditEntry): Promise<void> {
    const { principal, requestId, ipAddress } = requestContext.get();
    await db.auditLog.create({
      data: {
        actorType: entry.actor?.type ?? principal?.type,
        actorId: entry.actor?.id ?? principal?.id,
        action: entry.action,
        entityType: entry.entityType,
        entityId: entry.entityId,
        metadata: entry.metadata,
        requestId,
        ipAddress,
      },
    });
  }
}
