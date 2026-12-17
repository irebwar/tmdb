import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tmdb/core/error/exceptions.dart';
import '../../../domain/usecases/get_trending_movies.dart';
import 'trending_event.dart';
import 'trending_state.dart';

class TrendingBloc extends Bloc<TrendingEvent, TrendingState> {
  final GetTrendingMovies getTrendingMovies;

  TrendingBloc({required this.getTrendingMovies}) : super(TrendingInitial()) {
    on<FetchTrendingMovies>(_onFetchTrendingMovies);
  }

  Future<void> _onFetchTrendingMovies(
    FetchTrendingMovies event,
    Emitter<TrendingState> emit,
  ) async {
    if (!event.isRefresh) {
      emit(TrendingLoading());
    }

    try {
      final movies = await getTrendingMovies();
      emit(TrendingLoaded(movies: movies));
    } on AppException catch (e) {
      emit(TrendingError(message: e.message));
    } catch (e) {
      emit(TrendingError(message: 'Failed to fetch trending movies: $e'));
    }
  }
}
