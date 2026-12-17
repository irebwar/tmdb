import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../movies/domain/entities/movie.dart';
import '../blocs/watchlist/watchlist_bloc.dart';
import '../blocs/watchlist/watchlist_event.dart';
import '../blocs/watchlist/watchlist_state.dart';
import '../screens/movie_detail_screen.dart';
import 'rating_badge.dart';

class MovieCard extends StatelessWidget {
  final Movie movie;
  final String heroPrefix;

  const MovieCard({super.key, required this.movie, this.heroPrefix = 'movie'});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1,
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withAlpha(8),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MovieDetailScreen(
                  movieId: movie.id,
                  initialMovie: movie,
                  heroTag: '${heroPrefix}_${movie.id}',
                ),
              ),
            );
          },
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Poster with Hero Animation
              ClipRRect(
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(15),
                ),
                child: Hero(
                  tag: '${heroPrefix}_${movie.id}',
                  child: movie.fullPosterUrl != null
                      ? CachedNetworkImage(
                          imageUrl: movie.fullPosterUrl!,
                          width: 100,
                          height: 145,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            width: 100,
                            height: 145,
                            color: isDark
                                ? AppColors.darkSurface
                                : AppColors.lightBorder,
                            child: const Center(
                              child: Icon(
                                Icons.movie_rounded,
                                color: Colors.grey,
                                size: 28,
                              ),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            width: 100,
                            height: 145,
                            color: isDark
                                ? AppColors.darkSurface
                                : AppColors.lightBorder,
                            child: const Center(
                              child: Icon(
                                Icons.broken_image_rounded,
                                color: Colors.grey,
                                size: 28,
                              ),
                            ),
                          ),
                        )
                      : Container(
                          width: 100,
                          height: 145,
                          color: isDark
                              ? AppColors.darkSurface
                              : AppColors.lightBorder,
                          child: const Center(
                            child: Icon(
                              Icons.movie_rounded,
                              color: Colors.grey,
                              size: 28,
                            ),
                          ),
                        ),
                ),
              ),
              // Movie Information
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              movie.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.lightTextPrimary,
                              ),
                            ),
                          ),
                          // Quick watchlist toggle
                          BlocBuilder<WatchlistBloc, WatchlistState>(
                            builder: (context, state) {
                              final isSaved =
                                  state is WatchlistLoaded &&
                                  state.contains(movie.id);
                              return IconButton(
                                iconSize: 22,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: Icon(
                                  isSaved
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_border_rounded,
                                  color: isSaved
                                      ? AppColors.primary
                                      : (isDark
                                            ? AppColors.darkTextMuted
                                            : AppColors.lightTextMuted),
                                ),
                                onPressed: () {
                                  final bloc = context.read<WatchlistBloc>();
                                  if (isSaved) {
                                    bloc.add(
                                      RemoveFromWatchlistEvent(movie.id),
                                    );
                                  } else {
                                    bloc.add(AddToWatchlistEvent(movie));
                                  }
                                },
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          RatingBadge(rating: movie.voteAverage),
                          const SizedBox(width: 8),
                          Text(
                            movie.releaseYear,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? AppColors.darkTextMuted
                                  : AppColors.lightTextMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        movie.overview.isNotEmpty
                            ? movie.overview
                            : 'No overview available.',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.3,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
