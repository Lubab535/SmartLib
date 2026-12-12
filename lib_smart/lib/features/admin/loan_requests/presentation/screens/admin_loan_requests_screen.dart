import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/admin/loan_requests/data/models/admin_transaction_model.dart';
import 'package:lib_smart/features/admin/loan_requests/presentation/widgets/admin_transaction_card.dart';
import 'package:lib_smart/features/admin/loan_requests/providers/admin_transactions_provider.dart';
import 'package:lib_smart/features/admin/shared/widgets/confirmation_dialog.dart';
import 'package:lib_smart/shared/widgets/animated_content.dart';
import 'package:lib_smart/shared/widgets/empty_view.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/responsive_body.dart';
import 'package:lib_smart/shared/widgets/skeleton_box.dart';

class AdminLoanRequestsScreen extends ConsumerWidget {
  const AdminLoanRequestsScreen({super.key});

  Future<void> _reject(
    BuildContext context,
    WidgetRef ref,
    AdminTransactionModel transaction,
  ) async {
    final confirmed = await confirmAdminAction(
      context,
      title: 'Tolak pengajuan?',
      message: 'Pengajuan #${transaction.id} akan ditolak.',
      confirmLabel: 'Tolak',
    );
    if (!confirmed || !context.mounted) {
      return;
    }
    try {
      await ref
          .read(adminTransactionsProvider('pending').notifier)
          .reject(transaction.id);
    } catch (error) {
      if (context.mounted) {
        _showError(context, error, 'Pengajuan belum dapat ditolak.');
      }
    }
  }

  Future<void> _approve(
    BuildContext context,
    WidgetRef ref,
    AdminTransactionModel transaction,
  ) async {
    try {
      await ref
          .read(adminTransactionsProvider('pending').notifier)
          .approve(transaction.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pengajuan berhasil disetujui.')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        _showError(context, error, 'Pengajuan belum dapat disetujui.');
      }
    }
  }

  void _showError(BuildContext context, Object error, String fallback) {
    if (!context.mounted) {
      return;
    }
    final message = error is ApiException ? error.message : fallback;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requests = ref.watch(adminTransactionsProvider('pending'));
    return Scaffold(
      appBar: AppBar(title: const Text('Pengajuan Peminjaman')),
      body: ResponsiveBody(
        child: AnimatedContent(
          stateKey: requests.isLoading
              ? 'loading'
              : requests.hasError
              ? 'error'
              : 'data',
          child: requests.when(
            loading: () => const SkeletonList(),
            error: (error, stackTrace) => ErrorView(
              message: error is ApiException
                  ? error.message
                  : 'Daftar pengajuan belum dapat dimuat.',
              onRetry: () =>
                  ref.invalidate(adminTransactionsProvider('pending')),
            ),
            data: (state) {
              if (state.items.isEmpty) {
                return const EmptyView(message: 'Tidak ada pengajuan pending.');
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
                    return _loadMore(ref, state);
                  }
                  final transaction = state.items[index];
                  return AdminTransactionCard(
                    transaction: transaction,
                    actions: Wrap(
                      alignment: WrapAlignment.end,
                      spacing: AppTheme.spacingSmall,
                      children: [
                        OutlinedButton(
                          onPressed: () => _reject(context, ref, transaction),
                          child: const Text('Tolak'),
                        ),
                        FilledButton(
                          onPressed: () => _approve(context, ref, transaction),
                          child: const Text('Setujui'),
                        ),
                      ],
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

  Widget _loadMore(WidgetRef ref, AdminTransactionsState state) {
    if (state.isLoadingMore) {
      return const Center(child: CircularProgressIndicator());
    }
    return TextButton(
      onPressed: () =>
          ref.read(adminTransactionsProvider('pending').notifier).loadMore(),
      child: Text(
        state.isLoadingMore
            ? 'Memuat...'
            : state.loadMoreError == null
            ? 'Muat pengajuan berikutnya'
            : 'Gagal memuat pengajuan. Ketuk untuk mencoba lagi.',
      ),
    );
  }
}
