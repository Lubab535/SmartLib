import 'package:flutter/material.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/core/utils/currency_formatter.dart';
import 'package:lib_smart/core/utils/date_formatter.dart';
import 'package:lib_smart/features/admin/loan_requests/data/models/admin_transaction_model.dart';

class AdminTransactionCard extends StatelessWidget {
  const AdminTransactionCard({
    required this.transaction,
    this.actions,
    super.key,
  });

  final AdminTransactionModel transaction;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final title = transaction.details.isEmpty
        ? 'Transaksi #${transaction.id}'
        : transaction.details
              .map((detail) => detail.book?.title ?? 'Buku')
              .join(', ');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingSmall),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                'Transaksi #${transaction.id} • Anggota #${transaction.userId}\n'
                'Status: ${transaction.statusLabel}\n'
                'Jatuh tempo: ${transaction.dueDate == null ? '-' : formatDate(transaction.dueDate!)}'
                '${transaction.isOverdue ? '\nTerlambat ${transaction.lateDays} hari • Estimasi denda ${formatRupiah(transaction.estimatedFine)}' : ''}',
              ),
              isThreeLine: true,
            ),
            ?actions,
          ],
        ),
      ),
    );
  }
}
