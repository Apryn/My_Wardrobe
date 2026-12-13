import 'package:drift/drift.dart';

import '../../database/app_database.dart';
import '../../sync/data/drift_sync_outbox_store.dart';
import '../../sync/data/idempotency_key_generator.dart';
import '../../sync/domain/sync_models.dart';
import '../domain/entities/wardrobe_entities.dart';
import '../domain/repositories/wardrobe_repository.dart';

class DriftWardrobeRepository implements WardrobeRepository {
  DriftWardrobeRepository(
    this._db, {
    DriftSyncOutboxStore? outboxStore,
    IdempotencyKeyGenerator? keyGenerator,
  })  : _outbox = outboxStore ?? DriftSyncOutboxStore(_db),
        _keyGen = keyGenerator ?? IdempotencyKeyGenerator();

  final AppDatabase _db;
  final DriftSyncOutboxStore _outbox;
  final IdempotencyKeyGenerator _keyGen;

  @override
  Future<void> upsertProfile(WardrobeProfile profile) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      await _db.into(_db.profiles).insertOnConflictUpdate(
            ProfilesCompanion.insert(
              id: profile.id,
              googleSubject: Value(profile.googleSubject),
              email: profile.email,
              displayName: Value(profile.displayName),
              avatarUrl: Value(profile.avatarUrl),
              version: Value(profile.version),
              updatedAt: Value(now),
            ),
          );
    });
  }

  @override
  Future<WardrobeProfile?> getProfile(String id) async {
    final row = await (_db.select(_db.profiles)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (row == null) return null;
    return WardrobeProfile(
      id: row.id,
      googleSubject: row.googleSubject,
      email: row.email,
      displayName: row.displayName,
      avatarUrl: row.avatarUrl,
      version: row.version,
    );
  }

  @override
  Future<void> upsertLocation(WardrobeLocation location) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      final existing = await (_db.select(_db.locations)
            ..where((t) => t.id.equals(location.id)))
          .getSingleOrNull();
      final op = existing == null ? SyncOperation.create : SyncOperation.update;

      await _db.into(_db.locations).insertOnConflictUpdate(
            LocationsCompanion.insert(
              id: location.id,
              name: location.name,
              description: Value(location.description),
              sortOrder: Value(location.sortOrder),
              version: Value(location.version),
              updatedAt: Value(now),
            ),
          );

      await _outbox.enqueue(
        idempotencyKey: _keyGen.generate(
          entityType: SyncEntityType.location,
          entityId: location.id,
          operation: op,
        ),
        entityType: SyncEntityType.location,
        entityId: location.id,
        operation: op,
        baseVersion: existing?.version ?? 0,
        payload: {
          'name': location.name,
          'description': location.description,
          'sortOrder': location.sortOrder,
        },
      );
    });
  }

  @override
  Future<List<WardrobeLocation>> listLocations() async {
    final rows = await (_db.select(_db.locations)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
    return [
      for (final row in rows)
        WardrobeLocation(
          id: row.id,
          name: row.name,
          description: row.description,
          sortOrder: row.sortOrder,
          version: row.version,
        ),
    ];
  }

  @override
  Future<void> upsertCategory(WardrobeCategory category) async {
    final now = DateTime.now().toUtc();
    await _db.into(_db.categories).insertOnConflictUpdate(
          CategoriesCompanion.insert(
            id: category.id,
            name: category.name,
            iconName: Value(category.iconName),
            sortOrder: Value(category.sortOrder),
            isSystem: Value(category.isSystem),
            version: Value(category.version),
            updatedAt: Value(now),
          ),
        );
  }

  @override
  Future<List<WardrobeCategory>> listCategories() async {
    final rows = await (_db.select(_db.categories)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
    return [
      for (final row in rows)
        WardrobeCategory(
          id: row.id,
          name: row.name,
          iconName: row.iconName,
          sortOrder: row.sortOrder,
          isSystem: row.isSystem,
          version: row.version,
        ),
    ];
  }

  @override
  Future<void> upsertColor(WardrobeColor color) async {
    final now = DateTime.now().toUtc();
    await _db.into(_db.colorsTable).insertOnConflictUpdate(
          ColorsTableCompanion.insert(
            id: color.id,
            name: color.name,
            hexCode: color.hexCode,
            sortOrder: Value(color.sortOrder),
            isSystem: Value(color.isSystem),
            version: Value(color.version),
            updatedAt: Value(now),
          ),
        );
  }

  @override
  Future<List<WardrobeColor>> listColors() async {
    final rows = await (_db.select(_db.colorsTable)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
    return [
      for (final row in rows)
        WardrobeColor(
          id: row.id,
          name: row.name,
          hexCode: row.hexCode,
          sortOrder: row.sortOrder,
          isSystem: row.isSystem,
          version: row.version,
        ),
    ];
  }

  @override
  Future<void> saveClothingItem(ClothingItem item) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      final existing = await (_db.select(_db.clothingItems)
            ..where((t) => t.id.equals(item.id)))
          .getSingleOrNull();
      final op = existing == null ? SyncOperation.create : SyncOperation.update;

      await _db.into(_db.clothingItems).insertOnConflictUpdate(
            ClothingItemsCompanion.insert(
              id: item.id,
              name: item.name,
              brand: Value(item.brand),
              size: Value(item.size),
              notes: Value(item.notes),
              categoryId: Value(item.categoryId),
              locationId: Value(item.locationId),
              primaryColorId: Value(item.primaryColorId),
              isFavorite: Value(item.isFavorite),
              wearCount: Value(item.wearCount),
              version: Value(item.version),
              syncState: Value(LocalSyncState.pending.name),
              updatedAt: Value(now),
            ),
          );

      await _outbox.enqueue(
        idempotencyKey: _keyGen.generate(
          entityType: SyncEntityType.clothingItem,
          entityId: item.id,
          operation: op,
        ),
        entityType: SyncEntityType.clothingItem,
        entityId: item.id,
        operation: op,
        baseVersion: existing?.version ?? 0,
        payload: {
          'name': item.name,
          'brand': item.brand,
          'size': item.size,
          'categoryId': item.categoryId,
          'locationId': item.locationId,
          'primaryColorId': item.primaryColorId,
          'isFavorite': item.isFavorite,
          'wearCount': item.wearCount,
        },
      );
    });
  }

  @override
  Future<ClothingItem?> getClothingItem(String id) async {
    final row = await (_db.select(_db.clothingItems)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (row == null) return null;
    return _mapItem(row);
  }

  @override
  Future<List<ClothingItem>> listClothingItems() async {
    final rows = await (_db.select(_db.clothingItems)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
    return rows.map(_mapItem).toList();
  }

  @override
  Future<void> softDeleteClothingItem(String id) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      final existing = await (_db.select(_db.clothingItems)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (existing == null) return;

      await (_db.update(_db.clothingItems)..where((t) => t.id.equals(id)))
          .write(
        ClothingItemsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          syncState: Value(LocalSyncState.pending.name),
        ),
      );

      await _outbox.enqueue(
        idempotencyKey: _keyGen.generate(
          entityType: SyncEntityType.clothingItem,
          entityId: id,
          operation: SyncOperation.delete,
        ),
        entityType: SyncEntityType.clothingItem,
        entityId: id,
        operation: SyncOperation.delete,
        baseVersion: existing.version,
        payload: {'deletedAt': now.toIso8601String()},
      );
    });
  }

  ClothingItem _mapItem(ClothingItemRecord row) {
    return ClothingItem(
      id: row.id,
      name: row.name,
      brand: row.brand,
      size: row.size,
      notes: row.notes,
      categoryId: row.categoryId,
      locationId: row.locationId,
      primaryColorId: row.primaryColorId,
      isFavorite: row.isFavorite,
      wearCount: row.wearCount,
      version: row.version,
    );
  }
}
