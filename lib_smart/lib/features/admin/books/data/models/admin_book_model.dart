class AdminBookModel {
  const AdminBookModel({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.author,
    required this.publisher,
    required this.publishYear,
    required this.isbn,
    required this.stock,
    this.coverUrl,
  });

  final int id;
  final int categoryId;
  final String title;
  final String author;
  final String publisher;
  final int publishYear;
  final String isbn;
  final int stock;
  final String? coverUrl;

  factory AdminBookModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final categoryId = json['category_id'];
    final publishYear = json['publish_year'];
    final stock = json['stock'];
    if (id is! num ||
        categoryId is! num ||
        publishYear is! num ||
        stock is! num ||
        json['title'] is! String ||
        json['author'] is! String ||
        json['publisher'] is! String ||
        json['isbn'] is! String) {
      throw const FormatException('Data buku dari server tidak valid.');
    }

    return AdminBookModel(
      id: id.toInt(),
      categoryId: categoryId.toInt(),
      title: json['title'] as String,
      author: json['author'] as String,
      publisher: json['publisher'] as String,
      publishYear: publishYear.toInt(),
      isbn: json['isbn'] as String,
      stock: stock.toInt(),
      coverUrl: json['cover_url'] as String?,
    );
  }
}
