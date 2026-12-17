import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/movie_model.dart';
import '../models/movie_detail_model.dart';

abstract class MovieRemoteDataSource {
  Future<List<MovieModel>> getTrendingMovies({int page = 1});
  Future<List<MovieModel>> searchMovies(String query, {int page = 1});
  Future<MovieDetailModel> getMovieDetail(int movieId);
}

class MovieRemoteDataSourceImpl implements MovieRemoteDataSource {
  final ApiClient apiClient;

  MovieRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<MovieModel>> getTrendingMovies({int page = 1}) async {
    final response = await apiClient.get(
      ApiConstants.trendingMoviesEndpoint,
      queryParameters: {'page': page},
    );

    final results = response['results'] as List<dynamic>? ?? [];
    return results
        .map((json) => MovieModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<MovieModel>> searchMovies(String query, {int page = 1}) async {
    if (query.trim().isEmpty) return [];

    final response = await apiClient.get(
      ApiConstants.searchMovieEndpoint,
      queryParameters: {'query': query.trim(), 'page': page},
    );

    final results = response['results'] as List<dynamic>? ?? [];
    return results
        .map((json) => MovieModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<MovieDetailModel> getMovieDetail(int movieId) async {
    final response = await apiClient.get(
      ApiConstants.movieDetailEndpoint(movieId),
    );

    return MovieDetailModel.fromJson(response);
  }
}
