import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../database/app_database.dart';
import '../../sync/data/drift_sync_outbox_store.dart';
import '../../sync/data/idempotency_key_generator.dart';
import '../../sync/domain/sync_models.dart';
import '../../wardrobe/domain/entities/wardrobe_entities.dart';

class PackingItemEntity {
  const PackingItemEntity({
    required this.id,
    required this.packingListId,
    required this.clothingItemId,
    required this.clothingItemName,
    required this.isPacked,
    this.originalLocationId,
    this.returnedAt,
  });

  final String id;
  final String packingListId;
  final String clothingItemId;
  final String clothingItemName;
  final bool isPacked;
  final String? originalLocationId;
  final DateTime? returnedAt;
}

class PackingListEntity {
  const PackingListEntity({
    required this.id,
    required this.name,
    required this.status,
    required this.items,
    this.destination,
    this.originLocationId,
    this.destinationLocationId,
    this.notes,
  });

  final String id;
  final String name;
  final String? destination;
  final String? originLocationId;
  final String? destinationLocationId;
  final String status;
  final String? notes;
  final List<PackingItemEntity> items;

  int get packedCount => items.where((i) => i.isPacked).length;
}

class ClothingMovementEntity {
  const ClothingMovementEntity({
    required this.id,
    required this.clothingItemId,
    required this.clothingItemName,
    this.fromLocationName,
    this.toLocationName,
    this.reason,
    required this.movedAt,
  });

  final String id;
  final String clothingItemId;
  final String clothingItemName;
  final String? fromLocationName;
  final String? toLocationName;
  final String? reason;
  final DateTime movedAt;
}

class DriftPackingRepository {
  DriftPackingRepository(
    this._db, {
    DriftSyncOutboxStore? outbox,
    IdempotencyKeyGenerator? keyGen,
  })  : _outbox = outbox ?? DriftSyncOutboxStore(_db),
        _keyGen = keyGen ?? IdempotencyKeyGenerator();

  final AppDatabase _db;
  final DriftSyncOutboxStore _outbox;
  final IdempotencyKeyGenerator _keyGen;
  static const _uuid = Uuid();

  Future<List<PackingListEntity>> listPackingLists() async {
    final rows = await (_db.select(_db.packingLists)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
    final allItems = {
      for (final i in await _db.select(_db.clothingItems).get()) i.id: i.name,
    };

    final result = <PackingListEntity>[];
    for (final row in rows) {
      final packItems = await (_db.select(_db.packingItems)
            ..where((t) => t.packingListId.equals(row.id)))
          .get();
      result.add(
        PackingListEntity(
          id: row.id,
          name: row.name,
          destination: row.destination,
          originLocationId: row.originLocationId,
          destinationLocationId: row.destinationLocationId,
          status: row.status,
          notes: row.notes,
          items: [
            for (final pi in packItems)
              PackingItemEntity(
                id: pi.id,
                packingListId: pi.packingListId,
                clothingItemId: pi.clothingItemId,
                clothingItemName: allItems[pi.clothingItemId] ?? 'Pakaian',
                isPacked: pi.isPacked,
                originalLocationId: pi.originalLocationId,
                returnedAt: pi.returnedAt,
              ),
          ],
        ),
      );
    }
    return result;
  }

  Future<void> createPackingList({
    required String name,
    String? destination,
    String? originLocationId,
    String? destinationLocationId,
    String? notes,
    required List<String> clothingItemIds,
  }) async {
    final listId = _uuid.v4();
    final now = DateTime.now().toUtc();

    await _db.transaction(() async {
      await _db.into(_db.packingLists).insert(
            PackingListsCompanion.insert(
              id: listId,
              name: name,
              destination: Value(destination),
              originLocationId: Value(originLocationId),
              destinationLocationId: Value(destinationLocationId),
              notes: Value(notes),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );

      for (final itemId in clothingItemIds.toSet()) {
        final item = await (_db.select(_db.clothingItems)
              ..where((t) => t.id.equals(itemId)))
            .getSingleOrNull();
        if (item == null) continue;
        await _db.into(_db.packingItems).insert(
              PackingItemsCompanion.insert(
                id: _uuid.v4(),
                packingListId: listId,
                clothingItemId: itemId,
                originalLocationId: Value(item.locationId),
              ),
            );
      }

      await _outbox.enqueue(
        idempotencyKey: _keyGen.generate(
          entityType: SyncEntityType.packingList,
          entityId: listId,
          operation: SyncOperation.create,
        ),
        entityType: SyncEntityType.packingList,
        entityId: listId,
        operation: SyncOperation.create,
        baseVersion: 0,
        payload: {
          'name': name,
          'destination': destination,
          'clothingItemIds': clothingItemIds,
        },
      );
    });
  }

  Future<void> toggleItemPacked({
    required String packingListId,
    required String clothingItemId,
    required bool isPacked,
  }) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      await (_db.update(_db.packingItems)
            ..where(
              (t) =>
                  t.packingListId.equals(packingListId) &
                  t.clothingItemId.equals(clothingItemId),
            ))
          .write(
        PackingItemsCompanion(
          isPacked: Value(isPacked),
          packedAt: Value(isPacked ? now : null),
          returnedAt: isPacked ? const Value(null) : Value(now),
        ),
      );

      final item = await (_db.select(_db.clothingItems)
            ..where((t) => t.id.equals(clothingItemId)))
          .getSingleOrNull();
      if (item != null) {
        final nextStatus = isPacked
            ? ClothingStatus.packed.name
            : ClothingStatus.available.name;
        await (_db.update(_db.clothingItems)
              ..where((t) => t.id.equals(clothingItemId)))
            .write(
          ClothingItemsCompanion(
            status: Value(nextStatus),
            version: Value(item.version + 1),
            syncState: Value(LocalSyncState.pending.name),
            updatedAt: Value(now),
          ),
        );

        await _outbox.enqueue(
          idempotencyKey: _keyGen.generate(
            entityType: SyncEntityType.clothingItem,
            entityId: clothingItemId,
            operation: SyncOperation.update,
          ),
          entityType: SyncEntityType.clothingItem,
          entityId: clothingItemId,
          operation: SyncOperation.update,
          baseVersion: item.version,
          payload: {'status': nextStatus},
        );
      }
    });
  }

  Future<void> transferClothing({
    required List<String> clothingItemIds,
    required String toLocationId,
    String? packingListId,
    String? reason,
  }) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      for (final itemId in clothingItemIds.toSet()) {
        final item = await (_db.select(_db.clothingItems)
              ..where((t) => t.id.equals(itemId)))
            .getSingleOrNull();
        if (item == null) continue;

        await (_db.update(_db.clothingItems)..where((t) => t.id.equals(itemId)))
            .write(
          ClothingItemsCompanion(
            locationId: Value(toLocationId),
            status: Value(ClothingStatus.available.name),
            version: Value(item.version + 1),
            syncState: Value(LocalSyncState.pending.name),
            updatedAt: Value(now),
          ),
        );

        final moveId = _uuid.v4();
        await _db.into(_db.clothingMovements).insert(
              ClothingMovementsCompanion.insert(
                id: moveId,
                clothingItemId: itemId,
                fromLocationId: Value(item.locationId),
                toLocationId: Value(toLocationId),
                packingListId: Value(packingListId),
                reason: Value(reason ?? 'Perpindahan lokasi'),
                movedAt: Value(now),
              ),
            );

        await _outbox.enqueue(
          idempotencyKey: _keyGen.generate(
            entityType: SyncEntityType.clothingMovement,
            entityId: moveId,
            operation: SyncOperation.create,
          ),
          entityType: SyncEntityType.clothingMovement,
          entityId: moveId,
          operation: SyncOperation.create,
          baseVersion: 0,
          payload: {
            'clothingItemId': itemId,
            'fromLocationId': item.locationId,
            'toLocationId': toLocationId,
            'reason': reason,
          },
        );
      }
    });
  }

  Future<void> returnListItemsToOrigin(String packingListId) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      final list = await (_db.select(_db.packingLists)
            ..where((t) => t.id.equals(packingListId)))
          .getSingleOrNull();
      if (list == null) return;

      final entries = await (_db.select(_db.packingItems)
            ..where((t) => t.packingListId.equals(packingListId)))
          .get();

      for (final entry in entries) {
        final item = await (_db.select(_db.clothingItems)
              ..where((t) => t.id.equals(entry.clothingItemId)))
            .getSingleOrNull();
        if (item == null) continue;
        final targetLoc = entry.originalLocationId ?? list.originLocationId;

        await (_db.update(_db.clothingItems)
              ..where((t) => t.id.equals(item.id)))
            .write(
          ClothingItemsCompanion(
            locationId: Value(targetLoc ?? item.locationId),
            status: Value(ClothingStatus.available.name),
            version: Value(item.version + 1),
            syncState: Value(LocalSyncState.pending.name),
            updatedAt: Value(now),
          ),
        );

        await (_db.update(_db.packingItems)
              ..where((t) => t.id.equals(entry.id)))
            .write(
          PackingItemsCompanion(
            isPacked: const Value(false),
            returnedAt: Value(now),
          ),
        );

        await _db.into(_db.clothingMovements).insert(
              ClothingMovementsCompanion.insert(
                id: _uuid.v4(),
                clothingItemId: item.id,
                fromLocationId: Value(item.locationId),
                toLocationId: Value(targetLoc ?? item.locationId),
                packingListId: Value(packingListId),
                reason: const Value('Dikembalikan ke lokasi asal'),
                movedAt: Value(now),
              ),
            );
      }

      await (_db.update(_db.packingLists)
            ..where((t) => t.id.equals(packingListId)))
          .write(
        PackingListsCompanion(
          status: const Value('completed'),
          updatedAt: Value(now),
        ),
      );
    });
  }

  Future<List<ClothingMovementEntity>> listMovements() async {
    final rows = await (_db.select(_db.clothingMovements)
          ..orderBy([(t) => OrderingTerm.desc(t.movedAt)]))
        .get();
    final items = {
      for (final i in await _db.select(_db.clothingItems).get()) i.id: i.name,
    };
    final locs = {
      for (final l in await _db.select(_db.locations).get()) l.id: l.name,
    };

    return [
      for (final r in rows)
        ClothingMovementEntity(
          id: r.id,
          clothingItemId: r.clothingItemId,
          clothingItemName: items[r.clothingItemId] ?? 'Pakaian',
          fromLocationName:
              r.fromLocationId != null ? locs[r.fromLocationId] : null,
          toLocationName: r.toLocationId != null ? locs[r.toLocationId] : null,
          reason: r.reason,
          movedAt: r.movedAt,
        ),
    ];
  }

  Future<void> deletePackingList(String listId) async {
    final now = DateTime.now().toUtc();
    await returnListItemsToOrigin(listId);
    await (_db.update(_db.packingLists)..where((t) => t.id.equals(listId)))
        .write(
      PackingListsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}
