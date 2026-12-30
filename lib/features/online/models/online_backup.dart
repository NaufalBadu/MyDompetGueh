/// Satu cadangan di server, tanpa isinya.
class OnlineBackup {
  const OnlineBackup({
    required this.id,
    required this.name,
    required this.size,
    required this.createdAt,
  });

  factory OnlineBackup.fromMap(Map<String, Object?> map) => OnlineBackup(
        id: map['id'] as int,
        name: map['name'] as String,
        size: map['size'] as int,
        createdAt: DateTime.parse(map['createdAt'] as String).toLocal(),
      );

  final int id;
  final String name;

  /// Ukuran dalam byte.
  final int size;
  final DateTime createdAt;
}
