import { Injectable } from '@nestjs/common';
import { Prisma } from '../../generated/prisma/client.js';
import { AppError } from '../../common/errors/app-error.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import { CompanyEmployeesService } from '../company-employees/company-employees.service.js';
import { UsersService } from '../users/users.service.js';
import type { LoginDto, RegisterDto } from './dto/auth.dto.js';
import { PasswordHasher } from './password-hasher.service.js';
import { TokenService } from './token.service.js';

@Injectable()
export class UserAuthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly hasher: PasswordHasher,
    private readonly tokens: TokenService,
    private readonly employees: CompanyEmployeesService,
    private readonly users: UsersService,
    private readonly audit: AuditLogService,
  ) {}

  /** B2C by default; B2B only with a valid invitation code issued to the same email address. */
  async register(dto: RegisterDto, request: RequestMeta) {
    const passwordHash = await this.hasher.hash(dto.password);
    let userId: string;
    try {
      userId = await this.prisma.runInTransaction(async (tx) => {
        const user = await tx.user.create({
          data: { email: dto.email, phone: dto.phone, fullName: dto.fullName, passwordHash },
        });
        if (dto.invitationCode) {
          await this.employees.acceptInvitation(tx, user, dto.invitationCode);
        }
        await this.audit.record(
          { actorType: 'USER', actorId: user.id, action: 'user.registered', entityType: 'User', entityId: user.id, metadata: { b2b: Boolean(dto.invitationCode) }, request },
          tx,
        );
        return user.id;
      });
    } catch (error) {
      if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
        throw AppError.conflict('An account with this email or phone number already exists', 'ACCOUNT_EXISTS');
      }
      throw error;
    }
    const tokens = await this.tokens.issue('USER', userId, { request });
    return { user: await this.users.getProfile(userId), tokens, deviceBound: false };
  }

  async login(dto: LoginDto, request: RequestMeta) {
    const user = await this.prisma.user.findFirst({
      where: dto.login.includes('@') ? { email: dto.login } : { phone: dto.login },
      include: { devices: { where: { revokedAt: null }, select: { id: true, deviceId: true } } },
    });
    const valid = await this.hasher.verify(dto.password, user?.passwordHash);
    if (!user || !valid) {
      await this.audit.record({
        actorType: 'SYSTEM',
        action: 'user.login_failed',
        entityType: 'User',
        entityId: user?.id,
        metadata: { reason: user ? 'invalid_password' : 'unknown_account' },
        request,
      });
      throw AppError.unauthorized('Invalid login or password', 'INVALID_CREDENTIALS');
    }
    if (user.status !== 'ACTIVE') {
      throw AppError.forbidden('This account is not active', 'ACCOUNT_INACTIVE');
    }
    if (this.hasher.needsRehash(user.passwordHash)) {
      await this.prisma.user.update({ where: { id: user.id }, data: { passwordHash: await this.hasher.hash(dto.password) } });
    }
    const boundDevice = dto.deviceId ? user.devices.find((d) => d.deviceId === dto.deviceId) : undefined;
    const tokens = await this.tokens.issue('USER', user.id, { request, deviceId: boundDevice?.id });
    await this.audit.record({ actorType: 'USER', actorId: user.id, action: 'user.login', entityType: 'User', entityId: user.id, request });
    return { user: await this.users.getProfile(user.id), tokens, deviceBound: Boolean(boundDevice) };
  }
}
