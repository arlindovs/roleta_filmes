import 'package:hive_flutter/hive_flutter.dart';
import '../models/movie.dart';
import '../models/tv_series.dart';
import '../models/genre.dart';
import '../models/person.dart';
import '../models/movie.g.dart';
import '../models/tv_series.g.dart';
import '../models/genre.g.dart';
import '../models/person.g.dart';

/// Service for local data persistence using Hive
class HiveService {
  static const String genresBoxName = 'genres';
  static const String favoritesBoxName = 'favorites';
  static const String historyBoxName = 'history';
  static const String settingsBoxName = 'settings';

  late Box<Genre> _genresBox;
  late Box<dynamic> _favoritesBox;
  late Box<dynamic> _historyBox;
  late Box<dynamic> _settingsBox;

  /// Initialize Hive and open boxes
  Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(MovieAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(TvSeriesAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(GenreAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(PersonAdapter());
    }

    _genresBox = await Hive.openBox<Genre>(genresBoxName);
    _favoritesBox = await Hive.openBox(favoritesBoxName);
    _historyBox = await Hive.openBox(historyBoxName);
    _settingsBox = await Hive.openBox(settingsBoxName);
  }

  // ===================
  // GENRES
  // ===================

  /// Cache genres locally
  Future<void> cacheGenres(List<Genre> genres) async {
    await _genresBox.clear();
    for (final genre in genres) {
      await _genresBox.put(genre.id, genre);
    }
  }

  /// Get cached genres
  List<Genre> getCachedGenres() {
    return _genresBox.values.toList();
  }

  /// Check if genres are cached
  bool hasGenresCache() {
    return _genresBox.isNotEmpty;
  }

  // ===================
  // FAVORITES
  // ===================

  /// Add movie to favorites
  Future<void> addMovieToFavorites(Movie movie) async {
    await _favoritesBox.put('movie_${movie.id}', movie.toJson());
  }

  /// Add TV series to favorites
  Future<void> addSeriesToFavorites(TvSeries series) async {
    await _favoritesBox.put('series_${series.id}', series.toJson());
  }

  /// Remove from favorites
  Future<void> removeFromFavorites(String key) async {
    await _favoritesBox.delete(key);
  }

  /// Check if item is favorite
  bool isFavorite(String key) {
    return _favoritesBox.containsKey(key);
  }

  /// Get all favorite movies
  List<Movie> getFavoriteMovies() {
    final favorites = <Movie>[];
    for (final key in _favoritesBox.keys) {
      if (key.toString().startsWith('movie_')) {
        final json = _favoritesBox.get(key) as Map<dynamic, dynamic>;
        favorites.add(Movie.fromJson(Map<String, dynamic>.from(json)));
      }
    }
    return favorites;
  }

  /// Get all favorite series
  List<TvSeries> getFavoriteSeries() {
    final favorites = <TvSeries>[];
    for (final key in _favoritesBox.keys) {
      if (key.toString().startsWith('series_')) {
        final json = _favoritesBox.get(key) as Map<dynamic, dynamic>;
        favorites.add(TvSeries.fromJson(Map<String, dynamic>.from(json)));
      }
    }
    return favorites;
  }

  // ===================
  // HISTORY
  // ===================

  /// Add item to spin history
  Future<void> addToHistory({
    required int id,
    required String title,
    required bool isMovie,
    required String? posterPath,
    required DateTime timestamp,
  }) async {
    final historyItem = {
      'id': id,
      'title': title,
      'isMovie': isMovie,
      'posterPath': posterPath,
      'timestamp': timestamp.toIso8601String(),
    };
    
    // Keep only last 50 items
    if (_historyBox.length >= 50) {
      await _historyBox.deleteAt(0);
    }
    
    await _historyBox.add(historyItem);
  }

  /// Get spin history
  List<Map<String, dynamic>> getHistory() {
    return _historyBox.values
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList()
        .reversed
        .toList();
  }

  /// Clear history
  Future<void> clearHistory() async {
    await _historyBox.clear();
  }

  // ===================
  // SETTINGS
  // ===================

  /// Save a setting
  Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  /// Get a setting
  T? getSetting<T>(String key, [T? defaultValue]) {
    return _settingsBox.get(key, defaultValue: defaultValue) as T?;
  }

  /// Get current language setting
  String getLanguage() {
    return _settingsBox.get('language', defaultValue: 'pt-BR') as String;
  }

  /// Save language setting
  Future<void> saveLanguage(String languageCode) async {
    await _settingsBox.put('language', languageCode);
  }

  /// Get dark mode setting
  bool isDarkMode() {
    return _settingsBox.get('darkMode', defaultValue: true) as bool;
  }

  /// Save dark mode setting
  Future<void> saveDarkMode(bool value) async {
    await _settingsBox.put('darkMode', value);
  }

  /// Close all boxes
  Future<void> close() async {
    await Hive.close();
  }
}
