import 'package:equatable/equatable.dart';
import '../../../domain/entities/movie.dart';

abstract class WatchlistEvent extends Equatable {
  const WatchlistEvent();

  @override
  List<Object?> get props => [];
}

class LoadWatchlist extends WatchlistEvent {}

class AddToWatchlistEvent extends WatchlistEvent {
  final Movie movie;

  const AddToWatchlistEvent(this.movie);

  @override
  List<Object?> get props => [movie];
}

class RemoveFromWatchlistEvent extends WatchlistEvent {
  final int movieId;

  const RemoveFromWatchlistEvent(this.movieId);

  @override
  List<Object?> get props => [movieId];
}
