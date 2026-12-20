import type { AuthUser } from '@my-wardrobe/api-contracts';
import type { DatabaseClient } from '../db/types.js';
import type { VerifiedGoogleIdentity } from './google-token-verifier.js';
import type { AuthRepository, StoredSessionRecord } from './session-service.js';

interface UserRow {
  id: string;
  google_subject: string;
  email: string;
  email_verified: boolean;
  display_name: string | null;
  avatar_url: string | null;
  created_at: Date | string;
  updated_at: Date | string;
}

interface SessionRow {
  id: string;
  user_id: string;
  refresh_token_hash: string;
  device_id: string | null;
  platform: string | null;
  expires_at: Date | string;
  revoked_at: Date | string | null;
}

function mapUserRow(row: UserRow): AuthUser {
  return {
    id: row.id,
    googleSubject: row.google_subject,
    email: row.email,
    emailVerified: row.email_verified,
    displayName: row.display_name,
    avatarUrl: row.avatar_url,
    createdAt:
      row.created_at instanceof Date ? row.created_at.toISOString() : String(row.created_at),
    updatedAt:
      row.updated_at instanceof Date ? row.updated_at.toISOString() : String(row.updated_at),
  };
}

export class PostgresAuthRepository implements AuthRepository {
  constructor(private readonly db: DatabaseClient) {}

  async upsertUserFromGoogle(identity: VerifiedGoogleIdentity): Promise<AuthUser> {
    const res = await this.db.query<UserRow>(
      `INSERT INTO users (google_subject, email, email_verified, display_name, avatar_url)
       VALUES ($1, $2, $3, $4, $5)
       ON CONFLICT (google_subject)
       DO UPDATE SET
         email = EXCLUDED.email,
         email_verified = EXCLUDED.email_verified,
         display_name = EXCLUDED.display_name,
         avatar_url = EXCLUDED.avatar_url,
         deleted_at = NULL,
         updated_at = NOW()
       RETURNING id, google_subject, email, email_verified, display_name, avatar_url, created_at, updated_at`,
      [
        identity.subject,
        identity.email,
        identity.emailVerified,
        identity.displayName,
        identity.avatarUrl,
      ],
    );
    const row = res.rows[0];
    if (!row) {
      throw new Error('Failed to upsert user from Google identity');
    }
    return mapUserRow(row);
  }

  async findUserById(userId: string): Promise<AuthUser | null> {
    const res = await this.db.query<UserRow>(
      `SELECT id, google_subject, email, email_verified, display_name, avatar_url, created_at, updated_at
       FROM users WHERE id = $1 AND deleted_at IS NULL`,
      [userId],
    );
    return res.rows[0] ? mapUserRow(res.rows[0]) : null;
  }

  async updateUserProfile(
    userId: string,
    patch: { displayName?: string; avatarUrl?: string | null },
  ): Promise<AuthUser | null> {
    const current = await this.findUserById(userId);
    if (!current) return null;
    const nextName = patch.displayName !== undefined ? patch.displayName : current.displayName;
    const nextAvatar = patch.avatarUrl !== undefined ? patch.avatarUrl : current.avatarUrl;
    const res = await this.db.query<UserRow>(
      `UPDATE users
       SET display_name = $2, avatar_url = $3, updated_at = NOW()
       WHERE id = $1 AND deleted_at IS NULL
       RETURNING id, google_subject, email, email_verified, display_name, avatar_url, created_at, updated_at`,
      [userId, nextName, nextAvatar],
    );
    return res.rows[0] ? mapUserRow(res.rows[0]) : null;
  }

  async softDeleteUser(userId: string): Promise<void> {
    await this.db.query('UPDATE users SET deleted_at = NOW(), updated_at = NOW() WHERE id = $1', [
      userId,
    ]);
    await this.revokeAllSessionsForUser(userId);
  }

  async createSession(record: StoredSessionRecord): Promise<void> {
    await this.db.query(
      `INSERT INTO user_sessions (id, user_id, refresh_token_hash, device_id, platform, expires_at)
       VALUES ($1, $2, $3, $4, $5, $6)`,
      [
        record.id,
        record.userId,
        record.refreshTokenHash,
        record.deviceId,
        record.platform,
        record.expiresAt.toISOString(),
      ],
    );
  }

  async findActiveSessionByRefreshHash(
    refreshTokenHash: string,
  ): Promise<StoredSessionRecord | null> {
    const res = await this.db.query<SessionRow>(
      `SELECT id, user_id, refresh_token_hash, device_id, platform, expires_at, revoked_at
       FROM user_sessions
       WHERE refresh_token_hash = $1 AND revoked_at IS NULL AND expires_at > NOW()`,
      [refreshTokenHash],
    );
    const row = res.rows[0];
    if (!row) return null;
    return {
      id: row.id,
      userId: row.user_id,
      refreshTokenHash: row.refresh_token_hash,
      deviceId: row.device_id,
      platform: row.platform,
      expiresAt: new Date(row.expires_at),
      revokedAt: row.revoked_at ? new Date(row.revoked_at) : null,
    };
  }

  async findSessionByRefreshHash(refreshTokenHash: string): Promise<StoredSessionRecord | null> {
    const res = await this.db.query<SessionRow>(
      `SELECT id, user_id, refresh_token_hash, device_id, platform, expires_at, revoked_at
       FROM user_sessions
       WHERE refresh_token_hash = $1`,
      [refreshTokenHash],
    );
    const row = res.rows[0];
    if (!row) return null;
    return {
      id: row.id,
      userId: row.user_id,
      refreshTokenHash: row.refresh_token_hash,
      deviceId: row.device_id,
      platform: row.platform,
      expiresAt: new Date(row.expires_at),
      revokedAt: row.revoked_at ? new Date(row.revoked_at) : null,
    };
  }

  async consumeActiveSessionByRefreshHash(
    refreshTokenHash: string,
  ): Promise<StoredSessionRecord | null> {
    const res = await this.db.query<SessionRow>(
      `UPDATE user_sessions
       SET revoked_at = NOW()
       WHERE refresh_token_hash = $1 AND revoked_at IS NULL AND expires_at > NOW()
       RETURNING id, user_id, refresh_token_hash, device_id, platform, expires_at, revoked_at`,
      [refreshTokenHash],
    );
    const row = res.rows[0];
    if (!row) return null;
    return {
      id: row.id,
      userId: row.user_id,
      refreshTokenHash: row.refresh_token_hash,
      deviceId: row.device_id,
      platform: row.platform,
      expiresAt: new Date(row.expires_at),
      revokedAt: row.revoked_at ? new Date(row.revoked_at) : null,
    };
  }

  async isSessionActive(sessionId: string, userId: string): Promise<boolean> {
    const res = await this.db.query<{ id: string }>(
      `SELECT s.id
       FROM user_sessions s
       INNER JOIN users u ON u.id = s.user_id
       WHERE s.id = $1
         AND s.user_id = $2
         AND s.revoked_at IS NULL
         AND s.expires_at > NOW()
         AND u.deleted_at IS NULL
       LIMIT 1`,
      [sessionId, userId],
    );
    return res.rows.length > 0;
  }

  async listActiveSessionsForUser(userId: string): Promise<StoredSessionRecord[]> {
    const res = await this.db.query<SessionRow>(
      `SELECT id, user_id, refresh_token_hash, device_id, platform, expires_at, revoked_at
       FROM user_sessions
       WHERE user_id = $1 AND revoked_at IS NULL AND expires_at > NOW()
       ORDER BY created_at DESC`,
      [userId],
    );
    return res.rows.map((row) => ({
      id: row.id,
      userId: row.user_id,
      refreshTokenHash: row.refresh_token_hash,
      deviceId: row.device_id,
      platform: row.platform,
      expiresAt: new Date(row.expires_at),
      revokedAt: row.revoked_at ? new Date(row.revoked_at) : null,
    }));
  }

  async revokeSessionByRefreshHash(refreshTokenHash: string): Promise<void> {
    await this.db.query(
      'UPDATE user_sessions SET revoked_at = NOW() WHERE refresh_token_hash = $1 AND revoked_at IS NULL',
      [refreshTokenHash],
    );
  }

  async revokeSessionById(sessionId: string): Promise<void> {
    await this.db.query(
      'UPDATE user_sessions SET revoked_at = NOW() WHERE id = $1 AND revoked_at IS NULL',
      [sessionId],
    );
  }

  async revokeAllSessionsForUser(userId: string): Promise<void> {
    await this.db.query(
      'UPDATE user_sessions SET revoked_at = NOW() WHERE user_id = $1 AND revoked_at IS NULL',
      [userId],
    );
  }
}
