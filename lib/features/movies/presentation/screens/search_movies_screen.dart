import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/debouncer.dart';
import '../blocs/search/search_bloc.dart';
import '../blocs/search/search_event.dart';
import '../blocs/search/search_state.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/movie_card.dart';
import '../widgets/movie_list_shimmer.dart';
import '../widgets/network_error_widget.dart';

/// Screen 2: Allows users to search for movie titles using debouncing and TMDB API.
class SearchMoviesScreen extends StatefulWidget {
  const SearchMoviesScreen({super.key});

  @override
  State<SearchMoviesScreen> createState() => _SearchMoviesScreenState();
}

class _SearchMoviesScreenState extends State<SearchMoviesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _debouncer = Debouncer(
    duration: const Duration(milliseconds: 400),
  );

  @override
  void dispose() {
    _searchController.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    setState(() {}); // Updates clear icon visibility
    _debouncer.run(() {
      if (mounted) {
        context.read<SearchBloc>().add(SearchQueryChanged(query));
      }
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {});
    context.read<SearchBloc>().add(ClearSearch());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Search Movies',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Input Field
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _onQueryChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search by title, keywords...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 20),
                          onPressed: _clearSearch,
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Search Body State Handler
            Expanded(
              child: BlocBuilder<SearchBloc, SearchState>(
                builder: (context, state) {
                  if (state is SearchInitial) {
                    return const EmptyStateWidget(
                      icon: Icons.movie_filter_rounded,
                      title: 'Find Your Next Favorite',
                      description:
                          'Type a movie title or keyword above to explore millions of films from TMDB.',
                    );
                  }

                  if (state is SearchLoading) {
                    return const MovieListShimmer();
                  }

                  if (state is SearchEmpty) {
                    return EmptyStateWidget(
                      icon: Icons.search_off_rounded,
                      title: 'No Movies Found',
                      description:
                          'We couldn'
                          't find any titles matching "${state.query}". Try a different keyword.',
                    );
                  }

                  if (state is SearchError) {
                    return NetworkErrorWidget(
                      message: state.message,
                      onRetry: () {
                        context.read<SearchBloc>().add(
                          SearchQueryChanged(_searchController.text),
                        );
                      },
                    );
                  }

                  if (state is SearchLoaded) {
                    final movies = state.movies;

                    // Requirement 2: Dynamic movie list strictly using ListView.builder
                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(top: 4, bottom: 24),
                      itemCount: movies.length,
                      itemBuilder: (context, index) {
                        final movie = movies[index];
                        return MovieCard(movie: movie, heroPrefix: 'search');
                      },
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
