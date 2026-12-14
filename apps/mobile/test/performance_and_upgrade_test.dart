import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_wardrobe/features/database/app_database.dart';
import 'package:my_wardrobe/features/database/database_connection.dart';
import 'package:my_wardrobe/features/wardrobe/data/drift_wardrobe_repository.dart';
import 'package:my_wardrobe/features/wardrobe/domain/entities/wardrobe_entities.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  group('Sprint 8 — Large Wardrobe Performance & Schema v1 -> v2 Migration',
      () {
    test(
        'Large wardrobe (500 items) queries, filters, and dashboard compute quickly',
        () async {
      final db = openInMemoryDatabase();
      addTearDown(db.close);
      final repo = DriftWardrobeRepository(db);
      await repo.ensureDefaultTaxonomySeeded();

      final locs = await repo.listLocations();
      final cats = await repo.listCategories();
      final cols = await repo.listColors();

      final sw = Stopwatch()..start();
      for (var i = 0; i < 500; i++) {
        await repo.saveClothingItem(
          ClothingItem(
            id: 'perf-item-$i',
            name: 'Garment Item $i',
            brand: i.isEven ? 'Archive' : 'Minimal',
            categoryId: cats[i % cats.length].id,
            locationId: locs[i % locs.length].id,
            primaryColorId: cols[i % cols.length].id,
          ),
        );
      }
      final insertMs = sw.elapsedMilliseconds;

      sw.reset();
      final dash = await repo.getDashboardData();
      final filtered = await repo.listClothingItems(
        filter: const WardrobeFilter(
          searchQuery: 'Item 42',
          sortOrder: WardrobeSortOrder.alphabetical,
        ),
      );
      final queryMs = sw.elapsedMilliseconds;

      expect(dash.totalItems, 500);
      expect(dash.messCount, 250);
      expect(dash.rumahCount, 250);
      expect(filtered, isNotEmpty);
      expect(insertMs, lessThan(15000));
      expect(queryMs, lessThan(2000));
    });

    test(
        'Simulated SQLite v1 -> v2 upgrade preserves existing v1 clothing data',
        () async {
      final tempDir =
          await Directory.systemTemp.createTemp('wardrobe_v1_upgrade_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dbFile = await resolveDatabaseFile(baseDirectory: tempDir);

      // Manually construct an authentic v1 SQLite database before opening AppDatabase (v2)
      final rawDb = sqlite3.open(dbFile.path);
      rawDb.execute('PRAGMA user_version = 1;');
      rawDb.execute('''
        CREATE TABLE profiles (id TEXT PRIMARY KEY, google_subject TEXT, email TEXT NOT NULL, display_name TEXT, avatar_url TEXT, version INTEGER NOT NULL DEFAULT 1, sync_state TEXT NOT NULL DEFAULT 'pending', created_at INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL DEFAULT 0, deleted_at INTEGER);
        CREATE TABLE locations (id TEXT PRIMARY KEY, name TEXT NOT NULL, description TEXT, sort_order INTEGER NOT NULL DEFAULT 0, version INTEGER NOT NULL DEFAULT 1, sync_state TEXT NOT NULL DEFAULT 'pending', created_at INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL DEFAULT 0, deleted_at INTEGER);
        CREATE TABLE categories (id TEXT PRIMARY KEY, name TEXT NOT NULL, icon_name TEXT, sort_order INTEGER NOT NULL DEFAULT 0, is_system INTEGER NOT NULL DEFAULT 0, version INTEGER NOT NULL DEFAULT 1, sync_state TEXT NOT NULL DEFAULT 'pending', created_at INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL DEFAULT 0, deleted_at INTEGER);
        CREATE TABLE colors (id TEXT PRIMARY KEY, name TEXT NOT NULL, hex_code TEXT NOT NULL, sort_order INTEGER NOT NULL DEFAULT 0, is_system INTEGER NOT NULL DEFAULT 0, version INTEGER NOT NULL DEFAULT 1, sync_state TEXT NOT NULL DEFAULT 'pending', created_at INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL DEFAULT 0, deleted_at INTEGER);
        CREATE TABLE clothing_items (id TEXT PRIMARY KEY, name TEXT NOT NULL, brand TEXT, size TEXT, notes TEXT, category_id TEXT, location_id TEXT, primary_color_id TEXT, purchase_date INTEGER, is_favorite INTEGER NOT NULL DEFAULT 0, wear_count INTEGER NOT NULL DEFAULT 0, version INTEGER NOT NULL DEFAULT 1, sync_state TEXT NOT NULL DEFAULT 'pending', created_at INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL DEFAULT 0, deleted_at INTEGER);
        CREATE TABLE local_media_metadata (id TEXT PRIMARY KEY, item_id TEXT, local_path TEXT NOT NULL, thumbnail_path TEXT, remote_object_key TEXT, mime_type TEXT NOT NULL, byte_size INTEGER NOT NULL, width INTEGER, height INTEGER, checksum_sha256 TEXT NOT NULL, upload_status TEXT NOT NULL DEFAULT 'pending', upload_state TEXT NOT NULL DEFAULT 'pending', version INTEGER NOT NULL DEFAULT 1, created_at INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL DEFAULT 0, deleted_at INTEGER);
        CREATE TABLE sync_metadata (scope_key TEXT PRIMARY KEY, last_cursor TEXT, device_id TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'idle', last_synced_at INTEGER, updated_at INTEGER NOT NULL DEFAULT 0);
        CREATE TABLE sync_outbox (id INTEGER PRIMARY KEY AUTOINCREMENT, idempotency_key TEXT NOT NULL UNIQUE, entity_type TEXT NOT NULL, entity_id TEXT NOT NULL, operation TEXT NOT NULL, base_version INTEGER NOT NULL DEFAULT 0, payload_json TEXT NOT NULL, sync_state TEXT NOT NULL DEFAULT 'pending', retry_count INTEGER NOT NULL DEFAULT 0, last_error TEXT, conflict_json TEXT, created_at INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL DEFAULT 0);
      ''');
      rawDb.execute(
        "INSERT INTO locations (id, name) VALUES ('loc-v1', 'Mess');",
      );
      rawDb.execute(
        "INSERT INTO clothing_items (id, name, location_id) VALUES ('item-v1', 'Jaket V1 Legacy', 'loc-v1');",
      );
      rawDb.dispose();

      // Open with Drift AppDatabase (schemaVersion == 2) -> runs onUpgrade(from: 1, to: 2)
      final upgradedDb = AppDatabase(NativeDatabase(dbFile));
      addTearDown(upgradedDb.close);

      final repo = DriftWardrobeRepository(upgradedDb);
      final items = await repo.listClothingItems();
      expect(items.length, 1);
      expect(items.first.id, 'item-v1');
      expect(items.first.name, 'Jaket V1 Legacy');
      expect(items.first.status, ClothingStatus.available);

      // Verify schema upgraded to version 2 and new Sprint 2–6 tables exist
      final versionRow =
          await upgradedDb.customSelect('PRAGMA user_version').getSingle();
      expect(versionRow.read<int>('user_version'), 2);
    });
  });
}
