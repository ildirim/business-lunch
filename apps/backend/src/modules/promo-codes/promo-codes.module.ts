import { Body, Controller, Get, Module, Post } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { AllowFor, RequirePermissions } from '../../common/security/decorators';
import { CreatePromoCodeDto } from './promo-codes.dto';
import { PromoCodesService } from './promo-codes.service';

@ApiTags('Admin: promo codes')
@AllowFor('ADMIN')
@Controller('admin/promo-codes')
class PromoCodesController {
  constructor(private readonly promoCodes: PromoCodesService) {}

  @Get()
  @RequirePermissions('plans:read')
  list() {
    return this.promoCodes.list();
  }

  @Post()
  @RequirePermissions('plans:manage')
  create(@Body() dto: CreatePromoCodeDto) {
    return this.promoCodes.create(dto);
  }
}

@Module({
  controllers: [PromoCodesController],
  providers: [PromoCodesService],
  exports: [PromoCodesService],
})
export class PromoCodesModule {}
