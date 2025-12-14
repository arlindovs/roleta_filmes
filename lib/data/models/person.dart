import 'package:hive/hive.dart';

part 'person.g.dart';

/// Person model for actors/directors from TMDB
@HiveType(typeId: 3)
class Person {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String? profilePath;

  @HiveField(3)
  final String? knownForDepartment;

  @HiveField(4)
  final double popularity;

  const Person({
    required this.id,
    required this.name,
    this.profilePath,
    this.knownForDepartment,
    required this.popularity,
  });

  factory Person.fromJson(Map<String, dynamic> json) {
    return Person(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      profilePath: json['profile_path'] as String?,
      knownForDepartment: json['known_for_department'] as String?,
      popularity: (json['popularity'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'profile_path': profilePath,
      'known_for_department': knownForDepartment,
      'popularity': popularity,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Person && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
