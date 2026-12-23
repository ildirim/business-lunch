import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { Page, PageQuery, toSkipTake } from '../../common/http/pagination';
import { Db, PrismaService } from '../../infrastructure/prisma/prisma.module';
import type { Funding } from '../company-employees/company-employees.service';
import { allocate } from './domain/allocation';

export interface OfflinePayment {
  userId: string;
  subscriptionId: string;
  listPriceMinor: number;
  discountMinor: number;
  currency: string;
  funding: Funding;
  reference?: string;
}

@Injectable()
export class PaymentsService {
  constructor(private readonly prisma: PrismaService) {}

  /**
   * Records money an administrator received outside the platform. The company part is only noted
   * as owed: corporate invoicing will later collect the AWAITING_INVOICE rows.
   */
  async recordOffline(tx: Db, input: OfflinePayment) {
    const { funding, ...payment } = input;
    const amountMinor = input.listPriceMinor - input.discountMinor;
    const { userMinor, companyMinor } = allocate(amountMinor, funding.companyShareBps);
    if (userMinor > 0 && !input.reference) {
      throw AppError.rule(
        'PAYMENT_REFERENCE_REQUIRED',
        'Enter the receipt or bank reference of the amount paid by the user',
        { userMinor, currency: input.currency },
      );
    }
    return tx.payment.create({
      data: {
        ...payment,
        amountMinor,
        method: 'OFFLINE',
        status: companyMinor > 0 ? 'PARTIALLY_PAID' : 'PAID',
        allocations: {
          create: [
            { payerType: 'USER' as const, amountMinor: userMinor, status: 'PAID' as const },
            {
              payerType: 'COMPANY' as const,
              companyId: funding.companyId,
              amountMinor: companyMinor,
              status: 'AWAITING_INVOICE' as const,
            },
          ].filter((row) => row.amountMinor > 0),
        },
      },
      include: { allocations: true },
    });
  }

  async list(query: PageQuery) {
    const [items, total] = await Promise.all([
      this.prisma.payment.findMany({
        include: {
          allocations: true,
          user: { select: { id: true, fullName: true, email: true } },
        },
        orderBy: { createdAt: 'desc' },
        ...toSkipTake(query),
      }),
      this.prisma.payment.count(),
    ]);
    return new Page(items, total, query);
  }
}
