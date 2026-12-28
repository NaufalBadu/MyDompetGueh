class AppUser {
  const AppUser({this.id, required this.name, required this.createdAt});

  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
        id: map['id'] as int,
        name: map['name'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
      );

  final int? id;
  final String name;
  final DateTime createdAt;

  Map<String, Object?> toMap() => {
        'id': ?id,
        'name': name,
        'created_at': createdAt.toIso8601String(),
      };
}
