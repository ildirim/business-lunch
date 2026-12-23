const { execFileSync } = require('node:child_process');
const path = require('node:path');
const { Client } = require('pg');

/**
 * Creates a new database for this run on the server of TEST_DATABASE_URL and migrates it.
 * Existing databases, including the one named in the URL, are never written to.
 */
module.exports = async () => {
  const serverUrl = process.env.TEST_DATABASE_URL;
  if (!serverUrl || !process.env.TEST_REDIS_URL) {
    throw new Error('Set TEST_DATABASE_URL and TEST_REDIS_URL to run the end-to-end tests');
  }
  const name = `bl_e2e_${Date.now()}_${process.pid}`;
  const client = new Client({ connectionString: serverUrl });
  await client.connect();
  await client.query(`CREATE DATABASE "${name}"`);
  await client.end();

  const url = new URL(serverUrl);
  url.pathname = `/${name}`;
  globalThis.__E2E_DATABASE__ = { serverUrl, name };
  process.env.E2E_DATABASE_URL = url.toString();
  execFileSync('npx', ['prisma', 'migrate', 'deploy'], {
    cwd: path.join(__dirname, '..'),
    env: { ...process.env, DATABASE_URL: process.env.E2E_DATABASE_URL },
    stdio: 'pipe',
  });
};
