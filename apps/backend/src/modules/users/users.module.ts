import { Module } from '@nestjs/common';
import { CompanyEmployeesModule } from '../company-employees/company-employees.module.js';
import { DevicesService } from './devices.service.js';
import { AdminAppUsersController, UsersController } from './users.controller.js';
import { UsersService } from './users.service.js';

@Module({
  imports: [CompanyEmployeesModule],
  controllers: [UsersController, AdminAppUsersController],
  providers: [UsersService, DevicesService],
  exports: [UsersService, DevicesService],
})
export class UsersModule {}
