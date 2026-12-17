import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart';
import '../../../movies/domain/entities/movie.dart';
import '../../../movies/domain/entities/movie_detail.dart';
import '../blocs/detail/detail_bloc.dart';
import '../blocs/detail/detail_event.dart';
import '../blocs/detail/detail_state.dart';
import '../blocs/watchlist/watchlist_bloc.dart';
import '../blocs/watchlist/watchlist_event.dart';
import '../widgets/rating_badge.dart';

/// Screen 4: Deep detail view demonstrating complete controller lifecycle (initState/dispose),
/// graceful notch/cutout handling, and offline-friendly fallback.
class MovieDetailScreen extends StatefulWidget {
  final int movieId;
  final Movie initialMovie;
  final String heroTag;

  const MovieDetailScreen({
    super.key,
    required this.movieId,
    required this.initialMovie,
    required this.heroTag,
  });

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen>
    with SingleTickerProviderStateMixin {
  /// Requirement 3: Explicitly initialized and disposed controllers/listeners
  late final ScrollController _scrollController;
  late final AnimationController _animationController;
  late final Animation<double> _pulseAnimation;

  bool _showAppBarTitle = false;

  @override
  void initState() {
    super.initState();

    // 1. Initialize ScrollController and attach scroll listener to detect app bar collapse
    _scrollController = ScrollController();
    _scrollController.addListener(_handleScrollListener);

    // 2. Initialize AnimationController for watchlist bookmark bounce animation
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _pulseAnimation =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35), weight: 50),
          TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0), weight: 50),
        ]).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeInOut,
          ),
        );
  }

  /// Scroll listener callback used to animate AppBar title visibility
  void _handleScrollListener() {
    if (!_scrollController.hasClients) return;
    final isScrolledPast = _scrollController.offset > 240;
    if (isScrolledPast != _showAppBarTitle) {
      setState(() {
        _showAppBarTitle = isScrolledPast;
      });
    }
  }

  /// Requirement 3: Clean up and dispose all controllers and listeners
  /// This prevents memory leaks and ensures resource deallocation when popped.
  @override
  void dispose() {
    // Remove listener before disposing to prevent callbacks on disposed state
    _scrollController.removeListener(_handleScrollListener);
    _scrollController.dispose();

    // Dispose animation controller to free TickerProvider
    _animationController.dispose();

    super.dispose();
  }

  void _triggerBookmarkAnimation() {
    _animationController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocProvider<DetailBloc>(
      create: (_) =>
          sl<DetailBloc>()..add(FetchMovieDetailEvent(widget.movieId)),
      child: Scaffold(
        body: BlocConsumer<DetailBloc, DetailState>(
          listenWhen: (previous, current) =>
              previous is DetailLoaded &&
              current is DetailLoaded &&
              previous.isWatchlisted != current.isWatchlisted,
          listener: (context, state) {
            // Animate bookmark icon only when watchlist status changes
            _triggerBookmarkAnimation();
          },
          builder: (context, state) {
            final detail = state is DetailLoaded ? state.movieDetail : null;
            final isWatchlisted = state is DetailLoaded
                ? state.isWatchlisted
                : false;

            return Stack(
              children: [
                CustomScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // Dynamic Collapsing Header
                    _buildSliverAppBar(context, isDark, detail),
                    // Movie Content Body
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20.0,
                          vertical: 16.0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title and Year
                            Text(
                              detail?.title ?? widget.initialMovie.title,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.lightTextPrimary,
                              ),
                            ),
                            if (detail != null &&
                                detail.tagline.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                '"${detail.tagline}"',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontStyle: FontStyle.italic,
                                  color: isDark
                                      ? AppColors.darkTextMuted
                                      : AppColors.lightTextMuted,
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            // Quick Specs Row (Rating, Year, Runtime)
                            Row(
                              children: [
                                RatingBadge(
                                  rating:
                                      detail?.voteAverage ??
                                      widget.initialMovie.voteAverage,
                                  iconSize: 16,
                                  fontSize: 14,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '(${detail?.voteCount ?? widget.initialMovie.voteCount} votes)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark
                                        ? AppColors.darkTextMuted
                                        : AppColors.lightTextMuted,
                                  ),
                                ),
                                const Spacer(),
                                Icon(
                                  Icons.calendar_today_rounded,
                                  size: 14,
                                  color: isDark
                                      ? AppColors.darkTextMuted
                                      : AppColors.lightTextMuted,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  detail?.releaseYear ??
                                      widget.initialMovie.releaseYear,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? AppColors.darkTextPrimary
                                        : AppColors.lightTextPrimary,
                                  ),
                                ),
                                if (detail != null && detail.runtime > 0) ...[
                                  const SizedBox(width: 14),
                                  Icon(
                                    Icons.timer_outlined,
                                    size: 15,
                                    color: isDark
                                        ? AppColors.darkTextMuted
                                        : AppColors.lightTextMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    detail.formattedRuntime,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? AppColors.darkTextPrimary
                                          : AppColors.lightTextPrimary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 18),
                            // Genre Chips
                            if (detail != null && detail.genres.isNotEmpty) ...[
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: detail.genres.map((genre) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withAlpha(25),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: AppColors.primary.withAlpha(60),
                                      ),
                                    ),
                                    child: Text(
                                      genre,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryLight,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 20),
                            ],
                            // Synopsis / Overview
                            Text(
                              'Overview',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.lightTextPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              (detail?.overview.isNotEmpty ?? false)
                                  ? detail!.overview
                                  : (widget.initialMovie.overview.isNotEmpty
                                        ? widget.initialMovie.overview
                                        : 'No synopsis available for this movie.'),
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.6,
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                              ),
                            ),
                            if (state is DetailError) ...[
                              const SizedBox(height: 20),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.warning.withAlpha(25),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.warning.withAlpha(100),
                                  ),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline_rounded,
                                      color: AppColors.warning,
                                      size: 20,
                                    ),
                                    SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Showing cached overview. Full online metadata could not be retrieved.',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.warning,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(
                              height: 100,
                            ), // Space for floating button
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // Requirement 4: Notch / Cutout-safe Floating Action Controls
                _buildFloatingWatchlistButton(context, isWatchlisted),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSliverAppBar(
    BuildContext context,
    bool isDark,
    MovieDetail? detail,
  ) {
    final backdropUrl =
        detail?.fullBackdropUrl ?? widget.initialMovie.fullBackdropUrl;

    return SliverAppBar(
      expandedHeight: 320,
      pinned: true,
      elevation: 0,
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      title: AnimatedOpacity(
        opacity: _showAppBarTitle ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 250),
        child: Text(
          widget.initialMovie.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
      leading: SafeArea(
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(140),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Backdrop Image
            if (backdropUrl != null)
              CachedNetworkImage(
                imageUrl: backdropUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: isDark ? AppColors.darkCard : AppColors.lightBorder,
                ),
                errorWidget: (context, url, error) => Container(
                  color: isDark ? AppColors.darkCard : AppColors.lightBorder,
                ),
              )
            else
              Container(
                color: isDark ? AppColors.darkCard : AppColors.lightBorder,
              ),

            // Top gradient for notch & back button visibility
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 100,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black.withAlpha(160), Colors.transparent],
                  ),
                ),
              ),
            ),

            // Bottom gradient seamlessly blending into scaffold background
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 180,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      isDark
                          ? AppColors.darkBackground
                          : AppColors.lightBackground,
                      (isDark
                              ? AppColors.darkBackground
                              : AppColors.lightBackground)
                          .withAlpha(180),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // Poster with Hero Animation
            Positioned(
              bottom: 16,
              left: 20,
              child: Hero(
                tag: widget.heroTag,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(90),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: widget.initialMovie.fullPosterUrl != null
                        ? CachedNetworkImage(
                            imageUrl: widget.initialMovie.fullPosterUrl!,
                            width: 100,
                            height: 145,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 100,
                            height: 145,
                            color: Colors.grey,
                            child: const Icon(Icons.movie, color: Colors.white),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Requirement 4: Floating Action Button with SafeArea to respect notches and home indicators
  Widget _buildFloatingWatchlistButton(
    BuildContext context,
    bool isWatchlisted,
  ) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor.withAlpha(230),
            border: Border(
              top: BorderSide(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.darkBorder
                    : AppColors.lightBorder,
                width: 1,
              ),
            ),
          ),
          child: ScaleTransition(
            scale: _pulseAnimation,
            child: ElevatedButton.icon(
              onPressed: () {
                final movie = widget.initialMovie;
                context.read<DetailBloc>().add(
                  ToggleWatchlistStatusEvent(movie),
                );
                // Keep global WatchlistBloc in sync
                final watchlistBloc = context.read<WatchlistBloc>();
                if (isWatchlisted) {
                  watchlistBloc.add(RemoveFromWatchlistEvent(movie.id));
                } else {
                  watchlistBloc.add(AddToWatchlistEvent(movie));
                }
              },
              icon: Icon(
                isWatchlisted
                    ? Icons.bookmark_remove_rounded
                    : Icons.bookmark_add_rounded,
                color: Colors.white,
              ),
              label: Text(
                isWatchlisted ? 'Remove from Watchlist' : 'Add to Watchlist',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: isWatchlisted
                    ? AppColors.accent
                    : AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 4,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
