import 'dart:math';
import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../models/tv_series.dart';
import '../models/filter_options.dart';
import '../services/tmdb_service.dart';
import '../services/hive_service.dart';

/// Represents a roulette item (either Movie or TvSeries)
class RouletteItem {
  final int id;
  final String title;
  final String? posterPath;
  final double voteAverage;
  final bool isMovie;
  final dynamic originalData;

  RouletteItem({
    required this.id,
    required this.title,
    this.posterPath,
    required this.voteAverage,
    required this.isMovie,
    required this.originalData,
  });

  factory RouletteItem.fromMovie(Movie movie) {
    return RouletteItem(
      id: movie.id,
      title: movie.title,
      posterPath: movie.posterPath,
      voteAverage: movie.voteAverage,
      isMovie: true,
      originalData: movie,
    );
  }

  factory RouletteItem.fromSeries(TvSeries series) {
    return RouletteItem(
      id: series.id,
      title: series.name,
      posterPath: series.posterPath,
      voteAverage: series.voteAverage,
      isMovie: false,
      originalData: series,
    );
  }
}

/// Provider for managing roulette state and spinning logic
class RouletteProvider extends ChangeNotifier {
  final TmdbService _tmdbService;
  final HiveService _hiveService;

  List<RouletteItem> _items = [];
  RouletteItem? _selectedItem;
  bool _isLoading = false;
  bool _isSpinning = false;
  String? _error;
  int _selectedIndex = 0;

  RouletteProvider({
    required TmdbService tmdbService,
    required HiveService hiveService,
  })  : _tmdbService = tmdbService,
        _hiveService = hiveService;

  // Getters
  List<RouletteItem> get items => _items;
  RouletteItem? get selectedItem => _selectedItem;
  bool get isLoading => _isLoading;
  bool get isSpinning => _isSpinning;
  String? get error => _error;
  int get selectedIndex => _selectedIndex;
  bool get hasItems => _items.isNotEmpty;

  /// Fetch items from TMDB based on current filters
  Future<void> fetchItems(FilterOptions filters) async {
    _isLoading = true;
    _error = null;
    _selectedItem = null;
    notifyListeners();

    try {
      final results = await _tmdbService.fetchForRoulette(
        filters: filters,
        maxItems: 20,
      );

      _items = results.map((item) {
        if (item is Movie) {
          return RouletteItem.fromMovie(item);
        } else if (item is TvSeries) {
          return RouletteItem.fromSeries(item);
        }
        throw Exception('Unknown item type');
      }).toList();

      // Shuffle for randomness
      _items.shuffle(Random());
    } catch (e) {
      _error = e.toString();
      _items = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Start spinning the roulette
  Future<void> spin() async {
    if (_items.isEmpty || _isSpinning) return;

    _isSpinning = true;
    _selectedItem = null;
    notifyListeners();

    // Generate random winning index
    final random = Random();
    _selectedIndex = random.nextInt(_items.length);
  }

  /// Called when spin animation completes
  void onSpinComplete() {
    _isSpinning = false;
    _selectedItem = _items[_selectedIndex];
    
    // Add to history
    _addToHistory(_selectedItem!);
    
    notifyListeners();
  }

  /// Add selected item to history
  Future<void> _addToHistory(RouletteItem item) async {
    try {
      await _hiveService.addToHistory(
        id: item.id,
        title: item.title,
        isMovie: item.isMovie,
        posterPath: item.posterPath,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      // Silent fail for history
    }
  }

  /// Add current item to favorites
  Future<void> addToFavorites() async {
    if (_selectedItem == null) return;

    try {
      if (_selectedItem!.isMovie) {
        await _hiveService.addMovieToFavorites(
          _selectedItem!.originalData as Movie,
        );
      } else {
        await _hiveService.addSeriesToFavorites(
          _selectedItem!.originalData as TvSeries,
        );
      }
    } catch (e) {
      _error = 'Failed to add to favorites';
      notifyListeners();
    }
  }

  /// Check if current item is favorite
  bool isCurrentFavorite() {
    if (_selectedItem == null) return false;
    final key = _selectedItem!.isMovie
        ? 'movie_${_selectedItem!.id}'
        : 'series_${_selectedItem!.id}';
    return _hiveService.isFavorite(key);
  }

  /// Clear selection and reset
  void reset() {
    _selectedItem = null;
    _selectedIndex = 0;
    notifyListeners();
  }

  /// Clear all items
  void clearItems() {
    _items = [];
    _selectedItem = null;
    _selectedIndex = 0;
    _error = null;
    notifyListeners();
  }
}
