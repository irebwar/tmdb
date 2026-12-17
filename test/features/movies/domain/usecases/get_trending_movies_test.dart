import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tmdb/features/movies/domain/entities/movie.dart';
import 'package:tmdb/features/movies/domain/repositories/movie_repository.dart';
import 'package:tmdb/features/movies/domain/usecases/get_trending_movies.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

void main() {
  late GetTrendingMovies usecase;
  late MockMovieRepository mockRepository;

  setUp(() {
    mockRepository = MockMovieRepository();
    usecase = GetTrendingMovies(mockRepository);
  });

  const tMovie = Movie(
    id: 1,
    title: 'Test Movie',
    overview: 'Test Overview',
    releaseDate: '2026-01-01',
    voteAverage: 8.2,
    voteCount: 100,
  );
  final tMoviesList = [tMovie];

  test('should fetch trending movies list from repository', () async {
    when(
      () => mockRepository.getTrendingMovies(page: 1),
    ).thenAnswer((_) async => tMoviesList);

    final result = await usecase(page: 1);

    expect(result, tMoviesList);
    verify(() => mockRepository.getTrendingMovies(page: 1)).called(1);
    verifyNoMoreInteractions(mockRepository);
  });
}
