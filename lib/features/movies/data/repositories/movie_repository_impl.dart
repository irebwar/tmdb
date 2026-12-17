import '../../domain/entities/movie.dart';
import '../../domain/entities/movie_detail.dart';
import '../../domain/repositories/movie_repository.dart';
import '../datasources/movie_local_data_source.dart';
import '../datasources/movie_remote_data_source.dart';
import '../models/movie_model.dart';

class MovieRepositoryImpl implements MovieRepository {
  final MovieRemoteDataSource remoteDataSource;
  final MovieLocalDataSource localDataSource;

  MovieRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<Movie>> getTrendingMovies({int page = 1}) async {
    return await remoteDataSource.getTrendingMovies(page: page);
  }

  @override
  Future<List<Movie>> searchMovies(String query, {int page = 1}) async {
    return await remoteDataSource.searchMovies(query, page: page);
  }

  @override
  Future<MovieDetail> getMovieDetail(int movieId) async {
    return await remoteDataSource.getMovieDetail(movieId);
  }

  @override
  Future<List<Movie>> getWatchlistMovies() async {
    return await localDataSource.getWatchlistMovies();
  }

  @override
  Future<void> addToWatchlist(Movie movie) async {
    final model = MovieModel.fromEntity(movie);
    await localDataSource.addToWatchlist(model);
  }

  @override
  Future<void> removeFromWatchlist(int movieId) async {
    await localDataSource.removeFromWatchlist(movieId);
  }

  @override
  Future<bool> isMovieInWatchlist(int movieId) async {
    return await localDataSource.isMovieInWatchlist(movieId);
  }
}
