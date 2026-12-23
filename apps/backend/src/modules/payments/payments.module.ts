import { Controller, Get, Module, Query } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { PageQuery } from '../../common/http/pagination';
import { AllowFor, RequirePermissions } from '../../common/security/decorators';
import { PaymentsService } from './payments.service';

@ApiTags('Admin: payments')
@AllowFor('ADMIN')
@Controller('admin/payments')
class PaymentsController {
  constructor(private readonly payments: PaymentsService) {}

  @Get()
  @RequirePermissions('subscriptions:read')
  list(@Query() query: PageQuery) {
    return this.payments.list(query);
  }
}

@Module({
  controllers: [PaymentsController],
  providers: [PaymentsService],
  exports: [PaymentsService],
})
export class PaymentsModule {}
