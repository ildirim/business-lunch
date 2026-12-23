import { randomInt } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import { Page, SearchQuery, toSkipTake } from '../../common/http/pagination';
import type { CompanyStatus, Prisma } from '../../generated/prisma/client';
import { PrismaService } from '../../infrastructure/prisma/prisma.module';
import { AuditService } from '../audit-logs/audit.service';
import type { RegisterCompanyDto } from './companies.dto';

// No 0/O or 1/I: people read these codes aloud.
const ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const newJoinCode = () => Array.from({ length: 8 }, () => ALPHABET[randomInt(32)]).join('');

@Injectable()
export class CompaniesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditService,
  ) {}

  /** Anyone may apply. The company stays PENDING until an administrator checks it. */
  register(dto: RegisterCompanyDto) {
    return this.prisma.$transaction(async (tx) => {
      const company = await tx.company.create({
        data: { ...dto, joinCode: newJoinCode() },
        select: { id: true, name: true, status: true },
      });
      await this.audit.record(tx, {
        action: 'company.registered',
        entityType: 'Company',
        entityId: company.id,
      });
      return company;
    });
  }

  async list(query: SearchQuery) {
    const where: Prisma.CompanyWhereInput = query.search
      ? {
          OR: [
            { name: { contains: query.search, mode: 'insensitive' } },
            { taxId: { contains: query.search, mode: 'insensitive' } },
          ],
        }
      : {};
    const [items, total] = await Promise.all([
      this.prisma.company.findMany({
        where,
        include: { _count: { select: { employees: true } } },
        orderBy: { createdAt: 'desc' },
        ...toSkipTake(query),
      }),
      this.prisma.company.count({ where }),
    ]);
    return new Page(items, total, query);
  }

  setStatus(id: string, status: CompanyStatus) {
    return this.prisma.$transaction(async (tx) => {
      const company = await tx.company.update({ where: { id }, data: { status } });
      await this.audit.record(tx, {
        action: 'company.status_changed',
        entityType: 'Company',
        entityId: id,
        metadata: { status },
      });
      return company;
    });
  }
}
