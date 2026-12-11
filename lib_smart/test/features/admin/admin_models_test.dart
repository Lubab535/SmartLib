import 'package:flutter_test/flutter_test.dart';
import 'package:lib_smart/features/admin/books/data/models/admin_book_model.dart';
import 'package:lib_smart/features/admin/loan_requests/data/models/admin_transaction_model.dart';

void main() {
  test('book resource retains stock, category, and cover URL', () {
    final book = AdminBookModel.fromJson({
      'id': 7,
      'category_id': 2,
      'title': 'Bumi Manusia',
      'author': 'Pramoedya Ananta Toer',
      'publisher': 'Hasta Mitra',
      'publish_year': 1980,
      'isbn': '9789799731234',
      'stock': 5,
      'cover_url': 'http://localhost/storage/books/cover.jpg',
    });

    expect(book.categoryId, 2);
    expect(book.stock, 5);
    expect(book.coverUrl, contains('cover.jpg'));
  });

  test('admin transaction resource parses nested books and server fine', () {
    final transaction = AdminTransactionModel.fromJson({
      'id': 11,
      'user_id': 4,
      'status': 'late',
      'loan_date': '2026-11-01',
      'due_date': '2026-11-05',
      'return_date': '2026-11-08',
      'fine_amount': '3000.00',
      'is_overdue': false,
      'late_days': 3,
      'estimated_fine': '3000.00',
      'details': [
        {
          'item_id': 7,
          'quantity': 1,
          'return_condition': 'Baik',
          'item': {
            'title': 'Bumi Manusia',
            'author': 'Pramoedya Ananta Toer',
            'cover_url': null,
          },
        },
      ],
    });

    expect(transaction.userId, 4);
    expect(transaction.status, 'late');
    expect(transaction.fineAmount, 3000);
    expect(transaction.isOverdue, isFalse);
    expect(transaction.lateDays, 3);
    expect(transaction.estimatedFine, 3000);
    expect(transaction.details.single.book?.title, 'Bumi Manusia');
  });

  test('admin transaction overdue fields default when API values are null', () {
    final transaction = AdminTransactionModel.fromJson({
      'id': 12,
      'user_id': 4,
      'status': 'late',
      'is_overdue': null,
      'late_days': null,
      'estimated_fine': null,
    });

    expect(transaction.isOverdue, isFalse);
    expect(transaction.lateDays, 0);
    expect(transaction.estimatedFine, 0);
  });
}
