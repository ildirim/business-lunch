import { Controller, Get, HttpCode, HttpStatus, Param, ParseUUIDPipe, Patch, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiNoContentResponse, ApiTags } from '@nestjs/swagger';
import { AllowPrincipals, RequirePermissions } from '../../common/decorators/authorization.decorator.js';
import { CurrentPrincipal } from '../../common/decorators/current-principal.decorator.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { PERMISSIONS } from '../access-control/permissions.js';
import { AdminNotificationQueryDto, MyNotificationQueryDto } from './dto/notification-query.dto.js';
import { NotificationsService } from './notifications.service.js';

@ApiTags('Notifications')
@ApiBearerAuth()
@Controller('notifications')
@AllowPrincipals('USER', 'RESTAURANT_STAFF')
export class NotificationsController {
  constructor(private readonly notifications: NotificationsService) {}

  @Get('me')
  listMine(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Query() query: MyNotificationQueryDto) {
    return this.notifications.listMine(principal, query);
  }

  @Patch(':id/read')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiNoContentResponse()
  async markRead(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Param('id', ParseUUIDPipe) id: string) {
    await this.notifications.markRead(principal, id);
  }
}

@ApiTags('Admin · Notifications')
@ApiBearerAuth()
@Controller('admin/notifications')
@AllowPrincipals('ADMIN')
export class AdminNotificationsController {
  constructor(private readonly notifications: NotificationsService) {}

  @Get()
  @RequirePermissions(PERMISSIONS.NOTIFICATIONS_READ)
  list(@Query() query: AdminNotificationQueryDto) {
    return this.notifications.listAll(query);
  }
}
