import { Injectable } from '@nestjs/common';
import { Prisma } from '../../generated/prisma/client.js';
import { AppError } from '../../common/errors/app-error.js';
import { Clock } from '../../common/clock/clock.js';
import { orderBy, pageArgs, toPaginated } from '../../common/pagination/pagination.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { PrismaService, type TransactionClient } from '../../infrastructure/database/prisma.service.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import { PasswordHasher } from '../auth/password-hasher.service.js';
import { TokenService } from '../auth/token.service.js';
import type { CreateStaffDto, StaffQueryDto, UpdateStaffDto } from './dto/staff.dto.js';

const STAFF_SELECT = {
  id: true,
  restaurantId: true,
  fullName: true,
  phone: true,
  email: true,
  role: true,
  status: true,
  lastLoginAt: true,
  createdAt: true,
  updatedAt: true,
  branches: { select: { branch: { select: { id: true, name: true } } } },
} as const satisfies Prisma.RestaurantStaffSelect;

type StaffRow = Prisma.RestaurantStaffGetPayload<{ select: typeof STAFF_SELECT }>;

@Injectable()
export class RestaurantStaffService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly hasher: PasswordHasher,
    private readonly tokens: TokenService,
    private readonly audit: AuditLogService,
    private readonly clock: Clock,
  ) {}

  async create(branchId: string, dto: CreateStaffDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    const branch = await this.prisma.restaurantBranch.findFirst({ where: { id: branchId, deletedAt: null }, select: { restaurantId: true } });
    if (!branch) throw AppError.notFound('Branch not found', 'BRANCH_NOT_FOUND');
    const branchIds = [...new Set([branchId, ...(dto.additionalBranchIds ?? [])])];
    const passwordHash = await this.hasher.hash(dto.password);
    try {
      const staff = await this.prisma.runInTransaction(async (tx) => {
        await this.assertBranchesBelong(tx, branch.restaurantId, branchIds);
        const created = await tx.restaurantStaff.create({
          data: {
            restaurantId: branch.restaurantId,
            fullName: dto.fullName,
            phone: dto.phone,
            email: dto.email,
            role: dto.role,
            passwordHash,
            branches: { create: branchIds.map((id) => ({ branchId: id })) },
          },
          select: STAFF_SELECT,
        });
        await this.audit.record(
          { actorType: 'ADMIN', actorId: actor.id, action: 'staff.created', entityType: 'RestaurantStaff', entityId: created.id, after: { role: dto.role, branchIds }, request },
          tx,
        );
        return created;
      });
      return this.present(staff);
    } catch (error) {
      if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
        throw AppError.conflict('A staff member with this phone or email already exists', 'STAFF_EXISTS');
      }
      throw error;
    }
  }

  async listForRestaurant(restaurantId: string, query: StaffQueryDto) {
    const where: Prisma.RestaurantStaffWhereInput = {
      restaurantId,
      deletedAt: null,
      ...(query.role ? { role: query.role } : {}),
      ...(query.status ? { status: query.status } : {}),
      ...(query.branchId ? { branches: { some: { branchId: query.branchId } } } : {}),
      ...(query.search
        ? {
            OR: [
              { fullName: { contains: query.search, mode: 'insensitive' } },
              { phone: { contains: query.search } },
              { email: { contains: query.search, mode: 'insensitive' } },
            ],
          }
        : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.restaurantStaff.findMany({ where, orderBy: orderBy(query.sortBy, query.sortOrder), ...pageArgs(query), select: STAFF_SELECT }),
      this.prisma.restaurantStaff.count({ where }),
    ]);
    return toPaginated(items.map((s) => this.present(s)), total, query);
  }

  async get(id: string) {
    const staff = await this.prisma.restaurantStaff.findFirst({ where: { id, deletedAt: null }, select: STAFF_SELECT });
    if (!staff) throw AppError.notFound('Staff member not found', 'STAFF_NOT_FOUND');
    return this.present(staff);
  }

  async update(id: string, dto: UpdateStaffDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    const before = await this.get(id);
    const passwordHash = dto.password ? await this.hasher.hash(dto.password) : undefined;
    try {
      await this.prisma.runInTransaction(async (tx) => {
        await tx.restaurantStaff.update({
          where: { id },
          data: { fullName: dto.fullName, phone: dto.phone, email: dto.email, role: dto.role, status: dto.status, ...(passwordHash ? { passwordHash } : {}) },
        });
        if (dto.branchIds) {
          await this.assertBranchesBelong(tx, before.restaurantId, dto.branchIds);
          await tx.restaurantStaffBranch.deleteMany({ where: { staffId: id } });
          await tx.restaurantStaffBranch.createMany({ data: dto.branchIds.map((branchId) => ({ staffId: id, branchId })) });
        }
        if (passwordHash || (dto.status && dto.status !== 'ACTIVE')) {
          await this.tokens.revokeAllForPrincipal('RESTAURANT_STAFF', id, tx);
        }
        await this.audit.record(
          {
            actorType: 'ADMIN',
            actorId: actor.id,
            action: 'staff.updated',
            entityType: 'RestaurantStaff',
            entityId: id,
            before: { role: before.role, status: before.status, branchIds: before.branches.map((b) => b.id) },
            after: { role: dto.role, status: dto.status, branchIds: dto.branchIds, passwordChanged: Boolean(passwordHash) },
            request,
          },
          tx,
        );
      });
    } catch (error) {
      if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
        throw AppError.conflict('A staff member with this phone or email already exists', 'STAFF_EXISTS');
      }
      throw error;
    }
    return this.get(id);
  }

  async remove(id: string, actor: AuthenticatedPrincipal, request: RequestMeta): Promise<void> {
    await this.get(id);
    await this.prisma.runInTransaction(async (tx) => {
      await tx.restaurantStaff.update({ where: { id }, data: { status: 'DISABLED', deletedAt: this.clock.now() } });
      await tx.restaurantStaffBranch.deleteMany({ where: { staffId: id } });
      await this.tokens.revokeAllForPrincipal('RESTAURANT_STAFF', id, tx);
      await this.audit.record({ actorType: 'ADMIN', actorId: actor.id, action: 'staff.deleted', entityType: 'RestaurantStaff', entityId: id, request }, tx);
    });
  }

  private async assertBranchesBelong(tx: TransactionClient, restaurantId: string, branchIds: string[]): Promise<void> {
    const count = await tx.restaurantBranch.count({ where: { id: { in: branchIds }, restaurantId, deletedAt: null } });
    if (count !== branchIds.length) {
      throw AppError.unprocessable('Staff can only be assigned to branches of their own restaurant', 'BRANCH_NOT_IN_RESTAURANT');
    }
  }

  // ── Partner (read-only) ──────────────────────────────────────────

  /**
   * Staff visible to a restaurant OWNER (the whole restaurant) or MANAGER (people who share at
   * least one of the manager's branches). Branch lists are limited to the viewer's own branches.
   */
  async listForPartner(principal: AuthenticatedPrincipal, query: StaffQueryDto) {
    const scope = await this.partnerScope(principal);
    if (query.branchId && !scope.branchIds.includes(query.branchId)) throw AppError.notFound('Branch not found', 'BRANCH_NOT_FOUND');
    const where: Prisma.RestaurantStaffWhereInput = {
      restaurantId: principal.restaurantId,
      deletedAt: null,
      ...(scope.all ? {} : { branches: { some: { branchId: { in: scope.branchIds } } } }),
      ...(query.role ? { role: query.role } : {}),
      ...(query.status ? { status: query.status } : {}),
      ...(query.branchId ? { AND: [{ branches: { some: { branchId: query.branchId } } }] } : {}),
      ...(query.search ? { OR: [{ fullName: { contains: query.search, mode: 'insensitive' } }, { phone: { contains: query.search } }] } : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.restaurantStaff.findMany({ where, orderBy: orderBy(query.sortBy, query.sortOrder), ...pageArgs(query), select: STAFF_SELECT }),
      this.prisma.restaurantStaff.count({ where }),
    ]);
    return toPaginated(items.map((s) => this.presentForPartner(s, scope.branchIds)), total, query);
  }

  async getForPartner(principal: AuthenticatedPrincipal, id: string) {
    const scope = await this.partnerScope(principal);
    const staff = await this.prisma.restaurantStaff.findFirst({
      where: { id, restaurantId: principal.restaurantId, deletedAt: null, ...(scope.all ? {} : { branches: { some: { branchId: { in: scope.branchIds } } } }) },
      select: STAFF_SELECT,
    });
    if (!staff) throw AppError.notFound('Staff member not found', 'STAFF_NOT_FOUND');
    return this.presentForPartner(staff, scope.branchIds);
  }

  private async partnerScope(principal: AuthenticatedPrincipal): Promise<{ all: boolean; branchIds: string[] }> {
    const me = await this.prisma.restaurantStaff.findUniqueOrThrow({ where: { id: principal.id }, select: { role: true } });
    return { all: me.role === 'OWNER', branchIds: [...(principal.branchIds ?? [])] };
  }

  private presentForPartner(staff: StaffRow, visibleBranchIds: string[]) {
    const { restaurantId: _r, updatedAt: _u, ...rest } = staff;
    return { ...rest, branches: staff.branches.map((b) => b.branch).filter((b) => visibleBranchIds.includes(b.id)) };
  }

  private present(staff: StaffRow) {
    return { ...staff, branches: staff.branches.map((b) => b.branch) };
  }
}
