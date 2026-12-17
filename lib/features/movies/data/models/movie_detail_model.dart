import '../../domain/entities/movie_detail.dart';

/// Data transfer object for detailed movie data from TMDB.
class MovieDetailModel extends MovieDetail {
  const MovieDetailModel({
    required super.id,
    required super.title,
    required super.overview,
    super.posterPath,
    super.backdropPath,
    required super.releaseDate,
    required super.voteAverage,
    required super.voteCount,
    required super.runtime,
    required super.genres,
    required super.tagline,
    required super.status,
    required super.budget,
    required super.revenue,
  });

  factory MovieDetailModel.fromJson(Map<String, dynamic> json) {
    final rawGenres = json['genres'] as List<dynamic>? ?? [];
    final parsedGenres = rawGenres
        .map(
          (g) =>
              (g is Map<String, dynamic>) ? (g['name'] as String? ?? '') : '',
        )
        .where((name) => name.isNotEmpty)
        .toList();

    return MovieDetailModel(
      id: json['id'] as int? ?? 0,
      title:
          json['title'] as String? ??
          json['original_title'] as String? ??
          'Untitled',
      overview: json['overview'] as String? ?? '',
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      releaseDate: json['release_date'] as String? ?? '',
      voteAverage: (json['vote_average'] is num)
          ? (json['vote_average'] as num).toDouble()
          : 0.0,
      voteCount: json['vote_count'] as int? ?? 0,
      runtime: json['runtime'] as int? ?? 0,
      genres: parsedGenres,
      tagline: json['tagline'] as String? ?? '',
      status: json['status'] as String? ?? 'Released',
      budget: json['budget'] as int? ?? 0,
      revenue: json['revenue'] as int? ?? 0,
    );
  }
}
