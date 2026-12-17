import 'package:equatable/equatable.dart';
import '../../../domain/entities/movie.dart';

abstract class DetailEvent extends Equatable {
  const DetailEvent();

  @override
  List<Object?> get props => [];
}

class FetchMovieDetailEvent extends DetailEvent {
  final int movieId;

  const FetchMovieDetailEvent(this.movieId);

  @override
  List<Object?> get props => [movieId];
}

class ToggleWatchlistStatusEvent extends DetailEvent {
  final Movie movie;

  const ToggleWatchlistStatusEvent(this.movie);

  @override
  List<Object?> get props => [movie];
}
