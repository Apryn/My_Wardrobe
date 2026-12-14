import type { DatabaseClient } from '../db/types.js';
import type { AiChatMessageEntity, AiUsageLogEntity } from './gemini-stylist-service.js';

export interface AiStylistRepository {
  getDailyUsageSummary(
    userId: string,
    sinceIso: string,
  ): Promise<{ count: number; estimatedCostUsd: number }>;
  recordUsageLog(log: AiUsageLogEntity): Promise<void>;
  appendChatMessage(message: AiChatMessageEntity): Promise<void>;
  listChatMessages(userId: string, sessionId: string): Promise<AiChatMessageEntity[]>;
  purgeUserData(userId: string): Promise<void>;
}

export class InMemoryAiStylistRepository implements AiStylistRepository {
  private readonly usageLogs: AiUsageLogEntity[] = [];
  private readonly chatMessages: AiChatMessageEntity[] = [];

  async getDailyUsageSummary(
    userId: string,
    sinceIso: string,
  ): Promise<{ count: number; estimatedCostUsd: number }> {
    const sinceMs = Date.parse(sinceIso);
    const todayLogs = this.usageLogs.filter(
      (l) => l.userId === userId && Date.parse(l.createdAt) >= sinceMs,
    );
    const estimatedCostUsd = Number(
      todayLogs.reduce((acc, l) => acc + l.estimatedCostUsd, 0).toFixed(6),
    );
    return { count: todayLogs.length, estimatedCostUsd };
  }

  async recordUsageLog(log: AiUsageLogEntity): Promise<void> {
    this.usageLogs.push(log);
  }

  async appendChatMessage(message: AiChatMessageEntity): Promise<void> {
    this.chatMessages.push(message);
  }

  async listChatMessages(userId: string, sessionId: string): Promise<AiChatMessageEntity[]> {
    return this.chatMessages.filter((m) => m.userId === userId && m.sessionId === sessionId);
  }

  async purgeUserData(userId: string): Promise<void> {
    for (let i = this.chatMessages.length - 1; i >= 0; i -= 1) {
      if (this.chatMessages[i]?.userId === userId) this.chatMessages.splice(i, 1);
    }
    for (let i = this.usageLogs.length - 1; i >= 0; i -= 1) {
      if (this.usageLogs[i]?.userId === userId) this.usageLogs.splice(i, 1);
    }
  }
}

interface ChatRow {
  id: string;
  user_id: string;
  session_id: string;
  role: string;
  content: string;
  recommended_item_ids: string[] | string;
  source: string;
  created_at: Date | string;
}

function toIso(value: Date | string): string {
  return value instanceof Date ? value.toISOString() : new Date(value).toISOString();
}

export class PostgresAiStylistRepository implements AiStylistRepository {
  constructor(private readonly db: DatabaseClient) {}

  async getDailyUsageSummary(
    userId: string,
    sinceIso: string,
  ): Promise<{ count: number; estimatedCostUsd: number }> {
    const res = await this.db.query<{ cnt: string | number; total_cost: string | number | null }>(
      `SELECT COUNT(*) AS cnt, COALESCE(SUM(estimated_cost_usd), 0) AS total_cost
       FROM ai_usage_logs
       WHERE user_id = $1 AND created_at >= $2`,
      [userId, sinceIso],
    );
    const row = res.rows[0];
    return {
      count: Number(row?.cnt ?? 0),
      estimatedCostUsd: Number(Number(row?.total_cost ?? 0).toFixed(6)),
    };
  }

  async recordUsageLog(log: AiUsageLogEntity): Promise<void> {
    await this.db.query(
      `INSERT INTO ai_usage_logs (
         id, user_id, endpoint, model, prompt_tokens, output_tokens,
         estimated_cost_usd, status, latency_ms, created_at
       )
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)`,
      [
        log.id,
        log.userId,
        log.endpoint,
        log.model,
        log.promptTokens,
        log.outputTokens,
        log.estimatedCostUsd,
        log.status,
        log.latencyMs,
        log.createdAt,
      ],
    );
  }

  async appendChatMessage(message: AiChatMessageEntity): Promise<void> {
    await this.db.query(
      `INSERT INTO ai_chat_messages (
         id, user_id, session_id, role, content, recommended_item_ids, source, created_at
       )
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8)`,
      [
        message.id,
        message.userId,
        message.sessionId,
        message.role,
        message.content,
        JSON.stringify(message.recommendedItemIds),
        message.source,
        message.createdAt,
      ],
    );
  }

  async listChatMessages(userId: string, sessionId: string): Promise<AiChatMessageEntity[]> {
    const res = await this.db.query<ChatRow>(
      `SELECT id, user_id, session_id, role, content, recommended_item_ids, source, created_at
       FROM ai_chat_messages
       WHERE user_id = $1 AND session_id = $2
       ORDER BY created_at ASC`,
      [userId, sessionId],
    );

    return res.rows.map((row) => ({
      id: row.id,
      userId: row.user_id,
      sessionId: row.session_id,
      role: row.role === 'assistant' ? 'assistant' : 'user',
      content: row.content,
      recommendedItemIds:
        typeof row.recommended_item_ids === 'string'
          ? (JSON.parse(row.recommended_item_ids) as string[])
          : row.recommended_item_ids,
      source: row.source === 'fallback' ? 'fallback' : 'gemini',
      createdAt: toIso(row.created_at),
    }));
  }

  async purgeUserData(userId: string): Promise<void> {
    await this.db.withTransaction(async (tx) => {
      await tx.query('DELETE FROM ai_chat_messages WHERE user_id = $1', [userId]);
      await tx.query('DELETE FROM ai_usage_logs WHERE user_id = $1', [userId]);
    });
  }
}
