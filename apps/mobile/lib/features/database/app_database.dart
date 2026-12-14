import 'package:drift/drift.dart';

part 'app_database.g.dart';

@DataClassName('ProfileRecord')
class Profiles extends Table {
  @override
  String get tableName => 'profiles';

  TextColumn get id => text()();
  TextColumn get googleSubject => text().nullable()();
  TextColumn get email => text()();
  TextColumn get displayName => text().nullable()();
  TextColumn get avatarUrl => text().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get syncState => text().withDefault(const Constant('pending'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('LocationRecord')
class Locations extends Table {
  @override
  String get tableName => 'locations';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get syncState => text().withDefault(const Constant('pending'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('CategoryRecord')
class Categories extends Table {
  @override
  String get tableName => 'categories';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get iconName => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get syncState => text().withDefault(const Constant('pending'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ColorRecord')
class ColorsTable extends Table {
  @override
  String get tableName => 'colors';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get hexCode => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get syncState => text().withDefault(const Constant('pending'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ClothingItemRecord')
class ClothingItems extends Table {
  @override
  String get tableName => 'clothing_items';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get brand => text().nullable()();
  TextColumn get size => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get locationId => text().nullable()();
  TextColumn get primaryColorId => text().nullable()();
  TextColumn get primaryMediaId => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('available'))();
  DateTimeColumn get purchaseDate => dateTime().nullable()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  IntColumn get wearCount => integer().withDefault(const Constant(0))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get syncState => text().withDefault(const Constant('pending'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => const [
        'FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL',
        'FOREIGN KEY (location_id) REFERENCES locations(id) ON DELETE SET NULL',
        'FOREIGN KEY (primary_color_id) REFERENCES colors(id) ON DELETE SET NULL',
      ];
}

@DataClassName('LocalMediaMetadataRecord')
class LocalMediaMetadata extends Table {
  @override
  String get tableName => 'local_media_metadata';

  TextColumn get id => text()();
  TextColumn get itemId => text().nullable()();
  TextColumn get localPath => text()();
  TextColumn get thumbnailPath => text().nullable()();
  TextColumn get remoteObjectKey => text().nullable()();
  TextColumn get mimeType => text()();
  IntColumn get byteSize => integer()();
  IntColumn get width => integer().nullable()();
  IntColumn get height => integer().nullable()();
  TextColumn get checksumSha256 => text()();
  TextColumn get uploadState => text().withDefault(const Constant('pending'))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isPrimary => boolean().withDefault(const Constant(false))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => const [
        'FOREIGN KEY (item_id) REFERENCES clothing_items(id) ON DELETE SET NULL',
      ];
}

@DataClassName('OutfitRecord')
class Outfits extends Table {
  @override
  String get tableName => 'outfits';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get notes => text().nullable()();
  TextColumn get occasion => text().nullable()();
  TextColumn get referenceMediaId => text().nullable()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  IntColumn get wearCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastWornAt => dateTime().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get syncState => text().withDefault(const Constant('pending'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('OutfitItemRecord')
class OutfitItems extends Table {
  @override
  String get tableName => 'outfit_items';

  TextColumn get id => text()();
  TextColumn get outfitId => text()();
  TextColumn get clothingItemId => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => const [
        'UNIQUE (outfit_id, clothing_item_id)',
        'FOREIGN KEY (outfit_id) REFERENCES outfits(id) ON DELETE CASCADE',
        'FOREIGN KEY (clothing_item_id) REFERENCES clothing_items(id) ON DELETE CASCADE',
      ];
}

@DataClassName('OutfitLogRecord')
class OutfitLogs extends Table {
  @override
  String get tableName => 'outfit_logs';

  TextColumn get id => text()();
  TextColumn get outfitId => text()();
  TextColumn get wornDate => text()();
  TextColumn get notes => text().nullable()();
  TextColumn get weatherSummary => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => const [
        'FOREIGN KEY (outfit_id) REFERENCES outfits(id) ON DELETE CASCADE',
      ];
}

@DataClassName('AiChatMessageRecord')
class AiChatMessages extends Table {
  @override
  String get tableName => 'ai_chat_messages';

  TextColumn get id => text()();
  TextColumn get sessionId => text().withDefault(const Constant('default'))();
  TextColumn get role => text()();
  TextColumn get content => text()();
  TextColumn get recommendedItemIdsJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get source => text().withDefault(const Constant('fallback'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('AvatarProfileRecord')
class AvatarProfiles extends Table {
  @override
  String get tableName => 'avatar_profiles';

  TextColumn get id => text()();
  TextColumn get mode => text().withDefault(const Constant('preset'))();
  TextColumn get presetId =>
      text().withDefault(const Constant('minimal_neutral_01'))();
  TextColumn get modelAssetPath => text()
      .withDefault(const Constant('assets/models/avatar_minimal_v1.glb'))();
  TextColumn get skinToneHex => text().withDefault(const Constant('#D8B49A'))();
  TextColumn get hairStyle =>
      text().withDefault(const Constant('short_clean'))();
  TextColumn get hairColorHex =>
      text().withDefault(const Constant('#1E1D1B'))();
  IntColumn get heightCm => integer().withDefault(const Constant(170))();
  IntColumn get weightKg => integer().withDefault(const Constant(65))();
  TextColumn get photoMediaId => text().nullable()();
  BoolColumn get photoConsentGranted =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get photoConsentAt => dateTime().nullable()();
  IntColumn get retentionDays => integer().withDefault(const Constant(30))();
  BoolColumn get animationEnabled =>
      boolean().withDefault(const Constant(true))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('PackingListRecord')
class PackingLists extends Table {
  @override
  String get tableName => 'packing_lists';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get destination => text().nullable()();
  TextColumn get originLocationId => text().nullable()();
  TextColumn get destinationLocationId => text().nullable()();
  TextColumn get startDate => text().nullable()();
  TextColumn get endDate => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  TextColumn get notes => text().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get syncState => text().withDefault(const Constant('pending'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => const [
        'FOREIGN KEY (origin_location_id) REFERENCES locations(id) ON DELETE SET NULL',
        'FOREIGN KEY (destination_location_id) REFERENCES locations(id) ON DELETE SET NULL',
      ];
}

@DataClassName('PackingItemRecord')
class PackingItems extends Table {
  @override
  String get tableName => 'packing_items';

  TextColumn get id => text()();
  TextColumn get packingListId => text()();
  TextColumn get clothingItemId => text()();
  BoolColumn get isPacked => boolean().withDefault(const Constant(false))();
  DateTimeColumn get packedAt => dateTime().nullable()();
  TextColumn get originalLocationId => text().nullable()();
  DateTimeColumn get returnedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => const [
        'UNIQUE (packing_list_id, clothing_item_id)',
        'FOREIGN KEY (packing_list_id) REFERENCES packing_lists(id) ON DELETE CASCADE',
        'FOREIGN KEY (clothing_item_id) REFERENCES clothing_items(id) ON DELETE CASCADE',
        'FOREIGN KEY (original_location_id) REFERENCES locations(id) ON DELETE SET NULL',
      ];
}

@DataClassName('ClothingMovementRecord')
class ClothingMovements extends Table {
  @override
  String get tableName => 'clothing_movements';

  TextColumn get id => text()();
  TextColumn get clothingItemId => text()();
  TextColumn get fromLocationId => text().nullable()();
  TextColumn get toLocationId => text().nullable()();
  TextColumn get packingListId => text().nullable()();
  TextColumn get reason => text().nullable()();
  DateTimeColumn get movedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => const [
        'FOREIGN KEY (clothing_item_id) REFERENCES clothing_items(id) ON DELETE CASCADE',
        'FOREIGN KEY (from_location_id) REFERENCES locations(id) ON DELETE SET NULL',
        'FOREIGN KEY (to_location_id) REFERENCES locations(id) ON DELETE SET NULL',
        'FOREIGN KEY (packing_list_id) REFERENCES packing_lists(id) ON DELETE SET NULL',
      ];
}

@DataClassName('UserPreferencesRecord')
class UserPreferences extends Table {
  @override
  String get tableName => 'user_preferences';

  TextColumn get key => text()();
  TextColumn get themeMode => text().withDefault(const Constant('dark'))();
  BoolColumn get aiEnabled => boolean().withDefault(const Constant(true))();
  BoolColumn get aiSendPhotoConsent =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get aiWeatherEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get notificationsEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get onboardingCompleted =>
      boolean().withDefault(const Constant(false))();
  TextColumn get privacyPolicyVersion =>
      text().withDefault(const Constant('1.0.0'))();
  TextColumn get tosVersion => text().withDefault(const Constant('1.0.0'))();
  DateTimeColumn get consentUpdatedAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DataClassName('SyncMetadataRecord')
class SyncMetadata extends Table {
  @override
  String get tableName => 'sync_metadata';

  TextColumn get scopeKey => text()();
  TextColumn get lastCursor => text().nullable()();
  TextColumn get deviceId => text()();
  TextColumn get status => text().withDefault(const Constant('idle'))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {scopeKey};
}

@DataClassName('SyncOutboxRecord')
class SyncOutbox extends Table {
  @override
  String get tableName => 'sync_outbox';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get idempotencyKey => text().unique()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get operation => text()();
  IntColumn get baseVersion => integer().withDefault(const Constant(0))();
  TextColumn get payloadJson => text()();
  TextColumn get syncState => text().withDefault(const Constant('pending'))();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  TextColumn get conflictJson => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(
  tables: [
    Profiles,
    Locations,
    Categories,
    ColorsTable,
    ClothingItems,
    LocalMediaMetadata,
    Outfits,
    OutfitItems,
    OutfitLogs,
    AiChatMessages,
    AvatarProfiles,
    PackingLists,
    PackingItems,
    ClothingMovements,
    UserPreferences,
    SyncMetadata,
    SyncOutbox,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  static const int currentSchemaVersion = 2;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.addColumn(clothingItems, clothingItems.primaryMediaId);
            await m.addColumn(clothingItems, clothingItems.status);
            await m.addColumn(localMediaMetadata, localMediaMetadata.sortOrder);
            await m.addColumn(localMediaMetadata, localMediaMetadata.isPrimary);
            await m.createTable(outfits);
            await m.createTable(outfitItems);
            await m.createTable(outfitLogs);
            await m.createTable(aiChatMessages);
            await m.createTable(avatarProfiles);
            await m.createTable(packingLists);
            await m.createTable(packingItems);
            await m.createTable(clothingMovements);
            await m.createTable(userPreferences);
          }
        },
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
