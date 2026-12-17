import 'package:equatable/equatable.dart';

abstract class TrendingEvent extends Equatable {
  const TrendingEvent();

  @override
  List<Object?> get props => [];
}

class FetchTrendingMovies extends TrendingEvent {
  final bool isRefresh;

  const FetchTrendingMovies({this.isRefresh = false});

  @override
  List<Object?> get props => [isRefresh];
}
