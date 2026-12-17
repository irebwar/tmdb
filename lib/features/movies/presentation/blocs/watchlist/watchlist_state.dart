import 'package:equatable/equatable.dart';
import '../../../domain/entities/movie.dart';

abstract class WatchlistState extends Equatable {
  const WatchlistState();

  @override
  List<Object?> get props => [];
}

class WatchlistInitial extends WatchlistState {}

class WatchlistLoading extends WatchlistState {}

class WatchlistLoaded extends WatchlistState {
  final List<Movie> movies;

  const WatchlistLoaded({required this.movies});

  bool contains(int movieId) {
    return movies.any((m) => m.id == movieId);
  }

  @override
  List<Object?> get props => [movies];
}

class WatchlistError extends WatchlistState {
  final String message;

  const WatchlistError({required this.message});

  @override
  List<Object?> get props => [message];
}
