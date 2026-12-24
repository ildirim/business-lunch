import { Controller, Get, Param, ParseUUIDPipe, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Prisma } from '../../generated/prisma/client.js';
import { AllowPrincipals, RequirePermissions } from '../../common/decorators/authorization.decorator.js';
import { AppError } from '../../common/errors/app-error.js';
import { pageArgs, toPaginated } from '../../common/pagination/pagination.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { PERMISSIONS } from '../access-control/permissions.js';
import { AuditLogQueryDto } from './dto/audit-log-query.dto.js';

@ApiTags('Admin · Audit logs')
@ApiBearerAuth()
@AllowPrincipals('ADMIN')
@Controller('admin/audit-logs')
export class AuditLogsController {
  constructor(private readonly prisma: PrismaService) {}

  @Get()
  @RequirePermissions(PERMISSIONS.AUDIT_LOGS_READ)
  async list(@Query() query: AuditLogQueryDto) {
    const where: Prisma.AuditLogWhereInput = {
      ...(query.actorType ? { actorType: query.actorType } : {}),
      ...(query.actorId ? { actorId: query.actorId } : {}),
      ...(query.action ? (query.action.endsWith('.') ? { action: { startsWith: query.action } } : { action: query.action }) : {}),
      ...(query.entityType ? { entityType: query.entityType } : {}),
      ...(query.entityId ? { entityId: query.entityId } : {}),
      ...(query.from || query.to
        ? { createdAt: { ...(query.from ? { gte: new Date(query.from) } : {}), ...(query.to ? { lt: new Date(query.to) } : {}) } }
        : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.auditLog.findMany({ where, orderBy: { createdAt: query.sortOrder }, ...pageArgs(query) }),
      this.prisma.auditLog.count({ where }),
    ]);
    return toPaginated(items, total, query);
  }

  @Get(':id')
  @RequirePermissions(PERMISSIONS.AUDIT_LOGS_READ)
  async get(@Param('id', ParseUUIDPipe) id: string) {
    const entry = await this.prisma.auditLog.findUnique({ where: { id } });
    if (!entry) throw AppError.notFound('Audit entry not found');
    return entry;
  }
}
