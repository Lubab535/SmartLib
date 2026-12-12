import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_smart/features/notifications/data/models/notification_model.dart';
import 'package:lib_smart/features/notifications/presentation/widgets/notification_card.dart';

void main() {
  testWidgets('notification card shows approval icon, unread dot, and age', (
    tester,
  ) async {
    final notification = NotificationModel(
      id: 1,
      title: 'Peminjaman disetujui',
      message: 'Buku siap diambil.',
      type: 'approval',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NotificationCard(notification: notification, onTap: _noop),
        ),
      ),
    );

    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    expect(find.text('2 jam lalu'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('notification-unread-indicator')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('rejected approval notification uses rejection styling', (
    tester,
  ) async {
    const notification = NotificationModel(
      id: 2,
      title: 'Pengajuan ditolak',
      message: 'Permohonan tidak disetujui.',
      type: 'approval',
      isRead: true,
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: NotificationCard(notification: notification, onTap: _noop),
        ),
      ),
    );

    expect(find.byIcon(Icons.cancel_outlined), findsOneWidget);
    expect(
      find.byKey(const ValueKey('notification-unread-indicator')),
      findsNothing,
    );
  });
}

void _noop() {}
