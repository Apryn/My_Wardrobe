import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_wardrobe/features/database/app_database.dart';
import 'package:my_wardrobe/features/database/database_connection.dart';
import 'package:my_wardrobe/features/wardrobe/data/drift_wardrobe_repository.dart';
import 'package:my_wardrobe/features/wardrobe/domain/entities/wardrobe_entities.dart';

void main() {
  group('Task 0.4 — Local Database Foundation & Migrations', () {
    test(
        'Initial schema v1 creates all required tables with foreign keys enabled',
        () async {
      final db = openInMemoryDatabase();
      addTearDown(db.close);

      final fkResult = await db.customSelect('PRAGMA foreign_keys').getSingle();
      expect(fkResult.read<int>('foreign_keys'), 1);

      final tableRows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
          )
          .get();
      final tableNames = tableRows.map((r) => r.read<String>('name')).toSet();

      expect(
        tableNames,
        containsAll(<String>{
          'profiles',
          'locations',
          'categories',
          'colors',
          'clothing_items',
          'local_media_metadata',
          'sync_metadata',
          'sync_outbox',
        }),
      );
    });

    test('CRUD repository operations work across all core domain tables',
        () async {
      final db = openInMemoryDatabase();
      addTearDown(db.close);
      final repo = DriftWardrobeRepository(db);

      await repo.upsertProfile(
        const WardrobeProfile(
          id: 'user-1',
          email: 'owner@mywardrobe.app',
          displayName: 'Minimalist Owner',
        ),
      );
      final profile = await repo.getProfile('user-1');
      expect(profile?.email, 'owner@mywardrobe.app');

      await repo.upsertLocation(
        const WardrobeLocation(
          id: 'loc-1',
          name: 'Bedroom Closet',
          description: 'Main hanging rail',
        ),
      );
      await repo.upsertCategory(
        const WardrobeCategory(
          id: 'cat-1',
          name: 'Outerwear',
          isSystem: true,
        ),
      );
      await repo.upsertColor(
        const WardrobeColor(
          id: 'col-1',
          name: 'Charcoal',
          hexCode: '#2B2B35',
          isSystem: true,
        ),
      );

      await repo.saveClothingItem(
        const ClothingItem(
          id: 'item-1',
          name: 'Wool Overcoat',
          brand: 'Studio Archive',
          size: 'M',
          categoryId: 'cat-1',
          locationId: 'loc-1',
          primaryColorId: 'col-1',
          isFavorite: true,
        ),
      );

      final items = await repo.listClothingItems();
      expect(items.length, 1);
      expect(items.first.name, 'Wool Overcoat');
      expect(items.first.categoryId, 'cat-1');

      // Soft delete removes from active list while enqueuing delete outbox mutation
      await repo.softDeleteClothingItem('item-1');
      expect(await repo.listClothingItems(), isEmpty);

      final outboxRows = await db.select(db.syncOutbox).get();
      expect(outboxRows.length, greaterThanOrEqualTo(3));
    });

    test('Database survives application restart with zero data loss', () async {
      final tempDir =
          await Directory.systemTemp.createTemp('wardrobe_db_test_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dbFile = await resolveDatabaseFile(baseDirectory: tempDir);

      // First session: open, write, close
      final firstDb = AppDatabase(NativeDatabase(dbFile));
      final firstRepo = DriftWardrobeRepository(firstDb);
      await firstRepo.upsertLocation(
        const WardrobeLocation(id: 'loc-persist', name: 'Entryway Rack'),
      );
      await firstRepo.saveClothingItem(
        const ClothingItem(
          id: 'item-persist',
          name: 'Selvedge Denim Jacket',
          locationId: 'loc-persist',
        ),
      );
      await firstDb.close();

      // Second session (simulated restart): reopen same file and verify data
      final secondDb = AppDatabase(NativeDatabase(dbFile));
      addTearDown(secondDb.close);
      final secondRepo = DriftWardrobeRepository(secondDb);

      final locations = await secondRepo.listLocations();
      final items = await secondRepo.listClothingItems();

      expect(locations.length, 1);
      expect(locations.first.name, 'Entryway Rack');
      expect(items.length, 1);
      expect(items.first.name, 'Selvedge Denim Jacket');

      // Verify migration version is persisted in SQLite user_version
      final versionRow =
          await secondDb.customSelect('PRAGMA user_version').getSingle();
      expect(versionRow.read<int>('user_version'),
          AppDatabase.currentSchemaVersion);
    });

    test(
        'Foreign key constraints reject orphan category, location, color, and media references',
        () async {
      final db = openInMemoryDatabase();
      addTearDown(db.close);
      final repo = DriftWardrobeRepository(db);

      // Verify SQLite DDL includes REFERENCES constraints
      final ddlRows = await db
          .customSelect(
            "SELECT sql FROM sqlite_master WHERE type = 'table' AND name IN ('clothing_items', 'local_media_metadata')",
          )
          .get();
      final combinedDdl = ddlRows.map((r) => r.read<String>('sql')).join('\n');
      expect(combinedDdl, contains('REFERENCES categories(id)'));
      expect(combinedDdl, contains('REFERENCES locations(id)'));
      expect(combinedDdl, contains('REFERENCES colors(id)'));
      expect(combinedDdl, contains('REFERENCES clothing_items(id)'));

      // Negative test: referencing nonexistent categoryId MUST fail with SqliteException
      await expectLater(
        () => repo.saveClothingItem(
          const ClothingItem(
            id: 'item-orphan-cat',
            name: 'Invalid Category Item',
            categoryId: 'does-not-exist',
          ),
        ),
        throwsA(isA<SqliteException>()),
      );

      // Negative test: referencing nonexistent locationId MUST fail
      await expectLater(
        () => repo.saveClothingItem(
          const ClothingItem(
            id: 'item-orphan-loc',
            name: 'Invalid Location Item',
            locationId: 'does-not-exist',
          ),
        ),
        throwsA(isA<SqliteException>()),
      );

      // Negative test: referencing nonexistent clothing item in local_media_metadata MUST fail
      await expectLater(
        () => db.into(db.localMediaMetadata).insert(
              LocalMediaMetadataCompanion.insert(
                id: 'media-orphan-1',
                itemId: const Value('missing-item-id'),
                localPath: '/private/orphan.jpg',
                mimeType: 'image/jpeg',
                byteSize: 1024,
                checksumSha256: 'a' * 64,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });
  });
}
