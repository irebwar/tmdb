import '../../domain/entities/movie.dart';

/// Data transfer object (DTO) representing a Movie.
class MovieModel extends Movie {
  const MovieModel({
    required super.id,
    required super.title,
    required super.overview,
    super.posterPath,
    super.backdropPath,
    required super.releaseDate,
    required super.voteAverage,
    required super.voteCount,
  });

  /// Factory constructor parsing TMDB API JSON with strict null safety.
  factory MovieModel.fromJson(Map<String, dynamic> json) {
    return MovieModel(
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
    );
  }

  /// Converts this model to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'overview': overview,
      'poster_path': posterPath,
      'backdrop_path': backdropPath,
      'release_date': releaseDate,
      'vote_average': voteAverage,
      'vote_count': voteCount,
    };
  }

  /// Factory constructor to reconstruct from an SQLite database row.
  factory MovieModel.fromMap(Map<String, dynamic> map) {
    return MovieModel(
      id: map['id'] as int,
      title: map['title'] as String? ?? '',
      overview: map['overview'] as String? ?? '',
      posterPath: map['poster_path'] as String?,
      backdropPath: map['backdrop_path'] as String?,
      releaseDate: map['release_date'] as String? ?? '',
      voteAverage: (map['vote_average'] is num)
          ? (map['vote_average'] as num).toDouble()
          : 0.0,
      voteCount: map['vote_count'] as int? ?? 0,
    );
  }

  /// Converts this model to an SQLite insertable map with timestamp.
  Map<String, dynamic> toMap({int? addedAt}) {
    return {
      'id': id,
      'title': title,
      'overview': overview,
      'poster_path': posterPath,
      'backdrop_path': backdropPath,
      'release_date': releaseDate,
      'vote_average': voteAverage,
      'vote_count': voteCount,
      'added_at': addedAt ?? DateTime.now().millisecondsSinceEpoch,
    };
  }

  /// Creates a [MovieModel] from a domain [Movie] entity.
  factory MovieModel.fromEntity(Movie entity) {
    return MovieModel(
      id: entity.id,
      title: entity.title,
      overview: entity.overview,
      posterPath: entity.posterPath,
      backdropPath: entity.backdropPath,
      releaseDate: entity.releaseDate,
      voteAverage: entity.voteAverage,
      voteCount: entity.voteCount,
    );
  }
}
