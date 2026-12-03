import 'package:flutter/material.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/loans/data/models/loan_model.dart';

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
      child: ListTile(
        onTap: onTap,
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: AppTheme.spacingSmall),
          child: Text(
            'Jatuh tempo: ${loan.dueDate == null ? '-' : _formatDate(loan.dueDate!)}',
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(loan.statusLabel, style: Theme.of(context).textTheme.labelSmall),
            if (loan.fineAmount > 0)
              Text(
                'Denda Rp ${loan.fineAmount.toStringAsFixed(0)}',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}
