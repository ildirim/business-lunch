# Backend API

NestJS 12, TypeScript, PostgreSQL through Prisma 7, Redis. How it is built:
[architecture](../../docs/architecture/README.md). How to start and test it: [main README](../../README.md).

| Command | Does |
| --- | --- |
| `npm run start:dev` | Runs with reload on port 3000 |
| `npm run build`, `npm start` | Compiles to `dist`, runs it |
| `npm run lint`, `npm run typecheck` | Static checks |
| `npm test` | Unit tests, no services needed |
| `npm run test:e2e` | Tests over HTTP; needs `TEST_DATABASE_URL` and `TEST_REDIS_URL` |
| `npm run db:migrate:dev`, `npm run db:migrate` | Creates and applies, or only applies migrations |
| `npm run db:bootstrap` | Installs permissions and roles, creates the first administrator (after `build`) |

Settings come from `apps/backend/.env`, then the `.env` in the repository root; real environment variables
win. The Prisma client is generated into `src/generated` and is not committed.

## Add an endpoint

1. Put it in the module that owns the data. Validate the input with a DTO.
2. Declare the audience with `@AllowFor(...)`, and `@RequirePermissions(...)` for administrators or staff.
   Without either the route is refused.
3. Add a new permission to `common/security/permissions.ts` and run `db:bootstrap`.
4. Change data and call `AuditService.record` in the same transaction.
5. Throw `AppError` with a stable code for expected failures.
