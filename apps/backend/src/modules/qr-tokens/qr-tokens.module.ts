import { Body, Controller, Get, Module, Param, ParseUUIDPipe, Post } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { IsUUID } from 'class-validator';
import { AllowFor, CurrentPrincipal } from '../../common/security/decorators';
import type { UserPrincipal } from '../../common/security/principal';
import { SubscriptionsModule } from '../subscriptions/subscriptions.module';
import { QrTokensService } from './qr-tokens.service';

class CreateQrTokenDto {
  @IsUUID()
  menuId: string;
}

@ApiTags('User: QR codes')
@AllowFor('USER')
@Controller('user/qr-tokens')
class QrTokensController {
  constructor(private readonly qrTokens: QrTokensService) {}

  @Post()
  issue(@CurrentPrincipal() user: UserPrincipal, @Body() dto: CreateQrTokenDto) {
    return this.qrTokens.issue(user, dto.menuId);
  }

  @Get(':id')
  status(@CurrentPrincipal() user: UserPrincipal, @Param('id', ParseUUIDPipe) id: string) {
    return this.qrTokens.status(user.id, id);
  }
}

@Module({
  imports: [SubscriptionsModule],
  controllers: [QrTokensController],
  providers: [QrTokensService],
  exports: [QrTokensService],
})
export class QrTokensModule {}
