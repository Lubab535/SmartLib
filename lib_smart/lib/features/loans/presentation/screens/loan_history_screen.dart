import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/loans/data/models/loan_model.dart';
import 'package:lib_smart/features/loans/providers/loans_provider.dart';
import 'package:lib_smart/features/loans/presentation/widgets/loan_card.dart';
import 'package:lib_smart/shared/widgets/animated_content.dart';
import 'package:lib_smart/shared/widgets/empty_view.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/responsive_body.dart';
import 'package:lib_smart/shared/widgets/skeleton_box.dart';
import 'package:lib_smart/shared/widgets/status_badge.dart';
import 'package:lib_smart/shared/widgets/section_header.dart';

class LoanHistoryScreen extends ConsumerWidget {
  const LoanHistoryScreen({super.key});

  static const _statuses = <String?>[
    null,
    'pending',
    'borrowed',
    'late',
    'returned',
    'rejected',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loans = ref.watch(loansProvider);
    final currentStatus = ref.watch(loansProvider.notifier).status;
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Peminjaman')),
      body: ResponsiveBody(
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                vertical: AppTheme.spacingSmall,
              ),
              child: Row(
                children: _statuses.map((status) {
                  return Padding(
                    padding: const EdgeInsets.only(
                      right: AppTheme.spacingSmall,
                    ),
                    child: ChoiceChip(
                      label: Text(StatusBadge.filterLabelFor(status)),
                      selected: currentStatus == status,
                      onSelected: (selected) => ref
                          .read(loansProvider.notifier)
                          .setStatus(selected ? status : null),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: AnimatedContent(
                stateKey: loans.isLoading
                    ? 'loading'
                    : loans.hasError
                    ? 'error'
                    : 'data',
                child: loans.when(
                  loading: () => const SkeletonList(),
                  error: (error, stackTrace) => ErrorView(
                    message: error is ApiException
                        ? error.message
                        : 'Riwayat belum dapat dimuat. Coba kembali.',
                    onRetry: () => ref.read(loansProvider.notifier).refresh(),
                  ),
                  data: (state) => LayoutBuilder(
                    builder: (context, constraints) {
                      final entries = _loanEntries(
                        state.loans,
                        groupSections: currentStatus == null,
                      );
                      final itemCount = entries.isEmpty
                          ? 1
                          : entries.length + (state.hasMore ? 1 : 0);

                      return RefreshIndicator(
                        onRefresh: () =>
                            ref.read(loansProvider.notifier).refresh(),
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                            vertical: AppTheme.spacingSmall,
                          ),
                          itemCount: itemCount,
                          itemBuilder: (context, index) {
                            if (entries.isEmpty) {
                              return SizedBox(
                                height: constraints.maxHeight,
                                child: const EmptyView(
                                  message: 'Belum ada riwayat peminjaman untuk status ini.',
                                ),
                              );
                            }
                            if (index >= entries.length) {
                              return _loadMoreFooter(ref, state);
                            }

                            final entry = entries[index];
                            final sectionTitle = entry.sectionTitle;
                            if (sectionTitle != null) {
                              return Padding(
                                padding: const EdgeInsets.only(
                                  top: AppTheme.spacingMedium,
                                  bottom: AppTheme.spacingSmall,
                                ),
                                child: SectionHeader(title: sectionTitle),
                              );
                            }
                            final loan = entry.loan!;
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppTheme.spacingSmall,
                              ),
                              child: LoanCard(
                                loan: loan,
                                onTap: () => context.push('/loans/${loan.id}'),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loadMoreFooter(WidgetRef ref, LoansState state) {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(AppTheme.spacingMedium),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.loadMoreError != null) {
      return TextButton(
        onPressed: () => ref.read(loansProvider.notifier).loadMore(),
        child: const Text('Gagal memuat lagi. Ketuk untuk mencoba kembali.'),
      );
    }
    return TextButton(
      onPressed: () => ref.read(loansProvider.notifier).loadMore(),
      child: const Text('Muat riwayat berikutnya'),
    );
  }

  List<_LoanListEntry> _loanEntries(
    List<LoanModel> loans, {
    required bool groupSections,
  }) {
    if (!groupSections) {
      return loans.map(_LoanListEntry.loan).toList();
    }

    final pendingLoans = loans
        .where((loan) => loan.status == 'pending')
        .toList();
    final activeLoans = loans
        .where((loan) => loan.status == 'borrowed' || loan.status == 'late')
        .toList();
    final completedLoans = loans.where((loan) => !_isActiveLoan(loan)).toList();
    return [
      if (pendingLoans.isNotEmpty) ...[
        const _LoanListEntry.section('Menunggu persetujuan'),
        ...pendingLoans.map(_LoanListEntry.loan),
      ],
      if (activeLoans.isNotEmpty) ...[
        const _LoanListEntry.section('Sedang dipinjam'),
        ...activeLoans.map(_LoanListEntry.loan),
      ],
      if (completedLoans.isNotEmpty) ...[
        const _LoanListEntry.section('Riwayat selesai'),
        ...completedLoans.map(_LoanListEntry.loan),
      ],
    ];
  }

  bool _isActiveLoan(LoanModel loan) =>
      loan.status == 'pending' ||
      loan.status == 'borrowed' ||
      loan.status == 'late';
}

class _LoanListEntry {
  const _LoanListEntry.loan(this.loan) : sectionTitle = null;
  const _LoanListEntry.section(this.sectionTitle) : loan = null;

  final LoanModel? loan;
  final String? sectionTitle;
}
