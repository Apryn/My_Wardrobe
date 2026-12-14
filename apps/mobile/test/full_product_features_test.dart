import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_wardrobe/core/errors/app_failure.dart';
import 'package:my_wardrobe/core/network/connectivity_service.dart';
import 'package:my_wardrobe/features/account/data/drift_account_repository.dart';
import 'package:my_wardrobe/features/ai/data/mobile_ai_stylist_service.dart';
import 'package:my_wardrobe/features/auth/domain/auth_models.dart';
import 'package:my_wardrobe/features/auth/domain/secure_session_storage.dart';
import 'package:my_wardrobe/features/avatar/data/drift_avatar_repository.dart';
import 'package:my_wardrobe/features/database/database_connection.dart';
import 'package:my_wardrobe/features/media/data/local_media_directory_service.dart';
import 'package:my_wardrobe/features/media/domain/image_picker_gateway.dart';
import 'package:my_wardrobe/features/media/domain/media_models.dart';
import 'package:my_wardrobe/features/outfits/data/drift_outfit_repository.dart';
import 'package:my_wardrobe/features/packing/data/drift_packing_repository.dart';
import 'package:my_wardrobe/features/wardrobe/data/drift_wardrobe_repository.dart';
import 'package:my_wardrobe/features/wardrobe/domain/entities/wardrobe_entities.dart';

class _OfflineConnectivity implements ConnectivityService {
  @override
  Future<bool> isOnline() async => false;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _MemorySecureStore implements SecureSessionStorage {
  AuthSession? session;
  @override
  Future<void> clearSession() async => session = null;
  @override
  Future<AuthSession?> readSession() async => session;
  @override
  Future<void> saveSession(AuthSession s) async => session = s;
}

class _NoopPicker implements ImagePickerGateway {
  @override
  Future<PickedImageFile?> pickImage(MediaPickSource source) async => null;
  @override
  Future<List<PickedImageFile>> pickMultipleImages() async => const [];
}

void main() {
  group('Sprints 1–6 Mobile Offline-First End-to-End Verification', () {
    test(
        'Seeds Mess/Rumah/12 categories/16 colors, supports wardrobe filters, outfits, AI fallback, avatar consent, packing/movement, export & deletion',
        () async {
      final tempDir =
          await Directory.systemTemp.createTemp('wardrobe_full_test_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final db = openInMemoryDatabase();
      addTearDown(db.close);

      final wardrobeRepo = DriftWardrobeRepository(db);
      final outfitRepo = DriftOutfitRepository(db);
      final packingRepo = DriftPackingRepository(db);
      final avatarRepo = DriftAvatarRepository(db);
      final mediaManager = LocalMediaDirectoryService(
        database: db,
        pickerGateway: _NoopPicker(),
        baseDirectoryProvider: () async => tempDir,
      );
      final secureStore = _MemorySecureStore();
      final accountRepo = DriftAccountRepository(
        db: db,
        secureStorage: secureStore,
        mediaManager: mediaManager,
      );
      final aiService = MobileAiStylistService(
        db: db,
        wardrobeRepository: wardrobeRepo,
        connectivity: _OfflineConnectivity(),
        apiBaseUrl: 'http://localhost:3000',
        accessTokenProvider: () async => null,
      );

      // 1. Seed default taxonomy
      await wardrobeRepo.ensureDefaultTaxonomySeeded();
      final locations = await wardrobeRepo.listLocations();
      final categories = await wardrobeRepo.listCategories();
      final colors = await wardrobeRepo.listColors();

      expect(locations.map((l) => l.name), containsAll(['Mess', 'Rumah']));
      expect(categories.length, 12);
      expect(colors.length, 16);

      final mess = locations.firstWhere((l) => l.name == 'Mess');
      final rumah = locations.firstWhere((l) => l.name == 'Rumah');
      final kaos = categories.firstWhere((c) => c.name == 'Kaos');
      final celana = categories.firstWhere((c) => c.name == 'Celana panjang');
      final hitam = colors.firstWhere((c) => c.name == 'Hitam');
      final navy = colors.firstWhere((c) => c.name == 'Navy');

      // 2. Add items in Mess & filter
      await wardrobeRepo.saveClothingItem(
        ClothingItem(
          id: 'item-a',
          name: 'Kaos Oversized Hitam',
          brand: 'Uniqlo',
          categoryId: kaos.id,
          locationId: mess.id,
          primaryColorId: hitam.id,
        ),
      );
      await wardrobeRepo.saveClothingItem(
        ClothingItem(
          id: 'item-b',
          name: 'Celana Chino Navy',
          categoryId: celana.id,
          locationId: mess.id,
          primaryColorId: navy.id,
        ),
      );

      final dash1 = await wardrobeRepo.getDashboardData();
      expect(dash1.totalItems, 2);
      expect(dash1.messCount, 2);
      expect(dash1.rumahCount, 0);
      expect(dash1.ownedColors.length, 2);
      expect(dash1.unownedColors.length, 14);

      final filteredByColor = await wardrobeRepo.listClothingItems(
        filter: WardrobeFilter(colorId: hitam.id),
      );
      expect(filteredByColor.length, 1);
      expect(filteredByColor.first.id, 'item-a');

      // 3. Transfer Mess -> Rumah & verify dashboard + movement log
      await packingRepo.transferClothing(
        clothingItemIds: const ['item-a'],
        toLocationId: rumah.id,
        reason: 'Pulang akhir pekan',
      );
      final dash2 = await wardrobeRepo.getDashboardData();
      expect(dash2.messCount, 1);
      expect(dash2.rumahCount, 1);

      final movements = await packingRepo.listMovements();
      expect(movements.length, 1);
      expect(movements.first.fromLocationName, 'Mess');
      expect(movements.first.toLocationName, 'Rumah');

      // 4. Outfits: reuse item-a across 2 outfits + wear calendar
      final outfit1 = await outfitRepo.saveOutfit(
        name: 'Daily Minimal',
        occasion: 'Kerja',
        clothingItemIds: const ['item-a', 'item-b'],
      );
      await outfitRepo.saveOutfit(
        name: 'Weekend',
        clothingItemIds: const ['item-a'],
      );
      await outfitRepo.logWorn(outfitId: outfit1.id, wornDate: '2026-12-14');
      final calendar = await outfitRepo.listWearCalendar();
      expect(calendar.length, 1);
      expect(calendar.first.outfitName, 'Daily Minimal');

      // 5. Offline AI Stylist strictly recommends only real local items
      final aiResult = await aiService.sendChat(
        message: 'Rekomendasi outfit santai hari ini',
      );
      expect(aiResult.source, 'fallback');
      expect(aiResult.suggestions, isNotEmpty);
      for (final id in aiResult.suggestions.first.itemIds) {
        expect(['item-a', 'item-b'], contains(id));
      }
      expect((await aiService.listChatMessages()).length, 2);

      // 6. 3D Avatar consent enforcement & delete photo-derived data
      await expectLater(
        () => avatarRepo.saveProfile(
          const AvatarProfileEntity(
            id: DriftAvatarRepository.defaultAvatarId,
            mode: 'photo_derived',
            photoMediaId: 'media-1',
            photoConsentGranted: false,
          ),
        ),
        throwsA(isA<MediaValidationFailure>()),
      );
      final savedAvatar = await avatarRepo.saveProfile(
        const AvatarProfileEntity(
          id: DriftAvatarRepository.defaultAvatarId,
          mode: 'photo_derived',
          photoMediaId: 'media-1',
          photoConsentGranted: true,
          heightCm: 174,
          weightKg: 68,
        ),
      );
      expect(savedAvatar.mode, 'photo_derived');
      final cleanedAvatar = await avatarRepo.deletePhotoDerivedData();
      expect(cleanedAvatar.mode, 'preset');
      expect(cleanedAvatar.photoMediaId, isNull);

      // 7. Packing list -> pack -> return to original location
      await packingRepo.createPackingList(
        name: 'Dinas Luar Kota',
        originLocationId: mess.id,
        clothingItemIds: const ['item-b'],
      );
      final lists = await packingRepo.listPackingLists();
      expect(lists.length, 1);
      await packingRepo.toggleItemPacked(
        packingListId: lists.first.id,
        clothingItemId: 'item-b',
        isPacked: true,
      );
      expect(
        (await wardrobeRepo.getClothingItem('item-b'))?.status,
        ClothingStatus.packed,
      );
      await packingRepo.returnListItemsToOrigin(lists.first.id);
      expect(
        (await wardrobeRepo.getClothingItem('item-b'))?.status,
        ClothingStatus.available,
      );

      // 8. Export JSON & Account Deletion clears all local user data
      final exportJson = await accountRepo.exportLocalDataJson();
      expect(exportJson, contains('Kaos Oversized Hitam'));

      await accountRepo.deleteAllLocalUserData();
      expect(await wardrobeRepo.listClothingItems(), isEmpty);
      expect(await outfitRepo.listOutfits(), isEmpty);
      expect(await packingRepo.listPackingLists(), isEmpty);
      expect(await secureStore.readSession(), isNull);
    });
  });
}
