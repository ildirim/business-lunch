import { Body, Controller, Get, Module, Param, ParseUUIDPipe, Patch, Query } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { PageQuery } from '../../common/http/pagination';
import { AllowFor, RequirePermissions } from '../../common/security/decorators';
import { UpdateEmployeeDto } from './company-employees.dto';
import { CompanyEmployeesService } from './company-employees.service';

@ApiTags('Admin: company employees')
@AllowFor('ADMIN')
@Controller('admin')
class CompanyEmployeesController {
  constructor(private readonly employees: CompanyEmployeesService) {}

  @Get('companies/:companyId/employees')
  @RequirePermissions('companies:read')
  list(@Param('companyId', ParseUUIDPipe) companyId: string, @Query() query: PageQuery) {
    return this.employees.list(companyId, query);
  }

  /** Approve, reject or remove an employee and set who pays. */
  @Patch('company-employees/:id')
  @RequirePermissions('companies:manage')
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdateEmployeeDto) {
    return this.employees.update(id, dto);
  }
}

@Module({
  controllers: [CompanyEmployeesController],
  providers: [CompanyEmployeesService],
  exports: [CompanyEmployeesService],
})
export class CompanyEmployeesModule {}
