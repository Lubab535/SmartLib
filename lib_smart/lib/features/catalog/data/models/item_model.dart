import 'package:lib_smart/features/catalog/data/models/category_model.dart';

class ItemModel {
  const ItemModel({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.author,
    required this.publisher,
    required this.stock,
    this.publishYear,
    this.isbn,
    this.coverUrl,
    this.category,
  });

  final int id;
  final int categoryId;
  final String title;
  final String author;
  final String publisher;
  final int stock;
  final int? publishYear;
  final String? isbn;
  final String? coverUrl;
  final CategoryModel? category;

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final categoryId = json['category_id'];
    final stock = json['stock'];
    if (id is! num ||
        categoryId is! num ||
        stock is! num ||
        json['title'] is! String ||
        json['author'] is! String ||
        json['publisher'] is! String) {
      throw const FormatException('Data buku dari server tidak valid.');
    }

    final rawCategory = json['category'];
    return ItemModel(
      id: id.toInt(),
      categoryId: categoryId.toInt(),
      title: json['title'] as String,
      author: json['author'] as String,
      publisher: json['publisher'] as String,
      stock: stock.toInt(),
      publishYear: (json['publish_year'] as num?)?.toInt(),
      isbn: json['isbn'] as String?,
      coverUrl: json['cover_url'] as String?,
      category: rawCategory is Map
          ? CategoryModel.fromJson(Map<String, dynamic>.from(rawCategory))
          : null,
    );
  }
}
