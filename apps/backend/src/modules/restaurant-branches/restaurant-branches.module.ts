import { Module } from '@nestjs/common';
import { LunchMenusModule } from '../lunch-menus/lunch-menus.module.js';
import { AdminBranchesController, PartnerBranchesController, PublicBranchesController } from './restaurant-branches.controller.js';
import { RestaurantBranchesService } from './restaurant-branches.service.js';

@Module({
  imports: [LunchMenusModule],
  controllers: [AdminBranchesController, PublicBranchesController, PartnerBranchesController],
  providers: [RestaurantBranchesService],
  exports: [RestaurantBranchesService],
})
export class RestaurantBranchesModule {}
