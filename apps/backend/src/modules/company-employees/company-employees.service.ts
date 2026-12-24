import { Injectable } from '@nestjs/common';
import { randomInt } from 'node:crypto';
import type { Prisma } from '../../generated/prisma/client.js';
import type { PaymentAllocationType } from '../../generated/prisma/enums.js';
import { AppError } from '../../common/errors/app-error.js';
import { Clock } from '../../common/clock/clock.js';
import { orderBy, pageArgs, toPaginated } from '../../common/pagination/pagination.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { sha256Hex } from '../../common/utils/crypto.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { AppConfigService } from '../../config/app-config.service.js';
import { PrismaService, type TransactionClient } from '../../infrastructure/database/prisma.service.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import { NotificationsService } from '../notifications/notifications.service.js';
import type { EmployeeQueryDto, InviteEmployeeDto, UpdateEmployeeDto } from './dto/company-employee.dto.js';

const CODE_ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

export interface CorporateFunding {
  allocationType: PaymentAllocationType;
  companyId: string | null;
  billingAccountId: string | null;
  billingReference: string | null;
}

/**
 * Company membership. Users can only become B2B members through an invitation code that was sent
 * to the invited email address; submitting a company id is never enough.
 */
@Injectable()
export class CompanyEmployeesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditLogService,
    private readonly notifications: NotificationsService,
    private readonly config: AppConfigService,
    private readonly clock: Clock,
  ) {}

  async invite(companyId: string, dto: InviteEmployeeDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    const company = await this.prisma.company.findFirst({ where: { id: companyId, deletedAt: null } });
    if (!company) throw AppError.notFound('Company not found', 'COMPANY_NOT_FOUND');
    if (company.status !== 'ACTIVE') {
      throw AppError.unprocessable('Only verified (active) companies can invite employees', 'COMPANY_NOT_ACTIVE');
    }
    const existing = await this.prisma.companyEmployee.findUnique({
      where: { companyId_invitedEmail: { companyId, invitedEmail: dto.email } },
    });
    if (existing?.status === 'ACTIVE') {
      throw AppError.conflict('This person is already an active employee', 'EMPLOYEE_ALREADY_ACTIVE');
    }

    const code = this.generateCode();
    const invitation = {
      status: 'INVITED' as const,
      employeeNumber: dto.employeeNumber ?? existing?.employeeNumber ?? null,
      allocationType: dto.allocationType ?? existing?.allocationType ?? null,
      invitationCodeHash: sha256Hex(code),
      invitationExpiresAt: new Date(this.clock.now().getTime() + this.config.get('COMPANY_INVITATION_TTL_DAYS') * 86_400_000),
      invitedById: actor.id,
      removedAt: null,
    };
    const employee = await this.prisma.runInTransaction(async (tx) => {
      const saved = existing
        ? await tx.companyEmployee.update({ where: { id: existing.id }, data: invitation })
        : await tx.companyEmployee.create({ data: { companyId, invitedEmail: dto.email, ...invitation } });
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'company_employee.invited', entityType: 'CompanyEmployee', entityId: saved.id, after: { email: dto.email }, request },
        tx,
      );
      return saved;
    });

    await this.notifications.send({
      recipientType: 'USER',
      destination: dto.email,
      channel: 'EMAIL',
      template: 'COMPANY_INVITATION',
      params: { companyName: company.displayName, ttlDays: this.config.get('COMPANY_INVITATION_TTL_DAYS') },
      secrets: { code },
      data: { companyId, employeeId: employee.id },
    });
    return this.strip(employee);
  }

  async resendInvitation(employeeId: string, actor: AuthenticatedPrincipal, request: RequestMeta) {
    const employee = await this.getRaw(employeeId);
    if (employee.status !== 'INVITED') {
      throw AppError.conflict('Only pending invitations can be resent', 'INVITATION_NOT_PENDING');
    }
    return this.invite(employee.companyId, { email: employee.invitedEmail }, actor, request);
  }

  async list(companyId: string, query: EmployeeQueryDto) {
    const where: Prisma.CompanyEmployeeWhereInput = {
      companyId,
      ...(query.status ? { status: query.status } : {}),
      ...(query.search
        ? {
            OR: [
              { invitedEmail: { contains: query.search, mode: 'insensitive' } },
              { employeeNumber: { contains: query.search, mode: 'insensitive' } },
              { user: { fullName: { contains: query.search, mode: 'insensitive' } } },
            ],
          }
        : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.companyEmployee.findMany({
        where,
        orderBy: orderBy(query.sortBy, query.sortOrder),
        ...pageArgs(query),
        include: { user: { select: { id: true, fullName: true, email: true, phone: true } } },
      }),
      this.prisma.companyEmployee.count({ where }),
    ]);
    return toPaginated(items.map((e) => this.strip(e)), total, query);
  }

  async update(employeeId: string, dto: UpdateEmployeeDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    await this.getRaw(employeeId);
    return this.prisma.runInTransaction(async (tx) => {
      const updated = await tx.companyEmployee.update({ where: { id: employeeId }, data: { ...dto } });
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'company_employee.updated', entityType: 'CompanyEmployee', entityId: employeeId, after: dto as unknown as Prisma.InputJsonValue, request },
        tx,
      );
      return this.strip(updated);
    });
  }

  /** Ends the membership. The user keeps the account as a B2C user; history stays attached to the company. */
  async remove(employeeId: string, actor: AuthenticatedPrincipal, request: RequestMeta): Promise<void> {
    const employee = await this.getRaw(employeeId);
    if (employee.status === 'REMOVED') return;
    await this.prisma.runInTransaction(async (tx) => {
      await tx.companyEmployee.update({
        where: { id: employeeId },
        data: { status: 'REMOVED', removedAt: this.clock.now(), invitationCodeHash: null },
      });
      await tx.user.updateMany({
        where: { companyEmployeeId: employeeId },
        data: { accountType: 'B2C', companyId: null, companyEmployeeId: null },
      });
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'company_employee.removed', entityType: 'CompanyEmployee', entityId: employeeId, request },
        tx,
      );
    });
  }

  /**
   * Binds a user to the company that invited them. The code must be valid, unexpired and issued for
   * the user's email address. Runs inside the caller's transaction (registration or acceptance).
   */
  async acceptInvitation(tx: TransactionClient, user: { id: string; email: string }, code: string): Promise<void> {
    const employee = await tx.companyEmployee.findUnique({
      where: { invitationCodeHash: sha256Hex(code.trim().toUpperCase()) },
      include: { company: true },
    });
    const now = this.clock.now();
    if (
      !employee ||
      employee.status !== 'INVITED' ||
      !employee.invitationExpiresAt ||
      employee.invitationExpiresAt <= now ||
      employee.invitedEmail.toLowerCase() !== user.email.toLowerCase()
    ) {
      throw AppError.unprocessable('The invitation code is invalid, expired or was issued for another email address', 'INVALID_INVITATION');
    }
    if (employee.company.status !== 'ACTIVE' || employee.company.deletedAt) {
      throw AppError.unprocessable('The inviting company is not active', 'COMPANY_NOT_ACTIVE');
    }
    const current = await tx.user.findUniqueOrThrow({ where: { id: user.id }, select: { companyEmployeeId: true } });
    if (current.companyEmployeeId) {
      throw AppError.conflict('You are already a member of a company', 'ALREADY_COMPANY_MEMBER');
    }
    const claimed = await tx.companyEmployee.updateMany({
      where: { id: employee.id, status: 'INVITED' },
      data: { status: 'ACTIVE', joinedAt: now, invitationCodeHash: null, invitationExpiresAt: null },
    });
    if (claimed.count !== 1) {
      throw AppError.unprocessable('The invitation code is no longer valid', 'INVALID_INVITATION');
    }
    await tx.user.update({
      where: { id: user.id },
      data: { accountType: 'B2B', companyId: employee.companyId, companyEmployeeId: employee.id },
    });
    await tx.auditLog.create({
      data: {
        actorType: 'USER',
        actorId: user.id,
        action: 'company_employee.joined',
        entityType: 'CompanyEmployee',
        entityId: employee.id,
        metadata: { companyId: employee.companyId },
      },
    });
  }

  /**
   * How a user's subscription is funded. B2C users (and B2B users whose membership or company is no
   * longer active) pay 100% themselves.
   */
  async resolveFunding(userId: string, tx?: TransactionClient): Promise<CorporateFunding> {
    const client = tx ?? this.prisma;
    const user = await client.user.findUniqueOrThrow({
      where: { id: userId },
      select: {
        accountType: true,
        companyEmployee: {
          select: {
            status: true,
            allocationType: true,
            company: { select: { id: true, status: true, deletedAt: true, defaultAllocationType: true, billingAccount: true } },
          },
        },
      },
    });
    const employee = user.companyEmployee;
    if (user.accountType !== 'B2B' || !employee || employee.status !== 'ACTIVE' || employee.company.status !== 'ACTIVE' || employee.company.deletedAt) {
      return { allocationType: 'USER_PAYS_100', companyId: null, billingAccountId: null, billingReference: null };
    }
    const allocationType = employee.allocationType ?? employee.company.defaultAllocationType;
    if (allocationType === 'USER_PAYS_100') {
      return { allocationType, companyId: employee.company.id, billingAccountId: null, billingReference: null };
    }
    const account = employee.company.billingAccount;
    if (!account || !account.isActive) {
      throw AppError.unprocessable('Your company has no active billing account yet. Contact your company administrator.', 'COMPANY_BILLING_NOT_CONFIGURED');
    }
    return { allocationType, companyId: employee.company.id, billingAccountId: account.id, billingReference: account.billingReference };
  }

  private async getRaw(id: string) {
    const employee = await this.prisma.companyEmployee.findUnique({ where: { id } });
    if (!employee) throw AppError.notFound('Employee not found', 'EMPLOYEE_NOT_FOUND');
    return employee;
  }

  private strip<T extends { invitationCodeHash?: string | null }>(employee: T): Omit<T, 'invitationCodeHash'> {
    const { invitationCodeHash: _hash, ...rest } = employee;
    return rest;
  }

  private generateCode(): string {
    return Array.from({ length: 10 }, () => CODE_ALPHABET[randomInt(CODE_ALPHABET.length)]).join('');
  }
}
