import 'dotenv/config';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { loadConfig } from '../config/env.js';
import { PostgresDatabaseClient } from './pool.js';
import { getAppliedMigrations, runMigrations } from './migrator.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const defaultMigrationsDir = path.resolve(
  __dirname,
  '../../../../infrastructure/database/migrations',
);

async function main(): Promise<void> {
  const statusOnly = process.argv.includes('--status');
  const config = loadConfig();
  const db = new PostgresDatabaseClient(config);

  try {
    if (statusOnly) {
      const applied = await getAppliedMigrations(db);
      process.stdout.write(JSON.stringify({ applied }, null, 2) + '\n');
      return;
    }

    const summary = await runMigrations(db, defaultMigrationsDir);
    process.stdout.write(JSON.stringify(summary, null, 2) + '\n');
  } finally {
    await db.close();
  }
}

main().catch((err) => {
  console.error(err instanceof Error ? err.message : err);
  process.exit(1);
});
