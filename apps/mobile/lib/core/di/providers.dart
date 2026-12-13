import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/data/auth_api_client.dart';
import '../../features/auth/data/auth_repository_impl.dart';
import '../../features/auth/data/flutter_secure_session_storage.dart';
import '../../features/auth/data/google_sign_in_adapter.dart';
import '../../features/auth/domain/auth_models.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/domain/google_sign_in_gateway.dart';
import '../../features/auth/domain/secure_session_storage.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/database/app_database.dart';
import '../../features/database/database_connection.dart';
import '../../features/media/data/cloud_storage_client.dart';
import '../../features/media/data/image_picker_adapter.dart';
import '../../features/media/data/image_processing_pipeline.dart';
import '../../features/media/data/local_media_directory_service.dart';
import '../../features/media/domain/image_picker_gateway.dart';
import '../../features/sync/data/drift_sync_outbox_store.dart';
import '../../features/sync/data/sync_manager_impl.dart';
import '../../features/sync/domain/sync_manager.dart';
import '../../features/sync/domain/sync_models.dart';
import '../../features/sync/domain/sync_transport.dart';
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

final wardrobeItemsProvider = FutureProvider<List<ClothingItem>>((ref) {
  return ref.watch(wardrobeRepositoryProvider).listClothingItems();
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

final syncOutboxStoreProvider = Provider<DriftSyncOutboxStore>((ref) {
  return DriftSyncOutboxStore(ref.watch(appDatabaseProvider));
});

final syncTransportProvider = Provider<SyncTransport>((ref) {
  return const NoopSyncTransport();
});

final syncManagerProvider = Provider<SyncManager>((ref) {
  final manager = SyncManagerImpl(
    store: ref.watch(syncOutboxStoreProvider),
    transport: ref.watch(syncTransportProvider),
    connectivity: ref.watch(connectivityServiceProvider),
    deviceId: 'local-device',
  );
  ref.onDispose(manager.dispose);
  return manager;
});

final syncStatusProvider = FutureProvider<SyncStatusSnapshot>((ref) {
  return ref.watch(syncManagerProvider).getStatus();
});
