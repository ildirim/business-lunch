import {
  Body,
  Controller,
  Get,
  Module,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Query,
} from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { SearchQuery } from '../../common/http/pagination';
import {
  AllowFor,
  Public,
  RequirePermissions,
  StrictRateLimit,
} from '../../common/security/decorators';
import { CompaniesService } from './companies.service';
import { CompanyStatusDto, RegisterCompanyDto } from './companies.dto';

@ApiTags('Companies')
@Controller('companies')
class CompanyRegistrationController {
  constructor(private readonly companies: CompaniesService) {}

  @Public()
  @StrictRateLimit()
  @Post('register')
  register(@Body() dto: RegisterCompanyDto) {
    return this.companies.register(dto);
  }
}

@ApiTags('Admin: companies')
@AllowFor('ADMIN')
@Controller('admin/companies')
class CompaniesController {
  constructor(private readonly companies: CompaniesService) {}

  @Get()
  @RequirePermissions('companies:read')
  list(@Query() query: SearchQuery) {
    return this.companies.list(query);
  }

  @Patch(':id/status')
  @RequirePermissions('companies:manage')
  setStatus(@Param('id', ParseUUIDPipe) id: string, @Body() dto: CompanyStatusDto) {
    return this.companies.setStatus(id, dto.status);
  }
}

@Module({
  controllers: [CompanyRegistrationController, CompaniesController],
  providers: [CompaniesService],
})
export class CompaniesModule {}
