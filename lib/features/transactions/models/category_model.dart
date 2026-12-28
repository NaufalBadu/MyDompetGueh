import '../../../core/models/transaction_type.dart';

class CategoryModel {
  const CategoryModel({
    this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.type,
    this.isDefault = false,
  });

  factory CategoryModel.fromMap(Map<String, Object?> map) => CategoryModel(
        id: map['id'] as int,
        name: map['name'] as String,
        icon: map['icon'] as String,
        color: map['color'] as String,
        type: TransactionType.values.byName(map['type'] as String),
        isDefault: map['is_default'] == 1,
      );

  final int? id;
  final String name;
  final String icon;
  final String color;
  final TransactionType type;
  final bool isDefault;

  Map<String, Object?> toMap() => {
        'id': ?id,
        'name': name,
        'icon': icon,
        'color': color,
        'type': type.name,
        'is_default': isDefault ? 1 : 0,
      };
}
