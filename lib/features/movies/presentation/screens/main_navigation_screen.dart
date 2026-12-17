import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../blocs/watchlist/watchlist_bloc.dart';
import '../blocs/watchlist/watchlist_state.dart';
import 'search_movies_screen.dart';
import 'trending_movies_screen.dart';
import 'watchlist_screen.dart';

/// Root navigation screen housing the 3 primary screens: Trending, Search, and Watchlist.
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  void _onTabSelected(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      const TrendingMoviesScreen(),
      const SearchMoviesScreen(),
      WatchlistScreen(onExploreTap: () => _onTabSelected(0)),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTabSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.whatshot_outlined),
            selectedIcon: Icon(Icons.whatshot_rounded),
            label: 'Trending',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_rounded),
            selectedIcon: Icon(Icons.manage_search_rounded),
            label: 'Search',
          ),
          NavigationDestination(
            icon: _WatchlistNavIcon(icon: Icons.bookmarks_outlined),
            selectedIcon: _WatchlistNavIcon(icon: Icons.bookmarks_rounded),
            label: 'Watchlist',
          ),
        ],
      ),
    );
  }
}

class _WatchlistNavIcon extends StatelessWidget {
  final IconData icon;

  const _WatchlistNavIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WatchlistBloc, WatchlistState>(
      builder: (context, state) {
        final count = state is WatchlistLoaded ? state.movies.length : 0;
        if (count == 0) {
          return Icon(icon);
        }
        return Badge(
          label: Text(
            '$count',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10),
          ),
          backgroundColor: AppColors.primary,
          child: Icon(icon),
        );
      },
    );
  }
}
