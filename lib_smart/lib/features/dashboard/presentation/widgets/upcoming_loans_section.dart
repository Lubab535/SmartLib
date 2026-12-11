import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/core/utils/currency_formatter.dart';
import 'package:lib_smart/core/utils/date_formatter.dart';
import 'package:lib_smart/features/loans/data/models/loan_model.dart';
import 'package:lib_smart/features/loans/providers/loans_provider.dart';
import 'package:lib_smart/shared/widgets/app_card.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/section_header.dart';
import 'package:lib_smart/shared/widgets/status_badge.dart';

class UpcomingLoansSection extends ConsumerWidget {
  const UpcomingLoansSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loans = ref.watch(loansProvider);
    if (loans.hasError) {
      final error = loans.error;
      return ErrorView(
        message: error is ApiException
            ? error.message
            : 'Pinjaman terdekat belum dapat dimuat.',
        onRetry: () => ref.read(loansProvider.notifier).refresh(),
      );
    }

    final activeLoans = loans.asData?.value.loans
        .where(
          (loan) =>
              loan.returnDate == null &&
              (loan.status == 'borrowed' || loan.status == 'late'),
        )
        .toList();
    if (activeLoans == null || activeLoans.isEmpty) {
      return const SizedBox.shrink();
    }

    activeLoans.sort((left, right) {
      final leftDueDate = left.dueDate;
      final rightDueDate = right.dueDate;
      if (leftDueDate == null) {
        return rightDueDate == null ? 0 : 1;
      }
      if (rightDueDate == null) {
        return -1;
      }
      return leftDueDate.compareTo(rightDueDate);
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Jatuh tempo segera',
          actionLabel: 'Lihat semua',
          onAction: () => context.go('/loans'),
        ),
        const SizedBox(height: AppTheme.spacingSmall),
        SizedBox(
          height: AppTheme.spacingXLarge * 4,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: activeLoans.length > 5 ? 5 : activeLoans.length,
            separatorBuilder: (context, index) =>
                const SizedBox(width: AppTheme.spacingSmall),
            itemBuilder: (context, index) {
              return _UpcomingLoanCard(loan: activeLoans[index]);
            },
          ),
        ),
      ],
    );
  }
}

class _UpcomingLoanCard extends StatelessWidget {
  const _UpcomingLoanCard({required this.loan});

  final LoanModel loan;

  @override
  Widget build(BuildContext context) {
    final title = loan.details.isEmpty
        ? 'Peminjaman #${loan.id}'
        : loan.details.first.book?.title ?? 'Peminjaman #${loan.id}';
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: 260,
      child: AppCard(
        onTap: () => context.push('/loans/${loan.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusBadge(status: loan.status),
            const SizedBox(height: AppTheme.spacingSmall),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Spacer(),
            Text(
              loan.isOverdue && loan.returnDate == null
                  ? 'Terlambat ${loan.lateDays} hari · ${formatRupiah(loan.estimatedFine)}'
                  : 'Jatuh tempo ${loan.dueDate == null ? '-' : formatDate(loan.dueDate!)}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: loan.isOverdue
                    ? colorScheme.error
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
