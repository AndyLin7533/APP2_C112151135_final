class CategoryModel {
  final int? id;
  final String name;
  final String type; // 'income' or 'expense'
  final int sortOrder;

  const CategoryModel({
    this.id,
    required this.name,
    required this.type,
    this.sortOrder = 0,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'type': type,
        'sort_order': sortOrder,
      };

  factory CategoryModel.fromMap(Map<String, dynamic> map) => CategoryModel(
        id: map['id'] as int,
        name: map['name'] as String,
        type: map['type'] as String? ?? 'expense',
        sortOrder: (map['sort_order'] as int?) ?? 0,
      );
}
