import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/core/utils/currency_formatter.dart';
import 'package:lib_smart/core/utils/date_formatter.dart';
import 'package:lib_smart/features/loans/providers/loans_provider.dart';
import 'package:lib_smart/shared/widgets/book_cover_image.dart';
import 'package:lib_smart/shared/widgets/empty_view.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/loading_view.dart';

class LoanDetailScreen extends ConsumerWidget {
  const LoanDetailScreen({required this.loanId, super.key});

  final int loanId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loan = ref.watch(loanDetailProvider(loanId));
    return Scaffold(
      appBar: AppBar(title: Text('Peminjaman #$loanId')),
      body: loan.when(
        loading: () => const LoadingView(message: 'Memuat transaksi...'),
        error: (error, stackTrace) => ErrorView(
          message: error is ApiException
              ? error.message
              : 'Detail peminjaman belum dapat dimuat.',
          onRetry: () => ref.invalidate(loanDetailProvider(loanId)),
        ),
        data: (transaction) => ListView(
          padding: const EdgeInsets.all(AppTheme.spacingMedium),
          children: [
            Card(
              child: ListTile(
                title: Text('Status: ${transaction.statusLabel}'),
                subtitle: Text(
                  'Tanggal pinjam: ${transaction.loanDate == null ? '-' : formatDate(transaction.loanDate!)}\n'
                  'Jatuh tempo: ${transaction.dueDate == null ? '-' : formatDate(transaction.dueDate!)}\n'
                  'Tanggal kembali: ${transaction.returnDate == null ? '-' : formatDate(transaction.returnDate!)}',
                ),
                isThreeLine: true,
              ),
            ),
            if (transaction.details.isEmpty)
              const EmptyView(message: 'Rincian buku tidak tersedia.')
            else
              ...transaction.details.map((detail) {
                final book = detail.book;
                return Card(
                  child: ListTile(
                    leading: SizedBox(
                      width: 48,
                      height: 64,
                      child: BookCoverImage(imageUrl: book?.coverUrl),
                    ),
                    title: Text(book?.title ?? 'Buku tidak tersedia'),
                    subtitle: Text(
                      'Penulis: ${book?.author ?? '-'}\nJumlah: ${detail.quantity}'
                      '${detail.returnCondition == null ? '' : '\nKondisi: ${detail.returnCondition}'}',
                    ),
                    isThreeLine: true,
                  ),
                );
              }),
            if (transaction.estimatedFine > 0)
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: ListTile(
                  leading: const Icon(Icons.warning_amber),
                  title: Text(
                    transaction.isOverdue
                        ? 'Estimasi denda keterlambatan'
                        : 'Denda keterlambatan',
                  ),
                  subtitle: transaction.lateDays > 0
                      ? Text('Terlambat ${transaction.lateDays} hari')
                      : null,
                  trailing: Text(formatRupiah(transaction.estimatedFine)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
