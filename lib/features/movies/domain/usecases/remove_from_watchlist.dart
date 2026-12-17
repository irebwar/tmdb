import '../repositories/movie_repository.dart';

class RemoveFromWatchlist {
  final MovieRepository repository;

  RemoveFromWatchlist(this.repository);

  Future<void> call(int movieId) async {
    return await repository.removeFromWatchlist(movieId);
  }
}
