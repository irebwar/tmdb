import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tmdb/features/movies/domain/entities/movie.dart';
import 'package:tmdb/features/movies/domain/usecases/search_movies.dart';
import 'package:tmdb/features/movies/presentation/blocs/search/search_bloc.dart';
import 'package:tmdb/features/movies/presentation/blocs/search/search_event.dart';
import 'package:tmdb/features/movies/presentation/blocs/search/search_state.dart';

class MockSearchMovies extends Mock implements SearchMovies {}

void main() {
  late SearchBloc searchBloc;
  late MockSearchMovies mockSearchMovies;

  setUp(() {
    mockSearchMovies = MockSearchMovies();
    searchBloc = SearchBloc(searchMovies: mockSearchMovies);
  });

  tearDown(() {
    searchBloc.close();
  });

  const tMovie = Movie(
    id: 101,
    title: 'Interstellar',
    overview: 'Mankind was born on Earth...',
    releaseDate: '2014-11-05',
    voteAverage: 8.6,
    voteCount: 32000,
  );
  final tMovies = [tMovie];

  test('initial state should be SearchInitial', () {
    expect(searchBloc.state, equals(SearchInitial()));
  });

  blocTest<SearchBloc, SearchState>(
    'emits [SearchLoading, SearchLoaded] when search succeeds with results',
    build: () {
      when(
        () => mockSearchMovies('Interstellar', page: 1),
      ).thenAnswer((_) async => tMovies);
      return searchBloc;
    },
    act: (bloc) => bloc.add(const SearchQueryChanged('Interstellar')),
    expect: () => [
      SearchLoading(),
      SearchLoaded(movies: tMovies, query: 'Interstellar'),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'emits [SearchLoading, SearchEmpty] when search returns empty results',
    build: () {
      when(
        () => mockSearchMovies('UnknownNonexistentMovie', page: 1),
      ).thenAnswer((_) async => []);
      return searchBloc;
    },
    act: (bloc) =>
        bloc.add(const SearchQueryChanged('UnknownNonexistentMovie')),
    expect: () => [
      SearchLoading(),
      const SearchEmpty(query: 'UnknownNonexistentMovie'),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'emits [SearchInitial] when query is empty or cleared',
    build: () => searchBloc,
    act: (bloc) => bloc.add(const SearchQueryChanged('   ')),
    expect: () => [SearchInitial()],
  );
}
