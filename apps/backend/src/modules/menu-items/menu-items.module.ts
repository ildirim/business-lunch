import { Body, Controller, Injectable, Module, Param, ParseUUIDPipe, Put } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  IsArray,
  IsOptional,
  IsString,
  Length,
  MaxLength,
  ValidateNested,
} from 'class-validator';
import { Trim } from '../../common/http/transforms';
import { AllowFor, RequirePermissions } from '../../common/security/decorators';
import { PrismaService } from '../../infrastructure/prisma/prisma.module';
import { AuditService } from '../audit-logs/audit.service';

class MenuItemDto {
  @Trim()
  @IsString()
  @Length(2, 160)
  name: string;

  @Trim()
  @IsString()
  @MaxLength(500)
  @IsOptional()
  description?: string;
}

class ReplaceMenuItemsDto {
  /** The complete list, in display order. */
  @IsArray()
  @ArrayMaxSize(50)
  @ValidateNested({ each: true })
  @Type(() => MenuItemDto)
  items: MenuItemDto[];
}

@Injectable()
export class MenuItemsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditService,
  ) {}

  replace(menuId: string, items: MenuItemDto[]) {
    return this.prisma.$transaction(async (tx) => {
      await tx.menuItem.deleteMany({ where: { menuId } });
      const created = await tx.menuItem.createManyAndReturn({
        data: items.map((item, position) => ({ ...item, menuId, position })),
      });
      await this.audit.record(tx, {
        action: 'menu.items_replaced',
        entityType: 'LunchMenu',
        entityId: menuId,
        metadata: { items: items.map((i) => i.name) },
      });
      return created;
    });
  }
}

@ApiTags('Admin: menu items')
@AllowFor('ADMIN')
@RequirePermissions('restaurants:manage')
@Controller('admin/menus/:menuId/items')
class MenuItemsController {
  constructor(private readonly items: MenuItemsService) {}

  @Put()
  replace(@Param('menuId', ParseUUIDPipe) menuId: string, @Body() dto: ReplaceMenuItemsDto) {
    return this.items.replace(menuId, dto.items);
  }
}

@Module({ controllers: [MenuItemsController], providers: [MenuItemsService] })
export class MenuItemsModule {}
