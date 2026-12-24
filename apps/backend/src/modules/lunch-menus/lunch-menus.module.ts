import { Module } from '@nestjs/common';
import { AdminLunchMenusController, PublicLunchMenusController } from './lunch-menus.controller.js';
import { LunchMenusService } from './lunch-menus.service.js';
import { MenuCatalogService } from './menu-catalog.service.js';

@Module({
  controllers: [AdminLunchMenusController, PublicLunchMenusController],
  providers: [LunchMenusService, MenuCatalogService],
  exports: [LunchMenusService, MenuCatalogService],
})
export class LunchMenusModule {}
