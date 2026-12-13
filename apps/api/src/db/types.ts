export interface QueryResultRow {
  [column: string]: unknown;
}

export interface QueryResult<T = QueryResultRow> {
  rows: T[];
  rowCount: number | null;
}

export interface QueryExecutor {
  query<T = QueryResultRow>(sql: string, params?: readonly unknown[]): Promise<QueryResult<T>>;
}

export interface DatabaseClient extends QueryExecutor {
  withTransaction<T>(fn: (tx: QueryExecutor) => Promise<T>): Promise<T>;
  ping(): Promise<{ ok: boolean; latencyMs: number; message?: string }>;
  close(): Promise<void>;
}
