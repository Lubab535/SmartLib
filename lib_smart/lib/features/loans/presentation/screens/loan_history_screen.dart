import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/loans/providers/loans_provider.dart';
import 'package:lib_smart/features/loans/presentation/widgets/loan_card.dart';
import 'package:lib_smart/shared/widgets/empty_view.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/loading_view.dart';

class LoanHistoryScreen extends ConsumerWidget {
  const LoanHistoryScreen({super.key});

  static const _statuses = <String, String>{
    '': 'Semua status',
    'pending': 'Menunggu persetujuan',
    'borrowed': 'Sedang dipinjam',
    'returned': 'Dikembalikan',
    'late': 'Terlambat',
    'rejected': 'Ditolak',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loans = ref.watch(loansProvider);
    final currentStatus = ref.watch(loansProvider.notifier).status;
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Peminjaman')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacingMedium),
            child: DropdownButtonFormField<String>(
              initialValue: currentStatus ?? '',
              decoration: const InputDecoration(labelText: 'Filter status'),
              items: _statuses.entries.map((entry) {
                return DropdownMenuItem(
                  value: entry.key,
                  child: Text(entry.value),
                );
              }).toList(),
              onChanged: (value) => ref
                  .read(loansProvider.notifier)
                  .setStatus(value == null || value.isEmpty ? null : value),
            ),
          ),
          Expanded(
            child: loans.when(
              loading: () => const LoadingView(message: 'Memuat peminjaman...'),
              error: (error, stackTrace) => ErrorView(
                message: error is ApiException
                    ? error.message
                    : 'Riwayat belum dapat dimuat. Coba kembali.',
                onRetry: () => ref.read(loansProvider.notifier).refresh(),
              ),
              data: (state) {
                if (state.loans.isEmpty) {
                  return const EmptyView(
                    message: 'Belum ada riwayat peminjaman untuk status ini.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spacingMedium,
                  ),
                  itemCount: state.loans.length + (state.hasMore ? 1 : 0),
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppTheme.spacingSmall),
                  itemBuilder: (context, index) {
                    if (index >= state.loans.length) {
                      return _loadMoreFooter(ref, state);
                    }
                    final loan = state.loans[index];
                    return LoanCard(
                      loan: loan,
                      onTap: () => context.push('/loans/${loan.id}'),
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
}
