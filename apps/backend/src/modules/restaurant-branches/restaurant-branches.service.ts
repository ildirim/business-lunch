import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../infrastructure/prisma/prisma.module';
import { AuditService } from '../audit-logs/audit.service';
import type { CreateBranchDto, UpdateBranchDto } from './restaurant-branches.dto';

@Injectable()
export class RestaurantBranchesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditService,
  ) {}

  create(restaurantId: string, dto: CreateBranchDto) {
    return this.prisma.$transaction(async (tx) => {
      const branch = await tx.restaurantBranch.create({ data: { ...dto, restaurantId } });
      await this.audit.record(tx, {
        action: 'branch.created',
        entityType: 'RestaurantBranch',
        entityId: branch.id,
        metadata: { restaurantId },
      });
      return branch;
    });
  }

  update(id: string, dto: UpdateBranchDto) {
    return this.prisma.$transaction(async (tx) => {
      const branch = await tx.restaurantBranch.update({ where: { id }, data: dto });
      await this.audit.record(tx, {
        action: 'branch.updated',
        entityType: 'RestaurantBranch',
        entityId: id,
        metadata: { ...dto },
      });
      return branch;
    });
  }
}
