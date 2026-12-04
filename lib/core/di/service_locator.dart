import 'package:api_pocket/core/network/http_client.dart';
import 'package:api_pocket/core/storage/hive_service.dart';
import 'package:api_pocket/core/storage/secure_storage_service.dart';
import 'package:api_pocket/core/theme/theme_cubit.dart';
import 'package:api_pocket/core/utils/app_logger.dart';
import 'package:api_pocket/data/datasources/http_datasource.dart';
import 'package:api_pocket/data/datasources/local_history_datasource.dart';
import 'package:api_pocket/data/repositories/api_repository.dart';
import 'package:api_pocket/data/repositories/history_repository.dart';
import 'package:api_pocket/data/repositories/settings_repository.dart';
import 'package:api_pocket/features/history/viewmodel/history_cubit.dart';
import 'package:api_pocket/features/home/viewmodel/home_cubit.dart';
import 'package:api_pocket/features/request_builder/viewmodel/request_builder_cubit.dart';
import 'package:api_pocket/features/response_viewer/viewmodel/response_viewer_cubit.dart';
import 'package:api_pocket/features/settings/viewmodel/api_tokens_cubit.dart';
import 'package:api_pocket/features/settings/viewmodel/settings_cubit.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

/// Global service locator instance.
final GetIt sl = GetIt.instance;

/// Registers core services, datasources, repositories, and ViewModels.
Future<void> initDependencies() async {
  sl
    // Utilities & logging
    ..registerLazySingleton<AppLogger>(AppLogger.new)
    ..registerLazySingleton<Uuid>(Uuid.new)
    // Storage services
    ..registerLazySingleton<FlutterSecureStorage>(
      () => const FlutterSecureStorage(aOptions: AndroidOptions()),
    )
    ..registerLazySingleton<SecureStorageService>(
      () => SecureStorageService(sl<FlutterSecureStorage>()),
    )
    ..registerLazySingleton<HiveService>(HiveService.new)
    // HTTP client
    ..registerLazySingleton<http.Client>(http.Client.new)
    ..registerLazySingleton<AppHttpClient>(
      () => AppHttpClient(sl<http.Client>(), sl<AppLogger>()),
    )
    // DataSources
    ..registerLazySingleton<LocalHistoryDataSource>(
      () => LocalHistoryDataSource(sl<HiveService>()),
    )
    ..registerLazySingleton<HttpDataSource>(
      () => HttpDataSource(sl<AppHttpClient>()),
    )
    // Repositories
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepository(
        hiveService: sl<HiveService>(),
        secureStorageService: sl<SecureStorageService>(),
      ),
    )
    ..registerLazySingleton<HistoryRepository>(
      () => HistoryRepository(
        localDataSource: sl<LocalHistoryDataSource>(),
        settingsRepository: sl<SettingsRepository>(),
        uuid: sl<Uuid>(),
      ),
    )
    ..registerLazySingleton<ApiRepository>(
      () => ApiRepository(
        httpDataSource: sl<HttpDataSource>(),
        secureStorageService: sl<SecureStorageService>(),
      ),
    )
    // ViewModels
    ..registerFactory<ThemeCubit>(() => ThemeCubit(sl<HiveService>()))
    ..registerFactory<HomeCubit>(
      () => HomeCubit(historyRepository: sl<HistoryRepository>()),
    )
    ..registerFactory<HistoryCubit>(
      () => HistoryCubit(historyRepository: sl<HistoryRepository>()),
    )
    ..registerFactory<RequestBuilderCubit>(
      () => RequestBuilderCubit(
        settingsRepository: sl<SettingsRepository>(),
        uuid: sl<Uuid>(),
      ),
    )
    ..registerFactory<ResponseViewerCubit>(
      () => ResponseViewerCubit(
        apiRepository: sl<ApiRepository>(),
        settingsRepository: sl<SettingsRepository>(),
        historyRepository: sl<HistoryRepository>(),
      ),
    )
    ..registerFactory<SettingsCubit>(
      () => SettingsCubit(
        settingsRepository: sl<SettingsRepository>(),
        historyRepository: sl<HistoryRepository>(),
      ),
    )
    ..registerFactory<ApiTokensCubit>(
      () => ApiTokensCubit(settingsRepository: sl<SettingsRepository>()),
    );
}
