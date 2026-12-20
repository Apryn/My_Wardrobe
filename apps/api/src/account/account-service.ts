import { randomUUID } from 'node:crypto';
import type {
  AccountDeletionInput,
  AuthUser,
  ProfileUpdateInput,
  UserPreferencesInput,
} from '@my-wardrobe/api-contracts';
import type { AuthRepository } from '../auth/session-service.js';
import type { GeminiStylistService } from '../ai/gemini-stylist-service.js';
import type { AvatarService } from '../avatar/avatar-service.js';
import type { DatabaseClient } from '../db/types.js';
import { AppError } from '../errors/app-error.js';
import type { MediaRepository } from '../media/media-repository.js';
import type { CloudObjectStorage } from '../media/storage-service.js';
import type { OutfitService } from '../outfits/outfit-service.js';
import type { PackingService } from '../packing/packing-service.js';
import type { SyncCoordinator } from '../sync/sync-service.js';
import type { WardrobeService } from '../wardrobe/wardrobe-service.js';
import { InMemoryAccountRepository, type AccountRepository } from './account-repository.js';

export interface UserPreferencesEntity {
  userId: string;
  themeMode: 'dark' | 'amoled';
  aiEnabled: boolean;
  aiSendPhotoConsent: boolean;
  aiWeatherEnabled: boolean;
  notificationsEnabled: boolean;
  onboardingCompleted: boolean;
  privacyPolicyVersion: string;
  tosVersion: string;
  consentUpdatedAt: string;
  updatedAt: string;
}

export interface AccountDeletionRecord {
  id: string;
  userId: string;
  status: 'scheduled' | 'completed';
  reason: string | null;
  requestedAt: string;
  scheduledPurgeAt: string;
  completedAt: string | null;
}

export const PRIVACY_POLICY_DOCUMENT = {
  version: '1.0.0',
  effectiveDate: '2026-12-14',
  title: 'My Wardrobe Privacy Policy',
  summary:
    'My Wardrobe stores your wardrobe inventory offline on your device (SQLite) and synchronizes encrypted data to private cloud storage when signed in. Garment photos are stored privately via signed URLs. AI Stylist requests only send structured wardrobe inventory metadata unless you explicitly enable photo consent. You may export your data or delete your account and all associated data at any time.',
  retentionDaysForDeletion: 30,
};

export const TERMS_OF_SERVICE_DOCUMENT = {
  version: '1.0.0',
  effectiveDate: '2026-12-14',
  title: 'My Wardrobe Terms of Service',
  summary:
    'My Wardrobe is provided as a personal digital closet and outfit organization tool. 3D avatar height/weight settings are visual proportion estimates only and do not represent garment sizing guarantees. AI Stylist suggestions are advisory and grounded strictly in your recorded wardrobe items.',
};

export class AccountService {
  private readonly accountRepository: AccountRepository;

  constructor(
    private readonly authRepository: AuthRepository,
    private readonly wardrobeService: WardrobeService,
    private readonly outfitService: OutfitService,
    private readonly packingService: PackingService,
    private readonly avatarService: AvatarService,
    private readonly getStylistService: () => GeminiStylistService | null,
    accountRepository?: AccountRepository,
    private readonly syncCoordinator?: SyncCoordinator,
    private readonly mediaRepository?: MediaRepository,
    private readonly storage?: CloudObjectStorage,
    private readonly db?: DatabaseClient,
  ) {
    this.accountRepository = accountRepository ?? new InMemoryAccountRepository();
  }

  async getPreferences(userId: string): Promise<UserPreferencesEntity> {
    const existing = await this.accountRepository.getPreferences(userId);
    if (existing) return existing;
    const now = new Date().toISOString();
    const initial: UserPreferencesEntity = {
      userId,
      themeMode: 'dark',
      aiEnabled: true,
      aiSendPhotoConsent: false,
      aiWeatherEnabled: true,
      notificationsEnabled: true,
      onboardingCompleted: false,
      privacyPolicyVersion: PRIVACY_POLICY_DOCUMENT.version,
      tosVersion: TERMS_OF_SERVICE_DOCUMENT.version,
      consentUpdatedAt: now,
      updatedAt: now,
    };
    return this.accountRepository.savePreferences(initial);
  }

  async updatePreferences(
    userId: string,
    input: UserPreferencesInput,
  ): Promise<UserPreferencesEntity> {
    const current = await this.getPreferences(userId);
    const now = new Date().toISOString();
    const consentChanged =
      input.aiSendPhotoConsent !== undefined ||
      input.privacyPolicyVersion !== undefined ||
      input.tosVersion !== undefined;

    const updated: UserPreferencesEntity = {
      ...current,
      themeMode: input.themeMode ?? current.themeMode,
      aiEnabled: input.aiEnabled ?? current.aiEnabled,
      aiSendPhotoConsent: input.aiSendPhotoConsent ?? current.aiSendPhotoConsent,
      aiWeatherEnabled: input.aiWeatherEnabled ?? current.aiWeatherEnabled,
      notificationsEnabled: input.notificationsEnabled ?? current.notificationsEnabled,
      onboardingCompleted: input.onboardingCompleted ?? current.onboardingCompleted,
      privacyPolicyVersion: input.privacyPolicyVersion ?? current.privacyPolicyVersion,
      tosVersion: input.tosVersion ?? current.tosVersion,
      consentUpdatedAt: consentChanged ? now : current.consentUpdatedAt,
      updatedAt: now,
    };
    return this.accountRepository.savePreferences(updated);
  }

  async updateProfile(userId: string, input: ProfileUpdateInput): Promise<AuthUser> {
    const updated = await this.authRepository.updateUserProfile(userId, input);
    if (!updated) throw AppError.notFound('User account not found');
    return updated;
  }

  async listSessions(userId: string, currentSessionId: string) {
    const sessions = await this.authRepository.listActiveSessionsForUser(userId);
    return sessions.map((s) => ({
      id: s.id,
      deviceId: s.deviceId,
      platform: s.platform,
      expiresAt: s.expiresAt.toISOString(),
      isCurrent: s.id === currentSessionId,
    }));
  }

  async revokeSession(userId: string, sessionId: string): Promise<void> {
    const sessions = await this.authRepository.listActiveSessionsForUser(userId);
    const owned = sessions.find((s) => s.id === sessionId);
    if (!owned) {
      throw AppError.notFound('Active session not found');
    }
    await this.authRepository.revokeSessionById(sessionId);
  }

  async exportUserData(userId: string) {
    const user = await this.authRepository.findUserById(userId);
    if (!user) throw AppError.notFound('User account not found');

    const [
      preferences,
      avatar,
      locations,
      categories,
      colors,
      items,
      outfits,
      outfitCalendar,
      packingLists,
      movements,
    ] = await Promise.all([
      this.getPreferences(userId),
      this.avatarService.getProfile(userId),
      this.wardrobeService.listLocations(userId),
      this.wardrobeService.listCategories(userId),
      this.wardrobeService.listColors(userId),
      this.wardrobeService.listItems(userId),
      this.outfitService.listOutfits(userId),
      this.outfitService.getWearCalendar(userId),
      this.packingService.listPackingLists(userId),
      this.packingService.listMovements(userId),
    ]);

    return {
      exportedAt: new Date().toISOString(),
      profile: user,
      preferences,
      avatar,
      wardrobe: {
        locations,
        categories,
        colors,
        items,
      },
      outfits,
      outfitCalendar,
      packingLists,
      movements,
    };
  }

  async requestAccountDeletion(
    userId: string,
    input: AccountDeletionInput,
  ): Promise<AccountDeletionRecord> {
    const now = new Date();
    const purgeAt = input.immediate
      ? now
      : new Date(now.getTime() + PRIVACY_POLICY_DOCUMENT.retentionDaysForDeletion * 86_400_000);

    const record: AccountDeletionRecord = {
      id: randomUUID(),
      userId,
      status: input.immediate ? 'completed' : 'scheduled',
      reason: input.reason ?? null,
      requestedAt: now.toISOString(),
      scheduledPurgeAt: purgeAt.toISOString(),
      completedAt: input.immediate ? now.toISOString() : null,
    };

    let mediaObjectKeys: string[] = [];

    if (this.db) {
      mediaObjectKeys = await this.db.withTransaction(async (tx) => {
        // 1. Revoke all active sessions and mark user deleted FIRST so concurrent requests are immediately rejected
        await tx.query(
          'UPDATE user_sessions SET revoked_at = NOW() WHERE user_id = $1 AND revoked_at IS NULL',
          [userId],
        );
        await tx.query('UPDATE users SET deleted_at = NOW(), updated_at = NOW() WHERE id = $1', [
          userId,
        ]);

        // 2. Collect all media object keys before deleting rows
        const mediaRows = await tx.query<{
          object_key: string;
          thumbnail_object_key: string | null;
        }>('SELECT object_key, thumbnail_object_key FROM media_assets WHERE user_id = $1', [
          userId,
        ]);
        const keys: string[] = [];
        for (const row of mediaRows.rows) {
          keys.push(row.object_key);
          if (row.thumbnail_object_key) keys.push(row.thumbnail_object_key);
        }

        // 3. Purge all domain tables in FK-safe child -> parent order inside the same transaction
        await tx.query('DELETE FROM clothing_movements WHERE user_id = $1', [userId]);
        await tx.query('DELETE FROM packing_items WHERE user_id = $1', [userId]);
        await tx.query('DELETE FROM packing_lists WHERE user_id = $1', [userId]);
        await tx.query('DELETE FROM outfit_logs WHERE user_id = $1', [userId]);
        await tx.query('DELETE FROM outfit_items WHERE user_id = $1', [userId]);
        await tx.query('DELETE FROM outfits WHERE user_id = $1', [userId]);
        await tx.query('DELETE FROM avatar_profiles WHERE user_id = $1', [userId]);
        await tx.query('DELETE FROM ai_chat_messages WHERE user_id = $1', [userId]);
        await tx.query('DELETE FROM ai_usage_logs WHERE user_id = $1', [userId]);
        await tx.query('DELETE FROM sync_idempotency_keys WHERE user_id = $1', [userId]);
        await tx.query('DELETE FROM sync_change_log WHERE user_id = $1', [userId]);
        await tx.query('UPDATE clothing_items SET primary_media_id = NULL WHERE user_id = $1', [
          userId,
        ]);
        await tx.query('UPDATE media_assets SET item_id = NULL WHERE user_id = $1', [userId]);
        await tx.query('DELETE FROM media_assets WHERE user_id = $1', [userId]);
        await tx.query('DELETE FROM clothing_items WHERE user_id = $1', [userId]);
        await tx.query('DELETE FROM locations WHERE user_id = $1', [userId]);
        await tx.query('DELETE FROM categories WHERE user_id = $1', [userId]);
        await tx.query('DELETE FROM colors WHERE user_id = $1', [userId]);
        await tx.query('DELETE FROM user_preferences WHERE user_id = $1', [userId]);

        await tx.query(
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

        return keys;
      });
    } else {
      // In-memory mode: revoke sessions & mark deleted first, then collect media keys & purge all services
      await this.authRepository.softDeleteUser(userId);
      if (this.mediaRepository) {
        mediaObjectKeys = await this.mediaRepository.listObjectKeysForUser(userId);
      }
      await this.packingService.purgeUserData(userId);
      await this.outfitService.purgeUserData(userId);
      await this.avatarService.purgeUserData(userId);
      const stylist = this.getStylistService();
      if (stylist) {
        await stylist.purgeUserData(userId);
      }
      if (this.syncCoordinator?.purgeUserData) {
        await this.syncCoordinator.purgeUserData(userId);
      }
      await this.wardrobeService.purgeUserData(userId);
      await this.accountRepository.deletePreferences(userId);
      await this.accountRepository.createDeletionRequest(record);
    }

    if (this.storage && mediaObjectKeys.length > 0) {
      await Promise.allSettled(mediaObjectKeys.map((key) => this.storage!.deleteObject(key)));
    }

    return record;
  }
}
