import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/account/data/drift_account_repository.dart';
import '../../features/ai/data/mobile_ai_stylist_service.dart';
import '../../features/auth/data/auth_api_client.dart';
import '../../features/auth/data/auth_repository_impl.dart';
import '../../features/auth/data/flutter_secure_session_storage.dart';
import '../../features/auth/data/google_sign_in_adapter.dart';
import '../../features/auth/domain/auth_models.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/domain/google_sign_in_gateway.dart';
import '../../features/auth/domain/secure_session_storage.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/avatar/data/drift_avatar_repository.dart';
import '../../features/database/app_database.dart';
import '../../features/database/database_connection.dart';
import '../../features/media/data/cloud_media_upload_worker.dart';
import '../../features/media/data/cloud_storage_client.dart';
import '../../features/media/data/image_picker_adapter.dart';
import '../../features/media/data/image_processing_pipeline.dart';
import '../../features/media/data/local_media_directory_service.dart';
import '../../features/media/domain/image_picker_gateway.dart';
import '../../features/outfits/data/drift_outfit_repository.dart';
import '../../features/packing/data/drift_packing_repository.dart';
import '../../features/sync/data/drift_sync_outbox_store.dart';
import '../../features/sync/data/drift_sync_pull_applier.dart';
import '../../features/sync/data/http_sync_transport.dart';
import '../../features/sync/data/sync_manager_impl.dart';
import '../../features/sync/domain/sync_manager.dart';
import '../../features/sync/domain/sync_models.dart';
import '../../features/sync/domain/sync_transport.dart';
import '../../features/updater/data/android_apk_installer_channel.dart';
import '../../features/updater/data/app_update_service.dart';
import '../../features/updater/domain/app_update_models.dart';
import '../../features/updater/presentation/app_update_controller.dart';
import '../../features/wardrobe/data/drift_wardrobe_repository.dart';
import '../../features/wardrobe/domain/entities/wardrobe_entities.dart';
import '../../features/wardrobe/domain/repositories/wardrobe_repository.dart';
import '../config/app_environment.dart';
import '../network/connectivity_service.dart';

final appEnvironmentProvider = Provider<AppEnvironmentConfig>((ref) {
  return AppEnvironmentConfig.fromDefines();
});

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase(openPersistentDatabase());
  ref.onDispose(db.close);
  return db;
});

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityPlusService();
});

final secureSessionStorageProvider = Provider<SecureSessionStorage>((ref) {
  return FlutterSecureSessionStorage();
});

final googleSignInGatewayProvider = Provider<GoogleSignInGateway>((ref) {
  final env = ref.watch(appEnvironmentProvider);
  return GoogleSignInAdapter(
    serverClientId: env.googleServerClientId,
    iosClientId: env.googleIosClientId,
  );
});

final authApiClientProvider = Provider<AuthApiClient>((ref) {
  final env = ref.watch(appEnvironmentProvider);
  return HttpAuthApiClient(baseUrl: env.apiBaseUrl);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    googleGateway: ref.watch(googleSignInGatewayProvider),
    apiClient: ref.watch(authApiClientProvider),
    secureStorage: ref.watch(secureSessionStorageProvider),
  );
});

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref.watch(authRepositoryProvider));
});

final wardrobeRepositoryProvider = Provider<WardrobeRepository>((ref) {
  return DriftWardrobeRepository(ref.watch(appDatabaseProvider));
});

final wardrobeFilterProvider = StateProvider<WardrobeFilter>((ref) {
  return const WardrobeFilter();
});

final wardrobeRefreshTickProvider = StateProvider<int>((ref) => 0);

final wardrobeDashboardProvider =
    FutureProvider<WardrobeDashboardData>((ref) async {
  ref.watch(wardrobeRefreshTickProvider);
  final repo = ref.watch(wardrobeRepositoryProvider);
  await repo.ensureDefaultTaxonomySeeded();
  return repo.getDashboardData();
});

final wardrobeLocationsProvider =
    FutureProvider<List<WardrobeLocation>>((ref) async {
  ref.watch(wardrobeRefreshTickProvider);
  final repo = ref.watch(wardrobeRepositoryProvider);
  await repo.ensureDefaultTaxonomySeeded();
  return repo.listLocations();
});

final wardrobeCategoriesProvider =
    FutureProvider<List<WardrobeCategory>>((ref) async {
  ref.watch(wardrobeRefreshTickProvider);
  final repo = ref.watch(wardrobeRepositoryProvider);
  await repo.ensureDefaultTaxonomySeeded();
  return repo.listCategories();
});

final wardrobeColorsProvider = FutureProvider<List<WardrobeColor>>((ref) async {
  ref.watch(wardrobeRefreshTickProvider);
  final repo = ref.watch(wardrobeRepositoryProvider);
  await repo.ensureDefaultTaxonomySeeded();
  return repo.listColors();
});

final wardrobeItemsProvider = FutureProvider<List<ClothingItem>>((ref) async {
  ref.watch(wardrobeRefreshTickProvider);
  final filter = ref.watch(wardrobeFilterProvider);
  final repo = ref.watch(wardrobeRepositoryProvider);
  await repo.ensureDefaultTaxonomySeeded();
  return repo.listClothingItems(filter: filter);
});

final imagePickerGatewayProvider = Provider<ImagePickerGateway>((ref) {
  return ImagePickerAdapter();
});

final imageProcessingPipelineProvider =
    Provider<ImageProcessingPipeline>((ref) {
  return ImageProcessingPipeline();
});

final localMediaManagerProvider = Provider<LocalMediaManager>((ref) {
  return LocalMediaDirectoryService(
    database: ref.watch(appDatabaseProvider),
    pickerGateway: ref.watch(imagePickerGatewayProvider),
    pipeline: ref.watch(imageProcessingPipelineProvider),
  );
});

final cloudStorageClientProvider = Provider<CloudObjectStorageClient>((ref) {
  final env = ref.watch(appEnvironmentProvider);
  return HttpCloudObjectStorageClient(apiBaseUrl: env.apiBaseUrl);
});

final outfitRepositoryProvider = Provider<DriftOutfitRepository>((ref) {
  return DriftOutfitRepository(ref.watch(appDatabaseProvider));
});

final outfitsProvider = FutureProvider<List<OutfitEntity>>((ref) {
  ref.watch(wardrobeRefreshTickProvider);
  return ref.watch(outfitRepositoryProvider).listOutfits();
});

final outfitCalendarProvider = FutureProvider<List<OutfitWearLogEntity>>((ref) {
  ref.watch(wardrobeRefreshTickProvider);
  return ref.watch(outfitRepositoryProvider).listWearCalendar();
});

final aiStylistServiceProvider = Provider<MobileAiStylistService>((ref) {
  final env = ref.watch(appEnvironmentProvider);
  final storage = ref.watch(secureSessionStorageProvider);
  return MobileAiStylistService(
    db: ref.watch(appDatabaseProvider),
    wardrobeRepository: ref.watch(wardrobeRepositoryProvider),
    connectivity: ref.watch(connectivityServiceProvider),
    apiBaseUrl: env.apiBaseUrl,
    accessTokenProvider: () async => (await storage.readSession())?.accessToken,
  );
});

final aiChatMessagesProvider = FutureProvider<List<AiChatEntry>>((ref) {
  ref.watch(wardrobeRefreshTickProvider);
  return ref.watch(aiStylistServiceProvider).listChatMessages();
});

final avatarRepositoryProvider = Provider<DriftAvatarRepository>((ref) {
  return DriftAvatarRepository(ref.watch(appDatabaseProvider));
});

final avatarProfileProvider = FutureProvider<AvatarProfileEntity>((ref) {
  ref.watch(wardrobeRefreshTickProvider);
  return ref.watch(avatarRepositoryProvider).getProfile();
});

final packingRepositoryProvider = Provider<DriftPackingRepository>((ref) {
  return DriftPackingRepository(ref.watch(appDatabaseProvider));
});

final packingListsProvider = FutureProvider<List<PackingListEntity>>((ref) {
  ref.watch(wardrobeRefreshTickProvider);
  return ref.watch(packingRepositoryProvider).listPackingLists();
});

final clothingMovementsProvider =
    FutureProvider<List<ClothingMovementEntity>>((ref) {
  ref.watch(wardrobeRefreshTickProvider);
  return ref.watch(packingRepositoryProvider).listMovements();
});

final accountRepositoryProvider = Provider<DriftAccountRepository>((ref) {
  return DriftAccountRepository(
    db: ref.watch(appDatabaseProvider),
    secureStorage: ref.watch(secureSessionStorageProvider),
    mediaManager: ref.watch(localMediaManagerProvider),
  );
});

final userPreferencesProvider = FutureProvider<UserPreferencesEntity>((ref) {
  ref.watch(wardrobeRefreshTickProvider);
  return ref.watch(accountRepositoryProvider).getPreferences();
});

final localProfileProvider = FutureProvider<LocalProfileEntity?>((ref) {
  ref.watch(wardrobeRefreshTickProvider);
  return ref.watch(accountRepositoryProvider).getLocalProfile();
});

final syncOutboxStoreProvider = Provider<DriftSyncOutboxStore>((ref) {
  return DriftSyncOutboxStore(ref.watch(appDatabaseProvider));
});

final syncPullApplierProvider = Provider<DriftSyncPullApplier>((ref) {
  return DriftSyncPullApplier(ref.watch(appDatabaseProvider));
});

final cloudMediaUploadWorkerProvider = Provider<CloudMediaUploadWorker>((ref) {
  final storage = ref.watch(secureSessionStorageProvider);
  return CloudMediaUploadWorker(
    db: ref.watch(appDatabaseProvider),
    storageClient: ref.watch(cloudStorageClientProvider),
    connectivity: ref.watch(connectivityServiceProvider),
    accessTokenProvider: () async => (await storage.readSession())?.accessToken,
  );
});

final syncTransportProvider = Provider<SyncTransport>((ref) {
  final env = ref.watch(appEnvironmentProvider);
  final storage = ref.watch(secureSessionStorageProvider);
  return HttpSyncTransport(
    apiBaseUrl: env.apiBaseUrl,
    accessTokenProvider: () async => (await storage.readSession())?.accessToken,
  );
});

final syncManagerProvider = Provider<SyncManager>((ref) {
  final applier = ref.watch(syncPullApplierProvider);
  final mediaWorker = ref.watch(cloudMediaUploadWorkerProvider);
  final manager = SyncManagerImpl(
    store: ref.watch(syncOutboxStoreProvider),
    transport: ref.watch(syncTransportProvider),
    connectivity: ref.watch(connectivityServiceProvider),
    deviceId: 'local-device',
    onPullChanges: (changes) async {
      await applier.applyChanges(changes);
    },
    onAfterSync: () async {
      await mediaWorker.uploadPendingMedia();
    },
  );
  ref.onDispose(manager.dispose);
  return manager;
});

final syncStatusProvider = FutureProvider<SyncStatusSnapshot>((ref) {
  ref.watch(wardrobeRefreshTickProvider);
  return ref.watch(syncManagerProvider).getStatus();
});

final appUpdaterPlatformGatewayProvider =
    Provider<AppUpdaterPlatformGateway>((ref) {
  return MethodChannelAppUpdaterGateway();
});

final appUpdateServiceProvider = Provider<AppUpdateService>((ref) {
  final env = ref.watch(appEnvironmentProvider);
  return AppUpdateService(
    platformGateway: ref.watch(appUpdaterPlatformGatewayProvider),
    githubReleasesRepo: env.githubReleasesRepo,
  );
});

final appUpdateControllerProvider =
    StateNotifierProvider<AppUpdateController, AppUpdateState>((ref) {
  final env = ref.watch(appEnvironmentProvider);
  return AppUpdateController(
    service: ref.watch(appUpdateServiceProvider),
    connectivity: ref.watch(connectivityServiceProvider),
    enabled: env.enableInAppUpdater,
  );
});
