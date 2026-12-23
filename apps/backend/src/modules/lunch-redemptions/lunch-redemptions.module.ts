import { Body, Controller, Get, Module, Post, Query } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { Matches } from 'class-validator';
import { PageQuery } from '../../common/http/pagination';
import { AllowFor, CurrentPrincipal, RequirePermissions } from '../../common/security/decorators';
import type { StaffPrincipal, UserPrincipal } from '../../common/security/principal';
import { QR_TOKEN_PATTERN } from '../qr-tokens/qr-token.codec';
import { QrTokensModule } from '../qr-tokens/qr-tokens.module';
import { SubscriptionsModule } from '../subscriptions/subscriptions.module';
import { LunchRedemptionsService } from './lunch-redemptions.service';

class RedeemDto {
  /** The text of the scanned QR code. */
  @Matches(QR_TOKEN_PATTERN, { message: 'token must be a Business Lunch QR code' })
  token: string;
}

@ApiTags('Partner: redemptions')
@AllowFor('STAFF')
@Controller('partner/redemptions')
class PartnerRedemptionsController {
  constructor(private readonly redemptions: LunchRedemptionsService) {}

  @Post()
  @RequirePermissions('lunches:redeem')
  redeem(@CurrentPrincipal() staff: StaffPrincipal, @Body() dto: RedeemDto) {
    return this.redemptions.redeem(staff, dto.token);
  }

  @Get()
  @RequirePermissions('lunches:read')
  list(@CurrentPrincipal() staff: StaffPrincipal, @Query() query: PageQuery) {
    return this.redemptions.listForStaff(staff, query);
  }
}

@ApiTags('User: redemptions')
@AllowFor('USER')
@Controller('user/redemptions')
class UserRedemptionsController {
  constructor(private readonly redemptions: LunchRedemptionsService) {}

  @Get()
  list(@CurrentPrincipal() user: UserPrincipal, @Query() query: PageQuery) {
    return this.redemptions.listForUser(user.id, query);
  }
}

@ApiTags('Admin: redemptions')
@AllowFor('ADMIN')
@Controller('admin/redemptions')
class AdminRedemptionsController {
  constructor(private readonly redemptions: LunchRedemptionsService) {}

  @Get()
  @RequirePermissions('redemptions:read')
  list(@Query() query: PageQuery) {
    return this.redemptions.listAll(query);
  }
}

@Module({
  imports: [QrTokensModule, SubscriptionsModule],
  controllers: [
    PartnerRedemptionsController,
    UserRedemptionsController,
    AdminRedemptionsController,
  ],
  providers: [LunchRedemptionsService],
})
export class LunchRedemptionsModule {}
