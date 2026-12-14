import 'package:drift/drift.dart';

import '../../database/app_database.dart';
import '../domain/sync_models.dart';

/// Applies incremental server changes returned by `GET /v1/sync/pull`
/// into the local Drift SQLite database so multi-device edits stay consistent.
class DriftSyncPullApplier {
  DriftSyncPullApplier(this._db);

  final AppDatabase _db;

  Future<int> applyChanges(List<SyncPullChange> changes) async {
    if (changes.isEmpty) return 0;
    var appliedCount = 0;

    await _db.transaction(() async {
      for (final change in changes) {
        final applied = await _applyOne(change);
        if (applied) appliedCount += 1;
      }
    });

    return appliedCount;
  }

  Future<bool> _applyOne(SyncPullChange change) async {
    final p = change.payload;
    final now = change.updatedAt.toUtc();
    final isDelete = change.operation == SyncOperation.delete;

    switch (change.entityType) {
      case SyncEntityType.location:
        if (isDelete) {
          await (_db.update(_db.locations)
                ..where((t) => t.id.equals(change.entityId)))
              .write(
            LocationsCompanion(
              deletedAt: Value(now),
              version: Value(change.version),
              syncState: const Value('synced'),
              updatedAt: Value(now),
            ),
          );
          return true;
        }
        final name = p['name'] as String?;
        if (name == null || name.isEmpty) return false;
        await _db.into(_db.locations).insertOnConflictUpdate(
              LocationsCompanion.insert(
                id: change.entityId,
                name: name,
                description: Value(p['description'] as String?),
                sortOrder: Value((p['sortOrder'] as num?)?.toInt() ?? 0),
                version: Value(change.version),
                syncState: const Value('synced'),
                updatedAt: Value(now),
                deletedAt: const Value(null),
              ),
            );
        return true;

      case SyncEntityType.category:
        if (isDelete) {
          await (_db.update(_db.categories)
                ..where((t) => t.id.equals(change.entityId)))
              .write(
            CategoriesCompanion(
              deletedAt: Value(now),
              version: Value(change.version),
              syncState: const Value('synced'),
              updatedAt: Value(now),
            ),
          );
          return true;
        }
        final name = p['name'] as String?;
        if (name == null || name.isEmpty) return false;
        await _db.into(_db.categories).insertOnConflictUpdate(
              CategoriesCompanion.insert(
                id: change.entityId,
                name: name,
                iconName: Value(p['iconName'] as String?),
                sortOrder: Value((p['sortOrder'] as num?)?.toInt() ?? 0),
                isSystem: Value(p['isSystem'] as bool? ?? false),
                version: Value(change.version),
                syncState: const Value('synced'),
                updatedAt: Value(now),
                deletedAt: const Value(null),
              ),
            );
        return true;

      case SyncEntityType.color:
        if (isDelete) {
          await (_db.update(_db.colorsTable)
                ..where((t) => t.id.equals(change.entityId)))
              .write(
            ColorsTableCompanion(
              deletedAt: Value(now),
              version: Value(change.version),
              syncState: const Value('synced'),
              updatedAt: Value(now),
            ),
          );
          return true;
        }
        final name = p['name'] as String?;
        final hex = p['hexCode'] as String?;
        if (name == null || hex == null) return false;
        await _db.into(_db.colorsTable).insertOnConflictUpdate(
              ColorsTableCompanion.insert(
                id: change.entityId,
                name: name,
                hexCode: hex,
                sortOrder: Value((p['sortOrder'] as num?)?.toInt() ?? 0),
                isSystem: Value(p['isSystem'] as bool? ?? false),
                version: Value(change.version),
                syncState: const Value('synced'),
                updatedAt: Value(now),
                deletedAt: const Value(null),
              ),
            );
        return true;

      case SyncEntityType.clothingItem:
        if (isDelete) {
          await (_db.update(_db.clothingItems)
                ..where((t) => t.id.equals(change.entityId)))
              .write(
            ClothingItemsCompanion(
              deletedAt: Value(now),
              version: Value(change.version),
              syncState: const Value('synced'),
              updatedAt: Value(now),
            ),
          );
          return true;
        }
        final name = p['name'] as String?;
        if (name == null || name.isEmpty) return false;
        await _db.into(_db.clothingItems).insertOnConflictUpdate(
              ClothingItemsCompanion.insert(
                id: change.entityId,
                name: name,
                brand: Value(p['brand'] as String?),
                size: Value(p['size'] as String?),
                notes: Value(p['notes'] as String?),
                categoryId: Value(p['categoryId'] as String?),
                locationId: Value(p['locationId'] as String?),
                primaryColorId: Value(p['primaryColorId'] as String?),
                primaryMediaId: Value(p['primaryMediaId'] as String?),
                status: Value(p['status'] as String? ?? 'available'),
                isFavorite: Value(p['isFavorite'] as bool? ?? false),
                wearCount: Value((p['wearCount'] as num?)?.toInt() ?? 0),
                version: Value(change.version),
                syncState: const Value('synced'),
                updatedAt: Value(now),
                deletedAt: const Value(null),
              ),
            );
        return true;

      case SyncEntityType.outfit:
        if (isDelete) {
          await (_db.update(_db.outfits)
                ..where((t) => t.id.equals(change.entityId)))
              .write(
            OutfitsCompanion(
              deletedAt: Value(now),
              version: Value(change.version),
              syncState: const Value('synced'),
              updatedAt: Value(now),
            ),
          );
          return true;
        }
        final name = p['name'] as String?;
        if (name == null || name.isEmpty) return false;
        await _db.into(_db.outfits).insertOnConflictUpdate(
              OutfitsCompanion.insert(
                id: change.entityId,
                name: name,
                notes: Value(p['notes'] as String?),
                occasion: Value(p['occasion'] as String?),
                referenceMediaId: Value(p['referenceMediaId'] as String?),
                isFavorite: Value(p['isFavorite'] as bool? ?? false),
                wearCount: Value((p['wearCount'] as num?)?.toInt() ?? 0),
                version: Value(change.version),
                syncState: const Value('synced'),
                updatedAt: Value(now),
                deletedAt: const Value(null),
              ),
            );
        final rawIds = p['clothingItemIds'];
        if (rawIds is List) {
          await (_db.delete(_db.outfitItems)
                ..where((t) => t.outfitId.equals(change.entityId)))
              .go();
          for (var i = 0; i < rawIds.length; i++) {
            final itemId = rawIds[i]?.toString();
            if (itemId == null || itemId.isEmpty) continue;
            final exists = await (_db.select(_db.clothingItems)
                  ..where((t) => t.id.equals(itemId)))
                .getSingleOrNull();
            if (exists == null) continue;
            await _db.into(_db.outfitItems).insertOnConflictUpdate(
                  OutfitItemsCompanion.insert(
                    id: '${change.entityId}_$itemId',
                    outfitId: change.entityId,
                    clothingItemId: itemId,
                    sortOrder: Value(i),
                  ),
                );
          }
        }
        return true;

      case SyncEntityType.packingList:
        if (isDelete) {
          await (_db.update(_db.packingLists)
                ..where((t) => t.id.equals(change.entityId)))
              .write(
            PackingListsCompanion(
              deletedAt: Value(now),
              version: Value(change.version),
              syncState: const Value('synced'),
              updatedAt: Value(now),
            ),
          );
          return true;
        }
        final name = p['name'] as String?;
        if (name == null || name.isEmpty) return false;
        await _db.into(_db.packingLists).insertOnConflictUpdate(
              PackingListsCompanion.insert(
                id: change.entityId,
                name: name,
                destination: Value(p['destination'] as String?),
                originLocationId: Value(p['originLocationId'] as String?),
                destinationLocationId:
                    Value(p['destinationLocationId'] as String?),
                status: Value(p['status'] as String? ?? 'active'),
                notes: Value(p['notes'] as String?),
                version: Value(change.version),
                syncState: const Value('synced'),
                updatedAt: Value(now),
                deletedAt: const Value(null),
              ),
            );
        return true;

      case SyncEntityType.avatarProfile:
        await _db.into(_db.avatarProfiles).insertOnConflictUpdate(
              AvatarProfilesCompanion.insert(
                id: change.entityId,
                mode: Value(p['mode'] as String? ?? 'preset'),
                presetId:
                    Value(p['presetId'] as String? ?? 'minimal_neutral_01'),
                modelAssetPath: Value(
                  p['modelAssetPath'] as String? ??
                      'assets/models/avatar_minimal_v1.glb',
                ),
                skinToneHex: Value(p['skinToneHex'] as String? ?? '#D8B49A'),
                hairStyle: Value(p['hairStyle'] as String? ?? 'short_clean'),
                hairColorHex: Value(p['hairColorHex'] as String? ?? '#1E1D1B'),
                heightCm: Value((p['heightCm'] as num?)?.toInt() ?? 170),
                weightKg: Value((p['weightKg'] as num?)?.toInt() ?? 65),
                animationEnabled: Value(p['animationEnabled'] as bool? ?? true),
                version: Value(change.version),
                updatedAt: Value(now),
              ),
            );
        return true;

      case SyncEntityType.userPreferences:
        await _db.into(_db.userPreferences).insertOnConflictUpdate(
              UserPreferencesCompanion.insert(
                key: 'default',
                themeMode: Value(p['themeMode'] as String? ?? 'dark'),
                aiEnabled: Value(p['aiEnabled'] as bool? ?? true),
                aiSendPhotoConsent:
                    Value(p['aiSendPhotoConsent'] as bool? ?? false),
                aiWeatherEnabled: Value(p['aiWeatherEnabled'] as bool? ?? true),
                notificationsEnabled:
                    Value(p['notificationsEnabled'] as bool? ?? true),
                onboardingCompleted:
                    Value(p['onboardingCompleted'] as bool? ?? true),
                updatedAt: Value(now),
              ),
            );
        return true;

      case SyncEntityType.profile:
      case SyncEntityType.media:
      case SyncEntityType.outfitItem:
      case SyncEntityType.outfitLog:
      case SyncEntityType.packingItem:
      case SyncEntityType.clothingMovement:
        return false;
    }
  }
}
