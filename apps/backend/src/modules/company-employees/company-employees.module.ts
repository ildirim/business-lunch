import { Module } from '@nestjs/common';
import { CompanyEmployeesController } from './company-employees.controller.js';
import { CompanyEmployeesService } from './company-employees.service.js';

@Module({
  controllers: [CompanyEmployeesController],
  providers: [CompanyEmployeesService],
  exports: [CompanyEmployeesService],
})
export class CompanyEmployeesModule {}
