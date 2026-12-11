import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_smart/shared/widgets/status_badge.dart';

void main() {
  testWidgets('renders localized status labels', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Wrap(
            children: const [
              StatusBadge(status: 'pending'),
              StatusBadge(status: 'borrowed'),
              StatusBadge(status: 'late'),
              StatusBadge(status: 'returned'),
              StatusBadge(status: 'rejected'),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Menunggu'), findsOneWidget);
    expect(find.text('Dipinjam'), findsOneWidget);
    expect(find.text('Terlambat'), findsOneWidget);
    expect(find.text('Dikembalikan'), findsOneWidget);
    expect(find.text('Ditolak'), findsOneWidget);
  });
}
