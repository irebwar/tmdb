import 'package:flutter_test/flutter_test.dart';
import 'package:tmdb/features/movies/data/models/movie_model.dart';
import 'package:tmdb/features/movies/domain/entities/movie.dart';

void main() {
  const tMovieModel = MovieModel(
    id: 1288445,
    title: 'Mutiny',
    overview: 'After witnessing his billionaire boss murder...',
    posterPath: '/pu2VxGlpGwffOx292w18b1tv96j.jpg',
    backdropPath: '/qDa0fqDqIBCovRp975RvtGPcuN3.jpg',
    releaseDate: '2026-08-19',
    voteAverage: 6.4,
    voteCount: 260,
  );

  group('MovieModel', () {
    test('should be a subclass of Movie entity', () {
      expect(tMovieModel, isA<Movie>());
    });

    test('should parse JSON correctly with double vote_average', () {
      final jsonMap = {
        'id': 1288445,
        'title': 'Mutiny',
        'overview': 'After witnessing his billionaire boss murder...',
        'poster_path': '/pu2VxGlpGwffOx292w18b1tv96j.jpg',
        'backdrop_path': '/qDa0fqDqIBCovRp975RvtGPcuN3.jpg',
        'release_date': '2026-08-19',
        'vote_average': 6.4,
        'vote_count': 260,
      };

      final result = MovieModel.fromJson(jsonMap);
      expect(result, tMovieModel);
      expect(result.releaseYear, '2026');
      expect(result.formattedRating, '6.4');
    });

    test('should safely handle integer vote_average and null poster_path', () {
      final jsonMap = {
        'id': 999,
        'title': 'Indie Film',
        'overview': 'A great indie story',
        'poster_path': null,
        'backdrop_path': null,
        'release_date': '2025-11-04',
        'vote_average': 8, // integer instead of double
        'vote_count': 15,
      };

      final result = MovieModel.fromJson(jsonMap);
      expect(result.voteAverage, 8.0);
      expect(result.posterPath, isNull);
      expect(result.fullPosterUrl, isNull);
    });

    test(
      'should convert to and from SQLite map correctly for offline storage',
      () {
        final map = tMovieModel.toMap(addedAt: 1756910000000);
        expect(map['id'], 1288445);
        expect(map['added_at'], 1756910000000);

        final fromMap = MovieModel.fromMap(map);
        expect(fromMap.id, tMovieModel.id);
        expect(fromMap.title, tMovieModel.title);
        expect(fromMap.voteAverage, tMovieModel.voteAverage);
      },
    );
  });
}
