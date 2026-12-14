import { randomUUID } from 'node:crypto';
import type { AvatarProfileInput } from '@my-wardrobe/api-contracts';
import type { DatabaseClient } from '../db/types.js';
import { AppError } from '../errors/app-error.js';
import {
  AVATAR_DISCLAIMER,
  type AvatarProfileEntity,
  type AvatarService,
} from './avatar-service.js';

interface AvatarRow {
  id: string;
  user_id: string;
  mode: string;
  preset_id: string;
  model_asset_path: string;
  skin_tone_hex: string;
  hair_style: string;
  hair_color_hex: string;
  height_cm: number;
  weight_kg: number;
  photo_media_id: string | null;
  photo_consent_granted: boolean;
  photo_consent_at: Date | string | null;
  retention_days: number;
  animation_enabled: boolean;
  version: number;
  updated_at: Date | string;
}

function toIso(value: Date | string): string {
  return value instanceof Date ? value.toISOString() : new Date(value).toISOString();
}

function toNullableIso(value: Date | string | null): string | null {
  return value ? toIso(value) : null;
}

function mapAvatarRow(row: AvatarRow): AvatarProfileEntity {
  return {
    id: row.id,
    userId: row.user_id,
    mode: row.mode === 'photo_derived' ? 'photo_derived' : 'preset',
    presetId: row.preset_id,
    modelAssetPath: row.model_asset_path,
    skinToneHex: row.skin_tone_hex,
    hairStyle: row.hair_style,
    hairColorHex: row.hair_color_hex,
    heightCm: Number(row.height_cm),
    weightKg: Number(row.weight_kg),
    photoMediaId: row.photo_media_id,
    photoConsentGranted: Boolean(row.photo_consent_granted),
    photoConsentAt: toNullableIso(row.photo_consent_at),
    retentionDays: Number(row.retention_days),
    animationEnabled: Boolean(row.animation_enabled),
    disclaimer: AVATAR_DISCLAIMER,
    version: Number(row.version),
    updatedAt: toIso(row.updated_at),
  };
}

export class PostgresAvatarService implements AvatarService {
  constructor(private readonly db: DatabaseClient) {}

  async getProfile(userId: string): Promise<AvatarProfileEntity> {
    const existingRes = await this.db.query<AvatarRow>(
      `SELECT id, user_id, mode, preset_id, model_asset_path, skin_tone_hex, hair_style,
              hair_color_hex, height_cm, weight_kg, photo_media_id, photo_consent_granted,
              photo_consent_at, retention_days, animation_enabled, version, updated_at
       FROM avatar_profiles
       WHERE user_id = $1 AND deleted_at IS NULL`,
      [userId],
    );

    if (existingRes.rows[0]) {
      return mapAvatarRow(existingRes.rows[0]);
    }

    const insertedRes = await this.db.query<AvatarRow>(
      `INSERT INTO avatar_profiles (id, user_id)
       VALUES ($1, $2)
       ON CONFLICT (user_id)
       DO UPDATE SET deleted_at = NULL, updated_at = NOW()
       RETURNING id, user_id, mode, preset_id, model_asset_path, skin_tone_hex, hair_style,
                 hair_color_hex, height_cm, weight_kg, photo_media_id, photo_consent_granted,
                 photo_consent_at, retention_days, animation_enabled, version, updated_at`,
      [randomUUID(), userId],
    );
    return mapAvatarRow(insertedRes.rows[0]!);
  }

  async upsertProfile(userId: string, input: AvatarProfileInput): Promise<AvatarProfileEntity> {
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

    const existing = await this.getProfile(userId);
    const now = new Date().toISOString();
    const photoMediaId = input.mode === 'photo_derived' ? (input.photoMediaId ?? null) : null;
    const photoConsentGranted = input.mode === 'photo_derived' ? input.photoConsentGranted : false;
    const photoConsentAt =
      input.mode === 'photo_derived' && input.photoConsentGranted
        ? (existing.photoConsentAt ?? now)
        : null;

    const res = await this.db.query<AvatarRow>(
      `UPDATE avatar_profiles
       SET mode = $2,
           preset_id = $3,
           model_asset_path = $4,
           skin_tone_hex = $5,
           hair_style = $6,
           hair_color_hex = $7,
           height_cm = $8,
           weight_kg = $9,
           photo_media_id = $10,
           photo_consent_granted = $11,
           photo_consent_at = $12,
           retention_days = $13,
           animation_enabled = $14,
           version = version + 1,
           deleted_at = NULL,
           updated_at = NOW()
       WHERE user_id = $1
       RETURNING id, user_id, mode, preset_id, model_asset_path, skin_tone_hex, hair_style,
                 hair_color_hex, height_cm, weight_kg, photo_media_id, photo_consent_granted,
                 photo_consent_at, retention_days, animation_enabled, version, updated_at`,
      [
        userId,
        input.mode,
        input.presetId,
        input.modelAssetPath,
        input.skinToneHex.toUpperCase(),
        input.hairStyle,
        input.hairColorHex.toUpperCase(),
        input.heightCm,
        input.weightKg,
        photoMediaId,
        photoConsentGranted,
        photoConsentAt,
        input.retentionDays,
        input.animationEnabled,
      ],
    );
    return mapAvatarRow(res.rows[0]!);
  }

  async deletePhotoDerivedData(userId: string): Promise<AvatarProfileEntity> {
    await this.getProfile(userId);
    const res = await this.db.query<AvatarRow>(
      `UPDATE avatar_profiles
       SET mode = 'preset',
           photo_media_id = NULL,
           photo_consent_granted = FALSE,
           photo_consent_at = NULL,
           version = version + 1,
           updated_at = NOW()
       WHERE user_id = $1
       RETURNING id, user_id, mode, preset_id, model_asset_path, skin_tone_hex, hair_style,
                 hair_color_hex, height_cm, weight_kg, photo_media_id, photo_consent_granted,
                 photo_consent_at, retention_days, animation_enabled, version, updated_at`,
      [userId],
    );
    return mapAvatarRow(res.rows[0]!);
  }

  async purgeUserData(userId: string): Promise<void> {
    await this.db.query('DELETE FROM avatar_profiles WHERE user_id = $1', [userId]);
  }
}
