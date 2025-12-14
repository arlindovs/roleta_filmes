import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/filter_options.dart';
import '../../data/models/genre.dart';
import '../../data/models/person.dart';
import '../providers/filter_provider.dart';

/// Screen for configuring filters
class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  final TextEditingController _actorSearchController = TextEditingController();
  late int _yearFrom;
  late int _yearTo;
  late double _minRating;

  @override
  void initState() {
    super.initState();
    final filters = context.read<FilterProvider>().filters;
    _yearFrom = filters.yearFrom ?? 1970;
    _yearTo = filters.yearTo ?? DateTime.now().year;
    _minRating = filters.minRating ?? 0.0;
  }

  @override
  void dispose() {
    _actorSearchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    Navigator.pop(context, true);
  }

  void _clearFilters() {
    context.read<FilterProvider>().clearFilters();
    setState(() {
      _yearFrom = 1970;
      _yearTo = DateTime.now().year;
      _minRating = 0.0;
    });
    _actorSearchController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('filters.title'.tr()),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context, false),
        ),
        actions: [
          TextButton(
            onPressed: _clearFilters,
            child: Text(
              'filters.clear'.tr(),
              style: const TextStyle(color: AppTheme.accentGold),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Media Type Section
            _buildSectionTitle('filters.media_type'.tr()),
            _buildMediaTypeSelector(),
            const SizedBox(height: 24),

            // Genres Section
            _buildSectionTitle('filters.genres'.tr()),
            _buildGenresSection(),
            const SizedBox(height: 24),

            // Year Range Section
            _buildSectionTitle('filters.year_range'.tr()),
            _buildYearRangeSlider(),
            const SizedBox(height: 24),

            // Rating Section
            _buildSectionTitle('filters.min_rating'.tr()),
            _buildRatingSlider(),
            const SizedBox(height: 24),

            // Actor Search Section
            _buildSectionTitle('filters.search_actor'.tr()),
            _buildActorSearch(),
            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: _buildApplyButton(),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }

  Widget _buildMediaTypeSelector() {
    return Consumer<FilterProvider>(
      builder: (context, provider, _) {
        return Row(
          children: [
            _buildMediaTypeChip(
              label: 'filters.movies'.tr(),
              type: MediaType.movie,
              selected: provider.filters.mediaType == MediaType.movie,
              icon: Icons.movie,
            ),
            const SizedBox(width: 8),
            _buildMediaTypeChip(
              label: 'filters.series'.tr(),
              type: MediaType.tvSeries,
              selected: provider.filters.mediaType == MediaType.tvSeries,
              icon: Icons.tv,
            ),
            const SizedBox(width: 8),
            _buildMediaTypeChip(
              label: 'filters.both'.tr(),
              type: MediaType.both,
              selected: provider.filters.mediaType == MediaType.both,
              icon: Icons.video_library,
            ),
          ],
        );
      },
    );
  }

  Widget _buildMediaTypeChip({
    required String label,
    required MediaType type,
    required bool selected,
    required IconData icon,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () => context.read<FilterProvider>().setMediaType(type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppTheme.primaryColor : AppTheme.darkCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppTheme.primaryLight : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: selected ? Colors.white : AppTheme.textMuted,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : AppTheme.textMuted,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenresSection() {
    return Consumer<FilterProvider>(
      builder: (context, provider, _) {
        if (provider.isLoadingGenres) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(color: AppTheme.primaryColor),
            ),
          );
        }

        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: provider.availableGenres.map((genre) {
            final isSelected = provider.filters.selectedGenres.contains(genre);
            return FilterChip(
              label: Text(genre.name),
              selected: isSelected,
              onSelected: (_) => provider.toggleGenre(genre),
              selectedColor: AppTheme.primaryColor,
              checkmarkColor: Colors.white,
              backgroundColor: AppTheme.darkCard,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textLight,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected ? AppTheme.primaryLight : Colors.transparent,
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildYearRangeSlider() {
    final currentYear = DateTime.now().year;

    return Consumer<FilterProvider>(
      builder: (context, provider, _) {
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${'filters.year_from'.tr()}: $_yearFrom',
                  style: const TextStyle(color: AppTheme.textMuted),
                ),
                Text(
                  '${'filters.year_to'.tr()}: $_yearTo',
                  style: const TextStyle(color: AppTheme.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 8),
            RangeSlider(
              values: RangeValues(_yearFrom.toDouble(), _yearTo.toDouble()),
              min: 1900,
              max: currentYear.toDouble(),
              divisions: currentYear - 1900,
              activeColor: AppTheme.primaryColor,
              inactiveColor: AppTheme.darkCard,
              onChanged: (values) {
                setState(() {
                  _yearFrom = values.start.round();
                  _yearTo = values.end.round();
                });
              },
              onChangeEnd: (values) {
                provider.setYearRange(values.start.round(), values.end.round());
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildRatingSlider() {
    return Consumer<FilterProvider>(
      builder: (context, provider, _) {
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.star, color: AppTheme.accentGold, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      _minRating.toStringAsFixed(1),
                      style: const TextStyle(
                        color: AppTheme.textLight,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Text(
                  '/10',
                  style: TextStyle(color: AppTheme.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                thumbShape: _StarThumbShape(),
              ),
              child: Slider(
                value: _minRating,
                min: 0,
                max: 10,
                divisions: 20,
                activeColor: AppTheme.accentGold,
                inactiveColor: AppTheme.darkCard,
                onChanged: (value) {
                  setState(() {
                    _minRating = value;
                  });
                },
                onChangeEnd: (value) {
                  provider.setMinRating(value > 0 ? value : null);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildActorSearch() {
    return Consumer<FilterProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search input
            TextField(
              controller: _actorSearchController,
              decoration: InputDecoration(
                hintText: 'filters.search_actor'.tr(),
                prefixIcon: const Icon(Icons.search, color: AppTheme.textMuted),
                suffixIcon: _actorSearchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: AppTheme.textMuted),
                        onPressed: () {
                          _actorSearchController.clear();
                          provider.clearSearch();
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                provider.searchPerson(value);
              },
            ),
            const SizedBox(height: 12),

            // Search results
            if (provider.isSearchingPerson)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: CircularProgressIndicator(color: AppTheme.primaryColor),
                ),
              )
            else if (provider.searchedPersons.isNotEmpty)
              Container(
                constraints: const BoxConstraints(maxHeight: 150),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: provider.searchedPersons.length,
                  itemBuilder: (context, index) {
                    final person = provider.searchedPersons[index];
                    return ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.darkCard,
                        child: const Icon(Icons.person, color: AppTheme.textMuted),
                      ),
                      title: Text(person.name),
                      subtitle: Text(
                        person.knownForDepartment ?? '',
                        style: const TextStyle(color: AppTheme.textMuted),
                      ),
                      onTap: () {
                        provider.addActor(person);
                        _actorSearchController.clear();
                        provider.clearSearch();
                      },
                    );
                  },
                ),
              ),

            // Selected actors
            if (provider.filters.selectedActors.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: provider.filters.selectedActors.map((person) {
                  return Chip(
                    avatar: const CircleAvatar(
                      backgroundColor: AppTheme.primaryDark,
                      child: Icon(Icons.person, size: 16, color: Colors.white),
                    ),
                    label: Text(person.name),
                    onDeleted: () => provider.removeActor(person),
                    deleteIconColor: Colors.white70,
                    backgroundColor: AppTheme.primaryColor,
                    labelStyle: const TextStyle(color: Colors.white),
                  );
                }).toList(),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildApplyButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkSurface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: ElevatedButton(
          onPressed: _applyFilters,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 56),
          ),
          child: Text(
            'filters.apply'.tr(),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom star-shaped thumb for rating slider
class _StarThumbShape extends SliderComponentShape {
  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return const Size(24, 24);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    final paint = Paint()
      ..color = AppTheme.accentGold
      ..style = PaintingStyle.fill;

    // Draw a simple circle with star icon
    canvas.drawCircle(center, 12, paint);

    // Draw star icon
    final textPainter = TextPainter(
      text: const TextSpan(
        text: '★',
        style: TextStyle(
          color: Colors.white,
          fontSize: 14,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(center.dx - 7, center.dy - 8),
    );
  }
}
