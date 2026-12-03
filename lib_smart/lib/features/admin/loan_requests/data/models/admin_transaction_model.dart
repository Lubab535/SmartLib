class AdminTransactionBookModel {
  const AdminTransactionBookModel({
    required this.title,
    this.author,
    this.coverUrl,
  });

  final String title;
  final String? author;
  final String? coverUrl;

  factory AdminTransactionBookModel.fromJson(Map<String, dynamic> json) {
    return AdminTransactionBookModel(
      title: json['title'] as String? ?? 'Buku tidak tersedia',
      author: json['author'] as String?,
      coverUrl: json['cover_url'] as String?,
    );
  }
}

class AdminTransactionDetailModel {
  const AdminTransactionDetailModel({
    required this.itemId,
    required this.quantity,
    this.book,
    this.returnCondition,
  });

  final int itemId;
  final int quantity;
  final AdminTransactionBookModel? book;
  final String? returnCondition;

  factory AdminTransactionDetailModel.fromJson(Map<String, dynamic> json) {
    final itemId = json['item_id'];
    final quantity = json['quantity'];
    final item = json['item'];
    return AdminTransactionDetailModel(
      itemId: itemId is num ? itemId.toInt() : 0,
      quantity: quantity is num ? quantity.toInt() : 0,
      book: item is Map
          ? AdminTransactionBookModel.fromJson(
              Map<String, dynamic>.from(item),
            )
          : null,
      returnCondition: json['return_condition'] as String?,
    );
  }
}

class AdminTransactionModel {
  const AdminTransactionModel({
    required this.id,
    required this.userId,
    required this.status,
    required this.fineAmount,
    this.loanDate,
    this.dueDate,
    this.returnDate,
    this.details = const [],
  });

  final int id;
  final int userId;
  final String status;
  final double fineAmount;
  final DateTime? loanDate;
  final DateTime? dueDate;
  final DateTime? returnDate;
  final List<AdminTransactionDetailModel> details;

  String get statusLabel => switch (status) {
    'pending' => 'Menunggu persetujuan',
    'borrowed' => 'Sedang dipinjam',
    'returned' => 'Dikembalikan',
    'late' => 'Terlambat',
    'rejected' => 'Ditolak',
    _ => status,
  };

  factory AdminTransactionModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final userId = json['user_id'];
    if (id is! num || userId is! num || json['status'] is! String) {
      throw const FormatException('Data transaksi dari server tidak valid.');
    }

    final rawDetails = json['details'];
    final details = rawDetails is List
        ? rawDetails
              .whereType<Map>()
              .map(
                (detail) => AdminTransactionDetailModel.fromJson(
                  Map<String, dynamic>.from(detail),
                ),
              )
              .toList()
        : <AdminTransactionDetailModel>[];

    return AdminTransactionModel(
      id: id.toInt(),
      userId: userId.toInt(),
      status: json['status'] as String,
      fineAmount: _number(json['fine_amount']),
      loanDate: _date(json['loan_date']),
      dueDate: _date(json['due_date']),
      returnDate: _date(json['return_date']),
      details: details,
    );
  }

  static DateTime? _date(dynamic value) {
    return value is String ? DateTime.tryParse(value) : null;
  }

  static double _number(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value) ?? 0;
    }
    return 0;
  }
}
