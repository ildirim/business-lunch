import {
  Controller,
  Get,
  Global,
  HttpCode,
  Module,
  Param,
  ParseUUIDPipe,
  Post,
  Query,
} from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { PageQuery } from '../../common/http/pagination';
import { AllowFor, CurrentPrincipal } from '../../common/security/decorators';
import type { UserPrincipal } from '../../common/security/principal';
import { NotificationsService } from './notifications.service';

@ApiTags('User: notifications')
@AllowFor('USER')
@Controller('user/notifications')
class NotificationsController {
  constructor(private readonly notifications: NotificationsService) {}

  @Get()
  list(@CurrentPrincipal() user: UserPrincipal, @Query() query: PageQuery) {
    return this.notifications.list(user.id, query);
  }

  @HttpCode(200)
  @Post(':id/read')
  markRead(@CurrentPrincipal() user: UserPrincipal, @Param('id', ParseUUIDPipe) id: string) {
    return this.notifications.markRead(user.id, id);
  }
}

@Global()
@Module({
  controllers: [NotificationsController],
  providers: [NotificationsService],
  exports: [NotificationsService],
})
export class NotificationsModule {}
