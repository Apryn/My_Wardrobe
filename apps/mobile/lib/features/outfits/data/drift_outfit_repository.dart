import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../database/app_database.dart';
import '../../sync/data/drift_sync_outbox_store.dart';
import '../../sync/data/idempotency_key_generator.dart';
import '../../sync/domain/sync_models.dart';
import '../../wardrobe/domain/entities/wardrobe_entities.dart';

class OutfitEntity {
  const OutfitEntity({
    required this.id,
    required this.name,
    required this.clothingItemIds,
    this.notes,
    this.occasion,
    this.referenceMediaId,
    this.isFavorite = false,
    this.wearCount = 0,
    this.lastWornAt,
    this.version = 1,
    this.items = const [],
  });

  final String id;
  final String name;
  final String? notes;
  final String? occasion;
  final String? referenceMediaId;
  final bool isFavorite;
  final int wearCount;
  final DateTime? lastWornAt;
  final int version;
  final List<String> clothingItemIds;
  final List<ClothingItem> items;
}

class OutfitWearLogEntity {
  const OutfitWearLogEntity({
    required this.id,
    required this.outfitId,
    required this.outfitName,
    required this.wornDate,
    this.notes,
    this.weatherSummary,
  });

  final String id;
  final String outfitId;
  final String outfitName;
  final String wornDate;
  final String? notes;
  final String? weatherSummary;
}

class DriftOutfitRepository {
  DriftOutfitRepository(
    this._db, {
    DriftSyncOutboxStore? outbox,
    IdempotencyKeyGenerator? keyGen,
  })  : _outbox = outbox ?? DriftSyncOutboxStore(_db),
        _keyGen = keyGen ?? IdempotencyKeyGenerator();

  final AppDatabase _db;
  final DriftSyncOutboxStore _outbox;
  final IdempotencyKeyGenerator _keyGen;
  static const _uuid = Uuid();

  Future<List<OutfitEntity>> listOutfits({bool favoriteOnly = false}) async {
    final query = _db.select(_db.outfits)..where((t) => t.deletedAt.isNull());
    if (favoriteOnly) {
      query.where((t) => t.isFavorite.equals(true));
    }
    query.orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    final rows = await query.get();
    final results = <OutfitEntity>[];
    for (final row in rows) {
      results.add(await _hydrate(row));
    }
    return results;
  }

  Future<OutfitEntity> saveOutfit({
    String? id,
    required String name,
    required List<String> clothingItemIds,
    String? notes,
    String? occasion,
    String? referenceMediaId,
    bool isFavorite = false,
  }) async {
    final outfitId = id ?? _uuid.v4();
    final now = DateTime.now().toUtc();
    final uniqueItemIds = clothingItemIds.toSet().toList();

    await _db.transaction(() async {
      final existing = await (_db.select(_db.outfits)
            ..where((t) => t.id.equals(outfitId)))
          .getSingleOrNull();
      final op = existing == null ? SyncOperation.create : SyncOperation.update;
      final nextVersion = existing != null ? existing.version + 1 : 1;

      await _db.into(_db.outfits).insertOnConflictUpdate(
            OutfitsCompanion.insert(
              id: outfitId,
              name: name,
              notes: Value(notes),
              occasion: Value(occasion),
              referenceMediaId: Value(referenceMediaId),
              isFavorite: Value(isFavorite),
              wearCount: Value(existing?.wearCount ?? 0),
              lastWornAt: Value(existing?.lastWornAt),
              version: Value(nextVersion),
              syncState: Value(LocalSyncState.pending.name),
              createdAt: Value(existing?.createdAt ?? now),
              updatedAt: Value(now),
            ),
          );

      await (_db.delete(_db.outfitItems)
            ..where((t) => t.outfitId.equals(outfitId)))
          .go();

      for (var i = 0; i < uniqueItemIds.length; i++) {
        await _db.into(_db.outfitItems).insert(
              OutfitItemsCompanion.insert(
                id: _uuid.v4(),
                outfitId: outfitId,
                clothingItemId: uniqueItemIds[i],
                sortOrder: Value(i),
              ),
            );
      }

      await _outbox.enqueue(
        idempotencyKey: _keyGen.generate(
          entityType: SyncEntityType.outfit,
          entityId: outfitId,
          operation: op,
        ),
        entityType: SyncEntityType.outfit,
        entityId: outfitId,
        operation: op,
        baseVersion: existing?.version ?? 0,
        payload: {
          'name': name,
          'notes': notes,
          'occasion': occasion,
          'isFavorite': isFavorite,
          'clothingItemIds': uniqueItemIds,
        },
      );
    });

    final saved = await (_db.select(_db.outfits)
          ..where((t) => t.id.equals(outfitId)))
        .getSingle();
    return _hydrate(saved);
  }

  Future<void> toggleFavorite(String outfitId) async {
    final existing = await (_db.select(_db.outfits)
          ..where((t) => t.id.equals(outfitId)))
        .getSingleOrNull();
    if (existing == null) return;
    await (_db.update(_db.outfits)..where((t) => t.id.equals(outfitId))).write(
      OutfitsCompanion(
        isFavorite: Value(!existing.isFavorite),
        version: Value(existing.version + 1),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  Future<void> logWorn({
    required String outfitId,
    required String wornDate,
    String? notes,
    String? weatherSummary,
  }) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      final outfit = await (_db.select(_db.outfits)
            ..where((t) => t.id.equals(outfitId)))
          .getSingleOrNull();
      if (outfit == null) return;

      final logId = _uuid.v4();
      await _db.into(_db.outfitLogs).insert(
            OutfitLogsCompanion.insert(
              id: logId,
              outfitId: outfitId,
              wornDate: wornDate,
              notes: Value(notes),
              weatherSummary: Value(weatherSummary),
            ),
          );

      await (_db.update(_db.outfits)..where((t) => t.id.equals(outfitId)))
          .write(
        OutfitsCompanion(
          wearCount: Value(outfit.wearCount + 1),
          lastWornAt: Value(now),
          version: Value(outfit.version + 1),
          updatedAt: Value(now),
        ),
      );

      final links = await (_db.select(_db.outfitItems)
            ..where((t) => t.outfitId.equals(outfitId)))
          .get();
      for (final link in links) {
        final item = await (_db.select(_db.clothingItems)
              ..where((t) => t.id.equals(link.clothingItemId)))
            .getSingleOrNull();
        if (item != null) {
          await (_db.update(_db.clothingItems)
                ..where((t) => t.id.equals(item.id)))
              .write(
            ClothingItemsCompanion(
              wearCount: Value(item.wearCount + 1),
              updatedAt: Value(now),
            ),
          );
        }
      }

      await _outbox.enqueue(
        idempotencyKey: _keyGen.generate(
          entityType: SyncEntityType.outfitLog,
          entityId: logId,
          operation: SyncOperation.create,
        ),
        entityType: SyncEntityType.outfitLog,
        entityId: logId,
        operation: SyncOperation.create,
        baseVersion: 0,
        payload: {
          'outfitId': outfitId,
          'wornDate': wornDate,
          'notes': notes,
          'weatherSummary': weatherSummary,
        },
      );
    });
  }

  Future<List<OutfitWearLogEntity>> listWearCalendar() async {
    final logs = await (_db.select(_db.outfitLogs)
          ..orderBy([
            (t) => OrderingTerm.desc(t.wornDate),
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .get();
    final outfits = await _db.select(_db.outfits).get();
    final namesById = {for (final o in outfits) o.id: o.name};
    return [
      for (final l in logs)
        OutfitWearLogEntity(
          id: l.id,
          outfitId: l.outfitId,
          outfitName: namesById[l.outfitId] ?? 'Outfit',
          wornDate: l.wornDate,
          notes: l.notes,
          weatherSummary: l.weatherSummary,
        ),
    ];
  }

  Future<void> deleteOutfit(String outfitId) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.outfits)..where((t) => t.id.equals(outfitId))).write(
      OutfitsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  Future<OutfitEntity> _hydrate(OutfitRecord row) async {
    final links = await (_db.select(_db.outfitItems)
          ..where((t) => t.outfitId.equals(row.id))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
    final itemIds = links.map((l) => l.clothingItemId).toList();
    final items = <ClothingItem>[];
    if (itemIds.isNotEmpty) {
      final rows = await (_db.select(_db.clothingItems)
            ..where((t) => t.id.isIn(itemIds) & t.deletedAt.isNull()))
          .get();
      for (final r in rows) {
        items.add(
          ClothingItem(
            id: r.id,
            name: r.name,
            brand: r.brand,
            size: r.size,
            notes: r.notes,
            categoryId: r.categoryId,
            locationId: r.locationId,
            primaryColorId: r.primaryColorId,
            primaryMediaId: r.primaryMediaId,
            status: ClothingStatus.fromName(r.status),
            isFavorite: r.isFavorite,
            wearCount: r.wearCount,
            version: r.version,
          ),
        );
      }
    }

    return OutfitEntity(
      id: row.id,
      name: row.name,
      notes: row.notes,
      occasion: row.occasion,
      referenceMediaId: row.referenceMediaId,
      isFavorite: row.isFavorite,
      wearCount: row.wearCount,
      lastWornAt: row.lastWornAt,
      version: row.version,
      clothingItemIds: itemIds,
      items: items,
    );
  }
}
