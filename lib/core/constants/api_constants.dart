/// TMDB API Constants
class ApiConstants {
  ApiConstants._();

  /// Base URL for TMDB API v3
  static const String baseUrl = 'https://api.themoviedb.org/3';

  /// TMDB API Key - Replace with your own key from https://www.themoviedb.org/settings/api
  /// TODO: Replace with your TMDB API key
  static const String apiKey = 'YOUR_TMDB_API_KEY_HERE';

  /// Base URL for TMDB images
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p';

  /// Image sizes
  static const String posterSize = 'w500';
  static const String backdropSize = 'w780';
  static const String profileSize = 'w185';

  /// Full image URLs
  static String posterUrl(String? path) =>
      path != null ? '$imageBaseUrl/$posterSize$path' : '';

  static String backdropUrl(String? path) =>
      path != null ? '$imageBaseUrl/$backdropSize$path' : '';

  static String profileUrl(String? path) =>
      path != null ? '$imageBaseUrl/$profileSize$path' : '';

  /// API Endpoints
  static const String discoverMovie = '/discover/movie';
  static const String discoverTv = '/discover/tv';
  static const String movieGenres = '/genre/movie/list';
  static const String tvGenres = '/genre/tv/list';
  static const String searchPerson = '/search/person';
  static const String movieDetails = '/movie'; // + /{id}
  static const String tvDetails = '/tv'; // + /{id}

  /// Default query parameters
  static Map<String, dynamic> get defaultParams => {
        'api_key': apiKey,
        'language': 'pt-BR',
      };
}
