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

  static const defaultLocations = <WardrobeLocation>[
    WardrobeLocation(
      id: '00000000-0000-4000-8000-000000000101',
      name: 'Mess',
      description: 'Lemari & tempat penyimpanan di Mess',
      sortOrder: 0,
    ),
    WardrobeLocation(
      id: '00000000-0000-4000-8000-000000000102',
      name: 'Rumah',
      description: 'Lemari & tempat penyimpanan di Rumah',
      sortOrder: 1,
    ),
  ];

  static const defaultCategories = <WardrobeCategory>[
    WardrobeCategory(
      id: '00000000-0000-4000-8000-000000000201',
      name: 'Kaos',
      iconName: 'checkroom',
      sortOrder: 0,
      isSystem: true,
    ),
    WardrobeCategory(
      id: '00000000-0000-4000-8000-000000000202',
      name: 'Kemeja',
      iconName: 'dry_cleaning',
      sortOrder: 1,
      isSystem: true,
    ),
    WardrobeCategory(
      id: '00000000-0000-4000-8000-000000000203',
      name: 'Celana panjang',
      iconName: 'straighten',
      sortOrder: 2,
      isSystem: true,
    ),
    WardrobeCategory(
      id: '00000000-0000-4000-8000-000000000204',
      name: 'Celana pendek',
      iconName: 'content_cut',
      sortOrder: 3,
      isSystem: true,
    ),
    WardrobeCategory(
      id: '00000000-0000-4000-8000-000000000205',
      name: 'Jaket',
      iconName: 'layers',
      sortOrder: 4,
      isSystem: true,
    ),
    WardrobeCategory(
      id: '00000000-0000-4000-8000-000000000206',
      name: 'Hoodie',
      iconName: 'hoodie',
      sortOrder: 5,
      isSystem: true,
    ),
    WardrobeCategory(
      id: '00000000-0000-4000-8000-000000000207',
      name: 'Sweater',
      iconName: 'texture',
      sortOrder: 6,
      isSystem: true,
    ),
    WardrobeCategory(
      id: '00000000-0000-4000-8000-000000000208',
      name: 'Sepatu',
      iconName: 'hiking',
      sortOrder: 7,
      isSystem: true,
    ),
    WardrobeCategory(
      id: '00000000-0000-4000-8000-000000000209',
      name: 'Sandal',
      iconName: 'beach_access',
      sortOrder: 8,
      isSystem: true,
    ),
    WardrobeCategory(
      id: '00000000-0000-4000-8000-000000000210',
      name: 'Topi',
      iconName: 'face',
      sortOrder: 9,
      isSystem: true,
    ),
    WardrobeCategory(
      id: '00000000-0000-4000-8000-000000000211',
      name: 'Aksesori',
      iconName: 'watch',
      sortOrder: 10,
      isSystem: true,
    ),
    WardrobeCategory(
      id: '00000000-0000-4000-8000-000000000212',
      name: 'Lainnya',
      iconName: 'category',
      sortOrder: 11,
      isSystem: true,
    ),
  ];

  static const defaultColors = <WardrobeColor>[
    WardrobeColor(
      id: '00000000-0000-4000-8000-000000000301',
      name: 'Hitam',
      hexCode: '#18181B',
      sortOrder: 0,
      isSystem: true,
    ),
    WardrobeColor(
      id: '00000000-0000-4000-8000-000000000302',
      name: 'Putih',
      hexCode: '#F5F4F0',
      sortOrder: 1,
      isSystem: true,
    ),
    WardrobeColor(
      id: '00000000-0000-4000-8000-000000000303',
      name: 'Abu-abu',
      hexCode: '#71717A',
      sortOrder: 2,
      isSystem: true,
    ),
    WardrobeColor(
      id: '00000000-0000-4000-8000-000000000304',
      name: 'Navy',
      hexCode: '#1E293B',
      sortOrder: 3,
      isSystem: true,
    ),
    WardrobeColor(
      id: '00000000-0000-4000-8000-000000000305',
      name: 'Biru',
      hexCode: '#2563EB',
      sortOrder: 4,
      isSystem: true,
    ),
    WardrobeColor(
      id: '00000000-0000-4000-8000-000000000306',
      name: 'Cokelat',
      hexCode: '#78350F',
      sortOrder: 5,
      isSystem: true,
    ),
    WardrobeColor(
      id: '00000000-0000-4000-8000-000000000307',
      name: 'Beige',
      hexCode: '#D6C7B2',
      sortOrder: 6,
      isSystem: true,
    ),
    WardrobeColor(
      id: '00000000-0000-4000-8000-000000000308',
      name: 'Cream',
      hexCode: '#EFECE6',
      sortOrder: 7,
      isSystem: true,
    ),
    WardrobeColor(
      id: '00000000-0000-4000-8000-000000000309',
      name: 'Hijau Olive',
      hexCode: '#556B2F',
      sortOrder: 8,
      isSystem: true,
    ),
    WardrobeColor(
      id: '00000000-0000-4000-8000-000000000310',
      name: 'Hijau',
      hexCode: '#15803D',
      sortOrder: 9,
      isSystem: true,
    ),
    WardrobeColor(
      id: '00000000-0000-4000-8000-000000000311',
      name: 'Merah',
      hexCode: '#DC2626',
      sortOrder: 10,
      isSystem: true,
    ),
    WardrobeColor(
      id: '00000000-0000-4000-8000-000000000312',
      name: 'Maroon',
      hexCode: '#7F1D1D',
      sortOrder: 11,
      isSystem: true,
    ),
    WardrobeColor(
      id: '00000000-0000-4000-8000-000000000313',
      name: 'Kuning',
      hexCode: '#CA8A04',
      sortOrder: 12,
      isSystem: true,
    ),
    WardrobeColor(
      id: '00000000-0000-4000-8000-000000000314',
      name: 'Oranye',
      hexCode: '#EA580C',
      sortOrder: 13,
      isSystem: true,
    ),
    WardrobeColor(
      id: '00000000-0000-4000-8000-000000000315',
      name: 'Ungu',
      hexCode: '#7E22CE',
      sortOrder: 14,
      isSystem: true,
    ),
    WardrobeColor(
      id: '00000000-0000-4000-8000-000000000316',
      name: 'Pink',
      hexCode: '#DB2777',
      sortOrder: 15,
      isSystem: true,
    ),
  ];

  @override
  Future<void> ensureDefaultTaxonomySeeded() async {
    final existingLocs = await _db.select(_db.locations).get();
    final existingCats = await _db.select(_db.categories).get();
    final existingCols = await _db.select(_db.colorsTable).get();

    await _db.transaction(() async {
      if (existingLocs.isEmpty) {
        for (final loc in defaultLocations) {
          await _db.into(_db.locations).insert(
                LocationsCompanion.insert(
                  id: loc.id,
                  name: loc.name,
                  description: Value(loc.description),
                  sortOrder: Value(loc.sortOrder),
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }
      }
      if (existingCats.isEmpty) {
        for (final cat in defaultCategories) {
          await _db.into(_db.categories).insert(
                CategoriesCompanion.insert(
                  id: cat.id,
                  name: cat.name,
                  iconName: Value(cat.iconName),
                  sortOrder: Value(cat.sortOrder),
                  isSystem: Value(cat.isSystem),
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }
      }
      if (existingCols.isEmpty) {
        for (final col in defaultColors) {
          await _db.into(_db.colorsTable).insert(
                ColorsTableCompanion.insert(
                  id: col.id,
                  name: col.name,
                  hexCode: col.hexCode,
                  sortOrder: Value(col.sortOrder),
                  isSystem: Value(col.isSystem),
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }
      }
    });
  }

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
  Future<void> deleteLocation(String id) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      final existing = await (_db.select(_db.locations)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (existing == null) return;
      await (_db.update(_db.locations)..where((t) => t.id.equals(id))).write(
        LocationsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await (_db.update(_db.clothingItems)
            ..where((t) => t.locationId.equals(id)))
          .write(
        ClothingItemsCompanion(
          locationId: const Value(null),
          updatedAt: Value(now),
        ),
      );
      await _outbox.enqueue(
        idempotencyKey: _keyGen.generate(
          entityType: SyncEntityType.location,
          entityId: id,
          operation: SyncOperation.delete,
        ),
        entityType: SyncEntityType.location,
        entityId: id,
        operation: SyncOperation.delete,
        baseVersion: existing.version,
        payload: {'deletedAt': now.toIso8601String()},
      );
    });
  }

  @override
  Future<void> upsertCategory(WardrobeCategory category) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      final existing = await (_db.select(_db.categories)
            ..where((t) => t.id.equals(category.id)))
          .getSingleOrNull();
      final op = existing == null ? SyncOperation.create : SyncOperation.update;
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
      await _outbox.enqueue(
        idempotencyKey: _keyGen.generate(
          entityType: SyncEntityType.category,
          entityId: category.id,
          operation: op,
        ),
        entityType: SyncEntityType.category,
        entityId: category.id,
        operation: op,
        baseVersion: existing?.version ?? 0,
        payload: {'name': category.name, 'iconName': category.iconName},
      );
    });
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
  Future<void> deleteCategory(String id) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      await (_db.update(_db.categories)..where((t) => t.id.equals(id))).write(
        CategoriesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await (_db.update(_db.clothingItems)
            ..where((t) => t.categoryId.equals(id)))
          .write(
        ClothingItemsCompanion(
          categoryId: const Value(null),
          updatedAt: Value(now),
        ),
      );
    });
  }

  @override
  Future<void> upsertColor(WardrobeColor color) async {
    final now = DateTime.now().toUtc();
    await _db.into(_db.colorsTable).insertOnConflictUpdate(
          ColorsTableCompanion.insert(
            id: color.id,
            name: color.name,
            hexCode: color.hexCode.toUpperCase(),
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
  Future<void> deleteColor(String id) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      await (_db.update(_db.colorsTable)..where((t) => t.id.equals(id))).write(
        ColorsTableCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await (_db.update(_db.clothingItems)
            ..where((t) => t.primaryColorId.equals(id)))
          .write(
        ClothingItemsCompanion(
          primaryColorId: const Value(null),
          updatedAt: Value(now),
        ),
      );
    });
  }

  @override
  Future<void> saveClothingItem(ClothingItem item) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      final existing = await (_db.select(_db.clothingItems)
            ..where((t) => t.id.equals(item.id)))
          .getSingleOrNull();
      final op = existing == null ? SyncOperation.create : SyncOperation.update;
      final nextVersion =
          existing != null ? existing.version + 1 : item.version;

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
              primaryMediaId: Value(item.primaryMediaId),
              status: Value(item.status.name),
              isFavorite: Value(item.isFavorite),
              wearCount: Value(item.wearCount),
              version: Value(nextVersion),
              syncState: Value(LocalSyncState.pending.name),
              createdAt: Value(existing?.createdAt ?? item.createdAt ?? now),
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
          'notes': item.notes,
          'categoryId': item.categoryId,
          'locationId': item.locationId,
          'primaryColorId': item.primaryColorId,
          'primaryMediaId': item.primaryMediaId,
          'status': item.status.name,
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
  Future<List<ClothingItem>> listClothingItems({WardrobeFilter? filter}) async {
    final query = _db.select(_db.clothingItems)
      ..where((t) => t.deletedAt.isNull());

    if (filter?.categoryId != null) {
      query.where((t) => t.categoryId.equals(filter!.categoryId!));
    }
    if (filter?.colorId != null) {
      query.where((t) => t.primaryColorId.equals(filter!.colorId!));
    }
    if (filter?.locationId != null) {
      query.where((t) => t.locationId.equals(filter!.locationId!));
    }
    if (filter?.status != null) {
      query.where((t) => t.status.equals(filter!.status!.name));
    }

    switch (filter?.sortOrder ?? WardrobeSortOrder.newest) {
      case WardrobeSortOrder.newest:
        query.orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
      case WardrobeSortOrder.oldest:
        query.orderBy([(t) => OrderingTerm.asc(t.createdAt)]);
      case WardrobeSortOrder.alphabetical:
        query.orderBy([(t) => OrderingTerm.asc(t.name)]);
    }

    final rows = await query.get();
    var items = rows.map(_mapItem).toList();

    final search = filter?.searchQuery.trim().toLowerCase() ?? '';
    if (search.isNotEmpty) {
      items = items
          .where(
            (i) =>
                i.name.toLowerCase().contains(search) ||
                (i.brand?.toLowerCase().contains(search) ?? false) ||
                (i.notes?.toLowerCase().contains(search) ?? false),
          )
          .toList();
    }

    return items;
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

  @override
  Future<WardrobeDashboardData> getDashboardData() async {
    final locations = await listLocations();
    final categories = await listCategories();
    final colors = await listColors();
    final items = await listClothingItems(
      filter: const WardrobeFilter(sortOrder: WardrobeSortOrder.newest),
    );

    final locNameById = {for (final l in locations) l.id: l.name.toLowerCase()};
    var messCount = 0;
    var rumahCount = 0;
    final countByColor = <String, int>{};

    for (final item in items) {
      final locName =
          item.locationId != null ? locNameById[item.locationId] : null;
      if (locName == 'mess') messCount += 1;
      if (locName == 'rumah') rumahCount += 1;
      if (item.primaryColorId != null) {
        countByColor[item.primaryColorId!] =
            (countByColor[item.primaryColorId!] ?? 0) + 1;
      }
    }

    final colorSummary = [
      for (final c in colors)
        ColorSummaryItem(color: c, itemCount: countByColor[c.id] ?? 0),
    ];

    return WardrobeDashboardData(
      totalItems: items.length,
      messCount: messCount,
      rumahCount: rumahCount,
      categoryCount: categories.length,
      colorSummary: colorSummary,
      recentItems: items.take(6).toList(),
      locations: locations,
    );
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
      primaryMediaId: row.primaryMediaId,
      status: ClothingStatus.fromName(row.status),
      isFavorite: row.isFavorite,
      wearCount: row.wearCount,
      version: row.version,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
