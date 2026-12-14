import { randomUUID } from 'node:crypto';
import type { AvatarProfileInput } from '@my-wardrobe/api-contracts';
import { AppError } from '../errors/app-error.js';

export interface AvatarProfileEntity {
  id: string;
  userId: string;
  mode: 'preset' | 'photo_derived';
  presetId: string;
  modelAssetPath: string;
  skinToneHex: string;
  hairStyle: string;
  hairColorHex: string;
  heightCm: number;
  weightKg: number;
  photoMediaId: string | null;
  photoConsentGranted: boolean;
  photoConsentAt: string | null;
  retentionDays: number;
  animationEnabled: boolean;
  disclaimer: string;
  version: number;
  updatedAt: string;
}

export const AVATAR_PRESETS = [
  {
    id: 'minimal_neutral_01',
    label: 'Studio Neutral',
    modelAssetPath: 'assets/models/avatar_minimal_v1.glb',
    estimatedSizeKb: 18,
  },
  {
    id: 'minimal_athletic_02',
    label: 'Studio Tailored',
    modelAssetPath: 'assets/models/avatar_minimal_v1.glb',
    estimatedSizeKb: 18,
  },
  {
    id: 'minimal_relaxed_03',
    label: 'Studio Relaxed',
    modelAssetPath: 'assets/models/avatar_minimal_v1.glb',
    estimatedSizeKb: 18,
  },
] as const;

export const AVATAR_DISCLAIMER =
  'Tinggi dan berat badan hanya digunakan sebagai estimasi proporsi visual 3D, bukan pengukuran tubuh atau jaminan kecocokan ukuran pakaian.';

export class AvatarService {
  private readonly profiles = new Map<string, AvatarProfileEntity>();

  getProfile(userId: string): AvatarProfileEntity {
    const existing = this.profiles.get(userId);
    if (existing) return existing;

    const initial: AvatarProfileEntity = {
      id: randomUUID(),
      userId,
      mode: 'preset',
      presetId: 'minimal_neutral_01',
      modelAssetPath: 'assets/models/avatar_minimal_v1.glb',
      skinToneHex: '#D8B49A',
      hairStyle: 'short_clean',
      hairColorHex: '#1E1D1B',
      heightCm: 170,
      weightKg: 65,
      photoMediaId: null,
      photoConsentGranted: false,
      photoConsentAt: null,
      retentionDays: 30,
      animationEnabled: true,
      disclaimer: AVATAR_DISCLAIMER,
      version: 1,
      updatedAt: new Date().toISOString(),
    };
    this.profiles.set(userId, initial);
    return initial;
  }

  upsertProfile(userId: string, input: AvatarProfileInput): AvatarProfileEntity {
    if (input.mode === 'photo_derived' || input.photoMediaId) {
      if (!input.photoConsentGranted) {
        throw AppError.validation(
          'Explicit user consent (photoConsentGranted = true) is required for photo-derived avatars',
        );
      }
      if (!input.photoMediaId) {
        throw AppError.validation('photoMediaId is required when mode is photo_derived');
      }
    }

    const existing = this.getProfile(userId);
    const now = new Date().toISOString();
    const updated: AvatarProfileEntity = {
      ...existing,
      mode: input.mode,
      presetId: input.presetId,
      modelAssetPath: input.modelAssetPath,
      skinToneHex: input.skinToneHex.toUpperCase(),
      hairStyle: input.hairStyle,
      hairColorHex: input.hairColorHex.toUpperCase(),
      heightCm: input.heightCm,
      weightKg: input.weightKg,
      photoMediaId: input.mode === 'photo_derived' ? (input.photoMediaId ?? null) : null,
      photoConsentGranted: input.mode === 'photo_derived' ? input.photoConsentGranted : false,
      photoConsentAt:
        input.mode === 'photo_derived' && input.photoConsentGranted
          ? (existing.photoConsentAt ?? now)
          : null,
      retentionDays: input.retentionDays,
      animationEnabled: input.animationEnabled,
      version: existing.version + 1,
      updatedAt: now,
    };
    this.profiles.set(userId, updated);
    return updated;
  }

  deletePhotoDerivedData(userId: string): AvatarProfileEntity {
    const existing = this.getProfile(userId);
    const updated: AvatarProfileEntity = {
      ...existing,
      mode: 'preset',
      photoMediaId: null,
      photoConsentGranted: false,
      photoConsentAt: null,
      version: existing.version + 1,
      updatedAt: new Date().toISOString(),
    };
    this.profiles.set(userId, updated);
    return updated;
  }

  purgeUserData(userId: string): void {
    this.profiles.delete(userId);
  }
}
