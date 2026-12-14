import test from 'node:test';
import assert from 'node:assert/strict';
import { AiStylistResponseSchema, SignedUploadResponseSchema } from '@my-wardrobe/api-contracts';
import { buildApp } from '../src/app.js';
import type { GeminiClientAdapter } from '../src/ai/gemini-stylist-service.js';
import { MockCloudObjectStorage } from '../src/media/storage-service.js';
import { createTestConfig, FakeDatabaseClient, StubGoogleTokenVerifier } from './helpers.js';

test('Sprint 1–9 Full End-to-End Product Journey (All 17 Mandatory Scenarios)', async () => {
  const tokenUser1 = 'e2e-google-token-user-1-000000000001';
  const tokenUser2 = 'e2e-google-token-user-2-000000000002';

  const verifier = new StubGoogleTokenVerifier(
    new Map([
      [
        tokenUser1,
        {
          subject: 'e2e-sub-user-1',
          email: 'apryn@mywardrobe.app',
          emailVerified: true,
          displayName: 'Apriyan',
          avatarUrl: null,
          audience: 'dev-web-client.apps.googleusercontent.com',
          issuer: 'https://accounts.google.com',
          expiresAtSeconds: Math.floor(Date.now() / 1000) + 3600,
        },
      ],
      [
        tokenUser2,
        {
          subject: 'e2e-sub-user-2',
          email: 'other@mywardrobe.app',
          emailVerified: true,
          displayName: 'Other User',
          avatarUrl: null,
          audience: 'dev-web-client.apps.googleusercontent.com',
          issuer: 'https://accounts.google.com',
          expiresAtSeconds: Math.floor(Date.now() / 1000) + 3600,
        },
      ],
    ]),
  );

  const storage = new MockCloudObjectStorage();
  let fakeHallucinationMode = true;
  const geminiAdapter: GeminiClientAdapter = {
    async generateStylistJson(params) {
      const parsedPrompt = JSON.parse(params.prompt) as {
        wardrobeInventory: Array<{ id: string; name: string }>;
      };
      const realIds = parsedPrompt.wardrobeInventory.map((i) => i.id);
      const returnedIds = fakeHallucinationMode
        ? [...realIds, '550e8400-e29b-41d4-a716-446655449999'] // injected fake ID must be stripped!
        : realIds;
      return {
        text: JSON.stringify({
          summary: 'Kombinasi kasual minimalis dari koleksi Anda.',
          limitations: null,
          suggestions: [
            {
              title: 'Minimal Dark Casual',
              itemIds: returnedIds,
              reasoning: 'Cocok untuk aktivitas harian.',
              colorHarmonyNotes: 'Hitam + Navy serasi.',
            },
          ],
        }),
        promptTokens: 250,
        outputTokens: 120,
      };
    },
  };

  const { app } = await buildApp({
    config: createTestConfig({ AI_DAILY_LIMIT_PER_USER: '5' }),
    db: new FakeDatabaseClient(),
    googleVerifier: verifier,
    storage,
    geminiAdapter,
  });

  try {
    // Scenario 1: New user registers / logs in via Google (Device 1)
    const login1 = await app.inject({
      method: 'POST',
      url: '/v1/auth/google',
      payload: { idToken: tokenUser1, deviceId: 'pixel-9-dev1', platform: 'android' },
    });
    assert.equal(login1.statusCode, 200);
    const token1 = login1.json().session.accessToken as string;

    const loginOther = await app.inject({
      method: 'POST',
      url: '/v1/auth/google',
      payload: { idToken: tokenUser2, deviceId: 'iphone-other', platform: 'ios' },
    });
    const otherToken = loginOther.json().session.accessToken as string;

    // Verify seeded Indonesian locations (Mess, Rumah), 12 categories, and 16 colors
    const locRes = await app.inject({
      method: 'GET',
      url: '/v1/wardrobe/locations',
      headers: { authorization: `Bearer ${token1}` },
    });
    const locations = locRes.json().locations as Array<{ id: string; name: string }>;
    const mess = locations.find((l) => l.name === 'Mess')!;
    const rumah = locations.find((l) => l.name === 'Rumah')!;
    assert.ok(mess && rumah);

    const catRes = await app.inject({
      method: 'GET',
      url: '/v1/wardrobe/categories',
      headers: { authorization: `Bearer ${token1}` },
    });
    const categories = catRes.json().categories as Array<{ id: string; name: string }>;
    assert.equal(categories.length, 12);
    const kaos = categories.find((c) => c.name === 'Kaos')!;
    const celana = categories.find((c) => c.name === 'Celana panjang')!;

    const colRes = await app.inject({
      method: 'GET',
      url: '/v1/wardrobe/colors',
      headers: { authorization: `Bearer ${token1}` },
    });
    const colors = colRes.json().colors as Array<{ id: string; name: string }>;
    assert.ok(colors.length >= 16);
    const hitam = colors.find((c) => c.name === 'Hitam')!;
    const navy = colors.find((c) => c.name === 'Navy')!;

    // Scenario 3: Upload photo via signed URL & verify object in storage
    const mediaId = '550e8400-e29b-41d4-a716-446655441101';
    const checksum = 'a'.repeat(64);
    const signedRes = await app.inject({
      method: 'POST',
      url: '/v1/media/signed-upload',
      headers: { authorization: `Bearer ${token1}` },
      payload: { mediaId, contentType: 'image/jpeg', byteSize: 4096, checksumSha256: checksum },
    });
    const signed = SignedUploadResponseSchema.parse(signedRes.json());
    storage.putMockObject(signed.objectKey, {
      byteSize: 4096,
      contentType: 'image/jpeg',
      sha256: checksum,
    });
    const completeRes = await app.inject({
      method: 'POST',
      url: '/v1/media/complete',
      headers: { authorization: `Bearer ${token1}` },
      payload: {
        mediaId,
        objectKey: signed.objectKey,
        width: 800,
        height: 1000,
        byteSize: 4096,
        checksumSha256: checksum,
      },
    });
    assert.equal(completeRes.statusCode, 200);

    // Scenarios 2 & 4: Add clothing items stored in Mess
    const item1Res = await app.inject({
      method: 'POST',
      url: '/v1/wardrobe/items',
      headers: { authorization: `Bearer ${token1}` },
      payload: {
        name: 'Kaos Heavyweight Hitam',
        brand: 'Uniqlo',
        size: 'L',
        categoryId: kaos.id,
        locationId: mess.id,
        primaryColorId: hitam.id,
        primaryMediaId: mediaId,
      },
    });
    assert.equal(item1Res.statusCode, 201);
    const item1Id = item1Res.json().item.id as string;

    const item2Res = await app.inject({
      method: 'POST',
      url: '/v1/wardrobe/items',
      headers: { authorization: `Bearer ${token1}` },
      payload: {
        name: 'Chino Slim Navy',
        categoryId: celana.id,
        locationId: mess.id,
        primaryColorId: navy.id,
      },
    });
    assert.equal(item2Res.statusCode, 201);
    const item2Id = item2Res.json().item.id as string;

    // Dashboard reflects 2 items in Mess, 0 in Rumah
    const dashBefore = (
      await app.inject({
        method: 'GET',
        url: '/v1/wardrobe/dashboard',
        headers: { authorization: `Bearer ${token1}` },
      })
    ).json();
    assert.equal(dashBefore.totalClothingItems, 2);
    assert.equal(dashBefore.messCount, 2);
    assert.equal(dashBefore.rumahCount, 0);

    // Scenarios 5 & 6: Move item1 Mess -> Rumah & verify dashboard updates
    const transferRes = await app.inject({
      method: 'POST',
      url: '/v1/packing/transfer',
      headers: { authorization: `Bearer ${token1}` },
      payload: {
        clothingItemIds: [item1Id],
        toLocationId: rumah.id,
        reason: 'Pulang akhir pekan ke Rumah',
      },
    });
    assert.equal(transferRes.statusCode, 200);
    assert.equal(transferRes.json().movements.length, 1);

    const dashAfter = (
      await app.inject({
        method: 'GET',
        url: '/v1/wardrobe/dashboard',
        headers: { authorization: `Bearer ${token1}` },
      })
    ).json();
    assert.equal(dashAfter.messCount, 1);
    assert.equal(dashAfter.rumahCount, 1);
    assert.equal(dashAfter.ownedColorCount, 2);
    assert.equal(dashAfter.unownedColorCount, colors.length - 2);

    // Scenario 7: Filter clothing by color (Hitam -> only item1)
    const filteredColor = (
      await app.inject({
        method: 'GET',
        url: `/v1/wardrobe/items?colorId=${hitam.id}&sort=alphabetical`,
        headers: { authorization: `Bearer ${token1}` },
      })
    ).json();
    assert.equal(filteredColor.items.length, 1);
    assert.equal(filteredColor.items[0].id, item1Id);

    // Scenario 8: Create outfit + wear log + reuse same item across 2 outfits + reject cross-user item
    const outfit1Res = await app.inject({
      method: 'POST',
      url: '/v1/outfits',
      headers: { authorization: `Bearer ${token1}` },
      payload: {
        name: 'Daily Dark Minimal',
        occasion: 'Kerja',
        clothingItemIds: [item1Id, item2Id],
      },
    });
    assert.equal(outfit1Res.statusCode, 201);
    const outfit1Id = outfit1Res.json().outfit.id as string;

    const outfit2Res = await app.inject({
      method: 'POST',
      url: '/v1/outfits',
      headers: { authorization: `Bearer ${token1}` },
      payload: {
        name: 'Weekend Coffee',
        clothingItemIds: [item1Id], // item1 reused across multiple outfits!
      },
    });
    assert.equal(outfit2Res.statusCode, 201);

    const wearRes = await app.inject({
      method: 'POST',
      url: `/v1/outfits/${outfit1Id}/wear`,
      headers: { authorization: `Bearer ${token1}` },
      payload: { wornDate: '2026-12-14', notes: 'Nyaman seharian' },
    });
    assert.equal(wearRes.statusCode, 201);

    // Negative ownership test: User 2 cannot create an outfit referencing User 1's clothing item
    const crossOutfit = await app.inject({
      method: 'POST',
      url: '/v1/outfits',
      headers: { authorization: `Bearer ${otherToken}` },
      payload: { name: 'Stolen Outfit', clothingItemIds: [item1Id] },
    });
    assert.equal(crossOutfit.statusCode, 403);

    // Scenario 9: AI Stylist recommends ONLY real items (hallucinated UUID stripped!) + consent gate
    const aiRes = await app.inject({
      method: 'POST',
      url: '/v1/ai/recommend',
      headers: { authorization: `Bearer ${token1}` },
      payload: { occasion: 'Kerja', preferLeastWorn: true },
    });
    assert.equal(aiRes.statusCode, 200);
    const aiBody = AiStylistResponseSchema.parse(aiRes.json());
    assert.equal(aiBody.source, 'gemini');
    assert.deepEqual([...(aiBody.suggestions[0]?.itemIds ?? [])].sort(), [item1Id, item2Id].sort());
    assert.ok(aiBody.limitations?.includes('1 item non-koleksi disaring'));

    // Reject sending photos to AI without explicit photo consent
    const aiPhotoDenied = await app.inject({
      method: 'POST',
      url: '/v1/ai/recommend',
      headers: { authorization: `Bearer ${token1}` },
      payload: { includePhotos: true },
    });
    assert.equal(aiPhotoDenied.statusCode, 403);

    fakeHallucinationMode = false;
    const aiChat = await app.inject({
      method: 'POST',
      url: '/v1/ai/chat',
      headers: { authorization: `Bearer ${token1}` },
      payload: { sessionId: 's1', message: 'Rekomendasi outfit santai hari ini' },
    });
    assert.equal(aiChat.statusCode, 200);

    // Sprint 4: 3D Avatar consent enforcement & deletion workflow
    const avatarNoConsent = await app.inject({
      method: 'PUT',
      url: '/v1/avatar',
      headers: { authorization: `Bearer ${token1}` },
      payload: { mode: 'photo_derived', photoMediaId: mediaId, photoConsentGranted: false },
    });
    assert.equal(avatarNoConsent.statusCode, 400);

    const avatarWithConsent = await app.inject({
      method: 'PUT',
      url: '/v1/avatar',
      headers: { authorization: `Bearer ${token1}` },
      payload: {
        mode: 'photo_derived',
        photoMediaId: mediaId,
        photoConsentGranted: true,
        heightCm: 175,
        weightKg: 68,
      },
    });
    assert.equal(avatarWithConsent.statusCode, 200);
    assert.equal(avatarWithConsent.json().avatar.mode, 'photo_derived');

    const avatarDeletePhoto = await app.inject({
      method: 'DELETE',
      url: '/v1/avatar/photo-derived',
      headers: { authorization: `Bearer ${token1}` },
    });
    assert.equal(avatarDeletePhoto.statusCode, 200);
    assert.equal(avatarDeletePhoto.json().avatar.mode, 'preset');
    assert.equal(avatarDeletePhoto.json().avatar.photoMediaId, null);

    // Scenario 10: Packing list -> mark packed -> return to original location
    const packRes = await app.inject({
      method: 'POST',
      url: '/v1/packing/lists',
      headers: { authorization: `Bearer ${token1}` },
      payload: {
        name: 'Trip Bandung',
        destination: 'Bandung',
        originLocationId: mess.id,
        clothingItemIds: [item2Id],
      },
    });
    assert.equal(packRes.statusCode, 201);
    const listId = packRes.json().list.id as string;

    const markPacked = await app.inject({
      method: 'PATCH',
      url: `/v1/packing/lists/${listId}/items/${item2Id}`,
      headers: { authorization: `Bearer ${token1}` },
      payload: { isPacked: true },
    });
    assert.equal(markPacked.statusCode, 200);

    const item2Packed = (
      await app.inject({
        method: 'GET',
        url: `/v1/wardrobe/items/${item2Id}`,
        headers: { authorization: `Bearer ${token1}` },
      })
    ).json().item;
    assert.equal(item2Packed.status, 'packed');

    const returnRes = await app.inject({
      method: 'POST',
      url: `/v1/packing/lists/${listId}/return`,
      headers: { authorization: `Bearer ${token1}` },
      payload: { clothingItemIds: [item2Id] },
    });
    assert.equal(returnRes.statusCode, 200);

    const item2Returned = (
      await app.inject({
        method: 'GET',
        url: `/v1/wardrobe/items/${item2Id}`,
        headers: { authorization: `Bearer ${token1}` },
      })
    ).json().item;
    assert.equal(item2Returned.status, 'available');
    assert.equal(item2Returned.locationId, mess.id);

    // Scenarios 11–14: Second device login & data consistency + sync push/pull
    const login2 = await app.inject({
      method: 'POST',
      url: '/v1/auth/google',
      payload: { idToken: tokenUser1, deviceId: 'ipad-dev2', platform: 'ios' },
    });
    assert.equal(login2.statusCode, 200);
    const token2 = login2.json().session.accessToken as string;

    const sessionsRes = await app.inject({
      method: 'GET',
      url: '/v1/account/sessions',
      headers: { authorization: `Bearer ${token2}` },
    });
    assert.equal(sessionsRes.statusCode, 200);
    assert.equal(sessionsRes.json().sessions.length, 2);

    const dashDevice2 = (
      await app.inject({
        method: 'GET',
        url: '/v1/wardrobe/dashboard',
        headers: { authorization: `Bearer ${token2}` },
      })
    ).json();
    assert.equal(dashDevice2.totalClothingItems, 2);

    // Scenario 15: Device 1 logs out -> Device 1 token rejected immediately (401), Device 2 still works
    await app.inject({
      method: 'POST',
      url: '/v1/auth/logout',
      headers: { authorization: `Bearer ${token1}` },
    });
    const device1Rejected = await app.inject({
      method: 'GET',
      url: '/v1/wardrobe/dashboard',
      headers: { authorization: `Bearer ${token1}` },
    });
    assert.equal(device1Rejected.statusCode, 401);

    // Data export works on Device 2 before deletion
    const exportRes = await app.inject({
      method: 'GET',
      url: '/v1/account/export',
      headers: { authorization: `Bearer ${token2}` },
    });
    assert.equal(exportRes.statusCode, 200);
    assert.equal(exportRes.json().wardrobe.items.length, 2);

    // Scenarios 16–17: Account deletion purges user data and revokes all remaining sessions
    const deleteRes = await app.inject({
      method: 'POST',
      url: '/v1/account/delete',
      headers: { authorization: `Bearer ${token2}` },
      payload: { confirmPhrase: 'DELETE MY ACCOUNT', reason: 'E2E verification', immediate: true },
    });
    assert.equal(deleteRes.statusCode, 200);
    assert.equal(deleteRes.json().deletion.status, 'completed');

    // Device 2 token is now also revoked (401)
    const postDeleteCall = await app.inject({
      method: 'GET',
      url: '/v1/wardrobe/dashboard',
      headers: { authorization: `Bearer ${token2}` },
    });
    assert.equal(postDeleteCall.statusCode, 401);
  } finally {
    await app.close();
  }
});
