class DashboardModel {
  const DashboardModel({
    required this.activeLoans,
    required this.pendingLoans,
    required this.unreadNotifications,
    required this.totalBooks,
    required this.totalCategories,
    required this.pendingRequests,
    required this.borrowedBooks,
    required this.lateTransactions,
    this.nearestDue,
    this.nearestDueTransactionId,
  });

  final int activeLoans;
  final int pendingLoans;
  final int unreadNotifications;
  final int totalBooks;
  final int totalCategories;
  final int pendingRequests;
  final int borrowedBooks;
  final int lateTransactions;
  final DateTime? nearestDue;
  final int? nearestDueTransactionId;

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    final nearestDue = json['nearest_due'];
    return DashboardModel(
      activeLoans: _number(json['active_loans']),
      pendingLoans: _number(json['pending_loans']),
      unreadNotifications: _number(json['unread_notifications']),
      totalBooks: _number(json['total_books']),
      totalCategories: _number(json['total_categories']),
      pendingRequests: _number(json['pending_requests']),
      borrowedBooks: _number(json['borrowed_books']),
      lateTransactions: _number(json['late_transactions']),
      nearestDue: nearestDue is Map && nearestDue['due_date'] is String
          ? DateTime.tryParse(nearestDue['due_date'] as String)
          : null,
      nearestDueTransactionId: nearestDue is Map && nearestDue['transaction_id'] is num
          ? (nearestDue['transaction_id'] as num).toInt()
          : null,
    );
  }

  static int _number(dynamic value) => value is num ? value.toInt() : 0;
}
