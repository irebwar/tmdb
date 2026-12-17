import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tmdb/core/error/exceptions.dart';
import '../../../domain/usecases/add_to_watchlist.dart';
import '../../../domain/usecases/get_movie_detail.dart';
import '../../../domain/usecases/is_movie_in_watchlist.dart';
import '../../../domain/usecases/remove_from_watchlist.dart';
import 'detail_event.dart';
import 'detail_state.dart';

class DetailBloc extends Bloc<DetailEvent, DetailState> {
  final GetMovieDetail getMovieDetail;
  final IsMovieInWatchlist isMovieInWatchlist;
  final AddToWatchlist addToWatchlist;
  final RemoveFromWatchlist removeFromWatchlist;

  DetailBloc({
    required this.getMovieDetail,
    required this.isMovieInWatchlist,
    required this.addToWatchlist,
    required this.removeFromWatchlist,
  }) : super(DetailInitial()) {
    on<FetchMovieDetailEvent>(_onFetchMovieDetail);
    on<ToggleWatchlistStatusEvent>(_onToggleWatchlistStatus);
  }

  Future<void> _onFetchMovieDetail(
    FetchMovieDetailEvent event,
    Emitter<DetailState> emit,
  ) async {
    emit(DetailLoading());
    try {
      final detail = await getMovieDetail(event.movieId);
      final isSaved = await isMovieInWatchlist(event.movieId);
      emit(DetailLoaded(movieDetail: detail, isWatchlisted: isSaved));
    } on AppException catch (e) {
      emit(DetailError(message: e.message));
    } catch (e) {
      emit(DetailError(message: 'Failed to load movie details: $e'));
    }
  }

  Future<void> _onToggleWatchlistStatus(
    ToggleWatchlistStatusEvent event,
    Emitter<DetailState> emit,
  ) async {
    if (state is DetailLoaded) {
      final currentState = state as DetailLoaded;
      final currentStatus = currentState.isWatchlisted;

      try {
        if (currentStatus) {
          await removeFromWatchlist(event.movie.id);
          emit(currentState.copyWith(isWatchlisted: false));
        } else {
          await addToWatchlist(event.movie);
          emit(currentState.copyWith(isWatchlisted: true));
        }
      } catch (e) {
        // preserve current state without breaking UI
      }
    }
  }
}
