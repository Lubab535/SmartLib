import 'package:flutter_test/flutter_test.dart';
import 'package:lib_smart/core/network/api_page.dart';
import 'package:lib_smart/features/catalog/data/models/category_model.dart';
import 'package:lib_smart/features/catalog/data/models/item_model.dart';
import 'package:lib_smart/features/dashboard/data/models/dashboard_model.dart';
import 'package:lib_smart/features/loans/data/models/loan_model.dart';
import 'package:lib_smart/features/notifications/data/models/notification_model.dart';

void main() {
  group('API response models', () {
    test('parses Laravel pagination metadata and keeps later-page state', () {
      final page = ApiPage<int>.fromJson({
        'data': [
          {'id': 42},
        ],
        'meta': {'current_page': 2, 'last_page': 4},
      }, (json) => json['id'] as int);

      expect(page.items, [42]);
      expect(page.currentPage, 2);
      expect(page.hasMore, isTrue);
    });

    test('parses book details and nested category from the API resource', () {
      final book = ItemModel.fromJson({
        'id': 8,
        'category_id': 3,
        'title': 'Laut Bercerita',
        'author': 'Leila S. Chudori',
        'publisher': 'Kepustakaan Populer Gramedia',
        'publish_year': 2017,
        'isbn': '9786024246945',
        'stock': 0,
        'cover_url': null,
        'category': {'id': 3, 'name': 'Novel', 'description': null},
      });

      expect(book.stock, 0);
      expect(book.coverUrl, isNull);
      expect(book.category, isA<CategoryModel>());
      expect(book.category?.name, 'Novel');
    });

    test(
      'parses loan due date, nested book, status, and string fine amount',
      () {
        final loan = LoanModel.fromJson({
          'id': 19,
          'status': 'late',
          'loan_date': '2026-11-01',
          'due_date': '2026-11-10',
          'return_date': '2026-11-12',
          'fine_amount': '2000.00',
          'is_overdue': false,
          'late_days': 2,
          'estimated_fine': '2000.00',
          'details': [
            {
              'item_id': 8,
              'quantity': 1,
              'return_condition': 'Baik',
              'item': {
                'title': 'Laut Bercerita',
                'author': 'Leila S. Chudori',
                'cover_url': null,
              },
            },
          ],
        });

        expect(loan.status, 'late');
        expect(loan.dueDate, DateTime(2026, 11, 10));
        expect(loan.fineAmount, 2000);
        expect(loan.isOverdue, isFalse);
        expect(loan.lateDays, 2);
        expect(loan.estimatedFine, 2000);
        expect(loan.details.single.book?.title, 'Laut Bercerita');
      },
    );

    test('uses safe defaults for missing overdue estimate fields', () {
      final loan = LoanModel.fromJson({
        'id': 20,
        'status': 'borrowed',
        'is_overdue': null,
        'late_days': null,
        'estimated_fine': null,
      });

      expect(loan.isOverdue, isFalse);
      expect(loan.lateDays, 0);
      expect(loan.estimatedFine, 0);
    });

    test(
      'parses unread dashboard count and marks notification read locally',
      () {
        final dashboard = DashboardModel.fromJson({
          'active_loans': 2,
          'pending_loans': 1,
          'unread_notifications': 4,
          'nearest_due': {'transaction_id': 19, 'due_date': '2026-12-10'},
        });
        final notification = NotificationModel.fromJson({
          'id': 5,
          'title': 'Peminjaman disetujui',
          'message': 'Pengajuan peminjaman buku Anda telah disetujui.',
          'type': 'approval',
          'is_read': false,
          'transaction_id': 19,
          'created_at': '2026-12-01T10:00:00.000000Z',
        });

        expect(dashboard.unreadNotifications, 4);
        expect(dashboard.nearestDueTransactionId, 19);
        expect(notification.isRead, isFalse);
        expect(notification.markRead().isRead, isTrue);
      },
    );
  });
}
