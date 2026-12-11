import 'package:flutter/material.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/core/utils/date_formatter.dart';
import 'package:lib_smart/features/admin/loan_requests/data/models/admin_transaction_model.dart';
import 'package:lib_smart/shared/widgets/overdue_notice.dart';
import 'package:lib_smart/shared/widgets/status_badge.dart';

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
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppTheme.spacingSmall),
            Wrap(
              spacing: AppTheme.spacingSmall,
              runSpacing: AppTheme.spacingSmall,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusBadge(status: transaction.status),
                Text(
                  'Transaksi #${transaction.id} • Anggota #${transaction.userId}',
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingSmall),
            Text(
              'Jatuh tempo: ${transaction.dueDate == null ? '-' : formatDate(transaction.dueDate!)}',
            ),
            if (transaction.isOverdue && transaction.returnDate == null) ...[
              const SizedBox(height: AppTheme.spacingSmall),
              OverdueNotice(
                lateDays: transaction.lateDays,
                estimatedFine: transaction.estimatedFine,
              ),
            ],
            if (actions != null) ...[
              const SizedBox(height: AppTheme.spacingSmall),
              actions!,
            ],
          ],
        ),
      ),
    );
  }
}
