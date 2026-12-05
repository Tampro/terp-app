class CategoryModel {
  final String? id;
  final String? name;

  /// #rrggbb or null
  final String? color;

  const CategoryModel({this.id, this.name, this.color});

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
    id: json['id']?.toString(),
    name: json['name']?.toString(),
    color: json['color']?.toString(),
  );

  static List<CategoryModel> listFromJson(Object? raw) => raw is List
      ? raw
            .whereType<Map<String, dynamic>>()
            .map(CategoryModel.fromJson)
            .toList()
      : const [];
}
