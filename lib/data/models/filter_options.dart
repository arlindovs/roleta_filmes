import 'genre.dart';
import 'person.dart';

/// Enum for media type selection
enum MediaType {
  movie,
  tvSeries,
  both,
}

/// Filter options for discovering movies/series
class FilterOptions {
  final MediaType mediaType;
  final List<Genre> selectedGenres;
  final int? yearFrom;
  final int? yearTo;
  final double? minRating;
  final List<Person> selectedActors;
  final String? sortBy;

  const FilterOptions({
    this.mediaType = MediaType.both,
    this.selectedGenres = const [],
    this.yearFrom,
    this.yearTo,
    this.minRating,
    this.selectedActors = const [],
    this.sortBy,
  });

  /// Create a copy with updated values
  FilterOptions copyWith({
    MediaType? mediaType,
    List<Genre>? selectedGenres,
    int? yearFrom,
    int? yearTo,
    double? minRating,
    List<Person>? selectedActors,
    String? sortBy,
    bool clearYearFrom = false,
    bool clearYearTo = false,
    bool clearMinRating = false,
  }) {
    return FilterOptions(
      mediaType: mediaType ?? this.mediaType,
      selectedGenres: selectedGenres ?? this.selectedGenres,
      yearFrom: clearYearFrom ? null : (yearFrom ?? this.yearFrom),
      yearTo: clearYearTo ? null : (yearTo ?? this.yearTo),
      minRating: clearMinRating ? null : (minRating ?? this.minRating),
      selectedActors: selectedActors ?? this.selectedActors,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  /// Check if any filters are active
  bool get hasActiveFilters {
    return selectedGenres.isNotEmpty ||
        yearFrom != null ||
        yearTo != null ||
        minRating != null ||
        selectedActors.isNotEmpty ||
        mediaType != MediaType.both;
  }

  /// Count of active filters
  int get activeFilterCount {
    int count = 0;
    if (selectedGenres.isNotEmpty) count++;
    if (yearFrom != null || yearTo != null) count++;
    if (minRating != null) count++;
    if (selectedActors.isNotEmpty) count++;
    if (mediaType != MediaType.both) count++;
    return count;
  }

  /// Clear all filters
  FilterOptions clear() {
    return const FilterOptions();
  }

  /// Convert genres to comma-separated IDs for API
  String? get genreIdsString {
    if (selectedGenres.isEmpty) return null;
    return selectedGenres.map((g) => g.id).join(',');
  }

  /// Convert actors to comma-separated IDs for API
  String? get actorIdsString {
    if (selectedActors.isEmpty) return null;
    return selectedActors.map((a) => a.id).join(',');
  }

  @override
  String toString() {
    return 'FilterOptions(mediaType: $mediaType, genres: ${selectedGenres.length}, '
        'years: $yearFrom-$yearTo, minRating: $minRating, actors: ${selectedActors.length})';
  }
}
