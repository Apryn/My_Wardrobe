import type { DatabaseClient } from '../db/types.js';

export interface MediaAssetRecord {
  id: string;
  userId: string;
  itemId: string | null;
  objectKey: string;
  mimeType: string;
  byteSize: number;
  width: number | null;
  height: number | null;
  checksumSha256: string;
  uploadStatus: 'pending' | 'uploaded' | 'failed';
  deletedAt: Date | null;
}

export interface MediaRepository {
  createPending(
    record: Omit<MediaAssetRecord, 'width' | 'height' | 'uploadStatus' | 'deletedAt'>,
  ): Promise<MediaAssetRecord>;
  findById(mediaId: string): Promise<MediaAssetRecord | null>;
  findByIdIncludingDeleted(mediaId: string): Promise<MediaAssetRecord | null>;
  listObjectKeysForUser(userId: string): Promise<string[]>;
  deleteByIdForUser(userId: string, mediaId: string): Promise<MediaAssetRecord | null>;
  markUploaded(params: {
    mediaId: string;
    userId: string;
    objectKey: string;
    width: number;
    height: number;
    byteSize: number;
    checksumSha256: string;
  }): Promise<MediaAssetRecord | null>;
}

export class InMemoryMediaRepository implements MediaRepository {
  private readonly records = new Map<string, MediaAssetRecord>();

  async createPending(
    record: Omit<MediaAssetRecord, 'width' | 'height' | 'uploadStatus' | 'deletedAt'>,
  ): Promise<MediaAssetRecord> {
    const stored: MediaAssetRecord = {
      ...record,
      width: null,
      height: null,
      uploadStatus: 'pending',
      deletedAt: null,
    };
    this.records.set(stored.id, stored);
    return stored;
  }

  async findById(mediaId: string): Promise<MediaAssetRecord | null> {
    const rec = this.records.get(mediaId);
    if (!rec || rec.deletedAt !== null) return null;
    return rec;
  }

  async findByIdIncludingDeleted(mediaId: string): Promise<MediaAssetRecord | null> {
    return this.records.get(mediaId) ?? null;
  }

  async listObjectKeysForUser(userId: string): Promise<string[]> {
    return [...this.records.values()].filter((r) => r.userId === userId).map((r) => r.objectKey);
  }

  async deleteByIdForUser(userId: string, mediaId: string): Promise<MediaAssetRecord | null> {
    const existing = this.records.get(mediaId);
    if (!existing || existing.userId !== userId) return null;
    this.records.delete(mediaId);
    return existing;
  }

  async markUploaded(params: {
    mediaId: string;
    userId: string;
    objectKey: string;
    width: number;
    height: number;
    byteSize: number;
    checksumSha256: string;
  }): Promise<MediaAssetRecord | null> {
    const existing = this.records.get(params.mediaId);
    if (
      !existing ||
      existing.deletedAt !== null ||
      existing.userId !== params.userId ||
      existing.objectKey !== params.objectKey
    ) {
      return null;
    }
    const updated: MediaAssetRecord = {
      ...existing,
      width: params.width,
      height: params.height,
      byteSize: params.byteSize,
      checksumSha256: params.checksumSha256,
      uploadStatus: 'uploaded',
    };
    this.records.set(updated.id, updated);
    return updated;
  }
}

interface MediaAssetRow {
  id: string;
  user_id: string;
  item_id: string | null;
  object_key: string;
  mime_type: string;
  byte_size: number;
  width: number | null;
  height: number | null;
  checksum_sha256: string;
  upload_status: string;
  deleted_at: Date | string | null;
}

function mapMediaRow(row: MediaAssetRow): MediaAssetRecord {
  return {
    id: row.id,
    userId: row.user_id,
    itemId: row.item_id,
    objectKey: row.object_key,
    mimeType: row.mime_type,
    byteSize: row.byte_size,
    width: row.width,
    height: row.height,
    checksumSha256: row.checksum_sha256,
    uploadStatus:
      row.upload_status === 'uploaded' || row.upload_status === 'failed'
        ? row.upload_status
        : 'pending',
    deletedAt: row.deleted_at ? new Date(row.deleted_at) : null,
  };
}

export class PostgresMediaRepository implements MediaRepository {
  constructor(private readonly db: DatabaseClient) {}

  async createPending(
    record: Omit<MediaAssetRecord, 'width' | 'height' | 'uploadStatus' | 'deletedAt'>,
  ): Promise<MediaAssetRecord> {
    const res = await this.db.query<MediaAssetRow>(
      `INSERT INTO media_assets (id, user_id, item_id, object_key, mime_type, byte_size, checksum_sha256, upload_status)
       VALUES ($1, $2, $3, $4, $5, $6, $7, 'pending')
       ON CONFLICT (id)
       DO UPDATE SET
         object_key = EXCLUDED.object_key,
         mime_type = EXCLUDED.mime_type,
         byte_size = EXCLUDED.byte_size,
         checksum_sha256 = EXCLUDED.checksum_sha256,
         upload_status = 'pending',
         deleted_at = NULL,
         updated_at = NOW()
       WHERE media_assets.user_id = EXCLUDED.user_id
       RETURNING id, user_id, item_id, object_key, mime_type, byte_size, width, height, checksum_sha256, upload_status, deleted_at`,
      [
        record.id,
        record.userId,
        record.itemId,
        record.objectKey,
        record.mimeType,
        record.byteSize,
        record.checksumSha256,
      ],
    );
    const row = res.rows[0];
    if (!row) {
      throw new Error('Failed to persist pending media metadata');
    }
    return mapMediaRow(row);
  }

  async findById(mediaId: string): Promise<MediaAssetRecord | null> {
    const res = await this.db.query<MediaAssetRow>(
      `SELECT id, user_id, item_id, object_key, mime_type, byte_size, width, height, checksum_sha256, upload_status, deleted_at
       FROM media_assets
       WHERE id = $1 AND deleted_at IS NULL`,
      [mediaId],
    );
    return res.rows[0] ? mapMediaRow(res.rows[0]) : null;
  }

  async findByIdIncludingDeleted(mediaId: string): Promise<MediaAssetRecord | null> {
    const res = await this.db.query<MediaAssetRow>(
      `SELECT id, user_id, item_id, object_key, mime_type, byte_size, width, height, checksum_sha256, upload_status, deleted_at
       FROM media_assets
       WHERE id = $1`,
      [mediaId],
    );
    return res.rows[0] ? mapMediaRow(res.rows[0]) : null;
  }

  async listObjectKeysForUser(userId: string): Promise<string[]> {
    const res = await this.db.query<{ object_key: string; thumbnail_object_key: string | null }>(
      `SELECT object_key, thumbnail_object_key
       FROM media_assets
       WHERE user_id = $1`,
      [userId],
    );
    const keys: string[] = [];
    for (const row of res.rows) {
      keys.push(row.object_key);
      if (row.thumbnail_object_key) {
        keys.push(row.thumbnail_object_key);
      }
    }
    return keys;
  }

  async deleteByIdForUser(userId: string, mediaId: string): Promise<MediaAssetRecord | null> {
    const res = await this.db.query<MediaAssetRow>(
      `DELETE FROM media_assets
       WHERE id = $1 AND user_id = $2
       RETURNING id, user_id, item_id, object_key, mime_type, byte_size, width, height, checksum_sha256, upload_status, deleted_at`,
      [mediaId, userId],
    );
    return res.rows[0] ? mapMediaRow(res.rows[0]) : null;
  }

  async markUploaded(params: {
    mediaId: string;
    userId: string;
    objectKey: string;
    width: number;
    height: number;
    byteSize: number;
    checksumSha256: string;
  }): Promise<MediaAssetRecord | null> {
    const res = await this.db.query<MediaAssetRow>(
      `UPDATE media_assets
       SET width = $4,
           height = $5,
           byte_size = $6,
           checksum_sha256 = $7,
           upload_status = 'uploaded',
           updated_at = NOW()
       WHERE id = $1 AND user_id = $2 AND object_key = $3 AND deleted_at IS NULL
       RETURNING id, user_id, item_id, object_key, mime_type, byte_size, width, height, checksum_sha256, upload_status, deleted_at`,
      [
        params.mediaId,
        params.userId,
        params.objectKey,
        params.width,
        params.height,
        params.byteSize,
        params.checksumSha256,
      ],
    );
    return res.rows[0] ? mapMediaRow(res.rows[0]) : null;
  }
}
