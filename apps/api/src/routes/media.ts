import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import {
  CompleteUploadRequestSchema,
  SignedUploadRequestSchema,
  type SignedDownloadResponse,
} from '@my-wardrobe/api-contracts';
import type { AuthMiddleware } from '../auth/middleware.js';
import { AppError } from '../errors/app-error.js';
import type { MediaRepository } from '../media/media-repository.js';
import type { CloudObjectStorage } from '../media/storage-service.js';
import type { WardrobeService } from '../wardrobe/wardrobe-service.js';

export interface MediaRouteDeps {
  storage: CloudObjectStorage;
  mediaRepository: MediaRepository;
  authMiddleware: AuthMiddleware;
  wardrobeService?: WardrobeService;
}

const MediaIdParamsSchema = z.object({
  mediaId: z.string().uuid('mediaId must be a valid UUID'),
});

export async function registerMediaRoutes(
  app: FastifyInstance,
  deps: MediaRouteDeps,
): Promise<void> {
  app.post(
    '/v1/media/signed-upload',
    { preHandler: [deps.authMiddleware.requireAuth] },
    async (request, reply) => {
      const userId = request.authPrincipal?.userId;
      if (!userId) throw AppError.unauthorized();
      const parsed = SignedUploadRequestSchema.parse(request.body);

      const existing = await deps.mediaRepository.findByIdIncludingDeleted(parsed.mediaId);
      if (existing && existing.userId !== userId) {
        throw AppError.forbidden('Media identifier belongs to another user');
      }

      if (parsed.itemId && deps.wardrobeService) {
        await deps.wardrobeService.getOwnedItem(userId, parsed.itemId);
      }

      const signed = await deps.storage.createSignedUpload(userId, parsed);
      await deps.mediaRepository.createPending({
        id: parsed.mediaId,
        userId,
        itemId: parsed.itemId ?? null,
        objectKey: signed.objectKey,
        mimeType: parsed.contentType,
        byteSize: parsed.byteSize,
        checksumSha256: parsed.checksumSha256,
      });

      return reply.status(200).send(signed);
    },
  );

  app.post(
    '/v1/media/complete',
    { preHandler: [deps.authMiddleware.requireAuth] },
    async (request, reply) => {
      const userId = request.authPrincipal?.userId;
      if (!userId) throw AppError.unauthorized();
      const parsed = CompleteUploadRequestSchema.parse(request.body);

      if (!parsed.objectKey.startsWith(`users/${userId}/media/${parsed.mediaId}/`)) {
        throw AppError.forbidden('Object key does not match authenticated user ownership');
      }

      const existing = await deps.mediaRepository.findById(parsed.mediaId);
      if (!existing) {
        throw AppError.notFound('Pending media upload record not found');
      }
      if (existing.userId !== userId || existing.objectKey !== parsed.objectKey) {
        throw AppError.forbidden('Media record does not match authenticated user ownership');
      }

      const objectMeta = await deps.storage.verifyObjectExists(parsed.objectKey);
      if (!objectMeta.exists) {
        throw AppError.notFound('Uploaded media object was not found in storage');
      }
      if (objectMeta.byteSize === undefined || objectMeta.byteSize !== parsed.byteSize) {
        throw new AppError({
          statusCode: 400,
          code: 'MEDIA_INVALID',
          message: 'Uploaded object size does not match declared byteSize',
        });
      }
      const normalizedContentType = objectMeta.contentType?.split(';')[0]?.trim().toLowerCase();
      if (!normalizedContentType || normalizedContentType !== existing.mimeType.toLowerCase()) {
        throw new AppError({
          statusCode: 400,
          code: 'MEDIA_INVALID',
          message: 'Uploaded object Content-Type does not match declared MIME type',
        });
      }
      if (
        !objectMeta.sha256 ||
        objectMeta.sha256.toLowerCase() !== parsed.checksumSha256.toLowerCase()
      ) {
        throw new AppError({
          statusCode: 400,
          code: 'MEDIA_INVALID',
          message: 'Uploaded object checksum does not match declared SHA-256 digest',
        });
      }

      await deps.mediaRepository.markUploaded({
        mediaId: parsed.mediaId,
        userId,
        objectKey: parsed.objectKey,
        width: parsed.width,
        height: parsed.height,
        byteSize: parsed.byteSize,
        checksumSha256: parsed.checksumSha256,
      });

      return reply.status(200).send({
        mediaId: parsed.mediaId,
        objectKey: parsed.objectKey,
        status: 'uploaded',
      });
    },
  );

  app.get(
    '/v1/media/:mediaId/signed-download',
    { preHandler: [deps.authMiddleware.requireAuth] },
    async (request, reply) => {
      const userId = request.authPrincipal?.userId;
      if (!userId) throw AppError.unauthorized();
      const { mediaId } = MediaIdParamsSchema.parse(request.params);

      const record = await deps.mediaRepository.findById(mediaId);
      if (!record) {
        throw AppError.notFound('Media asset not found');
      }
      if (record.userId !== userId) {
        throw AppError.forbidden('Authenticated user does not own this media asset');
      }
      if (record.uploadStatus !== 'uploaded') {
        throw AppError.conflict('Media asset upload is not completed');
      }

      const objectMeta = await deps.storage.verifyObjectExists(record.objectKey);
      if (!objectMeta.exists) {
        throw AppError.notFound('Media object is unavailable in storage');
      }

      const signed = await deps.storage.createSignedDownload(record.objectKey);
      const response: SignedDownloadResponse = {
        mediaId: record.id,
        objectKey: record.objectKey,
        downloadUrl: signed.downloadUrl,
        method: 'GET',
        expiresAt: signed.expiresAt,
      };
      return reply.status(200).send(response);
    },
  );
}
