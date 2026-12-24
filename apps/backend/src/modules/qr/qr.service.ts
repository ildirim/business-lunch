import { HttpStatus, Injectable, Logger } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import type { LunchMenu, MenuItem, Restaurant, RestaurantBranch, UserSubscription } from '../../generated/prisma/client.js';
import { AppError } from '../../common/errors/app-error.js';
import { Clock } from '../../common/clock/clock.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { AppConfigService } from '../../config/app-config.service.js';
import { checkMenuAvailability } from '../../domain/menu-availability.js';
import type { LimitEvaluation, LunchUsage } from '../../domain/redemption-limits.js';
import { GeolocationService } from '../../domain/services/geolocation.service.js';
import { MenuPlanEligibilityService } from '../../domain/services/menu-plan-eligibility.service.js';
import { RedemptionLimitsService } from '../../domain/services/redemption-limits.service.js';
import { SubscriptionEligibilityService } from '../../domain/services/subscription-eligibility.service.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import { LunchRedemptionsService, maskName } from '../lunch-redemptions/lunch-redemptions.service.js';
import { NotificationsService } from '../notifications/notifications.service.js';
import { DevicesService } from '../users/devices.service.js';
import type { GenerateQrDto, LocationDto, ScanQrDto } from './dto/qr.dto.js';
import { type QrState, QrStateStore } from './qr-state.store.js';
import { QrTokenCodec } from './qr-token-codec.js';
import { ScanAttemptsService } from './scan-attempts.service.js';

type MenuWithBranch = LunchMenu & { branch: RestaurantBranch & { restaurant: Restaurant }; items?: MenuItem[] };

interface ValidatedScan {
  state: QrState;
  subscription: UserSubscription;
  menu: MenuWithBranch;
  limits: LimitEvaluation & { usage: LunchUsage };
  customerName: string;
}

/** How long Redis remembers a token after it was issued (so status queries can explain what happened). */
const STATE_RETENTION_MS = 10 * 60_000;

const toReported = (location: LocationDto) => ({
  latitude: location.latitude,
  longitude: location.longitude,
  accuracyMeters: location.accuracyMeters,
  capturedAt: new Date(location.capturedAt),
  isMocked: location.isMocked,
});

/**
 * Dynamic QR codes.
 *
 * Generation (user app): a short-lived (QR_TOKEN_TTL_SECONDS, default 30 s), HMAC-signed, single-use
 * token bound to the user, their active subscription, the chosen branch and menu, and their bound
 * device — issued only after subscription, plan eligibility, availability, limits and a 200 m
 * geofence were verified on the server.
 *
 * Redemption (partner app) is two-step to prevent accidental redemptions: `scan` validates
 * everything and atomically moves the token to SCANNED with a short verification window; `confirm`
 * atomically claims it and writes the immutable redemption in one database transaction.
 */
@Injectable()
export class QrService {
  private readonly logger = new Logger(QrService.name);
  private readonly codec: QrTokenCodec;

  constructor(
    private readonly prisma: PrismaService,
    private readonly store: QrStateStore,
    private readonly devices: DevicesService,
    private readonly subscriptions: SubscriptionEligibilityService,
    private readonly planMenus: MenuPlanEligibilityService,
    private readonly limits: RedemptionLimitsService,
    private readonly geo: GeolocationService,
    private readonly redemptions: LunchRedemptionsService,
    private readonly notifications: NotificationsService,
    private readonly audit: AuditLogService,
    private readonly config: AppConfigService,
    private readonly clock: Clock,
    private readonly attempts: ScanAttemptsService,
  ) {
    this.codec = new QrTokenCodec(config.get('QR_TOKEN_SECRET'));
  }

  // ── User side ─────────────────────────────────────────────────────

  async generate(principal: AuthenticatedPrincipal, dto: GenerateQrDto, device: { deviceId?: string; deviceSecret?: string }, request: RequestMeta) {
    const userDeviceId = await this.devices.verifyRequestDevice(principal, device);
    const now = this.clock.now();
    const subscription = await this.subscriptions.requireActive(principal.id, now);

    const menu = await this.loadMenu(dto.lunchMenuId);
    if (!menu || menu.deletedAt) throw AppError.notFound('Menu not found', 'MENU_NOT_FOUND');
    if (menu.branchId !== dto.branchId) {
      throw AppError.unprocessable('This menu is not served at the selected branch', 'MENU_NOT_AT_BRANCH');
    }
    if (!(await this.planMenus.isMenuInPlan(subscription.planId, menu.id))) {
      throw AppError.forbidden('Your subscription plan does not include this menu', 'MENU_NOT_IN_PLAN');
    }
    const availability = checkMenuAvailability(menu, menu.branch, menu.branch.restaurant, now);
    if (!availability.available) {
      throw AppError.unprocessable('This lunch is not available right now', 'LUNCH_NOT_AVAILABLE', { reasons: availability.reasons });
    }
    const geofence = await this.geo.verify({
      principalType: 'USER',
      principalId: principal.id,
      reported: toReported(dto.location),
      target: { latitude: Number(menu.branch.latitude), longitude: Number(menu.branch.longitude) },
      targetId: menu.branchId,
      now,
      purpose: 'qr.generate',
      request,
    });
    const limit = await this.limits.evaluate(subscription, availability.local.date, now);
    if (!limit.allowed && limit.violation) {
      throw AppError.unprocessable('You have reached your lunch limit', limit.violation, { usage: limit.usage, remaining: limit.remaining });
    }

    await this.revokeActiveToken(principal.id);

    const ttlMs = this.config.get('QR_TOKEN_TTL_SECONDS') * 1000;
    const expiresAt = new Date(now.getTime() + ttlMs);
    const { nonce, nonceHash } = QrTokenCodec.newNonce();
    const token = await this.prisma.qrToken.create({
      data: {
        userId: principal.id,
        subscriptionId: subscription.id,
        branchId: menu.branchId,
        lunchMenuId: menu.id,
        userDeviceId,
        nonceHash,
        issuedAt: now,
        expiresAt,
        userLatitude: dto.location.latitude,
        userLongitude: dto.location.longitude,
        userAccuracyM: dto.location.accuracyMeters,
        distanceM: geofence.distanceMeters,
      },
    });
    await this.store.save(
      {
        id: token.id,
        userId: principal.id,
        subscriptionId: subscription.id,
        branchId: menu.branchId,
        menuId: menu.id,
        userDeviceId,
        nonceHash,
        issuedAt: String(now.getTime()),
        expiresAt: String(expiresAt.getTime()),
        status: 'ISSUED',
      },
      ttlMs + this.verificationTtlMs + STATE_RETENTION_MS,
    );

    return {
      tokenId: token.id,
      qrPayload: this.codec.encode(token.id, nonce, expiresAt),
      expiresAt,
      ttlSeconds: ttlMs / 1000,
      branch: { id: menu.branch.id, name: menu.branch.name },
      menu: { id: menu.id, name: menu.name },
      distanceMeters: geofence.distanceMeters,
      remaining: limit.remaining,
    };
  }

  async status(principal: AuthenticatedPrincipal, tokenId: string) {
    const now = this.clock.now();
    const state = await this.store.get(tokenId);
    if (state) {
      if (state.userId !== principal.id) throw AppError.notFound('QR code not found', 'QR_NOT_FOUND');
      const expired = state.status === 'ISSUED' && now.getTime() > Number(state.expiresAt);
      const status = expired ? 'EXPIRED' : state.status === 'REDEEMING' ? 'PROCESSING' : state.status === 'ISSUED' ? 'ACTIVE' : state.status;
      return { tokenId, status, expiresAt: new Date(Number(state.expiresAt)), redemptionId: state.redemptionId ?? null };
    }
    const token = await this.prisma.qrToken.findFirst({ where: { id: tokenId, userId: principal.id }, include: { redemption: { select: { id: true } } } });
    if (!token) throw AppError.notFound('QR code not found', 'QR_NOT_FOUND');
    const status = token.status === 'REDEEMED' ? 'REDEEMED' : token.status === 'REVOKED' ? 'REVOKED' : 'EXPIRED';
    return { tokenId, status, expiresAt: token.expiresAt, redemptionId: token.redemption?.id ?? null };
  }

  // ── Partner side ──────────────────────────────────────────────────

  /** Read-only check: tells staff whether the code would be accepted, without changing its state. */
  async verify(principal: AuthenticatedPrincipal, dto: ScanQrDto, scannerDeviceId: string | undefined, request: RequestMeta) {
    try {
      const scan = await this.validateScan(principal, dto, scannerDeviceId, request, 'verify');
      return { valid: true as const, ...this.describe(scan) };
    } catch (error) {
      if (error instanceof AppError && error.status < 500) {
        return { valid: false as const, code: error.code, message: error.message, details: error.details ?? null };
      }
      throw error;
    }
  }

  async scan(principal: AuthenticatedPrincipal, dto: ScanQrDto, scannerDeviceId: string | undefined, request: RequestMeta) {
    let tokenId: string | null = null;
    try {
      const scan = await this.validateScan(principal, dto, scannerDeviceId, request, 'scan');
      tokenId = scan.state.id;
      const now = this.clock.now();
      const verificationId = randomUUID();
      const result = await this.store.scan(scan.state.id, scan.state.nonceHash, principal.id, verificationId, now.getTime(), this.verificationTtlMs);
      if (result !== 'OK') this.throwForTokenState(result);

      await this.prisma.qrToken.updateMany({
        where: { id: scan.state.id, status: 'ISSUED' },
        data: { status: 'SCANNED', scannedAt: now, scannedByStaffId: principal.id },
      });
      await this.attempts.record({ principal, branchId: dto.branchId, outcome: 'VERIFIED', qrTokenId: tokenId, request });
      return {
        status: 'VERIFIED',
        verificationId,
        verificationExpiresAt: new Date(now.getTime() + this.verificationTtlMs),
        ...this.describe(scan),
      };
    } catch (error) {
      if (error instanceof AppError && error.status < 500) {
        await this.attempts.record({ principal, branchId: dto.branchId, outcome: 'REJECTED', qrTokenId: tokenId ?? this.codec.peekTokenId(dto.qrPayload), errorCode: error.code, request });
      }
      throw error;
    }
  }

  async confirm(principal: AuthenticatedPrincipal, verificationId: string, scannerDeviceId: string | undefined, request: RequestMeta) {
    this.assertScannerDevice(principal, scannerDeviceId);
    const tokenId = await this.store.tokenForVerification(verificationId);
    if (!tokenId) {
      throw new AppError(HttpStatus.GONE, 'VERIFICATION_EXPIRED', 'This verification has expired. Scan the code again.');
    }
    const now = this.clock.now();
    const { result, state } = await this.store.confirm(tokenId, verificationId, principal.id, now.getTime());
    if (result === 'REPLAY' && state?.redemptionId) {
      // The same staff member retried the same confirmation (e.g. the response was lost): return
      // the original redemption instead of failing. Nothing is written twice.
      return { status: 'REDEEMED', redemption: await this.redemptions.findForReplay(state.redemptionId, principal), replayed: true };
    }
    if (result !== 'OK' || !state) {
      if (state?.branchId) {
        await this.attempts.record({ principal, branchId: state.branchId, outcome: 'CONFIRM_REJECTED', qrTokenId: tokenId, errorCode: this.codeForTokenState(result), request });
      }
      this.throwForTokenState(result);
    }
    const live = state as QrState;

    try {
      const redemption = await this.redemptions.redeem(
        { qrTokenId: live.id, userId: live.userId, subscriptionId: live.subscriptionId, branchId: live.branchId, menuId: live.menuId },
        principal,
        request,
      );
      await this.store.transition(live.id, ['REDEEMING'], 'REDEEMED', redemption.id);
      await this.store.retainVerification(verificationId, live.id, STATE_RETENTION_MS);
      await this.notifications.send({
        recipientType: 'USER',
        recipientId: live.userId,
        channel: 'IN_APP',
        template: 'LUNCH_REDEEMED',
        params: { menuName: redemption.menuNameSnapshot, branchName: redemption.branch.name, reference: redemption.transactionReference },
        data: { redemptionId: redemption.id },
      });
      await this.attempts.record({ principal, branchId: live.branchId, outcome: 'CONFIRMED', qrTokenId: live.id, request });
      return { status: 'REDEEMED', redemption, replayed: false };
    } catch (error) {
      await this.store.transition(live.id, ['REDEEMING'], 'FAILED');
      await this.prisma.qrToken.updateMany({ where: { id: live.id, status: { in: ['ISSUED', 'SCANNED'] } }, data: { status: 'REVOKED' } });
      if (error instanceof AppError && error.status < 500) {
        await this.attempts.record({ principal, branchId: live.branchId, outcome: 'CONFIRM_REJECTED', qrTokenId: live.id, errorCode: error.code, request });
      }
      throw error;
    }
  }

  // ── Internals ─────────────────────────────────────────────────────

  private get verificationTtlMs(): number {
    return this.config.get('QR_VERIFICATION_TTL_SECONDS') * 1000;
  }

  private async validateScan(
    principal: AuthenticatedPrincipal,
    dto: ScanQrDto,
    scannerDeviceId: string | undefined,
    request: RequestMeta,
    purpose: 'verify' | 'scan',
  ): Promise<ValidatedScan> {
    this.assertScannerDevice(principal, scannerDeviceId);
    if (!principal.branchIds?.includes(dto.branchId)) {
      throw AppError.forbidden('You are not authorized to redeem lunches at this branch', 'BRANCH_NOT_AUTHORIZED');
    }
    const now = this.clock.now();

    const decoded = this.codec.decode(dto.qrPayload, now);
    if (!decoded.ok) {
      if (decoded.reason === 'EXPIRED') {
        throw new AppError(HttpStatus.GONE, 'QR_EXPIRED', 'This QR code has expired. Ask the customer to generate a new one.');
      }
      if (decoded.reason === 'BAD_SIGNATURE') {
        await this.audit.record({
          actorType: 'RESTAURANT_STAFF',
          actorId: principal.id,
          action: 'qr.forged_code_scanned',
          entityType: 'RestaurantBranch',
          entityId: dto.branchId,
          request,
        });
      }
      throw AppError.badRequest('This is not a valid Business Lunch QR code', 'QR_INVALID');
    }

    const state = await this.store.get(decoded.payload.tid);
    if (!state) {
      const token = await this.prisma.qrToken.findUnique({ where: { id: decoded.payload.tid }, select: { status: true, nonceHash: true } });
      if (token && token.nonceHash === decoded.nonceHash && token.status === 'REDEEMED') this.throwForTokenState('ALREADY_REDEEMED');
      if (token) this.throwForTokenState('EXPIRED');
      throw AppError.badRequest('This is not a valid Business Lunch QR code', 'QR_INVALID');
    }
    if (state.nonceHash !== decoded.nonceHash) throw AppError.badRequest('This is not a valid Business Lunch QR code', 'QR_INVALID');
    if (state.status !== 'ISSUED') {
      this.throwForTokenState(
        state.status === 'SCANNED' ? 'ALREADY_SCANNED' : state.status === 'REDEEMING' || state.status === 'REDEEMED' ? 'ALREADY_REDEEMED' : state.status,
      );
    }
    if (now.getTime() > Number(state.expiresAt)) this.throwForTokenState('EXPIRED');

    if (state.branchId !== dto.branchId) {
      await this.audit.record({
        actorType: 'RESTAURANT_STAFF',
        actorId: principal.id,
        action: 'qr.wrong_branch_scan',
        entityType: 'QrToken',
        entityId: state.id,
        metadata: { scannedAt: dto.branchId, issuedFor: state.branchId },
        request,
      });
      throw AppError.unprocessable('This code was generated for another branch', 'QR_BRANCH_MISMATCH');
    }

    const menu = await this.loadMenu(state.menuId);
    if (!menu || menu.branch.restaurantId !== principal.restaurantId) {
      throw AppError.forbidden('You are not authorized to redeem this lunch', 'BRANCH_NOT_AUTHORIZED');
    }
    await this.geo.verify({
      principalType: 'RESTAURANT_STAFF',
      principalId: principal.id,
      reported: toReported(dto.scannerLocation),
      target: { latitude: Number(menu.branch.latitude), longitude: Number(menu.branch.longitude) },
      targetId: menu.branchId,
      now,
      purpose: `qr.${purpose}`,
      request,
    });

    const subscription = await this.prisma.userSubscription.findUnique({ where: { id: state.subscriptionId } });
    if (!subscription || subscription.userId !== state.userId || !this.subscriptions.isUsable(subscription, now)) {
      throw AppError.unprocessable('The customer has no active subscription', 'SUBSCRIPTION_NOT_ACTIVE');
    }
    if (!(await this.planMenus.isMenuInPlan(subscription.planId, menu.id))) {
      throw AppError.forbidden("This menu is not included in the customer's plan", 'MENU_NOT_IN_PLAN');
    }
    const availability = checkMenuAvailability(menu, menu.branch, menu.branch.restaurant, now);
    if (!availability.available) {
      throw AppError.unprocessable('This lunch is not available right now', 'LUNCH_NOT_AVAILABLE', { reasons: availability.reasons });
    }
    const limits = await this.limits.evaluate(subscription, availability.local.date, now);
    if (!limits.allowed && limits.violation) {
      throw AppError.unprocessable('The customer has reached their lunch limit', limits.violation, { usage: limits.usage });
    }
    const user = await this.prisma.user.findUniqueOrThrow({ where: { id: state.userId }, select: { fullName: true, status: true } });
    if (user.status !== 'ACTIVE') throw AppError.unprocessable('The customer account is not active', 'CUSTOMER_INACTIVE');

    return { state, subscription, menu, limits, customerName: maskName(user.fullName) };
  }

  private describe(scan: ValidatedScan) {
    return {
      tokenId: scan.state.id,
      expiresAt: new Date(Number(scan.state.expiresAt)),
      customer: { displayName: scan.customerName },
      restaurant: { id: scan.menu.branch.restaurant.id, name: scan.menu.branch.restaurant.name },
      menu: {
        id: scan.menu.id,
        name: scan.menu.name,
        description: scan.menu.description,
        regularPrice: scan.menu.regularPrice,
        currency: scan.menu.currency,
        items: (scan.menu.items ?? []).map((item) => ({ id: item.id, name: item.name, description: item.description })),
      },
      branch: { id: scan.menu.branch.id, name: scan.menu.branch.name },
      subscription: { planName: scan.subscription.planName, endsAt: scan.subscription.endsAt },
      remaining: scan.limits.remaining,
    };
  }

  private assertScannerDevice(principal: AuthenticatedPrincipal, scannerDeviceId: string | undefined): void {
    if (principal.type !== 'RESTAURANT_STAFF' || !principal.sessionDeviceId || principal.sessionDeviceId !== scannerDeviceId) {
      throw AppError.forbidden('Scans must come from the device you signed in on', 'SCANNER_DEVICE_NOT_AUTHORIZED');
    }
  }

  private loadMenu(id: string): Promise<MenuWithBranch | null> {
    return this.prisma.lunchMenu.findUnique({ where: { id }, include: { branch: { include: { restaurant: true } }, items: { orderBy: { displayOrder: 'asc' } } } });
  }

  private async revokeActiveToken(userId: string): Promise<void> {
    const previous = await this.store.activeTokenOf(userId);
    if (!previous) return;
    if (await this.store.transition(previous, ['ISSUED'], 'REVOKED')) {
      await this.prisma.qrToken.updateMany({ where: { id: previous, status: 'ISSUED' }, data: { status: 'REVOKED' } });
    }
  }

  private codeForTokenState(result: string): string {
    try {
      this.throwForTokenState(result);
    } catch (error) {
      if (error instanceof AppError) return error.code;
    }
    return 'QR_INVALID';
  }

  private throwForTokenState(result: string): never {
    switch (result) {
      case 'EXPIRED':
        throw new AppError(HttpStatus.GONE, 'QR_EXPIRED', 'This QR code has expired. Ask the customer to generate a new one.');
      case 'ALREADY_REDEEMED':
        throw AppError.conflict('This QR code was already used', 'QR_ALREADY_USED');
      case 'ALREADY_SCANNED':
        throw AppError.conflict('This QR code is already being redeemed', 'QR_ALREADY_SCANNED');
      case 'REVOKED':
        throw new AppError(HttpStatus.GONE, 'QR_REVOKED', 'This QR code was replaced by a newer one');
      case 'VERIFICATION_EXPIRED':
        throw new AppError(HttpStatus.GONE, 'VERIFICATION_EXPIRED', 'This verification has expired. Scan the code again.');
      case 'INVALID_VERIFICATION':
        throw AppError.conflict('This verification is not valid for your session', 'INVALID_VERIFICATION');
      case 'FAILED':
        throw AppError.conflict('This QR code can no longer be used', 'QR_FAILED');
      case 'IN_PROGRESS':
        throw AppError.conflict('This redemption is still being processed. Try again in a moment.', 'REDEMPTION_IN_PROGRESS');
      default:
        this.logger.warn({ message: 'unexpected QR state', result });
        throw AppError.badRequest('This is not a valid Business Lunch QR code', 'QR_INVALID');
    }
  }
}
