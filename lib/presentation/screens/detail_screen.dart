import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../core/constants/api_constants.dart';
import '../../core/theme/app_theme.dart';
import '../providers/roulette_provider.dart';
import '../../data/models/movie.dart';
import '../../data/models/tv_series.dart';

/// Detail screen for movie or TV series
class DetailScreen extends StatelessWidget {
  final RouletteItem item;

  const DetailScreen({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Backdrop image app bar
          _buildSliverAppBar(context),

          // Content
          SliverToBoxAdapter(
            child: _buildContent(context),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    final backdropPath = item.isMovie
        ? (item.originalData as Movie).backdropPath
        : (item.originalData as TvSeries).backdropPath;

    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: AppTheme.darkSurface,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Backdrop image
            if (backdropPath != null)
              CachedNetworkImage(
                imageUrl: ApiConstants.backdropUrl(backdropPath),
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: AppTheme.darkCard,
                ),
                errorWidget: (context, url, error) => Container(
                  color: AppTheme.darkCard,
                  child: const Icon(
                    Icons.movie,
                    size: 64,
                    color: AppTheme.textMuted,
                  ),
                ),
              )
            else
              Container(color: AppTheme.darkCard),

            // Gradient overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    AppTheme.darkBackground.withOpacity(0.7),
                    AppTheme.darkBackground,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.darkBackground.withOpacity(0.5),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back),
        ),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final overview = item.isMovie
        ? (item.originalData as Movie).overview
        : (item.originalData as TvSeries).overview;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title and poster row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Poster
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: item.posterPath != null
                      ? CachedNetworkImage(
                          imageUrl: ApiConstants.posterUrl(item.posterPath),
                          width: 120,
                          height: 180,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          width: 120,
                          height: 180,
                          color: AppTheme.darkCard,
                          child: const Icon(
                            Icons.movie,
                            size: 48,
                            color: AppTheme.textMuted,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 16),

              // Title and info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),

                    // Rating
                    _buildInfoRow(
                      icon: Icons.star,
                      iconColor: AppTheme.accentGold,
                      text: '${item.voteAverage.toStringAsFixed(1)} / 10',
                    ),
                    const SizedBox(height: 8),

                    // Release date
                    _buildInfoRow(
                      icon: Icons.calendar_today,
                      iconColor: AppTheme.primaryLight,
                      text: _getReleaseInfo(),
                    ),

                    // TV specific info
                    if (!item.isMovie) ...[
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        icon: Icons.tv,
                        iconColor: AppTheme.primaryLight,
                        text: _getSeasonsInfo(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Overview section
          Text(
            'details.overview'.tr(),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            overview.isNotEmpty ? overview : 'No overview available.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              height: 1.6,
            ),
          ),
          const SizedBox(height: 32),

          // Type badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  item.isMovie ? Icons.movie : Icons.tv,
                  color: AppTheme.primaryLight,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  item.isMovie ? 'filters.movies'.tr() : 'filters.series'.tr(),
                  style: const TextStyle(
                    color: AppTheme.primaryLight,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Bottom padding for safe area
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required Color iconColor,
    required String text,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: AppTheme.textMuted),
          ),
        ),
      ],
    );
  }

  String _getReleaseInfo() {
    if (item.isMovie) {
      final movie = item.originalData as Movie;
      return movie.releaseDate ?? 'Unknown';
    } else {
      final series = item.originalData as TvSeries;
      return series.firstAirDate ?? 'Unknown';
    }
  }

  String _getSeasonsInfo() {
    final series = item.originalData as TvSeries;
    final seasons = series.numberOfSeasons ?? 0;
    final episodes = series.numberOfEpisodes ?? 0;
    return '$seasons seasons • $episodes episodes';
  }
}
