import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_smart/features/admin/loan_requests/data/models/admin_transaction_model.dart';
import 'package:lib_smart/features/admin/returns/presentation/widgets/return_loan_dialog.dart';

void main() {
  testWidgets(
    'return cannot be recorded until each book condition is entered',
    (tester) async {
      var submitted = false;
      const transaction = AdminTransactionModel(
        id: 11,
        userId: 4,
        status: 'borrowed',
        fineAmount: 0,
        isOverdue: false,
        lateDays: 0,
        estimatedFine: 0,
        details: [
          AdminTransactionDetailModel(
            itemId: 7,
            quantity: 1,
            book: AdminTransactionBookModel(title: 'Bumi Manusia'),
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (context) => ReturnLoanDialog(
                    transaction: transaction,
                    onSubmit: (conditions) async {
                      submitted = true;
                      return transaction;
                    },
                  ),
                ),
                child: const Text('Open return form'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open return form'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Catat Pengembalian'));
      await tester.pumpAndSettle();

      expect(submitted, isFalse);
      expect(find.text('Kondisi buku wajib diisi.'), findsOneWidget);
    },
  );
}
