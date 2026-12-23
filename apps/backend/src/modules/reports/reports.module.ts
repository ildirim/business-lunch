import { Controller, Get, Injectable, Module } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { BusinessClock, toDbDate } from '../../common/business-clock';
import { AllowFor, RequirePermissions } from '../../common/security/decorators';
import { PrismaService } from '../../infrastructure/prisma/prisma.module';

/** Read-only queries across modules. Owns no tables. */
@Injectable()
export class ReportsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly clock: BusinessClock,
  ) {}

  async overview() {
    const now = this.clock.now();
    const today = this.clock.local(now).date;
    const [users, activeSubscriptions, activeRestaurants, pendingCompanies, lunchesToday, payouts] =
      await Promise.all([
        this.prisma.user.count(),
        this.prisma.subscription.count({ where: { status: 'ACTIVE', endsAt: { gt: now } } }),
        this.prisma.restaurant.count({ where: { status: 'ACTIVE' } }),
        this.prisma.company.count({ where: { status: 'PENDING' } }),
        this.prisma.redemption.count({ where: { businessDate: toDbDate(today) } }),
        this.prisma.redemption.groupBy({
          by: ['currency'],
          where: { settlementId: null },
          _sum: { payoutMinor: true },
        }),
      ]);
    return {
      businessDate: today,
      users,
      activeSubscriptions,
      activeRestaurants,
      pendingCompanies,
      lunchesToday,
      unsettledPayouts: payouts.map((p) => ({
        currency: p.currency,
        amountMinor: p._sum.payoutMinor ?? 0,
      })),
    };
  }
}

@ApiTags('Admin: reports')
@AllowFor('ADMIN')
@Controller('admin/reports')
class ReportsController {
  constructor(private readonly reports: ReportsService) {}

  @Get('overview')
  @RequirePermissions('reports:read')
  overview() {
    return this.reports.overview();
  }
}

@Module({ controllers: [ReportsController], providers: [ReportsService] })
export class ReportsModule {}
