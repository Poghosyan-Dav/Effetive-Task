import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:effective_mobile_task/presentation/appbloc/app_bloc/app_bloc.dart';
import 'package:effective_mobile_task/presentation/page/home/tabs/character/bloc/character_bloc.dart';
import 'package:effective_mobile_task/presentation/page/home/tabs/favorites/bloc/favorites_bloc.dart';
import 'package:effective_mobile_task/presentation/router/app_router.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';



import 'data/datasources/character_local_data_source_impl.dart';
import 'data/datasources/character_remote_data_source_impl.dart';
import 'data/datasources/favorites_local_data_source_impl.dart';
import 'data/datasources/settings_local_data_source_impl.dart';
import 'data/repo/character_repository_impl.dart';
import 'data/repo/favorites_repository_impl.dart';
import 'data/repo/settings_repository_impl.dart';
import 'domain/repo/character_repository.dart';
import 'domain/repo/datasource/character_local_data_source.dart';
import 'domain/repo/datasource/character_remote_data_source.dart';
import 'domain/repo/datasource/favorites_local_data_source.dart';
import 'domain/repo/datasource/settings_local_data_source.dart';
import 'domain/repo/favorites_repository.dart';
import 'domain/repo/settings_repository.dart';
import 'features/connectivity/bloc/connectivity_bloc.dart';

final GetIt sl = GetIt.instance;
void _initRouter() {
  sl.registerSingleton<AppRouter>(AppRouter());
}

Future<void> init() async {
  //! External dependencies
  await _initExternalDependencies();

  //! Data Sources
  _initDataSources();

  //! Repositories
  _initRepositories();

  //! BLoCs
  _initBlocs();

  _initRouter();

}

Future<void> _initExternalDependencies() async {
  // HTTP Client
  sl.registerLazySingleton(() => http.Client());

  // Shared Preferences
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  // Connectivity
  sl.registerLazySingleton(() => Connectivity());
}


void _initDataSources() {
  // Character Remote Data Source
  sl.registerLazySingleton<CharacterRemoteDataSource>(
        () => CharacterRemoteDataSourceImpl(client: sl()),
  );

  // Character Local Data Source
  sl.registerLazySingleton<CharacterLocalDataSource>(
        () => CharacterLocalDataSourceImpl(),
  );

  // Favorites Local Data Source
  sl.registerLazySingleton<FavoritesLocalDataSource>(
        () => FavoritesLocalDataSourceImpl(),
  );

  // Settings Local Data Source
  sl.registerLazySingleton<SettingsLocalDataSource>(
        () => SettingsLocalDataSourceImpl(),
  );
}

void _initRepositories() {
  // Character Repository
  sl.registerLazySingleton<CharacterRepository>(
        () => CharacterRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );

  // Favorites Repository
  sl.registerLazySingleton<FavoritesRepository>(
        () => FavoritesRepositoryImpl(localDataSource: sl()),
  );

  // Settings Repository
  sl.registerLazySingleton<SettingsRepository>(
        () => SettingsRepositoryImpl(localDataSource: sl()),
  );
}

void _initBlocs() {
  // Characters BLoC
  sl.registerFactory(
        () => CharactersBloc(repository: sl()),
  );

  // Favorites BLoC
  sl.registerFactory(
        () => FavoritesBloc(favoritesRepository: sl()),
  );

  // App BLoC
  sl.registerSingleton<AppBloc>(
    AppBloc(sl()),
  );

  sl.registerLazySingleton<ConnectivityBloc>(
        () => ConnectivityBloc(connectivity: sl()),
  );
}

// Helper method для получения BLoC'ов с автоматическим созданием
//T getBloc<T extends BlocBase>() => sl.get<T>();