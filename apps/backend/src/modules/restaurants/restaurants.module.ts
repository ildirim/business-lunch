import { Module } from '@nestjs/common';
import { LunchMenusModule } from '../lunch-menus/lunch-menus.module.js';
import { RestaurantBranchesModule } from '../restaurant-branches/restaurant-branches.module.js';
import { RestaurantDiscoveryService } from './restaurant-discovery.service.js';
import { AdminRestaurantsController, RestaurantDiscoveryController } from './restaurants.controller.js';
import { RestaurantsService } from './restaurants.service.js';

@Module({
  imports: [LunchMenusModule, RestaurantBranchesModule],
  controllers: [AdminRestaurantsController, RestaurantDiscoveryController],
  providers: [RestaurantsService, RestaurantDiscoveryService],
})
export class RestaurantsModule {}
