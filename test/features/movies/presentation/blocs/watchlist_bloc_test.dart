import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tmdb/features/movies/domain/entities/movie.dart';
import 'package:tmdb/features/movies/domain/usecases/add_to_watchlist.dart';
import 'package:tmdb/features/movies/domain/usecases/get_watchlist_movies.dart';
import 'package:tmdb/features/movies/domain/usecases/remove_from_watchlist.dart';
import 'package:tmdb/features/movies/presentation/blocs/watchlist/watchlist_bloc.dart';
import 'package:tmdb/features/movies/presentation/blocs/watchlist/watchlist_event.dart';
import 'package:tmdb/features/movies/presentation/blocs/watchlist/watchlist_state.dart';

class MockGetWatchlistMovies extends Mock implements GetWatchlistMovies {}

class MockAddToWatchlist extends Mock implements AddToWatchlist {}

class MockRemoveFromWatchlist extends Mock implements RemoveFromWatchlist {}

void main() {
  late WatchlistBloc watchlistBloc;
  late MockGetWatchlistMovies mockGetWatchlistMovies;
  late MockAddToWatchlist mockAddToWatchlist;
  late MockRemoveFromWatchlist mockRemoveFromWatchlist;

  setUp(() {
    mockGetWatchlistMovies = MockGetWatchlistMovies();
    mockAddToWatchlist = MockAddToWatchlist();
    mockRemoveFromWatchlist = MockRemoveFromWatchlist();

    watchlistBloc = WatchlistBloc(
      getWatchlistMovies: mockGetWatchlistMovies,
      addToWatchlist: mockAddToWatchlist,
      removeFromWatchlist: mockRemoveFromWatchlist,
    );
  });

  tearDown(() {
    watchlistBloc.close();
  });

  const tMovie = Movie(
    id: 1,
    title: 'The Dark Knight',
    overview: 'Batman raises the stakes in his war on crime.',
    releaseDate: '2008-07-16',
    voteAverage: 9.0,
    voteCount: 30000,
  );

  test('initial state should be WatchlistInitial', () {
    expect(watchlistBloc.state, equals(WatchlistInitial()));
  });

  blocTest<WatchlistBloc, WatchlistState>(
    'emits [WatchlistLoading, WatchlistLoaded] when LoadWatchlist succeeds',
    build: () {
      when(() => mockGetWatchlistMovies()).thenAnswer((_) async => [tMovie]);
      return watchlistBloc;
    },
    act: (bloc) => bloc.add(LoadWatchlist()),
    expect: () => [
      WatchlistLoading(),
      const WatchlistLoaded(movies: [tMovie]),
    ],
  );

  blocTest<WatchlistBloc, WatchlistState>(
    'adds movie and refreshes watchlist',
    build: () {
      when(() => mockAddToWatchlist(tMovie)).thenAnswer((_) async {});
      when(() => mockGetWatchlistMovies()).thenAnswer((_) async => [tMovie]);
      return watchlistBloc;
    },
    act: (bloc) => bloc.add(const AddToWatchlistEvent(tMovie)),
    expect: () => [
      const WatchlistLoaded(movies: [tMovie]),
    ],
    verify: (_) {
      verify(() => mockAddToWatchlist(tMovie)).called(1);
      verify(() => mockGetWatchlistMovies()).called(1);
    },
  );
}
