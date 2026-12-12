import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_smart/features/loans/data/models/loan_model.dart';
import 'package:lib_smart/features/loans/presentation/screens/loan_history_screen.dart';
import 'package:lib_smart/features/loans/providers/loans_provider.dart';

class _LoansWithHistoryNotifier extends LoansNotifier {
  @override
  Future<LoansState> build() async => LoansState(
    loans: [
      _loan(1, 'returned', 'Buku Selesai'),
      _loan(2, 'late', 'Buku Terlambat'),
      _loan(3, 'pending', 'Buku Menunggu'),
    ],
  );
}

void main() {
  testWidgets('history shows active transactions before completed loans', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 1200);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [loansProvider.overrideWith(_LoansWithHistoryNotifier.new)],
        child: const MaterialApp(home: LoanHistoryScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final pendingSection = tester.getTopLeft(find.text('Menunggu persetujuan'));
    final activeSection = tester.getTopLeft(find.text('Sedang dipinjam'));
    final completedSection = tester.getTopLeft(find.text('Riwayat selesai'));

    expect(pendingSection.dy, lessThan(activeSection.dy));
    expect(activeSection.dy, lessThan(completedSection.dy));
    expect(find.byType(RefreshIndicator), findsOneWidget);
    expect(find.text('Buku Menunggu'), findsOneWidget);
    expect(find.text('Buku Terlambat'), findsOneWidget);
    expect(find.text('Buku Selesai'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

LoanModel _loan(int id, String status, String title) {
  return LoanModel(
    id: id,
    status: status,
    fineAmount: 0,
    isOverdue: status == 'late',
    lateDays: status == 'late' ? 2 : 0,
    estimatedFine: status == 'late' ? 2000 : 0,
    details: [
      LoanDetailModel(
        itemId: id,
        quantity: 1,
        book: LoanBookModel(title: title),
      ),
    ],
  );
}
