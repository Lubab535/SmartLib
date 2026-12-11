class LoanBookModel {
  const LoanBookModel({required this.title, this.author, this.coverUrl});

  final String title;
  final String? author;
  final String? coverUrl;

  factory LoanBookModel.fromJson(Map<String, dynamic> json) {
    return LoanBookModel(
      title: json['title'] as String? ?? 'Buku tidak tersedia',
      author: json['author'] as String?,
      coverUrl: json['cover_url'] as String?,
    );
  }
}

class LoanDetailModel {
  const LoanDetailModel({
    required this.itemId,
    required this.quantity,
    this.book,
    this.returnCondition,
  });

  final int itemId;
  final int quantity;
  final LoanBookModel? book;
  final String? returnCondition;

  factory LoanDetailModel.fromJson(Map<String, dynamic> json) {
    final itemId = json['item_id'];
    final quantity = json['quantity'];
    final rawItem = json['item'];
    return LoanDetailModel(
      itemId: itemId is num ? itemId.toInt() : 0,
      quantity: quantity is num ? quantity.toInt() : 0,
      returnCondition: json['return_condition'] as String?,
      book: rawItem is Map
          ? LoanBookModel.fromJson(Map<String, dynamic>.from(rawItem))
          : null,
    );
  }
}

class LoanModel {
  const LoanModel({
    required this.id,
    required this.status,
    required this.fineAmount,
    required this.isOverdue,
    required this.lateDays,
    required this.estimatedFine,
    this.loanDate,
    this.dueDate,
    this.returnDate,
    this.details = const [],
  });

  final int id;
  final String status;
  final double fineAmount;
  final bool isOverdue;
  final int lateDays;
  final double estimatedFine;
  final DateTime? loanDate;
  final DateTime? dueDate;
  final DateTime? returnDate;
  final List<LoanDetailModel> details;

  String get statusLabel => switch (status) {
    'pending' => 'Menunggu persetujuan',
    'borrowed' => 'Sedang dipinjam',
    'returned' => 'Dikembalikan',
    'late' => 'Terlambat',
    'rejected' => 'Ditolak',
    _ => status,
  };

  factory LoanModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! num || json['status'] is! String) {
      throw const FormatException('Data transaksi dari server tidak valid.');
    }
    final rawDetails = json['details'];
    final details = rawDetails is List
        ? rawDetails
              .whereType<Map>()
              .map(
                (detail) =>
                    LoanDetailModel.fromJson(Map<String, dynamic>.from(detail)),
              )
              .toList()
        : <LoanDetailModel>[];

    return LoanModel(
      id: id.toInt(),
      status: json['status'] as String,
      fineAmount: _number(json['fine_amount']),
      isOverdue: json['is_overdue'] == true,
      lateDays: _integer(json['late_days']),
      estimatedFine: _number(json['estimated_fine'] ?? json['fine_amount']),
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

  static int _integer(dynamic value) {
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }
}
