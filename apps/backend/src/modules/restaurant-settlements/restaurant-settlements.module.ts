import { Module } from '@nestjs/common';
import { RestaurantSettlementsController } from './restaurant-settlements.controller.js';
import { RestaurantSettlementsService } from './restaurant-settlements.service.js';

@Module({ controllers: [RestaurantSettlementsController], providers: [RestaurantSettlementsService] })
export class RestaurantSettlementsModule {}
