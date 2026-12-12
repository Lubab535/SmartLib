import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_smart/features/loans/data/models/loan_model.dart';
import 'package:lib_smart/features/loans/presentation/widgets/loan_card.dart';

void main() {
  testWidgets('active late loan shows cover, progress, and fine estimate', (
    tester,
  ) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final loan = LoanModel(
      id: 8,
      status: 'late',
      fineAmount: 0,
      isOverdue: true,
      lateDays: 3,
      estimatedFine: 3000,
      loanDate: today.subtract(const Duration(days: 10)),
      dueDate: today.subtract(const Duration(days: 3)),
      details: const [
        LoanDetailModel(
          itemId: 2,
          quantity: 1,
          book: LoanBookModel(title: 'Buku Jatuh Tempo'),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LoanCard(loan: loan, onTap: _noop),
        ),
      ),
    );

    expect(find.text('Buku Jatuh Tempo'), findsOneWidget);
    expect(find.textContaining('Dipinjam:'), findsOneWidget);
    expect(find.textContaining('Jatuh tempo:'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('Terlambat 3 hari'), findsOneWidget);
    expect(
      find.text('Terlambat 3 hari - estimasi denda Rp 3.000'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

void _noop() {}
