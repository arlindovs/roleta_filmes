import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../core/constants/api_constants.dart';
import '../../core/theme/app_theme.dart';
import '../providers/roulette_provider.dart';
import 'detail_screen.dart';

/// Screen showing the roulette result
class ResultScreen extends StatefulWidget {
  final RouletteItem item;

  const ResultScreen({
    super.key,
    required this.item,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticOut,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _spinAgain() {
    Navigator.pop(context);
  }

  void _viewDetails() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailScreen(item: widget.item),
      ),
    );
  }

  Future<void> _addToFavorites() async {
    final provider = context.read<RouletteProvider>();
    await provider.addToFavorites();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('result.add_favorite'.tr()),
          backgroundColor: AppTheme.primaryColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.darkBackground,
              AppTheme.primaryDark.withOpacity(0.3),
              AppTheme.darkBackground,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Close button
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                  color: AppTheme.textMuted,
                ),
              ),

              const Spacer(),

              // Result reveal
              AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return Opacity(
                    opacity: _fadeAnimation.value,
                    child: Transform.scale(
                      scale: _scaleAnimation.value,
                      child: child,
                    ),
                  );
                },
                child: _buildResultCard(),
              ),

              const Spacer(),

              // Action buttons
              _buildActionButtons(),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          // "Your pick is..." text
          Text(
            'result.your_pick'.tr(),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 24),

          // Poster with glow effect
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.4),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
                BoxShadow(
                  color: AppTheme.accentGold.withOpacity(0.2),
                  blurRadius: 50,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: widget.item.posterPath != null
                  ? CachedNetworkImage(
                      imageUrl: ApiConstants.posterUrl(widget.item.posterPath),
                      width: 200,
                      height: 300,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        width: 200,
                        height: 300,
                        color: AppTheme.darkCard,
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        width: 200,
                        height: 300,
                        color: AppTheme.darkCard,
                        child: const Icon(
                          Icons.movie,
                          size: 64,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    )
                  : Container(
                      width: 200,
                      height: 300,
                      color: AppTheme.darkCard,
                      child: const Icon(
                        Icons.movie,
                        size: 64,
                        color: AppTheme.textMuted,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 24),

          // Title
          Text(
            widget.item.title,
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),

          // Rating and type badge
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Rating
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.accentGold.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star,
                      color: AppTheme.accentGold,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.item.voteAverage.toStringAsFixed(1),
                      style: const TextStyle(
                        color: AppTheme.accentGold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Type badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      widget.item.isMovie ? Icons.movie : Icons.tv,
                      color: AppTheme.primaryLight,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.item.isMovie
                          ? 'filters.movies'.tr()
                          : 'filters.series'.tr(),
                      style: const TextStyle(
                        color: AppTheme.primaryLight,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          // View Details button
          ElevatedButton(
            onPressed: _viewDetails,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 56),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.info_outline),
                const SizedBox(width: 8),
                Text(
                  'result.view_details'.tr(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Spin Again and Favorite buttons
          Row(
            children: [
              // Spin Again
              Expanded(
                child: OutlinedButton(
                  onPressed: _spinAgain,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 50),
                    side: const BorderSide(color: AppTheme.primaryLight),
                    foregroundColor: AppTheme.primaryLight,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.refresh, size: 20),
                      const SizedBox(width: 8),
                      Text('result.spin_again'.tr()),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Add to Favorites
              IconButton(
                onPressed: _addToFavorites,
                style: IconButton.styleFrom(
                  backgroundColor: AppTheme.darkCard,
                  minimumSize: const Size(50, 50),
                ),
                icon: const Icon(
                  Icons.favorite_border,
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
