import '../entities/movie.dart';
import '../entities/movie_detail.dart';

/// Contract defining operations for fetching and managing movies.
abstract class MovieRepository {
  /// Fetches trending movies from TMDB API.
  Future<List<Movie>> getTrendingMovies({int page = 1});

  /// Searches movies matching the query from TMDB API.
  Future<List<Movie>> searchMovies(String query, {int page = 1});

  /// Fetches in-depth details for a single movie.
  Future<MovieDetail> getMovieDetail(int movieId);

  /// Retrieves saved movies from the local SQLite watchlist.
  Future<List<Movie>> getWatchlistMovies();

  /// Adds a movie to the local SQLite watchlist.
  Future<void> addToWatchlist(Movie movie);

  /// Removes a movie from the local SQLite watchlist by ID.
  Future<void> removeFromWatchlist(int movieId);

  /// Checks if a movie is already present in the local SQLite watchlist.
  Future<bool> isMovieInWatchlist(int movieId);
}
