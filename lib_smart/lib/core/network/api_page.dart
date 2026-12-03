class ApiPage<T> {
  const ApiPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
  });

  final List<T> items;
  final int currentPage;
  final int lastPage;

  bool get hasMore => currentPage < lastPage;

  factory ApiPage.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) parseItem,
  ) {
    final rawItems = json['data'];
    final meta = json['meta'];
    if (rawItems is! List || meta is! Map) {
      throw const FormatException('Format data halaman dari server tidak valid.');
    }

    return ApiPage<T>(
      items: rawItems.map((item) {
        if (item is! Map) {
          throw const FormatException('Data daftar dari server tidak valid.');
        }
        return parseItem(Map<String, dynamic>.from(item));
      }).toList(),
      currentPage: _readPage(meta['current_page']),
      lastPage: _readPage(meta['last_page']),
    );
  }

  static int _readPage(dynamic value) {
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value) ?? 1;
    }
    return 1;
  }
}
