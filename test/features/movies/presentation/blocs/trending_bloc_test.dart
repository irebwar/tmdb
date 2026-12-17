import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tmdb/core/error/exceptions.dart';
import 'package:tmdb/features/movies/domain/entities/movie.dart';
import 'package:tmdb/features/movies/domain/usecases/get_trending_movies.dart';
import 'package:tmdb/features/movies/presentation/blocs/trending/trending_bloc.dart';
import 'package:tmdb/features/movies/presentation/blocs/trending/trending_event.dart';
import 'package:tmdb/features/movies/presentation/blocs/trending/trending_state.dart';

class MockGetTrendingMovies extends Mock implements GetTrendingMovies {}

void main() {
  late TrendingBloc trendingBloc;
  late MockGetTrendingMovies mockGetTrendingMovies;

  setUp(() {
    mockGetTrendingMovies = MockGetTrendingMovies();
    trendingBloc = TrendingBloc(getTrendingMovies: mockGetTrendingMovies);
  });

  tearDown(() {
    trendingBloc.close();
  });

  const tMovie = Movie(
    id: 1,
    title: 'Inception',
    overview: 'A thief steals corporate secrets...',
    releaseDate: '2010-07-16',
    voteAverage: 8.8,
    voteCount: 35000,
  );
  final tMovies = [tMovie];

  test('initial state should be TrendingInitial', () {
    expect(trendingBloc.state, equals(TrendingInitial()));
  });

  blocTest<TrendingBloc, TrendingState>(
    'emits [TrendingLoading, TrendingLoaded] when FetchTrendingMovies is successful',
    build: () {
      when(
        () => mockGetTrendingMovies(page: 1),
      ).thenAnswer((_) async => tMovies);
      return trendingBloc;
    },
    act: (bloc) => bloc.add(const FetchTrendingMovies()),
    expect: () => [TrendingLoading(), TrendingLoaded(movies: tMovies)],
    verify: (_) {
      verify(() => mockGetTrendingMovies()).called(1);
    },
  );

  blocTest<TrendingBloc, TrendingState>(
    'emits [TrendingLoading, TrendingError] when FetchTrendingMovies fails with NetworkException',
    build: () {
      when(
        () => mockGetTrendingMovies(page: 1),
      ).thenThrow(const NetworkException(message: 'No internet connection'));
      return trendingBloc;
    },
    act: (bloc) => bloc.add(const FetchTrendingMovies()),
    expect: () => [
      TrendingLoading(),
      const TrendingError(message: 'No internet connection'),
    ],
  );
}
