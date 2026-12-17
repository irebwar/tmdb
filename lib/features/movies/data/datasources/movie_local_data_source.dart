import '../../../../core/database/database_helper.dart';
import '../models/movie_model.dart';

abstract class MovieLocalDataSource {
  Future<List<MovieModel>> getWatchlistMovies();
  Future<void> addToWatchlist(MovieModel movie);
  Future<void> removeFromWatchlist(int movieId);
  Future<bool> isMovieInWatchlist(int movieId);
}

class MovieLocalDataSourceImpl implements MovieLocalDataSource {
  final DatabaseHelper databaseHelper;

  MovieLocalDataSourceImpl({required this.databaseHelper});

  @override
  Future<List<MovieModel>> getWatchlistMovies() async {
    final rows = await databaseHelper.getWatchlistMovies();
    return rows.map((row) => MovieModel.fromMap(row)).toList();
  }

  @override
  Future<void> addToWatchlist(MovieModel movie) async {
    await databaseHelper.insertWatchlistMovie(movie.toMap());
  }

  @override
  Future<void> removeFromWatchlist(int movieId) async {
    await databaseHelper.deleteWatchlistMovie(movieId);
  }

  @override
  Future<bool> isMovieInWatchlist(int movieId) async {
    return await databaseHelper.isMovieInWatchlist(movieId);
  }
}
