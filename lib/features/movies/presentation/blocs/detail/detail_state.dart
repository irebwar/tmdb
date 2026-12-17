import 'package:equatable/equatable.dart';
import '../../../domain/entities/movie_detail.dart';

abstract class DetailState extends Equatable {
  const DetailState();

  @override
  List<Object?> get props => [];
}

class DetailInitial extends DetailState {}

class DetailLoading extends DetailState {}

class DetailLoaded extends DetailState {
  final MovieDetail movieDetail;
  final bool isWatchlisted;

  const DetailLoaded({required this.movieDetail, required this.isWatchlisted});

  DetailLoaded copyWith({MovieDetail? movieDetail, bool? isWatchlisted}) {
    return DetailLoaded(
      movieDetail: movieDetail ?? this.movieDetail,
      isWatchlisted: isWatchlisted ?? this.isWatchlisted,
    );
  }

  @override
  List<Object?> get props => [movieDetail, isWatchlisted];
}

class DetailError extends DetailState {
  final String message;

  const DetailError({required this.message});

  @override
  List<Object?> get props => [message];
}
