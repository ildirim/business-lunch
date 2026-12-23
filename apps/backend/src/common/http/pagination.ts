import { Type } from 'class-transformer';
import { IsInt, IsOptional, IsString, Max, MaxLength, Min } from 'class-validator';

export class PageQuery {
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(100000)
  @IsOptional()
  page: number = 1;

  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(100)
  @IsOptional()
  pageSize: number = 20;
}

export class SearchQuery extends PageQuery {
  @IsString()
  @MaxLength(100)
  @IsOptional()
  search?: string;
}

export const toSkipTake = (q: PageQuery) => ({
  skip: (q.page - 1) * q.pageSize,
  take: q.pageSize,
});

export class Page<T> {
  readonly meta: { page: number; pageSize: number; total: number; totalPages: number };

  constructor(
    readonly items: T[],
    total: number,
    query: PageQuery,
  ) {
    this.meta = {
      page: query.page,
      pageSize: query.pageSize,
      total,
      totalPages: Math.ceil(total / query.pageSize),
    };
  }
}
