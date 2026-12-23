const { Client } = require('pg');

/** Drops only the database that global-setup created for this run. */
module.exports = async () => {
  const { serverUrl, name } = globalThis.__E2E_DATABASE__;
  const client = new Client({ connectionString: serverUrl });
  await client.connect();
  await client.query(`DROP DATABASE "${name}"`);
  await client.end();
};
