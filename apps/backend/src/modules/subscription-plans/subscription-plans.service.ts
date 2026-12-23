import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../infrastructure/prisma/prisma.module';
import { AuditService } from '../audit-logs/audit.service';
import type { CreatePlanDto, UpdatePlanDto } from './subscription-plans.dto';

@Injectable()
export class SubscriptionPlansService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditService,
  ) {}

  listAll() {
    return this.prisma.subscriptionPlan.findMany({
      include: { _count: { select: { menus: true, subscriptions: true } } },
      orderBy: [{ tier: 'asc' }, { priceMinor: 'asc' }],
    });
  }

  listOnSale() {
    return this.prisma.subscriptionPlan.findMany({
      where: { isActive: true },
      include: { _count: { select: { menus: true } } },
      orderBy: [{ tier: 'asc' }, { priceMinor: 'asc' }],
    });
  }

  create(dto: CreatePlanDto) {
    return this.prisma.$transaction(async (tx) => {
      const plan = await tx.subscriptionPlan.create({ data: dto });
      await this.audit.record(tx, {
        action: 'plan.created',
        entityType: 'SubscriptionPlan',
        entityId: plan.id,
        metadata: { ...dto },
      });
      return plan;
    });
  }

  update(id: string, dto: UpdatePlanDto) {
    return this.prisma.$transaction(async (tx) => {
      const plan = await tx.subscriptionPlan.update({ where: { id }, data: dto });
      await this.audit.record(tx, {
        action: 'plan.updated',
        entityType: 'SubscriptionPlan',
        entityId: id,
        metadata: { ...dto },
      });
      return plan;
    });
  }
}
