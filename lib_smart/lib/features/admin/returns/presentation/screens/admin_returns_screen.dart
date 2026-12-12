import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/core/utils/currency_formatter.dart';
import 'package:lib_smart/features/admin/loan_requests/data/models/admin_transaction_model.dart';
import 'package:lib_smart/features/admin/loan_requests/presentation/widgets/admin_transaction_card.dart';
import 'package:lib_smart/features/admin/loan_requests/providers/admin_transactions_provider.dart';
import 'package:lib_smart/features/admin/returns/presentation/widgets/return_loan_dialog.dart';
import 'package:lib_smart/shared/widgets/animated_content.dart';
import 'package:lib_smart/shared/widgets/empty_view.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/responsive_body.dart';
import 'package:lib_smart/shared/widgets/skeleton_box.dart';
import 'package:lib_smart/shared/widgets/status_badge.dart';

class AdminReturnsScreen extends ConsumerWidget {
  const AdminReturnsScreen({super.key});

  static const _activeStatuses = 'borrowed,late';

  Future<void> _recordReturn(
    BuildContext context,
    WidgetRef ref,
    AdminTransactionModel transaction,
  ) async {
    final result = await showDialog<AdminTransactionModel>(
      context: context,
      builder: (context) => ReturnLoanDialog(
        transaction: transaction,
        onSubmit: (conditions) => ref
            .read(adminTransactionsProvider(_activeStatuses).notifier)
            .recordReturn(
              transactionId: transaction.id,
              conditions: conditions,
            ),
      ),
    );
    if (result == null || !context.mounted) {
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pengembalian dicatat'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusBadge(status: result.status),
            const SizedBox(height: AppTheme.spacingSmall),
            Text('Denda dari server: ${formatRupiah(result.fineAmount)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final returns = ref.watch(adminTransactionsProvider(_activeStatuses));
    return Scaffold(
      appBar: AppBar(title: const Text('Pengembalian Buku')),
      body: ResponsiveBody(
        child: AnimatedContent(
          stateKey: returns.isLoading
              ? 'loading'
              : returns.hasError
              ? 'error'
              : 'data',
          child: returns.when(
            loading: () => const SkeletonList(),
            error: (error, stackTrace) => ErrorView(
              message: error is ApiException
                  ? error.message
                  : 'Daftar pinjaman aktif belum dapat dimuat.',
              onRetry: () =>
                  ref.invalidate(adminTransactionsProvider(_activeStatuses)),
            ),
            data: (state) {
              if (state.items.isEmpty) {
                return const EmptyView(
                  message:
                      'Tidak ada peminjaman aktif yang perlu dikembalikan.',
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.symmetric(
                  vertical: AppTheme.spacingMedium,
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
                                  adminTransactionsProvider(_activeStatuses)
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
                  final transaction = state.items[index];
                  return AdminTransactionCard(
                    transaction: transaction,
                    actions: Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: () =>
                            _recordReturn(context, ref, transaction),
                        icon: const Icon(Icons.assignment_return),
                        label: const Text('Catat Pengembalian'),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
