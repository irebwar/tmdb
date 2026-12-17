/// Constants related to TMDB API endpoints, configurations, and image URLs.
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://api.themoviedb.org/3';
  static const String imageBaseW500 = 'https://image.tmdb.org/t/p/w500';
  static const String imageBaseOriginal = 'https://image.tmdb.org/t/p/original';

  /// TMDB v4 Read Access Token injected at compile time via:
  /// `flutter run --dart-define-from-file=.env`
  /// or `flutter run --dart-define=TMDB_ACCESS_TOKEN=your_token_here`
  static const String bearerToken = String.fromEnvironment('TMDB_ACCESS_TOKEN');

  /// TMDB v3 API Key injected at compile time via:
  /// `flutter run --dart-define-from-file=.env`
  /// or `flutter run --dart-define=TMDB_API_KEY=your_api_key_here`
  static const String apiKey = String.fromEnvironment('TMDB_API_KEY');

  /// Whether at least one TMDB credential (v4 Bearer token or v3 API key) is set.
  static bool get hasAuthCredentials =>
      bearerToken.trim().isNotEmpty || apiKey.trim().isNotEmpty;

  static const String trendingMoviesEndpoint = '/trending/movie/day';
  static const String searchMovieEndpoint = '/search/movie';
  static String movieDetailEndpoint(int movieId) => '/movie/$movieId';

  /// Helper to generate a full image URL or return null if path is empty/null
  static String? getImageUrl(String? path, {bool isOriginal = false}) {
    if (path == null || path.trim().isEmpty) return null;
    final prefix = isOriginal ? imageBaseOriginal : imageBaseW500;
    return '$prefix$path';
  }
}
