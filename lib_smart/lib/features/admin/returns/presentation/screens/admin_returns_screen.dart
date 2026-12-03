import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/core/utils/currency_formatter.dart';
import 'package:lib_smart/features/admin/loan_requests/data/models/admin_transaction_model.dart';
import 'package:lib_smart/features/admin/loan_requests/presentation/widgets/admin_transaction_card.dart';
import 'package:lib_smart/features/admin/loan_requests/providers/admin_transactions_provider.dart';
import 'package:lib_smart/features/admin/returns/presentation/widgets/return_loan_dialog.dart';
import 'package:lib_smart/shared/widgets/empty_view.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/loading_view.dart';

class AdminReturnsScreen extends ConsumerWidget {
  const AdminReturnsScreen({super.key});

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
            .read(adminTransactionsProvider('borrowed').notifier)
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
        content: Text(
          'Status: ${result.statusLabel}\nDenda dari server: ${formatRupiah(result.fineAmount)}',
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
    final returns = ref.watch(adminTransactionsProvider('borrowed'));
    return Scaffold(
      appBar: AppBar(title: const Text('Buku Sedang Dipinjam')),
      body: returns.when(
        loading: () => const LoadingView(message: 'Memuat pinjaman aktif...'),
        error: (error, stackTrace) => ErrorView(
          message: error is ApiException
              ? error.message
              : 'Daftar pinjaman aktif belum dapat dimuat.',
          onRetry: () =>
              ref.invalidate(adminTransactionsProvider('borrowed')),
        ),
        data: (state) {
          if (state.items.isEmpty) {
            return const EmptyView(message: 'Tidak ada buku yang sedang dipinjam.');
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppTheme.spacingMedium),
            itemCount: state.items.length + (state.hasMore ? 1 : 0),
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppTheme.spacingSmall),
            itemBuilder: (context, index) {
              if (index >= state.items.length) {
                return TextButton(
                  onPressed: state.isLoadingMore
                      ? null
                      : () => ref
                            .read(adminTransactionsProvider('borrowed').notifier)
                            .loadMore(),
                  child: Text(
                    state.isLoadingMore
                        ? 'Memuat...'
                        : state.loadMoreError == null
                        ? 'Muat pinjaman berikutnya'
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
    );
  }
}
