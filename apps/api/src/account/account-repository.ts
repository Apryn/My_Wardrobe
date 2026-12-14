import type { DatabaseClient } from '../db/types.js';
import type { AccountDeletionRecord, UserPreferencesEntity } from './account-service.js';

export interface AccountRepository {
  getPreferences(userId: string): Promise<UserPreferencesEntity | null>;
  savePreferences(prefs: UserPreferencesEntity): Promise<UserPreferencesEntity>;
  deletePreferences(userId: string): Promise<void>;
  createDeletionRequest(record: AccountDeletionRecord): Promise<AccountDeletionRecord>;
}

export class InMemoryAccountRepository implements AccountRepository {
  private readonly preferences = new Map<string, UserPreferencesEntity>();
  private readonly deletionRequests = new Map<string, AccountDeletionRecord>();

  async getPreferences(userId: string): Promise<UserPreferencesEntity | null> {
    return this.preferences.get(userId) ?? null;
  }

  async savePreferences(prefs: UserPreferencesEntity): Promise<UserPreferencesEntity> {
    this.preferences.set(prefs.userId, prefs);
    return prefs;
  }

  async deletePreferences(userId: string): Promise<void> {
    this.preferences.delete(userId);
  }

  async createDeletionRequest(record: AccountDeletionRecord): Promise<AccountDeletionRecord> {
    this.deletionRequests.set(record.id, record);
    return record;
  }
}

interface PreferencesRow {
  user_id: string;
  theme_mode: string;
  ai_enabled: boolean;
  ai_send_photo_consent: boolean;
  ai_weather_enabled: boolean;
  notifications_enabled: boolean;
  onboarding_completed: boolean;
  privacy_policy_version: string;
  tos_version: string;
  consent_updated_at: Date | string;
  updated_at: Date | string;
}

function toIso(value: Date | string): string {
  return value instanceof Date ? value.toISOString() : new Date(value).toISOString();
}

function mapPreferencesRow(row: PreferencesRow): UserPreferencesEntity {
  return {
    userId: row.user_id,
    themeMode: row.theme_mode === 'amoled' ? 'amoled' : 'dark',
    aiEnabled: Boolean(row.ai_enabled),
    aiSendPhotoConsent: Boolean(row.ai_send_photo_consent),
    aiWeatherEnabled: Boolean(row.ai_weather_enabled),
    notificationsEnabled: Boolean(row.notifications_enabled),
    onboardingCompleted: Boolean(row.onboarding_completed),
    privacyPolicyVersion: row.privacy_policy_version,
    tosVersion: row.tos_version,
    consentUpdatedAt: toIso(row.consent_updated_at),
    updatedAt: toIso(row.updated_at),
  };
}

export class PostgresAccountRepository implements AccountRepository {
  constructor(private readonly db: DatabaseClient) {}

  async getPreferences(userId: string): Promise<UserPreferencesEntity | null> {
    const res = await this.db.query<PreferencesRow>(
      `SELECT user_id, theme_mode, ai_enabled, ai_send_photo_consent, ai_weather_enabled,
              notifications_enabled, onboarding_completed, privacy_policy_version, tos_version,
              consent_updated_at, updated_at
       FROM user_preferences
       WHERE user_id = $1`,
      [userId],
    );
    return res.rows[0] ? mapPreferencesRow(res.rows[0]) : null;
  }

  async savePreferences(prefs: UserPreferencesEntity): Promise<UserPreferencesEntity> {
    const res = await this.db.query<PreferencesRow>(
      `INSERT INTO user_preferences (
         user_id, theme_mode, ai_enabled, ai_send_photo_consent, ai_weather_enabled,
         notifications_enabled, onboarding_completed, privacy_policy_version, tos_version,
         consent_updated_at, updated_at
       )
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11)
       ON CONFLICT (user_id)
       DO UPDATE SET
         theme_mode = EXCLUDED.theme_mode,
         ai_enabled = EXCLUDED.ai_enabled,
         ai_send_photo_consent = EXCLUDED.ai_send_photo_consent,
         ai_weather_enabled = EXCLUDED.ai_weather_enabled,
         notifications_enabled = EXCLUDED.notifications_enabled,
         onboarding_completed = EXCLUDED.onboarding_completed,
         privacy_policy_version = EXCLUDED.privacy_policy_version,
         tos_version = EXCLUDED.tos_version,
         consent_updated_at = EXCLUDED.consent_updated_at,
         updated_at = EXCLUDED.updated_at
       RETURNING user_id, theme_mode, ai_enabled, ai_send_photo_consent, ai_weather_enabled,
                 notifications_enabled, onboarding_completed, privacy_policy_version, tos_version,
                 consent_updated_at, updated_at`,
      [
        prefs.userId,
        prefs.themeMode,
        prefs.aiEnabled,
        prefs.aiSendPhotoConsent,
        prefs.aiWeatherEnabled,
        prefs.notificationsEnabled,
        prefs.onboardingCompleted,
        prefs.privacyPolicyVersion,
        prefs.tosVersion,
        prefs.consentUpdatedAt,
        prefs.updatedAt,
      ],
    );
    return mapPreferencesRow(res.rows[0]!);
  }

  async deletePreferences(userId: string): Promise<void> {
    await this.db.query('DELETE FROM user_preferences WHERE user_id = $1', [userId]);
  }

  async createDeletionRequest(record: AccountDeletionRecord): Promise<AccountDeletionRecord> {
    await this.db.query(
      `INSERT INTO account_deletion_requests (
         id, user_id, status, reason, requested_at, scheduled_purge_at, completed_at
       )
       VALUES ($1, $2, $3, $4, $5, $6, $7)`,
      [
        record.id,
        record.userId,
        record.status,
        record.reason,
        record.requestedAt,
        record.scheduledPurgeAt,
        record.completedAt,
      ],
    );
    return record;
  }
}
