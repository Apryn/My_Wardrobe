import { createHash, randomBytes, randomUUID } from 'node:crypto';
import { SignJWT, jwtVerify } from 'jose';
import type { AuthSessionResponse, AuthUser } from '@my-wardrobe/api-contracts';
import type { AppConfig } from '../config/env.js';
import { AppError } from '../errors/app-error.js';
import type { VerifiedGoogleIdentity } from './google-token-verifier.js';

export interface SessionPrincipal {
  userId: string;
  email: string;
  sessionId: string;
}

export interface StoredSessionRecord {
  id: string;
  userId: string;
  refreshTokenHash: string;
  deviceId: string | null;
  platform: string | null;
  expiresAt: Date;
  revokedAt: Date | null;
}

export interface AuthRepository {
  upsertUserFromGoogle(identity: VerifiedGoogleIdentity): Promise<AuthUser>;
  findUserById(userId: string): Promise<AuthUser | null>;
  updateUserProfile(
    userId: string,
    patch: { displayName?: string; avatarUrl?: string | null },
  ): Promise<AuthUser | null>;
  softDeleteUser(userId: string): Promise<void>;
  createSession(record: StoredSessionRecord): Promise<void>;
  findActiveSessionByRefreshHash(refreshTokenHash: string): Promise<StoredSessionRecord | null>;
  findSessionByRefreshHash(refreshTokenHash: string): Promise<StoredSessionRecord | null>;
  consumeActiveSessionByRefreshHash(refreshTokenHash: string): Promise<StoredSessionRecord | null>;
  isSessionActive(sessionId: string, userId: string): Promise<boolean>;
  listActiveSessionsForUser(userId: string): Promise<StoredSessionRecord[]>;
  revokeSessionByRefreshHash(refreshTokenHash: string): Promise<void>;
  revokeSessionById(sessionId: string): Promise<void>;
  revokeAllSessionsForUser(userId: string): Promise<void>;
}

export class InMemoryAuthRepository implements AuthRepository {
  private readonly usersById = new Map<string, AuthUser>();
  private readonly userIdBySubject = new Map<string, string>();
  private readonly sessionsByHash = new Map<string, StoredSessionRecord>();

  async upsertUserFromGoogle(identity: VerifiedGoogleIdentity): Promise<AuthUser> {
    const now = new Date().toISOString();
    const existingId = this.userIdBySubject.get(identity.subject);
    if (existingId) {
      const current = this.usersById.get(existingId)!;
      const updated: AuthUser = {
        ...current,
        email: identity.email,
        emailVerified: identity.emailVerified,
        displayName: identity.displayName,
        avatarUrl: identity.avatarUrl,
        updatedAt: now,
      };
      this.usersById.set(existingId, updated);
      return updated;
    }

    const created: AuthUser = {
      id: randomUUID(),
      googleSubject: identity.subject,
      email: identity.email,
      emailVerified: identity.emailVerified,
      displayName: identity.displayName,
      avatarUrl: identity.avatarUrl,
      createdAt: now,
      updatedAt: now,
    };
    this.usersById.set(created.id, created);
    this.userIdBySubject.set(created.googleSubject, created.id);
    return created;
  }

  async findUserById(userId: string): Promise<AuthUser | null> {
    return this.usersById.get(userId) ?? null;
  }

  async updateUserProfile(
    userId: string,
    patch: { displayName?: string; avatarUrl?: string | null },
  ): Promise<AuthUser | null> {
    const existing = this.usersById.get(userId);
    if (!existing) return null;
    const updated: AuthUser = {
      ...existing,
      displayName: patch.displayName !== undefined ? patch.displayName : existing.displayName,
      avatarUrl: patch.avatarUrl !== undefined ? patch.avatarUrl : existing.avatarUrl,
      updatedAt: new Date().toISOString(),
    };
    this.usersById.set(userId, updated);
    return updated;
  }

  async softDeleteUser(userId: string): Promise<void> {
    const existing = this.usersById.get(userId);
    if (existing) {
      this.userIdBySubject.delete(existing.googleSubject);
      this.usersById.delete(userId);
    }
    await this.revokeAllSessionsForUser(userId);
  }

  async createSession(record: StoredSessionRecord): Promise<void> {
    this.sessionsByHash.set(record.refreshTokenHash, record);
  }

  async findActiveSessionByRefreshHash(
    refreshTokenHash: string,
  ): Promise<StoredSessionRecord | null> {
    const rec = this.sessionsByHash.get(refreshTokenHash);
    if (!rec || rec.revokedAt !== null || rec.expiresAt.getTime() <= Date.now()) {
      return null;
    }
    return rec;
  }

  async findSessionByRefreshHash(refreshTokenHash: string): Promise<StoredSessionRecord | null> {
    return this.sessionsByHash.get(refreshTokenHash) ?? null;
  }

  async consumeActiveSessionByRefreshHash(
    refreshTokenHash: string,
  ): Promise<StoredSessionRecord | null> {
    const rec = this.sessionsByHash.get(refreshTokenHash);
    if (!rec || rec.revokedAt !== null || rec.expiresAt.getTime() <= Date.now()) {
      return null;
    }
    rec.revokedAt = new Date();
    return rec;
  }

  async isSessionActive(sessionId: string, userId: string): Promise<boolean> {
    if (!this.usersById.has(userId)) {
      return false;
    }
    const now = Date.now();
    for (const rec of this.sessionsByHash.values()) {
      if (rec.id === sessionId && rec.userId === userId) {
        return rec.revokedAt === null && rec.expiresAt.getTime() > now;
      }
    }
    return false;
  }

  async listActiveSessionsForUser(userId: string): Promise<StoredSessionRecord[]> {
    const now = Date.now();
    return [...this.sessionsByHash.values()].filter(
      (s) => s.userId === userId && s.revokedAt === null && s.expiresAt.getTime() > now,
    );
  }

  async revokeSessionByRefreshHash(refreshTokenHash: string): Promise<void> {
    const rec = this.sessionsByHash.get(refreshTokenHash);
    if (rec) {
      rec.revokedAt = new Date();
    }
  }

  async revokeSessionById(sessionId: string): Promise<void> {
    for (const rec of this.sessionsByHash.values()) {
      if (rec.id === sessionId) {
        rec.revokedAt = new Date();
      }
    }
  }

  async revokeAllSessionsForUser(userId: string): Promise<void> {
    const now = new Date();
    for (const rec of this.sessionsByHash.values()) {
      if (rec.userId === userId && rec.revokedAt === null) {
        rec.revokedAt = now;
      }
    }
  }
}

export function hashRefreshToken(token: string): string {
  return createHash('sha256').update(token, 'utf8').digest('hex');
}

export class SessionService {
  private readonly secretKey: Uint8Array;
  private readonly accessTtlSeconds: number;
  private readonly refreshTtlSeconds: number;
  private readonly issuer: string;
  private readonly audience: string;

  constructor(
    config: Pick<
      AppConfig,
      | 'SESSION_JWT_SECRET'
      | 'SESSION_ACCESS_TTL_SECONDS'
      | 'SESSION_REFRESH_TTL_SECONDS'
      | 'SESSION_ISSUER'
      | 'SESSION_AUDIENCE'
    >,
    private readonly repository: AuthRepository,
  ) {
    this.secretKey = new TextEncoder().encode(config.SESSION_JWT_SECRET);
    this.accessTtlSeconds = config.SESSION_ACCESS_TTL_SECONDS;
    this.refreshTtlSeconds = config.SESSION_REFRESH_TTL_SECONDS;
    this.issuer = config.SESSION_ISSUER;
    this.audience = config.SESSION_AUDIENCE;
  }

  async issueSessionForGoogleIdentity(
    identity: VerifiedGoogleIdentity,
    meta?: { deviceId?: string; platform?: string },
  ): Promise<AuthSessionResponse> {
    const user = await this.repository.upsertUserFromGoogle(identity);
    return this.createSessionForUser(user, meta);
  }

  async createSessionForUser(
    user: AuthUser,
    meta?: { deviceId?: string; platform?: string },
  ): Promise<AuthSessionResponse> {
    const sessionId = randomUUID();
    const refreshToken = randomBytes(48).toString('base64url');
    const refreshExpiresAt = new Date(Date.now() + this.refreshTtlSeconds * 1000);

    await this.repository.createSession({
      id: sessionId,
      userId: user.id,
      refreshTokenHash: hashRefreshToken(refreshToken),
      deviceId: meta?.deviceId ?? null,
      platform: meta?.platform ?? null,
      expiresAt: refreshExpiresAt,
      revokedAt: null,
    });

    const accessExpiresAt = new Date(Date.now() + this.accessTtlSeconds * 1000);
    const accessToken = await new SignJWT({
      email: user.email,
      sid: sessionId,
    })
      .setProtectedHeader({ alg: 'HS256' })
      .setSubject(user.id)
      .setIssuer(this.issuer)
      .setAudience(this.audience)
      .setIssuedAt()
      .setExpirationTime(`${this.accessTtlSeconds}s`)
      .sign(this.secretKey);

    return {
      user,
      session: {
        tokenType: 'Bearer',
        accessToken,
        refreshToken,
        expiresInSeconds: this.accessTtlSeconds,
        expiresAt: accessExpiresAt.toISOString(),
      },
    };
  }

  async verifyAccessToken(token: string): Promise<SessionPrincipal> {
    try {
      const { payload } = await jwtVerify(token, this.secretKey, {
        algorithms: ['HS256'],
        issuer: this.issuer,
        audience: this.audience,
      });

      if (!payload.sub || typeof payload.email !== 'string' || typeof payload.sid !== 'string') {
        throw AppError.unauthorized('Session token is missing required claims');
      }

      const active = await this.repository.isSessionActive(payload.sid, payload.sub);
      if (!active) {
        throw AppError.unauthorized('Session has been revoked or expired');
      }

      return {
        userId: payload.sub,
        email: payload.email,
        sessionId: payload.sid,
      };
    } catch (err) {
      if (err instanceof AppError) throw err;
      throw AppError.unauthorized('Invalid or expired session token');
    }
  }

  async refreshSession(refreshToken: string): Promise<AuthSessionResponse> {
    const hash = hashRefreshToken(refreshToken);
    const existing = await this.repository.consumeActiveSessionByRefreshHash(hash);
    if (!existing) {
      const reused = await this.repository.findSessionByRefreshHash(hash);
      if (reused && reused.revokedAt !== null) {
        await this.repository.revokeAllSessionsForUser(reused.userId);
      }
      throw AppError.unauthorized('Invalid or expired refresh token');
    }

    const user = await this.repository.findUserById(existing.userId);
    if (!user) {
      throw AppError.unauthorized('Account no longer exists');
    }

    return this.createSessionForUser(user, {
      deviceId: existing.deviceId ?? undefined,
      platform: existing.platform ?? undefined,
    });
  }

  async logout(params: { sessionId?: string; refreshToken?: string }): Promise<void> {
    if (params.refreshToken) {
      await this.repository.revokeSessionByRefreshHash(hashRefreshToken(params.refreshToken));
    }
    if (params.sessionId) {
      await this.repository.revokeSessionById(params.sessionId);
    }
  }

  async getUserById(userId: string): Promise<AuthUser | null> {
    return this.repository.findUserById(userId);
  }
}
