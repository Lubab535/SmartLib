import 'package:flutter/material.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/core/utils/currency_formatter.dart';
import 'package:lib_smart/features/loans/data/models/loan_model.dart';
import 'package:lib_smart/shared/widgets/overdue_notice.dart';
import 'package:lib_smart/shared/widgets/status_badge.dart';

class LoanCard extends StatelessWidget {
  const LoanCard({required this.loan, required this.onTap, super.key});

  final LoanModel loan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = loan.details.isEmpty
        ? 'Peminjaman #${loan.id}'
        : loan.details.first.book?.title ?? 'Peminjaman #${loan.id}';
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingMedium),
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
              StatusBadge(status: loan.status),
              const SizedBox(height: AppTheme.spacingSmall),
              Text(
                'Jatuh tempo: ${loan.dueDate == null ? '-' : _formatDate(loan.dueDate!)}',
              ),
              if (loan.isOverdue && loan.returnDate == null) ...[
                const SizedBox(height: AppTheme.spacingSmall),
                OverdueNotice(
                  lateDays: loan.lateDays,
                  estimatedFine: loan.estimatedFine,
                ),
              ] else if (loan.fineAmount > 0) ...[
                const SizedBox(height: AppTheme.spacingSmall),
                Text(
                  'Denda ${formatRupiah(loan.fineAmount)}',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}
