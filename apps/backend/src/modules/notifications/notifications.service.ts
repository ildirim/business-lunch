import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { Page, PageQuery, toSkipTake } from '../../common/http/pagination';
import type { NotificationType } from '../../generated/prisma/client';
import { Db, PrismaService } from '../../infrastructure/prisma/prisma.module';

/** In-app inbox. Push, SMS or e-mail delivery can read the same rows later. */
@Injectable()
export class NotificationsService {
  constructor(private readonly prisma: PrismaService) {}

  async notify(db: Db, userId: string, type: NotificationType, title: string, body: string) {
    await db.notification.create({ data: { userId, type, title, body } });
  }

  async list(userId: string, query: PageQuery) {
    const [items, total] = await Promise.all([
      this.prisma.notification.findMany({
        where: { userId },
        orderBy: { createdAt: 'desc' },
        ...toSkipTake(query),
      }),
      this.prisma.notification.count({ where: { userId } }),
    ]);
    return new Page(items, total, query);
  }

  async markRead(userId: string, id: string): Promise<void> {
    const { count } = await this.prisma.notification.updateMany({
      where: { id, userId },
      data: { readAt: new Date() },
    });
    if (count === 0) throw AppError.notFound('Notification');
  }
}
