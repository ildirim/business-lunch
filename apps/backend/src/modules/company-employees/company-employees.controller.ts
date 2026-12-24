import { Body, Controller, Delete, Get, HttpCode, HttpStatus, Param, ParseUUIDPipe, Patch, Post, Query, Req } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Request } from 'express';
import { AllowPrincipals, RequirePermissions } from '../../common/decorators/authorization.decorator.js';
import { CurrentPrincipal } from '../../common/decorators/current-principal.decorator.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { requestMeta } from '../../common/utils/request-meta.js';
import { PERMISSIONS } from '../access-control/permissions.js';
import { CompanyEmployeesService } from './company-employees.service.js';
import { EmployeeQueryDto, InviteEmployeeDto, UpdateEmployeeDto } from './dto/company-employee.dto.js';

@ApiTags('Admin · Company employees')
@ApiBearerAuth()
@AllowPrincipals('ADMIN')
@Controller('admin')
export class CompanyEmployeesController {
  constructor(private readonly employees: CompanyEmployeesService) {}

  @Post('companies/:companyId/employees')
  @RequirePermissions(PERMISSIONS.COMPANIES_WRITE)
  invite(@Param('companyId', ParseUUIDPipe) companyId: string, @Body() dto: InviteEmployeeDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.employees.invite(companyId, dto, actor, requestMeta(req));
  }

  @Get('companies/:companyId/employees')
  @RequirePermissions(PERMISSIONS.COMPANIES_READ)
  list(@Param('companyId', ParseUUIDPipe) companyId: string, @Query() query: EmployeeQueryDto) {
    return this.employees.list(companyId, query);
  }

  @Patch('company-employees/:id')
  @RequirePermissions(PERMISSIONS.COMPANIES_WRITE)
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdateEmployeeDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.employees.update(id, dto, actor, requestMeta(req));
  }

  @Post('company-employees/:id/resend-invitation')
  @HttpCode(HttpStatus.OK)
  @RequirePermissions(PERMISSIONS.COMPANIES_WRITE)
  resend(@Param('id', ParseUUIDPipe) id: string, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.employees.resendInvitation(id, actor, requestMeta(req));
  }

  @Delete('company-employees/:id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @RequirePermissions(PERMISSIONS.COMPANIES_WRITE)
  async remove(@Param('id', ParseUUIDPipe) id: string, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    await this.employees.remove(id, actor, requestMeta(req));
  }
}
