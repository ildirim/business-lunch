import { Controller, Get, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { AllowPrincipals, RequirePermissions } from '../../common/decorators/authorization.decorator.js';
import { PERMISSIONS } from '../access-control/permissions.js';
import { ReportRangeDto } from './dto/report.dto.js';
import { ReportsService } from './reports.service.js';

@ApiTags('Admin · Reports')
@ApiBearerAuth()
@AllowPrincipals('ADMIN')
@Controller('admin/reports')
export class ReportsController {
  constructor(private readonly reports: ReportsService) {}

  /** Dashboard KPIs and chart series (current month, last 12 months, last 30 days). */
  @Get('dashboard')
  @RequirePermissions(PERMISSIONS.REPORTS_READ)
  dashboard() {
    return this.reports.dashboard();
  }

  @Get('overview')
  @RequirePermissions(PERMISSIONS.REPORTS_READ)
  overview(@Query() range: ReportRangeDto) {
    return this.reports.overview(range);
  }

  /** Date-range restaurant payables, split into unsettled / pending / approved / paid. */
  @Get('settlements')
  @RequirePermissions(PERMISSIONS.SETTLEMENTS_READ)
  settlements(@Query() range: ReportRangeDto) {
    return this.reports.settlements(range);
  }
}
