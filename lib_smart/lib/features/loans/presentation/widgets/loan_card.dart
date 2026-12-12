import 'package:flutter/material.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/core/utils/currency_formatter.dart';
import 'package:lib_smart/core/utils/date_formatter.dart';
import 'package:lib_smart/features/loans/data/models/loan_model.dart';
import 'package:lib_smart/shared/widgets/book_cover_image.dart';
import 'package:lib_smart/shared/widgets/overdue_notice.dart';
import 'package:lib_smart/shared/widgets/status_badge.dart';

class LoanCard extends StatelessWidget {
  const LoanCard({required this.loan, required this.onTap, super.key});

  final LoanModel loan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = loan.details.isEmpty
        ? 'Peminjaman #${loan.id}'
        : loan.details.first.book?.title ?? 'Peminjaman #${loan.id}';
    final coverUrl = loan.details.isEmpty
        ? null
        : loan.details.first.book?.coverUrl;
    final isOverdue = loan.isOverdue && loan.returnDate == null;
    final progress = _loanProgress;
    final dueText = loan.dueDate == null ? '-' : formatDate(loan.dueDate!);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingSmall),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(
                      AppTheme.radiusBookCover,
                    ),
                    child: SizedBox(
                      width: AppTheme.catalogListCoverWidth,
                      height: AppTheme.catalogListCoverHeight,
                      child: BookCoverImage(imageUrl: coverUrl),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingMedium),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppTheme.spacingSmall),
                        StatusBadge(status: loan.status),
                        const SizedBox(height: AppTheme.spacingSmall),
                        Text(
                          'Dipinjam: ${loan.loanDate == null ? '-' : formatDate(loan.loanDate!)}',
                          style: theme.textTheme.bodySmall,
                        ),
                        Text(
                          'Jatuh tempo: $dueText',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (progress != null) ...[
                const SizedBox(height: AppTheme.spacingSmall),
                Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: progress,
                        color: isOverdue
                            ? theme.colorScheme.error
                            : theme.colorScheme.primary,
                        backgroundColor: isOverdue
                            ? theme.colorScheme.errorContainer
                            : theme.colorScheme.surfaceContainerHigh,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacingSmall),
                    Text(
                      _remainingText,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isOverdue ? theme.colorScheme.error : null,
                      ),
                    ),
                  ],
                ),
              ],
              if (isOverdue) ...[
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

  double? get _loanProgress {
    if (loan.loanDate == null ||
        loan.dueDate == null ||
        (loan.status != 'borrowed' && loan.status != 'late')) {
      return null;
    }

    final startDate = DateUtils.dateOnly(loan.loanDate!);
    final dueDate = DateUtils.dateOnly(loan.dueDate!);
    final durationDays = dueDate.difference(startDate).inDays;
    if (durationDays <= 0) {
      return null;
    }

    final elapsedDays = DateUtils.dateOnly(DateTime.now())
        .difference(startDate)
        .inDays;
    return (elapsedDays / durationDays).clamp(0, 1).toDouble();
  }

  String get _remainingText {
    final dueDate = loan.dueDate;
    if (dueDate == null) {
      return '';
    }

    final daysRemaining = DateUtils.dateOnly(dueDate)
        .difference(DateUtils.dateOnly(DateTime.now()))
        .inDays;
    if (daysRemaining < 0) {
      return 'Terlambat ${-daysRemaining} hari';
    }
    if (daysRemaining == 0) {
      return 'Jatuh tempo hari ini';
    }
    return 'Sisa $daysRemaining hari';
  }
}
