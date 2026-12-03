import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/admin/loan_requests/providers/admin_transactions_provider.dart';
import 'package:lib_smart/features/admin/loan_requests/presentation/widgets/admin_transaction_card.dart';
import 'package:lib_smart/shared/widgets/empty_view.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/loading_view.dart';

class AdminTransactionsScreen extends ConsumerStatefulWidget {
  const AdminTransactionsScreen({super.key});

  @override
  ConsumerState<AdminTransactionsScreen> createState() =>
      _AdminTransactionsScreenState();
}

class _AdminTransactionsScreenState
    extends ConsumerState<AdminTransactionsScreen> {
  static const _statuses = <String, String>{
    '': 'Semua status',
    'pending': 'Menunggu persetujuan',
    'borrowed': 'Sedang dipinjam',
    'returned': 'Dikembalikan',
    'late': 'Terlambat',
    'rejected': 'Ditolak',
  };

  String _selectedStatus = '';

  @override
  Widget build(BuildContext context) {
    final status = _selectedStatus.isEmpty ? null : _selectedStatus;
    final transactions = ref.watch(adminTransactionsProvider(status));
    return Scaffold(
      appBar: AppBar(title: const Text('Semua Transaksi')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacingMedium),
            child: DropdownButtonFormField<String>(
              initialValue: _selectedStatus,
              decoration: const InputDecoration(labelText: 'Filter status'),
              items: _statuses.entries
                  .map(
                    (entry) => DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                  )
                  .toList(),
              onChanged: (value) =>
                  setState(() => _selectedStatus = value ?? ''),
            ),
          ),
          Expanded(
            child: transactions.when(
              loading: () => const LoadingView(message: 'Memuat transaksi...'),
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
                    horizontal: AppTheme.spacingMedium,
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
                                    adminTransactionsProvider(status).notifier,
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
        ],
      ),
    );
  }
}
