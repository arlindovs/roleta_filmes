import 'package:flutter/material.dart';
import 'package:flutter_fortune_wheel/flutter_fortune_wheel.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:async';

import '../../core/constants/api_constants.dart';
import '../../core/theme/app_theme.dart';
import '../providers/filter_provider.dart';
import '../providers/roulette_provider.dart';
import '../widgets/spin_button.dart';
import 'filter_screen.dart';
import 'result_screen.dart';

/// Home screen with the main roulette wheel
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final StreamController<int> _selectedController = StreamController<int>();

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _selectedController.close();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    final filterProvider = context.read<FilterProvider>();
    await filterProvider.loadGenres();
    
    // Load initial items
    final rouletteProvider = context.read<RouletteProvider>();
    await rouletteProvider.fetchItems(filterProvider.filters);
  }

  void _onSpinPressed() async {
    final filterProvider = context.read<FilterProvider>();
    final rouletteProvider = context.read<RouletteProvider>();

    // Fetch items if not already loaded
    if (!rouletteProvider.hasItems) {
      await rouletteProvider.fetchItems(filterProvider.filters);
    }

    if (!rouletteProvider.hasItems) {
      _showNoResultsDialog();
      return;
    }

    // Start spin
    await rouletteProvider.spin();
    _selectedController.add(rouletteProvider.selectedIndex);
  }

  void _showNoResultsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkCard,
        title: Text('result.no_results'.tr()),
        content: Text('result.try_different_filters'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('common.back'.tr()),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToFilters();
            },
            child: Text('home.configure_filters'.tr()),
          ),
        ],
      ),
    );
  }

  void _navigateToFilters() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const FilterScreen()),
    );

    if (result == true && mounted) {
      // Filters were applied, refetch items
      final filterProvider = context.read<FilterProvider>();
      final rouletteProvider = context.read<RouletteProvider>();
      await rouletteProvider.fetchItems(filterProvider.filters);
    }
  }

  void _onSpinComplete() {
    final rouletteProvider = context.read<RouletteProvider>();
    rouletteProvider.onSpinComplete();

    // Navigate to result screen
    if (rouletteProvider.selectedItem != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(
            item: rouletteProvider.selectedItem!,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),
            
            // Active filters indicator
            _buildFiltersIndicator(),
            
            // Roulette wheel
            Expanded(child: _buildRouletteSection()),
            
            // Spin button
            _buildSpinButton(),
            
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          Text(
            'home.title'.tr(),
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
              fontWeight: FontWeight.bold,
              foreground: Paint()
                ..shader = const LinearGradient(
                  colors: [AppTheme.primaryColor, AppTheme.accentGold],
                ).createShader(const Rect.fromLTWH(0, 0, 200, 50)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'home.subtitle'.tr(),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersIndicator() {
    return Consumer<FilterProvider>(
      builder: (context, provider, _) {
        final hasFilters = provider.hasActiveFilters;
        final count = provider.activeFilterCount;

        return GestureDetector(
          onTap: _navigateToFilters,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppTheme.darkCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasFilters ? AppTheme.primaryColor : Colors.transparent,
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.tune,
                  color: hasFilters ? AppTheme.primaryColor : AppTheme.textMuted,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  hasFilters
                      ? 'home.filters_active'.tr(args: [count.toString()])
                      : 'home.configure_filters'.tr(),
                  style: TextStyle(
                    color: hasFilters ? AppTheme.primaryLight : AppTheme.textMuted,
                    fontWeight: hasFilters ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.chevron_right,
                  color: AppTheme.textMuted,
                  size: 20,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRouletteSection() {
    return Consumer<RouletteProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppTheme.primaryColor,
            ),
          );
        }

        if (provider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  color: Colors.red.shade400,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  'common.error'.tr(),
                  style: const TextStyle(color: AppTheme.textMuted),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loadInitialData,
                  child: Text('common.retry'.tr()),
                ),
              ],
            ),
          );
        }

        if (!provider.hasItems) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.movie_filter,
                  color: AppTheme.textMuted,
                  size: 64,
                ),
                const SizedBox(height: 16),
                Text(
                  'home.configure_filters'.tr(),
                  style: const TextStyle(color: AppTheme.textMuted),
                ),
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: FortuneWheel(
            selected: _selectedController.stream,
            animateFirst: false,
            duration: const Duration(seconds: 4),
            onAnimationEnd: _onSpinComplete,
            physics: CircularPanPhysics(
              duration: const Duration(seconds: 1),
              curve: Curves.decelerate,
            ),
            onFling: () {
              _onSpinPressed();
            },
            indicators: const [
              FortuneIndicator(
                alignment: Alignment.topCenter,
                child: TriangleIndicator(
                  color: AppTheme.accentGold,
                  width: 30,
                  height: 40,
                ),
              ),
            ],
            styleStrategy: UniformStyleStrategy(
              borderColor: AppTheme.darkBackground,
              borderWidth: 3,
            ),
            items: provider.items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final color = AppTheme.rouletteGradient[
                  index % AppTheme.rouletteGradient.length];

              return FortuneItem(
                style: FortuneItemStyle(
                  color: color,
                  borderColor: AppTheme.darkBackground,
                  borderWidth: 2,
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: 40),
                  child: Row(
                    children: [
                      if (item.posterPath != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Image.network(
                            ApiConstants.posterUrl(item.posterPath),
                            width: 30,
                            height: 45,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.movie,
                              size: 24,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildSpinButton() {
    return Consumer<RouletteProvider>(
      builder: (context, provider, _) {
        return SpinButton(
          onPressed: provider.isSpinning || provider.isLoading
              ? null
              : _onSpinPressed,
          isLoading: provider.isLoading,
          isSpinning: provider.isSpinning,
        );
      },
    );
  }
}
