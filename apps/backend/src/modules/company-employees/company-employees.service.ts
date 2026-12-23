import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { Page, PageQuery, toSkipTake } from '../../common/http/pagination';
import { FundingType } from '../../generated/prisma/client';
import { Db, PrismaService } from '../../infrastructure/prisma/prisma.module';
import { AuditService } from '../audit-logs/audit.service';
import { NotificationsService } from '../notifications/notifications.service';
import type { UpdateEmployeeDto } from './company-employees.dto';

export interface Funding {
  companyId: string | null;
  companyShareBps: number;
}

@Injectable()
export class CompanyEmployeesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly notifications: NotificationsService,
    private readonly audit: AuditService,
  ) {}

  async requestMembership(tx: Db, userId: string, joinCode: string): Promise<void> {
    const company = await tx.company.findUnique({ where: { joinCode } });
    if (company?.status !== 'ACTIVE') {
      throw AppError.rule('INVALID_JOIN_CODE', 'The company code is not valid');
    }
    const employee = await tx.companyEmployee.create({ data: { companyId: company.id, userId } });
    await this.audit.record(tx, {
      action: 'company_employee.requested',
      entityType: 'CompanyEmployee',
      entityId: employee.id,
      metadata: { companyId: company.id },
      actor: { type: 'USER', id: userId },
    });
  }

  /** B2C users, and employees who are not (or no longer) approved, pay 100% themselves. */
  async resolveFunding(db: Db, userId: string): Promise<Funding> {
    const employee = await db.companyEmployee.findFirst({
      where: { userId, status: 'ACTIVE', company: { status: 'ACTIVE' } },
    });
    if (!employee || employee.fundingType === FundingType.SELF) {
      return { companyId: null, companyShareBps: 0 };
    }
    return { companyId: employee.companyId, companyShareBps: employee.companyShareBps };
  }

  async list(companyId: string, query: PageQuery) {
    const where = { companyId };
    const [items, total] = await Promise.all([
      this.prisma.companyEmployee.findMany({
        where,
        include: { user: { select: { id: true, fullName: true, email: true } } },
        orderBy: { createdAt: 'desc' },
        ...toSkipTake(query),
      }),
      this.prisma.companyEmployee.count({ where }),
    ]);
    return new Page(items, total, query);
  }

  update(id: string, dto: UpdateEmployeeDto) {
    if (dto.fundingType === FundingType.SHARED && dto.companyShareBps === undefined) {
      throw AppError.rule('SHARE_REQUIRED', 'Shared funding needs the company share');
    }
    const companyShareBps = {
      SELF: 0,
      COMPANY: 10000,
      SHARED: dto.companyShareBps ?? 0,
    }[dto.fundingType];

    return this.prisma.$transaction(async (tx) => {
      const employee = await tx.companyEmployee.update({
        where: { id },
        data: { status: dto.status, fundingType: dto.fundingType, companyShareBps },
        include: { company: { select: { name: true } } },
      });
      await this.audit.record(tx, {
        action: 'company_employee.updated',
        entityType: 'CompanyEmployee',
        entityId: id,
        metadata: { status: dto.status, fundingType: dto.fundingType, companyShareBps },
      });
      await this.notifications.notify(
        tx,
        employee.userId,
        'COMPANY_MEMBERSHIP',
        'Company membership updated',
        `Your membership at ${employee.company.name} is now ${dto.status.toLowerCase()}.`,
      );
      return employee;
    });
  }
}
