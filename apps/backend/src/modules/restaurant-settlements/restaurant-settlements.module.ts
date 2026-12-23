import {
  Body,
  Controller,
  Get,
  HttpCode,
  Module,
  Param,
  ParseUUIDPipe,
  Post,
  Query,
} from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { PageQuery } from '../../common/http/pagination';
import { AllowFor, CurrentPrincipal, RequirePermissions } from '../../common/security/decorators';
import type { StaffPrincipal } from '../../common/security/principal';
import { CreateSettlementDto, MarkPaidDto } from './restaurant-settlements.dto';
import { RestaurantSettlementsService } from './restaurant-settlements.service';

@ApiTags('Admin: settlements')
@AllowFor('ADMIN')
@Controller('admin/settlements')
class SettlementsController {
  constructor(private readonly settlements: RestaurantSettlementsService) {}

  @Get()
  @RequirePermissions('settlements:read')
  list(@Query() query: PageQuery) {
    return this.settlements.list(query);
  }

  @Post()
  @RequirePermissions('settlements:manage')
  create(@Body() dto: CreateSettlementDto) {
    return this.settlements.create(dto);
  }

  @HttpCode(200)
  @Post(':id/pay')
  @RequirePermissions('settlements:manage')
  markPaid(@Param('id', ParseUUIDPipe) id: string, @Body() dto: MarkPaidDto) {
    return this.settlements.markPaid(id, dto.paymentRef);
  }
}

@ApiTags('Partner: settlements')
@AllowFor('STAFF')
@Controller('partner/settlements')
class PartnerSettlementsController {
  constructor(private readonly settlements: RestaurantSettlementsService) {}

  @Get()
  @RequirePermissions('payouts:read')
  list(@CurrentPrincipal() staff: StaffPrincipal, @Query() query: PageQuery) {
    return this.settlements.list(query, staff.restaurantId);
  }
}

@Module({
  controllers: [SettlementsController, PartnerSettlementsController],
  providers: [RestaurantSettlementsService],
})
export class RestaurantSettlementsModule {}
