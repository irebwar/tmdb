import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../blocs/trending/trending_bloc.dart';
import '../blocs/trending/trending_event.dart';
import '../blocs/trending/trending_state.dart';
import '../widgets/movie_card.dart';
import '../widgets/movie_list_shimmer.dart';
import '../widgets/network_error_widget.dart';
import '../widgets/theme_selector_sheet.dart';

/// Screen 1: Displays currently trending movies fetched from TMDB API.
class TrendingMoviesScreen extends StatefulWidget {
  const TrendingMoviesScreen({super.key});

  @override
  State<TrendingMoviesScreen> createState() => _TrendingMoviesScreenState();
}

class _TrendingMoviesScreenState extends State<TrendingMoviesScreen> {
  @override
  void initState() {
    super.initState();
    // Initial fetch if not already loaded
    final trendingBloc = context.read<TrendingBloc>();
    if (trendingBloc.state is TrendingInitial) {
      trendingBloc.add(const FetchTrendingMovies());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.local_movies_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'TMDB Discover',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.palette_outlined),
            tooltip: 'Change Theme',
            onPressed: () => ThemeSelectorSheet.show(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<TrendingBloc, TrendingState>(
          builder: (context, state) {
            if (state is TrendingLoading || state is TrendingInitial) {
              return const MovieListShimmer();
            }

            if (state is TrendingError) {
              return NetworkErrorWidget(
                message: state.message,
                onRetry: () {
                  context.read<TrendingBloc>().add(
                    const FetchTrendingMovies(isRefresh: true),
                  );
                },
              );
            }

            if (state is TrendingLoaded) {
              final movies = state.movies;

              if (movies.isEmpty) {
                return Center(
                  child: Text(
                    'No trending movies found.',
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextMuted
                          : AppColors.lightTextMuted,
                    ),
                  ),
                );
              }

              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async {
                  context.read<TrendingBloc>().add(
                    const FetchTrendingMovies(isRefresh: true),
                  );
                },
                // Requirement 2: Strict ListView.builder implementation
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.only(top: 8, bottom: 24),
                  itemCount: movies.length,
                  itemBuilder: (context, index) {
                    final movie = movies[index];
                    return MovieCard(movie: movie, heroPrefix: 'trending');
                  },
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
