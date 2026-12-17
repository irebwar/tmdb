import 'package:equatable/equatable.dart';
import '../../../domain/entities/movie.dart';

abstract class TrendingState extends Equatable {
  const TrendingState();

  @override
  List<Object?> get props => [];
}

class TrendingInitial extends TrendingState {}

class TrendingLoading extends TrendingState {}

class TrendingLoaded extends TrendingState {
  final List<Movie> movies;

  const TrendingLoaded({required this.movies});

  @override
  List<Object?> get props => [movies];
}

class TrendingError extends TrendingState {
  final String message;

  const TrendingError({required this.message});

  @override
  List<Object?> get props => [message];
}
