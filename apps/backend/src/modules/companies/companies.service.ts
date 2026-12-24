import { Injectable } from '@nestjs/common';
import { randomBytes } from 'node:crypto';
import type { Prisma } from '../../generated/prisma/client.js';
import { AppError } from '../../common/errors/app-error.js';
import { Clock } from '../../common/clock/clock.js';
import { orderBy, pageArgs, toPaginated } from '../../common/pagination/pagination.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import type { CompanyQueryDto, CreateCompanyDto, UpdateCompanyDto, UpsertBillingAccountDto } from './dto/company.dto.js';

@Injectable()
export class CompaniesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditLogService,
    private readonly clock: Clock,
  ) {}

  async create(dto: CreateCompanyDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    return this.prisma.runInTransaction(async (tx) => {
      const company = await tx.company.create({ data: { ...dto } });
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'company.created', entityType: 'Company', entityId: company.id, after: dto as unknown as Prisma.InputJsonValue, request },
        tx,
      );
      return company;
    });
  }

  async list(query: CompanyQueryDto) {
    const where: Prisma.CompanyWhereInput = {
      deletedAt: null,
      ...(query.status ? { status: query.status } : {}),
      ...(query.search
        ? {
            OR: [
              { legalName: { contains: query.search, mode: 'insensitive' } },
              { displayName: { contains: query.search, mode: 'insensitive' } },
              { taxId: { contains: query.search, mode: 'insensitive' } },
            ],
          }
        : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.company.findMany({
        where,
        orderBy: orderBy(query.sortBy, query.sortOrder),
        ...pageArgs(query),
        include: { _count: { select: { employees: { where: { status: 'ACTIVE' } } } } },
      }),
      this.prisma.company.count({ where }),
    ]);
    return toPaginated(items, total, query);
  }

  async get(id: string) {
    const company = await this.prisma.company.findFirst({
      where: { id, deletedAt: null },
      include: {
        billingAccount: true,
        _count: { select: { employees: { where: { status: 'ACTIVE' } }, subscriptions: true } },
      },
    });
    if (!company) throw AppError.notFound('Company not found', 'COMPANY_NOT_FOUND');
    return company;
  }

  async update(id: string, dto: UpdateCompanyDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    const before = await this.get(id);
    return this.prisma.runInTransaction(async (tx) => {
      const company = await tx.company.update({ where: { id }, data: { ...dto } });
      await this.audit.record(
        {
          actorType: 'ADMIN',
          actorId: actor.id,
          action: 'company.updated',
          entityType: 'Company',
          entityId: id,
          before: { status: before.status, defaultAllocationType: before.defaultAllocationType },
          after: dto as unknown as Prisma.InputJsonValue,
          request,
        },
        tx,
      );
      return company;
    });
  }

  /** Company verification: only verified (ACTIVE) companies can invite employees or fund subscriptions. */
  async verify(id: string, actor: AuthenticatedPrincipal, request: RequestMeta) {
    const company = await this.get(id);
    if (company.status === 'TERMINATED') {
      throw AppError.conflict('A terminated company cannot be verified', 'COMPANY_TERMINATED');
    }
    return this.prisma.runInTransaction(async (tx) => {
      const updated = await tx.company.update({
        where: { id },
        data: { status: 'ACTIVE', verifiedAt: company.verifiedAt ?? this.clock.now() },
      });
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'company.verified', entityType: 'Company', entityId: id, request },
        tx,
      );
      return updated;
    });
  }

  /** Soft delete: the company is terminated and hidden; history (subscriptions, payments) is kept. */
  async remove(id: string, actor: AuthenticatedPrincipal, request: RequestMeta): Promise<void> {
    await this.get(id);
    await this.prisma.runInTransaction(async (tx) => {
      await tx.company.update({ where: { id }, data: { status: 'TERMINATED', deletedAt: this.clock.now() } });
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'company.deleted', entityType: 'Company', entityId: id, request },
        tx,
      );
    });
  }

  async upsertBillingAccount(id: string, dto: UpsertBillingAccountDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    await this.get(id);
    return this.prisma.runInTransaction(async (tx) => {
      const account = await tx.corporateBillingAccount.upsert({
        where: { companyId: id },
        update: { ...dto },
        create: {
          companyId: id,
          billingReference: `CB-${randomBytes(5).toString('hex').toUpperCase()}`,
          ...dto,
        },
      });
      await this.audit.record(
        {
          actorType: 'ADMIN',
          actorId: actor.id,
          action: 'company.billing_account_saved',
          entityType: 'CorporateBillingAccount',
          entityId: account.id,
          after: dto as unknown as Prisma.InputJsonValue,
          request,
        },
        tx,
      );
      return account;
    });
  }
}
