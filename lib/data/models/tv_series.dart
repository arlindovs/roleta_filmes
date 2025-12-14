import 'package:hive/hive.dart';

part 'tv_series.g.dart';

/// TV Series model from TMDB API
@HiveType(typeId: 1)
class TvSeries {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String overview;

  @HiveField(3)
  final String? posterPath;

  @HiveField(4)
  final String? backdropPath;

  @HiveField(5)
  final double voteAverage;

  @HiveField(6)
  final int voteCount;

  @HiveField(7)
  final String? firstAirDate;

  @HiveField(8)
  final List<int> genreIds;

  @HiveField(9)
  final double popularity;

  @HiveField(10)
  final int? numberOfSeasons;

  @HiveField(11)
  final int? numberOfEpisodes;

  const TvSeries({
    required this.id,
    required this.name,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    required this.voteAverage,
    required this.voteCount,
    this.firstAirDate,
    required this.genreIds,
    required this.popularity,
    this.numberOfSeasons,
    this.numberOfEpisodes,
  });

  factory TvSeries.fromJson(Map<String, dynamic> json) {
    return TvSeries(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      overview: json['overview'] as String? ?? '',
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      voteCount: json['vote_count'] as int? ?? 0,
      firstAirDate: json['first_air_date'] as String?,
      genreIds: (json['genre_ids'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          [],
      popularity: (json['popularity'] as num?)?.toDouble() ?? 0.0,
      numberOfSeasons: json['number_of_seasons'] as int?,
      numberOfEpisodes: json['number_of_episodes'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'overview': overview,
      'poster_path': posterPath,
      'backdrop_path': backdropPath,
      'vote_average': voteAverage,
      'vote_count': voteCount,
      'first_air_date': firstAirDate,
      'genre_ids': genreIds,
      'popularity': popularity,
      'number_of_seasons': numberOfSeasons,
      'number_of_episodes': numberOfEpisodes,
    };
  }

  /// Get the year from first air date
  String? get releaseYear {
    if (firstAirDate == null || firstAirDate!.isEmpty) return null;
    return firstAirDate!.split('-').first;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TvSeries && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
