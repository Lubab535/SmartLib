import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/admin/loan_requests/providers/admin_transactions_provider.dart';
import 'package:lib_smart/features/admin/loan_requests/presentation/widgets/admin_transaction_card.dart';
import 'package:lib_smart/shared/widgets/animated_content.dart';
import 'package:lib_smart/shared/widgets/empty_view.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/responsive_body.dart';
import 'package:lib_smart/shared/widgets/skeleton_box.dart';
import 'package:lib_smart/shared/widgets/status_badge.dart';

class AdminTransactionsScreen extends ConsumerStatefulWidget {
  const AdminTransactionsScreen({super.key});

  @override
  ConsumerState<AdminTransactionsScreen> createState() =>
      _AdminTransactionsScreenState();
}

class _AdminTransactionsScreenState
    extends ConsumerState<AdminTransactionsScreen> {
  static const _statuses = <String?>[
    null,
    'pending',
    'borrowed',
    'late',
    'returned',
    'rejected',
  ];

  String? _selectedStatus;

  @override
  Widget build(BuildContext context) {
    final status = _selectedStatus;
    final transactions = ref.watch(adminTransactionsProvider(status));
    return Scaffold(
      appBar: AppBar(title: const Text('Semua Transaksi')),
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
                      selected: _selectedStatus == status,
                      onSelected: (selected) => setState(
                        () => _selectedStatus = selected ? status : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: AnimatedContent(
                stateKey: transactions.isLoading
                    ? 'loading'
                    : transactions.hasError
                    ? 'error'
                    : 'data',
                child: transactions.when(
                  loading: () => const SkeletonList(),
                  error: (error, stackTrace) => ErrorView(
                    message: error is ApiException
                        ? error.message
                        : 'Daftar transaksi belum dapat dimuat.',
                    onRetry: () =>
                        ref.invalidate(adminTransactionsProvider(status)),
                  ),
                  data: (state) {
                    if (state.items.isEmpty) {
                      return const EmptyView(
                        message: 'Tidak ada transaksi untuk status ini.',
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppTheme.spacingSmall,
                      ),
                      itemCount: state.items.length + (state.hasMore ? 1 : 0),
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppTheme.spacingSmall),
                      itemBuilder: (context, index) {
                        if (index >= state.items.length) {
                          return TextButton(
                            onPressed: state.isLoadingMore
                                ? null
                                : () => ref
                                      .read(
                                        adminTransactionsProvider(status)
                                            .notifier,
                                      )
                                      .loadMore(),
                            child: Text(
                              state.isLoadingMore
                                  ? 'Memuat...'
                                  : state.loadMoreError == null
                                  ? 'Muat transaksi berikutnya'
                                  : 'Gagal memuat. Ketuk untuk mencoba lagi.',
                            ),
                          );
                        }
                        return AdminTransactionCard(
                          transaction: state.items[index],
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
