import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/di/injection.dart';
import 'presentation/cubit/favorites_cubit.dart';
import 'presentation/bloc/character_list_bloc.dart';
import 'routing/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Hive.initFlutter();
  
  await Hive.openBox('characters_cache');
  await Hive.openBox('local_edits');
  await Hive.openBox('favorites');
  
  await setupDependencies();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => sl<FavoritesCubit>(),
        ),
        BlocProvider(
          create: (context) => sl<CharacterListBloc>(),
        ),
      ],
      child: MaterialApp.router(
        title: 'Rick & Morty Explorer',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
          useMaterial3: true,
        ),
        routerConfig: appRouter,
      ),
    );
  }
}
