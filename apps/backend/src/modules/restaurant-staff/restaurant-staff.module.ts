import { Module } from '@nestjs/common';
import { PartnerStaffController, RestaurantStaffController } from './restaurant-staff.controller.js';
import { RestaurantStaffService } from './restaurant-staff.service.js';

@Module({ controllers: [RestaurantStaffController, PartnerStaffController], providers: [RestaurantStaffService] })
export class RestaurantStaffModule {}
