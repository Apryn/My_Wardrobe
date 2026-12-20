import { createHmac } from 'node:crypto';
import {
  DeleteObjectCommand,
  GetObjectCommand,
  HeadObjectCommand,
  PutObjectCommand,
  S3Client,
} from '@aws-sdk/client-s3';
import { getSignedUrl } from '@aws-sdk/s3-request-presigner';
import {
  MAX_IMAGE_SIZE_BYTES,
  type SignedUploadRequest,
  type SignedUploadResponse,
} from '@my-wardrobe/api-contracts';
import type { AppConfig } from '../config/env.js';

export interface ObjectStorageHealth {
  ok: boolean;
  latencyMs: number;
  message?: string;
}

export interface StoredObjectMetadata {
  exists: boolean;
  byteSize?: number;
  contentType?: string;
  sha256?: string;
}

export interface SignedDownloadUrlResult {
  downloadUrl: string;
  expiresAt: string;
}

export interface CloudObjectStorage {
  createSignedUpload(userId: string, request: SignedUploadRequest): Promise<SignedUploadResponse>;
  verifyObjectExists(objectKey: string): Promise<StoredObjectMetadata>;
  createSignedDownload(objectKey: string): Promise<SignedDownloadUrlResult>;
  deleteObject(objectKey: string): Promise<void>;
  checkHealth(): Promise<ObjectStorageHealth>;
}

const EXTENSION_BY_MIME: Record<SignedUploadRequest['contentType'], string> = {
  'image/jpeg': 'jpg',
  'image/png': 'png',
  'image/webp': 'webp',
  'image/heic': 'heic',
};

export function buildMediaObjectKey(
  userId: string,
  request: Pick<SignedUploadRequest, 'mediaId' | 'contentType' | 'kind'>,
): string {
  const ext = EXTENSION_BY_MIME[request.contentType];
  return `users/${userId}/media/${request.mediaId}/${request.kind}.${ext}`;
}

export class S3CloudObjectStorage implements CloudObjectStorage {
  private readonly client: S3Client;
  private readonly bucket: string;
  private readonly ttlSeconds: number;

  constructor(
    config: Pick<
      AppConfig,
      | 'STORAGE_ENDPOINT'
      | 'STORAGE_REGION'
      | 'STORAGE_BUCKET'
      | 'STORAGE_ACCESS_KEY_ID'
      | 'STORAGE_SECRET_ACCESS_KEY'
      | 'STORAGE_SIGNED_URL_TTL_SECONDS'
      | 'STORAGE_FORCE_PATH_STYLE'
    >,
  ) {
    this.bucket = config.STORAGE_BUCKET;
    this.ttlSeconds = config.STORAGE_SIGNED_URL_TTL_SECONDS;
    this.client = new S3Client({
      region: config.STORAGE_REGION,
      endpoint: config.STORAGE_ENDPOINT,
      forcePathStyle: config.STORAGE_FORCE_PATH_STYLE,
      credentials: {
        accessKeyId: config.STORAGE_ACCESS_KEY_ID,
        secretAccessKey: config.STORAGE_SECRET_ACCESS_KEY,
      },
    });
  }

  async createSignedUpload(
    userId: string,
    request: SignedUploadRequest,
  ): Promise<SignedUploadResponse> {
    const objectKey = buildMediaObjectKey(userId, request);
    const checksumBase64 = Buffer.from(request.checksumSha256, 'hex').toString('base64');
    const command = new PutObjectCommand({
      Bucket: this.bucket,
      Key: objectKey,
      ContentType: request.contentType,
      ContentLength: request.byteSize,
      ChecksumAlgorithm: 'SHA256',
      ChecksumSHA256: checksumBase64,
      Metadata: {
        mediaId: request.mediaId,
        kind: request.kind,
      },
    });

    const uploadUrl = await getSignedUrl(this.client, command, {
      expiresIn: this.ttlSeconds,
    });
    const expiresAt = new Date(Date.now() + this.ttlSeconds * 1000).toISOString();

    return {
      mediaId: request.mediaId,
      objectKey,
      uploadUrl,
      method: 'PUT',
      headers: {
        'Content-Type': request.contentType,
        'x-amz-checksum-sha256': checksumBase64,
      },
      expiresAt,
      maxBytes: MAX_IMAGE_SIZE_BYTES,
    };
  }

  async verifyObjectExists(objectKey: string): Promise<StoredObjectMetadata> {
    try {
      const response = await this.client.send(
        new HeadObjectCommand({
          Bucket: this.bucket,
          Key: objectKey,
          ChecksumMode: 'ENABLED',
        }),
      );
      const verifiedSha256Hex = response.ChecksumSHA256
        ? Buffer.from(response.ChecksumSHA256, 'base64').toString('hex')
        : undefined;
      return {
        exists: true,
        byteSize: response.ContentLength,
        contentType: response.ContentType,
        sha256: verifiedSha256Hex,
      };
    } catch (err) {
      const code =
        typeof err === 'object' && err !== null && 'name' in err
          ? String((err as { name?: unknown }).name)
          : '';
      const status =
        typeof err === 'object' && err !== null && '$metadata' in err
          ? Number(
              (err as { $metadata?: { httpStatusCode?: number } }).$metadata?.httpStatusCode ?? 0,
            )
          : 0;
      if (status === 404 || code === 'NotFound' || code === 'NoSuchKey') {
        return { exists: false };
      }
      throw err;
    }
  }

  async createSignedDownload(objectKey: string): Promise<SignedDownloadUrlResult> {
    const command = new GetObjectCommand({
      Bucket: this.bucket,
      Key: objectKey,
    });
    const downloadUrl = await getSignedUrl(this.client, command, {
      expiresIn: this.ttlSeconds,
    });
    const expiresAt = new Date(Date.now() + this.ttlSeconds * 1000).toISOString();
    return { downloadUrl, expiresAt };
  }

  async deleteObject(objectKey: string): Promise<void> {
    try {
      await this.client.send(
        new DeleteObjectCommand({
          Bucket: this.bucket,
          Key: objectKey,
        }),
      );
    } catch (err) {
      const code =
        typeof err === 'object' && err !== null && 'name' in err
          ? String((err as { name?: unknown }).name)
          : '';
      const status =
        typeof err === 'object' && err !== null && '$metadata' in err
          ? Number(
              (err as { $metadata?: { httpStatusCode?: number } }).$metadata?.httpStatusCode ?? 0,
            )
          : 0;
      if (status === 404 || code === 'NotFound' || code === 'NoSuchKey') {
        return;
      }
      throw err;
    }
  }

  async checkHealth(): Promise<ObjectStorageHealth> {
    return {
      ok: true,
      latencyMs: 0,
      message: 'Configured S3-compatible storage',
    };
  }
}

export class MockCloudObjectStorage implements CloudObjectStorage {
  private readonly objects = new Map<
    string,
    { byteSize: number; contentType: string; sha256: string }
  >();

  constructor(
    private readonly baseUrl = 'https://storage.local.mywardrobe.invalid',
    private readonly ttlSeconds = 300,
    private readonly signingSalt = 'local-mock-signing-key',
  ) {}

  putMockObject(
    objectKey: string,
    meta: { byteSize: number; contentType: string; sha256: string },
  ): void {
    this.objects.set(objectKey, meta);
  }

  deleteMockObject(objectKey: string): void {
    this.objects.delete(objectKey);
  }

  async createSignedUpload(
    userId: string,
    request: SignedUploadRequest,
  ): Promise<SignedUploadResponse> {
    const objectKey = buildMediaObjectKey(userId, request);
    const expiresAtEpoch = Math.floor(Date.now() / 1000) + this.ttlSeconds;
    const signature = createHmac('sha256', this.signingSalt)
      .update(`put:${objectKey}:${expiresAtEpoch}:${request.checksumSha256}`)
      .digest('hex')
      .slice(0, 32);

    const checksumBase64 = Buffer.from(request.checksumSha256, 'hex').toString('base64');

    return {
      mediaId: request.mediaId,
      objectKey,
      uploadUrl: `${this.baseUrl}/${objectKey}?expires=${expiresAtEpoch}&sig=${signature}`,
      method: 'PUT',
      headers: {
        'Content-Type': request.contentType,
        'x-amz-checksum-sha256': checksumBase64,
      },
      expiresAt: new Date(expiresAtEpoch * 1000).toISOString(),
      maxBytes: MAX_IMAGE_SIZE_BYTES,
    };
  }

  async verifyObjectExists(objectKey: string): Promise<StoredObjectMetadata> {
    const obj = this.objects.get(objectKey);
    if (!obj) {
      return { exists: false };
    }
    return {
      exists: true,
      byteSize: obj.byteSize,
      contentType: obj.contentType,
      sha256: obj.sha256,
    };
  }

  async createSignedDownload(objectKey: string): Promise<SignedDownloadUrlResult> {
    const expiresAtEpoch = Math.floor(Date.now() / 1000) + this.ttlSeconds;
    const signature = createHmac('sha256', this.signingSalt)
      .update(`get:${objectKey}:${expiresAtEpoch}`)
      .digest('hex')
      .slice(0, 32);

    return {
      downloadUrl: `${this.baseUrl}/${objectKey}?op=get&expires=${expiresAtEpoch}&sig=${signature}`,
      expiresAt: new Date(expiresAtEpoch * 1000).toISOString(),
    };
  }

  async deleteObject(objectKey: string): Promise<void> {
    this.objects.delete(objectKey);
  }

  async checkHealth(): Promise<ObjectStorageHealth> {
    return { ok: true, latencyMs: 0, message: 'Mock storage ready' };
  }
}
