import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';
import '../network/api_client.dart';
import '../theme/theme_cubit.dart';
import '../../features/movies/data/datasources/movie_local_data_source.dart';
import '../../features/movies/data/datasources/movie_remote_data_source.dart';
import '../../features/movies/data/repositories/movie_repository_impl.dart';
import '../../features/movies/domain/repositories/movie_repository.dart';
import '../../features/movies/domain/usecases/add_to_watchlist.dart';
import '../../features/movies/domain/usecases/get_movie_detail.dart';
import '../../features/movies/domain/usecases/get_trending_movies.dart';
import '../../features/movies/domain/usecases/get_watchlist_movies.dart';
import '../../features/movies/domain/usecases/is_movie_in_watchlist.dart';
import '../../features/movies/domain/usecases/remove_from_watchlist.dart';
import '../../features/movies/domain/usecases/search_movies.dart';
import '../../features/movies/presentation/blocs/detail/detail_bloc.dart';
import '../../features/movies/presentation/blocs/search/search_bloc.dart';
import '../../features/movies/presentation/blocs/trending/trending_bloc.dart';
import '../../features/movies/presentation/blocs/watchlist/watchlist_bloc.dart';

final sl = GetIt.instance;

/// Initializes service locator and registers all dependencies cleanly.
Future<void> initDependencies() async {
  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  // Core
  sl.registerLazySingleton<ApiClient>(() => ApiClient());
  sl.registerLazySingleton<DatabaseHelper>(() => DatabaseHelper());
  sl.registerFactory<ThemeCubit>(() => ThemeCubit(sharedPreferences: sl()));

  // Data Sources
  sl.registerLazySingleton<MovieRemoteDataSource>(
    () => MovieRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<MovieLocalDataSource>(
    () => MovieLocalDataSourceImpl(databaseHelper: sl()),
  );

  // Repository
  sl.registerLazySingleton<MovieRepository>(
    () => MovieRepositoryImpl(remoteDataSource: sl(), localDataSource: sl()),
  );

  // Use Cases
  sl.registerLazySingleton(() => GetTrendingMovies(sl()));
  sl.registerLazySingleton(() => SearchMovies(sl()));
  sl.registerLazySingleton(() => GetMovieDetail(sl()));
  sl.registerLazySingleton(() => GetWatchlistMovies(sl()));
  sl.registerLazySingleton(() => AddToWatchlist(sl()));
  sl.registerLazySingleton(() => RemoveFromWatchlist(sl()));
  sl.registerLazySingleton(() => IsMovieInWatchlist(sl()));

  // Blocs (Factory registrations for new instances when needed)
  sl.registerFactory(() => TrendingBloc(getTrendingMovies: sl()));
  sl.registerFactory(() => SearchBloc(searchMovies: sl()));
  sl.registerFactory(
    () => WatchlistBloc(
      getWatchlistMovies: sl(),
      addToWatchlist: sl(),
      removeFromWatchlist: sl(),
    ),
  );
  sl.registerFactory(
    () => DetailBloc(
      getMovieDetail: sl(),
      isMovieInWatchlist: sl(),
      addToWatchlist: sl(),
      removeFromWatchlist: sl(),
    ),
  );
}
