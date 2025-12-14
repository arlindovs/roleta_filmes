import 'package:flutter/material.dart';
import '../models/filter_options.dart';
import '../models/genre.dart';
import '../models/person.dart';
import '../services/tmdb_service.dart';
import '../services/hive_service.dart';

/// Provider for managing filter state
class FilterProvider extends ChangeNotifier {
  final TmdbService _tmdbService;
  final HiveService _hiveService;

  FilterOptions _filters = const FilterOptions();
  List<Genre> _availableGenres = [];
  List<Person> _searchedPersons = [];
  bool _isLoadingGenres = false;
  bool _isSearchingPerson = false;
  String? _error;

  FilterProvider({
    required TmdbService tmdbService,
    required HiveService hiveService,
  })  : _tmdbService = tmdbService,
        _hiveService = hiveService;

  // Getters
  FilterOptions get filters => _filters;
  List<Genre> get availableGenres => _availableGenres;
  List<Person> get searchedPersons => _searchedPersons;
  bool get isLoadingGenres => _isLoadingGenres;
  bool get isSearchingPerson => _isSearchingPerson;
  String? get error => _error;
  bool get hasActiveFilters => _filters.hasActiveFilters;
  int get activeFilterCount => _filters.activeFilterCount;

  /// Load genres from API or cache
  Future<void> loadGenres() async {
    _isLoadingGenres = true;
    _error = null;
    notifyListeners();

    try {
      // Try cache first
      if (_hiveService.hasGenresCache()) {
        _availableGenres = _hiveService.getCachedGenres();
        _isLoadingGenres = false;
        notifyListeners();
      }

      // Fetch from API and update cache
      final genres = await _tmdbService.getAllGenres();
      _availableGenres = genres;
      await _hiveService.cacheGenres(genres);
    } catch (e) {
      _error = e.toString();
      // Fall back to cache if available
      if (_availableGenres.isEmpty && _hiveService.hasGenresCache()) {
        _availableGenres = _hiveService.getCachedGenres();
      }
    } finally {
      _isLoadingGenres = false;
      notifyListeners();
    }
  }

  /// Search for persons (actors)
  Future<void> searchPerson(String query) async {
    if (query.trim().isEmpty) {
      _searchedPersons = [];
      notifyListeners();
      return;
    }

    _isSearchingPerson = true;
    notifyListeners();

    try {
      _searchedPersons = await _tmdbService.searchPerson(query);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isSearchingPerson = false;
      notifyListeners();
    }
  }

  /// Update media type filter
  void setMediaType(MediaType type) {
    _filters = _filters.copyWith(mediaType: type);
    notifyListeners();
  }

  /// Toggle genre selection
  void toggleGenre(Genre genre) {
    final currentGenres = List<Genre>.from(_filters.selectedGenres);
    if (currentGenres.contains(genre)) {
      currentGenres.remove(genre);
    } else {
      currentGenres.add(genre);
    }
    _filters = _filters.copyWith(selectedGenres: currentGenres);
    notifyListeners();
  }

  /// Set year range
  void setYearRange(int? from, int? to) {
    _filters = _filters.copyWith(
      yearFrom: from,
      yearTo: to,
      clearYearFrom: from == null,
      clearYearTo: to == null,
    );
    notifyListeners();
  }

  /// Set minimum rating
  void setMinRating(double? rating) {
    _filters = _filters.copyWith(
      minRating: rating,
      clearMinRating: rating == null,
    );
    notifyListeners();
  }

  /// Add actor to filter
  void addActor(Person person) {
    final currentActors = List<Person>.from(_filters.selectedActors);
    if (!currentActors.contains(person)) {
      currentActors.add(person);
      _filters = _filters.copyWith(selectedActors: currentActors);
      notifyListeners();
    }
  }

  /// Remove actor from filter
  void removeActor(Person person) {
    final currentActors = List<Person>.from(_filters.selectedActors);
    currentActors.remove(person);
    _filters = _filters.copyWith(selectedActors: currentActors);
    notifyListeners();
  }

  /// Clear all filters
  void clearFilters() {
    _filters = const FilterOptions();
    _searchedPersons = [];
    notifyListeners();
  }

  /// Clear search results
  void clearSearch() {
    _searchedPersons = [];
    notifyListeners();
  }
}
