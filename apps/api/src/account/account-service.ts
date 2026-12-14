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
import { AppError } from '../errors/app-error.js';
import type { OutfitService } from '../outfits/outfit-service.js';
import type { PackingService } from '../packing/packing-service.js';
import type { WardrobeService } from '../wardrobe/wardrobe-service.js';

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
  private readonly preferences = new Map<string, UserPreferencesEntity>();
  private readonly deletionRequests = new Map<string, AccountDeletionRecord>();

  constructor(
    private readonly authRepository: AuthRepository,
    private readonly wardrobeService: WardrobeService,
    private readonly outfitService: OutfitService,
    private readonly packingService: PackingService,
    private readonly avatarService: AvatarService,
    private readonly getStylistService: () => GeminiStylistService | null,
  ) {}

  getPreferences(userId: string): UserPreferencesEntity {
    const existing = this.preferences.get(userId);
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
    this.preferences.set(userId, initial);
    return initial;
  }

  updatePreferences(userId: string, input: UserPreferencesInput): UserPreferencesEntity {
    const current = this.getPreferences(userId);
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
    this.preferences.set(userId, updated);
    return updated;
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

    return {
      exportedAt: new Date().toISOString(),
      profile: user,
      preferences: this.getPreferences(userId),
      avatar: this.avatarService.getProfile(userId),
      wardrobe: {
        locations: this.wardrobeService.listLocations(userId),
        categories: this.wardrobeService.listCategories(userId),
        colors: this.wardrobeService.listColors(userId),
        items: this.wardrobeService.listItems(userId),
      },
      outfits: this.outfitService.listOutfits(userId),
      outfitCalendar: this.outfitService.getWearCalendar(userId),
      packingLists: this.packingService.listPackingLists(userId),
      movements: this.packingService.listMovements(userId),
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

    // Purge user domain data, avatar photo data, AI logs, preferences & revoke ALL active sessions
    this.wardrobeService.purgeUserData(userId);
    this.outfitService.purgeUserData(userId);
    this.packingService.purgeUserData(userId);
    this.avatarService.purgeUserData(userId);
    this.getStylistService()?.purgeUserData(userId);
    this.preferences.delete(userId);
    await this.authRepository.softDeleteUser(userId);

    const record: AccountDeletionRecord = {
      id: randomUUID(),
      userId,
      status: input.immediate ? 'completed' : 'scheduled',
      reason: input.reason ?? null,
      requestedAt: now.toISOString(),
      scheduledPurgeAt: purgeAt.toISOString(),
      completedAt: input.immediate ? now.toISOString() : null,
    };
    this.deletionRequests.set(record.id, record);
    return record;
  }
}
