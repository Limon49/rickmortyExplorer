import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';

import '../../data/data_sources/local_data_source.dart';
import '../../data/data_sources/remote_data_source.dart';
import '../../data/repositories/character_repository_impl.dart';
import '../../domain/repositories/character_repository.dart';
import '../../presentation/bloc/character_list_bloc.dart';
import '../../presentation/bloc/character_detail_bloc.dart';
import '../../presentation/cubit/edit_cubit.dart';
import '../../presentation/cubit/favorites_cubit.dart';

final sl = GetIt.instance;

Future<void> setupDependencies() async {
  // Dio
  sl.registerLazySingleton(() => Dio(BaseOptions(
    baseUrl: 'https://rickandmortyapi.com/api',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  )));

  // Hive boxes - register as singletons after opening
  final charactersCacheBox = await Hive.openBox('characters_cache');
  final localEditsBox = await Hive.openBox('local_edits');
  final favoritesBox = await Hive.openBox('favorites');

  sl.registerSingleton<Box>(charactersCacheBox, instanceName: 'characters_cache');
  sl.registerSingleton<Box>(localEditsBox, instanceName: 'local_edits');
  sl.registerSingleton<Box>(favoritesBox, instanceName: 'favorites');

  // Data sources
  sl.registerLazySingleton<RemoteDataSource>(() => RemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<LocalDataSource>(() => LocalDataSourceImpl(
    charactersCacheBox: sl(instanceName: 'characters_cache'),
    localEditsBox: sl(instanceName: 'local_edits'),
    favoritesBox: sl(instanceName: 'favorites'),
  ));

  // Repository
  sl.registerLazySingleton<CharacterRepository>(() => CharacterRepositoryImpl(
    remoteDataSource: sl(),
    localDataSource: sl(),
  ));

  // BLoCs and Cubits
  sl.registerFactory(() => CharacterListBloc(sl()));
  sl.registerFactory(() => CharacterDetailBloc(sl()));
  sl.registerFactory(() => FavoritesCubit(sl()));
  sl.registerFactory(() => EditCubit(sl()));
}
