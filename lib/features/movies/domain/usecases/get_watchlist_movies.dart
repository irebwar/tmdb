import '../entities/movie.dart';
import '../repositories/movie_repository.dart';

class GetWatchlistMovies {
  final MovieRepository repository;

  GetWatchlistMovies(this.repository);

  Future<List<Movie>> call() async {
    return await repository.getWatchlistMovies();
  }
}
