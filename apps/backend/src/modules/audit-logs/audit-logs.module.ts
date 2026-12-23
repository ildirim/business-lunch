import { Controller, Get, Global, Module, Query } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { IsOptional, IsString, IsUUID, MaxLength } from 'class-validator';
import { Page, PageQuery, toSkipTake } from '../../common/http/pagination';
import { AllowFor, RequirePermissions } from '../../common/security/decorators';
import { PrismaService } from '../../infrastructure/prisma/prisma.module';
import { AuditService } from './audit.service';

class AuditQuery extends PageQuery {
  @IsString()
  @MaxLength(80)
  @IsOptional()
  action?: string;

  @IsString()
  @MaxLength(80)
  @IsOptional()
  entityId?: string;

  @IsUUID()
  @IsOptional()
  actorId?: string;
}

@ApiTags('Admin: audit logs')
@AllowFor('ADMIN')
@Controller('admin/audit-logs')
class AuditLogsController {
  constructor(private readonly prisma: PrismaService) {}

  @Get()
  @RequirePermissions('audit:read')
  async list(@Query() query: AuditQuery) {
    const where = { action: query.action, entityId: query.entityId, actorId: query.actorId };
    const [items, total] = await Promise.all([
      this.prisma.auditLog.findMany({
        where,
        orderBy: { createdAt: 'desc' },
        ...toSkipTake(query),
      }),
      this.prisma.auditLog.count({ where }),
    ]);
    return new Page(items, total, query);
  }
}

@Global()
@Module({
  controllers: [AuditLogsController],
  providers: [AuditService],
  exports: [AuditService],
})
export class AuditLogsModule {}
