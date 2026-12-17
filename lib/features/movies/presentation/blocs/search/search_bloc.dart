import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tmdb/core/error/exceptions.dart';
import '../../../domain/usecases/search_movies.dart';
import 'search_event.dart';
import 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final SearchMovies searchMovies;

  SearchBloc({required this.searchMovies}) : super(SearchInitial()) {
    on<SearchQueryChanged>(_onSearchQueryChanged);
    on<ClearSearch>(_onClearSearch);
  }

  Future<void> _onSearchQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    final query = event.query.trim();
    if (query.isEmpty) {
      emit(SearchInitial());
      return;
    }

    emit(SearchLoading());

    try {
      final movies = await searchMovies(query);
      if (movies.isEmpty) {
        emit(SearchEmpty(query: query));
      } else {
        emit(SearchLoaded(movies: movies, query: query));
      }
    } on AppException catch (e) {
      emit(SearchError(message: e.message));
    } catch (e) {
      emit(SearchError(message: 'Failed to search movies: $e'));
    }
  }

  void _onClearSearch(ClearSearch event, Emitter<SearchState> emit) {
    emit(SearchInitial());
  }
}
