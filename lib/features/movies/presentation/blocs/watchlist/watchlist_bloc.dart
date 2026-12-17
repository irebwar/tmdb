import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tmdb/core/error/exceptions.dart';
import '../../../domain/usecases/add_to_watchlist.dart';
import '../../../domain/usecases/get_watchlist_movies.dart';
import '../../../domain/usecases/remove_from_watchlist.dart';
import 'watchlist_event.dart';
import 'watchlist_state.dart';

class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  final GetWatchlistMovies getWatchlistMovies;
  final AddToWatchlist addToWatchlist;
  final RemoveFromWatchlist removeFromWatchlist;

  WatchlistBloc({
    required this.getWatchlistMovies,
    required this.addToWatchlist,
    required this.removeFromWatchlist,
  }) : super(WatchlistInitial()) {
    on<LoadWatchlist>(_onLoadWatchlist);
    on<AddToWatchlistEvent>(_onAddToWatchlist);
    on<RemoveFromWatchlistEvent>(_onRemoveFromWatchlist);
  }

  Future<void> _onLoadWatchlist(
    LoadWatchlist event,
    Emitter<WatchlistState> emit,
  ) async {
    emit(WatchlistLoading());
    try {
      final movies = await getWatchlistMovies();
      emit(WatchlistLoaded(movies: movies));
    } on AppException catch (e) {
      emit(WatchlistError(message: e.message));
    } catch (e) {
      emit(WatchlistError(message: 'Failed to access offline watchlist: $e'));
    }
  }

  Future<void> _onAddToWatchlist(
    AddToWatchlistEvent event,
    Emitter<WatchlistState> emit,
  ) async {
    try {
      await addToWatchlist(event.movie);
      final movies = await getWatchlistMovies();
      emit(WatchlistLoaded(movies: movies));
    } on AppException catch (e) {
      emit(WatchlistError(message: e.message));
    } catch (e) {
      emit(WatchlistError(message: 'Failed to add to watchlist: $e'));
    }
  }

  Future<void> _onRemoveFromWatchlist(
    RemoveFromWatchlistEvent event,
    Emitter<WatchlistState> emit,
  ) async {
    try {
      await removeFromWatchlist(event.movieId);
      final movies = await getWatchlistMovies();
      emit(WatchlistLoaded(movies: movies));
    } on AppException catch (e) {
      emit(WatchlistError(message: e.message));
    } catch (e) {
      emit(WatchlistError(message: 'Failed to remove from watchlist: $e'));
    }
  }
}
