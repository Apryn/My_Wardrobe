import { createHash } from 'node:crypto';
import { readdir, readFile } from 'node:fs/promises';
import path from 'node:path';
import type { DatabaseClient } from './types.js';

export interface MigrationRecord {
  version: string;
  filename: string;
  checksum: string;
  applied_at: string;
}

export interface MigrationRunSummary {
  applied: string[];
  skipped: string[];
  totalDiscovered: number;
}

const MIGRATIONS_TABLE_SQL = `
CREATE TABLE IF NOT EXISTS schema_migrations (
  version TEXT PRIMARY KEY,
  filename TEXT NOT NULL,
  checksum TEXT NOT NULL,
  applied_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
`;

function computeChecksum(content: string): string {
  return createHash('sha256').update(content, 'utf8').digest('hex');
}

export async function discoverMigrations(migrationsDir: string): Promise<
  Array<{
    version: string;
    filename: string;
    sql: string;
    checksum: string;
  }>
> {
  const entries = await readdir(migrationsDir, { withFileTypes: true });
  const sqlFiles = entries
    .filter((entry) => entry.isFile() && entry.name.endsWith('.sql'))
    .map((entry) => entry.name)
    .sort((a, b) => a.localeCompare(b));

  const discovered = [];
  for (const filename of sqlFiles) {
    const version = filename.split('_')[0] ?? filename.replace(/\.sql$/, '');
    const fullPath = path.join(migrationsDir, filename);
    const sql = await readFile(fullPath, 'utf8');
    discovered.push({
      version,
      filename,
      sql,
      checksum: computeChecksum(sql),
    });
  }
  return discovered;
}

export async function getAppliedMigrations(db: DatabaseClient): Promise<MigrationRecord[]> {
  await db.query(MIGRATIONS_TABLE_SQL);
  const res = await db.query<{
    version: string;
    filename: string;
    checksum: string;
    applied_at: string | Date;
  }>('SELECT version, filename, checksum, applied_at FROM schema_migrations ORDER BY version ASC');

  return res.rows.map((row) => ({
    version: row.version,
    filename: row.filename,
    checksum: row.checksum,
    applied_at:
      row.applied_at instanceof Date ? row.applied_at.toISOString() : String(row.applied_at),
  }));
}

export async function runMigrations(
  db: DatabaseClient,
  migrationsDir: string,
): Promise<MigrationRunSummary> {
  await db.query(MIGRATIONS_TABLE_SQL);
  const discovered = await discoverMigrations(migrationsDir);
  const existing = await getAppliedMigrations(db);
  const existingByVersion = new Map(existing.map((m) => [m.version, m]));

  const applied: string[] = [];
  const skipped: string[] = [];

  for (const migration of discovered) {
    const prior = existingByVersion.get(migration.version);
    if (prior) {
      if (prior.checksum !== migration.checksum) {
        throw new Error(
          `Migration checksum mismatch for ${migration.filename}: expected ${prior.checksum}, got ${migration.checksum}`,
        );
      }
      skipped.push(migration.filename);
      continue;
    }

    await db.withTransaction(async (tx) => {
      await tx.query(migration.sql);
      await tx.query(
        'INSERT INTO schema_migrations (version, filename, checksum) VALUES ($1, $2, $3)',
        [migration.version, migration.filename, migration.checksum],
      );
    });
    applied.push(migration.filename);
  }

  return {
    applied,
    skipped,
    totalDiscovered: discovered.length,
  };
}
