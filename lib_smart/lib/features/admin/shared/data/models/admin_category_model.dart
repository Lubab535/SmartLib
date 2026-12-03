class AdminCategoryModel {
  const AdminCategoryModel({
    required this.id,
    required this.name,
    this.description,
  });

  final int id;
  final String name;
  final String? description;

  factory AdminCategoryModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! num || json['name'] is! String) {
      throw const FormatException('Data kategori dari server tidak valid.');
    }

    return AdminCategoryModel(
      id: id.toInt(),
      name: json['name'] as String,
      description: json['description'] as String?,
    );
  }
}
