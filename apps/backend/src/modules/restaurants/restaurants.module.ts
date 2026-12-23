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
import { AllowFor, RequirePermissions } from '../../common/security/decorators';
import { CreateRestaurantDto, UpdateRestaurantDto } from './restaurants.dto';
import { RestaurantsService } from './restaurants.service';

@ApiTags('Admin: restaurants')
@AllowFor('ADMIN')
@Controller('admin/restaurants')
class RestaurantsController {
  constructor(private readonly restaurants: RestaurantsService) {}

  @Get()
  @RequirePermissions('restaurants:read')
  list(@Query() query: SearchQuery) {
    return this.restaurants.list(query);
  }

  @Get(':id')
  @RequirePermissions('restaurants:read')
  get(@Param('id', ParseUUIDPipe) id: string) {
    return this.restaurants.get(id);
  }

  @Post()
  @RequirePermissions('restaurants:manage')
  create(@Body() dto: CreateRestaurantDto) {
    return this.restaurants.create(dto);
  }

  @Patch(':id')
  @RequirePermissions('restaurants:manage')
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdateRestaurantDto) {
    return this.restaurants.update(id, dto);
  }
}

@Module({ controllers: [RestaurantsController], providers: [RestaurantsService] })
export class RestaurantsModule {}
