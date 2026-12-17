import 'package:equatable/equatable.dart';
import '../../../../core/constants/api_constants.dart';

/// Core business entity representing a Movie summary.
class Movie extends Equatable {
  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final String releaseDate;
  final double voteAverage;
  final int voteCount;

  const Movie({
    required this.id,
    required this.title,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    required this.releaseDate,
    required this.voteAverage,
    required this.voteCount,
  });

  /// Formatted rating string e.g. "7.5"
  String get formattedRating => voteAverage.toStringAsFixed(1);

  /// Extracted 4-digit release year e.g. "2026"
  String get releaseYear {
    if (releaseDate.isEmpty) return 'N/A';
    final parts = releaseDate.split('-');
    return parts.isNotEmpty ? parts[0] : 'N/A';
  }

  /// Full URL for movie poster (w500)
  String? get fullPosterUrl => ApiConstants.getImageUrl(posterPath);

  /// Full URL for movie backdrop (original quality)
  String? get fullBackdropUrl =>
      ApiConstants.getImageUrl(backdropPath, isOriginal: true);

  @override
  List<Object?> get props => [
    id,
    title,
    overview,
    posterPath,
    backdropPath,
    releaseDate,
    voteAverage,
    voteCount,
  ];
}
