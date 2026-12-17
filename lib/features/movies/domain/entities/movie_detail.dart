import 'package:equatable/equatable.dart';
import '../../../../core/constants/api_constants.dart';

/// Domain entity representing full movie details.
class MovieDetail extends Equatable {
  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final String releaseDate;
  final double voteAverage;
  final int voteCount;
  final int runtime; // in minutes
  final List<String> genres;
  final String tagline;
  final String status;
  final int budget;
  final int revenue;

  const MovieDetail({
    required this.id,
    required this.title,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    required this.releaseDate,
    required this.voteAverage,
    required this.voteCount,
    required this.runtime,
    required this.genres,
    required this.tagline,
    required this.status,
    required this.budget,
    required this.revenue,
  });

  String get formattedRating => voteAverage.toStringAsFixed(1);

  String get formattedRuntime {
    if (runtime <= 0) return 'N/A';
    final hours = runtime ~/ 60;
    final minutes = runtime % 60;
    if (hours == 0) return '${minutes}m';
    return '${hours}h ${minutes}m';
  }

  String get releaseYear {
    if (releaseDate.isEmpty) return 'N/A';
    final parts = releaseDate.split('-');
    return parts.isNotEmpty ? parts[0] : 'N/A';
  }

  String? get fullPosterUrl => ApiConstants.getImageUrl(posterPath);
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
    runtime,
    genres,
    tagline,
    status,
    budget,
    revenue,
  ];
}
