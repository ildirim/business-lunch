import { Body, Controller, Delete, Get, HttpCode, HttpStatus, Param, ParseUUIDPipe, Patch, Post, Put, Query, Req } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Request } from 'express';
import { AllowPrincipals, RequirePermissions } from '../../common/decorators/authorization.decorator.js';
import { CurrentPrincipal } from '../../common/decorators/current-principal.decorator.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { requestMeta } from '../../common/utils/request-meta.js';
import { PERMISSIONS } from '../access-control/permissions.js';
import { CompaniesService } from './companies.service.js';
import { CompanyQueryDto, CreateCompanyDto, UpdateCompanyDto, UpsertBillingAccountDto } from './dto/company.dto.js';

@ApiTags('Admin · Companies')
@ApiBearerAuth()
@AllowPrincipals('ADMIN')
@Controller('admin/companies')
export class CompaniesController {
  constructor(private readonly companies: CompaniesService) {}

  @Post()
  @RequirePermissions(PERMISSIONS.COMPANIES_WRITE)
  create(@Body() dto: CreateCompanyDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.companies.create(dto, actor, requestMeta(req));
  }

  @Get()
  @RequirePermissions(PERMISSIONS.COMPANIES_READ)
  list(@Query() query: CompanyQueryDto) {
    return this.companies.list(query);
  }

  @Get(':id')
  @RequirePermissions(PERMISSIONS.COMPANIES_READ)
  get(@Param('id', ParseUUIDPipe) id: string) {
    return this.companies.get(id);
  }

  @Patch(':id')
  @RequirePermissions(PERMISSIONS.COMPANIES_WRITE)
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdateCompanyDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.companies.update(id, dto, actor, requestMeta(req));
  }

  @Post(':id/verify')
  @HttpCode(HttpStatus.OK)
  @RequirePermissions(PERMISSIONS.COMPANIES_WRITE)
  verify(@Param('id', ParseUUIDPipe) id: string, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.companies.verify(id, actor, requestMeta(req));
  }

  @Put(':id/billing-account')
  @RequirePermissions(PERMISSIONS.COMPANIES_WRITE)
  upsertBilling(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpsertBillingAccountDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.companies.upsertBillingAccount(id, dto, actor, requestMeta(req));
  }

  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @RequirePermissions(PERMISSIONS.COMPANIES_WRITE)
  async remove(@Param('id', ParseUUIDPipe) id: string, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    await this.companies.remove(id, actor, requestMeta(req));
  }
}
