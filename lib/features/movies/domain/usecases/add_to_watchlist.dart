import '../entities/movie.dart';
import '../repositories/movie_repository.dart';

class AddToWatchlist {
  final MovieRepository repository;

  AddToWatchlist(this.repository);

  Future<void> call(Movie movie) async {
    return await repository.addToWatchlist(movie);
  }
}
