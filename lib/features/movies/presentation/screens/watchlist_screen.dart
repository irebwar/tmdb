import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../blocs/watchlist/watchlist_bloc.dart';
import '../blocs/watchlist/watchlist_event.dart';
import '../blocs/watchlist/watchlist_state.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/movie_card.dart';
import '../widgets/movie_list_shimmer.dart';

/// Screen 3: Displays locally persisted watchlist movies, fully operational offline.
class WatchlistScreen extends StatefulWidget {
  final VoidCallback? onExploreTap;

  const WatchlistScreen({super.key, this.onExploreTap});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  @override
  void initState() {
    super.initState();
    // Load local watchlist from SQLite database
    context.read<WatchlistBloc>().add(LoadWatchlist());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Watchlist',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.success.withAlpha(30),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.success.withAlpha(100)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.offline_pin_rounded,
                  color: AppColors.success,
                  size: 16,
                ),
                SizedBox(width: 4),
                Text(
                  'Offline Ready',
                  style: TextStyle(
                    color: AppColors.success,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<WatchlistBloc, WatchlistState>(
          builder: (context, state) {
            if (state is WatchlistLoading || state is WatchlistInitial) {
              return const MovieListShimmer(itemCount: 4);
            }

            if (state is WatchlistError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(
                    'Error: ${state.message}',
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
              );
            }

            if (state is WatchlistLoaded) {
              final movies = state.movies;

              if (movies.isEmpty) {
                return EmptyStateWidget(
                  icon: Icons.bookmark_remove_rounded,
                  title: 'Your Watchlist is Empty',
                  description:
                      'Save movies to your local watchlist to easily browse and view them anytime, even without an internet connection.',
                  actionButtonText: 'Explore Movies',
                  onAction: widget.onExploreTap,
                );
              }

              // Requirement 2: Strict ListView.builder implementation
              return ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(top: 8, bottom: 24),
                itemCount: movies.length,
                itemBuilder: (context, index) {
                  final movie = movies[index];
                  return Dismissible(
                    key: Key('watchlist_${movie.id}'),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error.withAlpha(200),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Icon(
                            Icons.delete_sweep_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Remove',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    onDismissed: (_) {
                      context.read<WatchlistBloc>().add(
                        RemoveFromWatchlistEvent(movie.id),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Removed "${movie.title}" from watchlist',
                          ),
                          duration: const Duration(seconds: 2),
                          action: SnackBarAction(
                            label: 'UNDO',
                            textColor: AppColors.ratingAmber,
                            onPressed: () {
                              context.read<WatchlistBloc>().add(
                                AddToWatchlistEvent(movie),
                              );
                            },
                          ),
                        ),
                      );
                    },
                    child: MovieCard(movie: movie, heroPrefix: 'watchlist'),
                  );
                },
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
