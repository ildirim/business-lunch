import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import type { Principal } from '../../common/security/principal';
import { PasswordService } from '../../common/security/password.service';
import { AccountStatus, Prisma } from '../../generated/prisma/client';
import { PrismaService } from '../../infrastructure/prisma/prisma.module';
import { AuditService } from '../audit-logs/audit.service';
import { CompanyEmployeesService } from '../company-employees/company-employees.service';
import type { LoginDto, RegisterUserDto, UserLoginDto } from './auth.dto';
import { DeviceBindingService } from './device-binding.service';
import { LoginThrottleService } from './login-throttle.service';
import { SessionService, TokenPair } from './session.service';

interface Account {
  id: string;
  passwordHash: string;
  status: AccountStatus;
}

@Injectable()
export class AuthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly passwords: PasswordService,
    private readonly sessions: SessionService,
    private readonly devices: DeviceBindingService,
    private readonly throttle: LoginThrottleService,
    private readonly employees: CompanyEmployeesService,
    private readonly audit: AuditService,
  ) {}

  async registerUser(dto: RegisterUserDto): Promise<TokenPair> {
    const passwordHash = await this.passwords.hash(dto.password);
    try {
      return await this.prisma.$transaction(async (tx) => {
        const user = await tx.user.create({
          data: { email: dto.email, phone: dto.phone, fullName: dto.fullName, passwordHash },
        });
        await this.audit.record(tx, {
          action: 'user.registered',
          entityType: 'User',
          entityId: user.id,
          actor: { type: 'USER', id: user.id },
        });
        if (dto.companyJoinCode) {
          await this.employees.requestMembership(tx, user.id, dto.companyJoinCode);
        }
        const device = await this.devices.bind(tx, user.id, dto);
        return this.sessions.open(tx, { type: 'USER', id: user.id, userDeviceId: device.id });
      });
    } catch (error) {
      if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
        throw AppError.conflict('ACCOUNT_EXISTS', 'This email or phone is already registered');
      }
      throw error;
    }
  }

  async loginUser(dto: UserLoginDto): Promise<TokenPair> {
    const user = await this.checkPassword('USER', dto, (email) =>
      this.prisma.user.findUnique({ where: { email } }),
    );
    return this.prisma.$transaction(async (tx) => {
      const device = await this.devices.bind(tx, user.id, dto);
      const pair = await this.sessions.open(tx, {
        type: 'USER',
        id: user.id,
        userDeviceId: device.id,
      });
      await this.auditLogin(tx, 'USER', user.id);
      return pair;
    });
  }

  async loginAdmin(dto: LoginDto): Promise<TokenPair> {
    const admin = await this.checkPassword('ADMIN', dto, (email) =>
      this.prisma.adminUser.findUnique({ where: { email } }),
    );
    return this.prisma.$transaction(async (tx) => {
      await tx.adminUser.update({ where: { id: admin.id }, data: { lastLoginAt: new Date() } });
      await this.auditLogin(tx, 'ADMIN', admin.id);
      return this.sessions.open(tx, { type: 'ADMIN', id: admin.id });
    });
  }

  async loginStaff(dto: LoginDto): Promise<TokenPair> {
    const staff = await this.checkPassword('STAFF', dto, (email) =>
      this.prisma.restaurantStaff.findUnique({
        where: { email },
        include: { restaurant: { select: { status: true } } },
      }),
    );
    if (staff.restaurant.status !== 'ACTIVE') {
      throw AppError.forbidden('RESTAURANT_INACTIVE', 'This restaurant is not active');
    }
    return this.prisma.$transaction(async (tx) => {
      await this.auditLogin(tx, 'STAFF', staff.id);
      return this.sessions.open(tx, { type: 'STAFF', id: staff.id });
    });
  }

  async logout(principal: Principal): Promise<void> {
    await this.sessions.revokeWhere(this.prisma, { id: principal.sessionId }, 'LOGOUT');
  }

  async profile(principal: Principal) {
    const permissions = [...principal.permissions];
    const select = { id: true, email: true, fullName: true } as const;
    const where = { id: principal.id };
    switch (principal.type) {
      case 'ADMIN': {
        const { roles, ...admin } = await this.prisma.adminUser.findUniqueOrThrow({
          where,
          select: {
            ...select,
            roles: { select: { role: { select: { code: true, name: true } } } },
          },
        });
        return { type: principal.type, ...admin, roles: roles.map((r) => r.role), permissions };
      }
      case 'STAFF': {
        const staff = await this.prisma.restaurantStaff.findUniqueOrThrow({
          where,
          select: {
            ...select,
            role: true,
            restaurant: { select: { id: true, name: true } },
            branch: { select: { id: true, name: true } },
          },
        });
        return { type: principal.type, ...staff, permissions };
      }
      case 'USER': {
        const user = await this.prisma.user.findUniqueOrThrow({
          where,
          select: {
            ...select,
            phone: true,
            employment: {
              select: { status: true, fundingType: true, company: { select: { name: true } } },
            },
          },
        });
        return { type: principal.type, ...user };
      }
    }
  }

  private async checkPassword<T extends Account>(
    realm: Principal['type'],
    dto: LoginDto,
    find: (email: string) => Promise<T | null>,
  ): Promise<T> {
    await this.throttle.assertAllowed(realm, dto.email);
    const account = await find(dto.email);
    if (!(await this.passwords.verify(account?.passwordHash, dto.password)) || !account) {
      await this.throttle.recordFailure(realm, dto.email);
      if (account) {
        await this.audit.record(this.prisma, {
          action: 'auth.login_failed',
          entityType: realm,
          entityId: account.id,
        });
      }
      throw AppError.unauthorized('INVALID_CREDENTIALS', 'Email or password is incorrect');
    }
    if (account.status !== 'ACTIVE') {
      throw AppError.forbidden('ACCOUNT_SUSPENDED', 'This account is suspended');
    }
    await this.throttle.clear(realm, dto.email);
    return account;
  }

  private auditLogin(db: Prisma.TransactionClient, type: Principal['type'], id: string) {
    return this.audit.record(db, {
      action: 'auth.login',
      entityType: type,
      entityId: id,
      actor: { type, id },
    });
  }
}
