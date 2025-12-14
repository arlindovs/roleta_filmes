import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../models/genre.dart';
import '../models/movie.dart';
import '../models/tv_series.dart';
import '../models/person.dart';
import '../models/filter_options.dart';

/// Service for interacting with TMDB API
class TmdbService {
  late final Dio _dio;

  TmdbService() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      queryParameters: ApiConstants.defaultParams,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));
  }

  /// Update language for API requests
  void setLanguage(String languageCode) {
    _dio.options.queryParameters['language'] = languageCode;
  }

  /// Get list of movie genres
  Future<List<Genre>> getMovieGenres() async {
    try {
      final response = await _dio.get(ApiConstants.movieGenres);
      final List<dynamic> genresJson = response.data['genres'];
      return genresJson.map((json) => Genre.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load movie genres: $e');
    }
  }

  /// Get list of TV genres
  Future<List<Genre>> getTvGenres() async {
    try {
      final response = await _dio.get(ApiConstants.tvGenres);
      final List<dynamic> genresJson = response.data['genres'];
      return genresJson.map((json) => Genre.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load TV genres: $e');
    }
  }

  /// Get all genres (merged movie and TV)
  Future<List<Genre>> getAllGenres() async {
    try {
      final movieGenres = await getMovieGenres();
      final tvGenres = await getTvGenres();
      
      // Merge and remove duplicates
      final allGenres = <int, Genre>{};
      for (final genre in [...movieGenres, ...tvGenres]) {
        allGenres[genre.id] = genre;
      }
      
      return allGenres.values.toList()..sort((a, b) => a.name.compareTo(b.name));
    } catch (e) {
      throw Exception('Failed to load genres: $e');
    }
  }

  /// Search for a person (actor/director)
  Future<List<Person>> searchPerson(String query) async {
    if (query.trim().isEmpty) return [];
    
    try {
      final response = await _dio.get(
        ApiConstants.searchPerson,
        queryParameters: {'query': query},
      );
      final List<dynamic> results = response.data['results'];
      return results.map((json) => Person.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to search person: $e');
    }
  }

  /// Discover movies based on filters
  Future<List<Movie>> discoverMovies({
    FilterOptions filters = const FilterOptions(),
    int page = 1,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'sort_by': filters.sortBy ?? 'popularity.desc',
      };

      // Add genre filter
      if (filters.genreIdsString != null) {
        params['with_genres'] = filters.genreIdsString;
      }

      // Add year filter
      if (filters.yearFrom != null) {
        params['primary_release_date.gte'] = '${filters.yearFrom}-01-01';
      }
      if (filters.yearTo != null) {
        params['primary_release_date.lte'] = '${filters.yearTo}-12-31';
      }

      // Add rating filter
      if (filters.minRating != null) {
        params['vote_average.gte'] = filters.minRating;
        params['vote_count.gte'] = 50; // Ensure meaningful ratings
      }

      // Add actor filter
      if (filters.actorIdsString != null) {
        params['with_cast'] = filters.actorIdsString;
      }

      final response = await _dio.get(
        ApiConstants.discoverMovie,
        queryParameters: params,
      );

      final List<dynamic> results = response.data['results'];
      return results.map((json) => Movie.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to discover movies: $e');
    }
  }

  /// Discover TV series based on filters
  Future<List<TvSeries>> discoverTvSeries({
    FilterOptions filters = const FilterOptions(),
    int page = 1,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'sort_by': filters.sortBy ?? 'popularity.desc',
      };

      // Add genre filter
      if (filters.genreIdsString != null) {
        params['with_genres'] = filters.genreIdsString;
      }

      // Add year filter
      if (filters.yearFrom != null) {
        params['first_air_date.gte'] = '${filters.yearFrom}-01-01';
      }
      if (filters.yearTo != null) {
        params['first_air_date.lte'] = '${filters.yearTo}-12-31';
      }

      // Add rating filter
      if (filters.minRating != null) {
        params['vote_average.gte'] = filters.minRating;
        params['vote_count.gte'] = 50;
      }

      final response = await _dio.get(
        ApiConstants.discoverTv,
        queryParameters: params,
      );

      final List<dynamic> results = response.data['results'];
      return results.map((json) => TvSeries.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to discover TV series: $e');
    }
  }

  /// Get movie details by ID
  Future<Movie> getMovieDetails(int movieId) async {
    try {
      final response = await _dio.get('${ApiConstants.movieDetails}/$movieId');
      return Movie.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to get movie details: $e');
    }
  }

  /// Get TV series details by ID
  Future<TvSeries> getTvSeriesDetails(int seriesId) async {
    try {
      final response = await _dio.get('${ApiConstants.tvDetails}/$seriesId');
      return TvSeries.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to get TV series details: $e');
    }
  }

  /// Fetch random content based on filters for the roulette
  Future<List<dynamic>> fetchForRoulette({
    required FilterOptions filters,
    int maxItems = 20,
  }) async {
    final List<dynamic> items = [];

    try {
      // Fetch based on media type preference
      if (filters.mediaType == MediaType.movie ||
          filters.mediaType == MediaType.both) {
        final movies = await discoverMovies(filters: filters);
        items.addAll(movies);
      }

      if (filters.mediaType == MediaType.tvSeries ||
          filters.mediaType == MediaType.both) {
        final series = await discoverTvSeries(filters: filters);
        items.addAll(series);
      }

      // Shuffle and limit results
      items.shuffle();
      return items.take(maxItems).toList();
    } catch (e) {
      throw Exception('Failed to fetch roulette content: $e');
    }
  }
}
