import '../repositories/movie_repository.dart';

class IsMovieInWatchlist {
  final MovieRepository repository;

  IsMovieInWatchlist(this.repository);

  Future<bool> call(int movieId) async {
    return await repository.isMovieInWatchlist(movieId);
  }
}
