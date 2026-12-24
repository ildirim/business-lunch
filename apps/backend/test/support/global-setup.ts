/**
 * Vitest global setup for integration tests: creates an isolated `<db>_test` database on the same
 * PostgreSQL server (override with E2E_DATABASE_URL), applies all migrations and truncates every
 * table, so each run starts clean and never touches development data.
 */
import { execFileSync } from 'node:child_process';
import { config as loadEnv } from 'dotenv';
import pg from 'pg';

export function testDatabaseUrl(): string {
  loadEnv({ path: ['.env', '../../.env'], quiet: true });
  if (process.env.E2E_DATABASE_URL) return process.env.E2E_DATABASE_URL;
  const base = process.env.DATABASE_URL;
  if (!base) throw new Error('DATABASE_URL (or E2E_DATABASE_URL) is required for integration tests');
  const url = new URL(base);
  url.pathname = `${url.pathname.replace(/\/$/, '')}_test`;
  return url.toString();
}

export default async function setup(): Promise<void> {
  const url = new URL(testDatabaseUrl());
  const database = url.pathname.slice(1);
  if (!/^[A-Za-z0-9_]+$/.test(database)) throw new Error(`Unsafe test database name: ${database}`);
  if (!database.endsWith('_test')) throw new Error('Integration tests only run against a database whose name ends in _test');

  const admin = new URL(url);
  admin.pathname = '/postgres';
  const client = new pg.Client({ connectionString: admin.toString() });
  await client.connect();
  const exists = await client.query('SELECT 1 FROM pg_database WHERE datname = $1', [database]);
  if (exists.rowCount === 0) await client.query(`CREATE DATABASE "${database}"`);
  await client.end();

  execFileSync('npx', ['prisma', 'migrate', 'deploy'], { env: { ...process.env, DATABASE_URL: url.toString() }, stdio: 'pipe' });

  const db = new pg.Client({ connectionString: url.toString() });
  await db.connect();
  const tables = await db.query<{ tablename: string }>(
    "SELECT tablename FROM pg_tables WHERE schemaname = 'public' AND tablename <> '_prisma_migrations'",
  );
  // TRUNCATE does not fire the row-level immutability triggers; this only ever runs on *_test.
  await db.query(`TRUNCATE ${tables.rows.map((t) => `"${t.tablename}"`).join(', ')} RESTART IDENTITY CASCADE`);
  await db.end();
}
