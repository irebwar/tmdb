import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/injection_container.dart' as di;
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/movies/presentation/blocs/search/search_bloc.dart';
import 'features/movies/presentation/blocs/trending/trending_bloc.dart';
import 'features/movies/presentation/blocs/watchlist/watchlist_bloc.dart';
import 'features/movies/presentation/blocs/watchlist/watchlist_event.dart';
import 'features/movies/presentation/screens/main_navigation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize all architectural dependencies, SQLite database & SharedPreferences
  await di.initDependencies();

  runApp(const TmdbApp());
}

class TmdbApp extends StatelessWidget {
  const TmdbApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(create: (_) => di.sl<ThemeCubit>()),
        BlocProvider<TrendingBloc>(create: (_) => di.sl<TrendingBloc>()),
        BlocProvider<SearchBloc>(create: (_) => di.sl<SearchBloc>()),
        BlocProvider<WatchlistBloc>(
          create: (_) => di.sl<WatchlistBloc>()..add(LoadWatchlist()),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'TMDB Discover',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            home: const MainNavigationScreen(),
          );
        },
      ),
    );
  }
}
