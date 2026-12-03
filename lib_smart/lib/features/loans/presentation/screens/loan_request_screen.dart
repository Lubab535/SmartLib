import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/core/utils/date_formatter.dart';
import 'package:lib_smart/features/catalog/providers/catalog_provider.dart';
import 'package:lib_smart/features/dashboard/providers/dashboard_provider.dart';
import 'package:lib_smart/features/loans/providers/loans_provider.dart';
import 'package:lib_smart/shared/widgets/app_button.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/loading_view.dart';

class LoanRequestScreen extends ConsumerStatefulWidget {
  const LoanRequestScreen({required this.itemId, super.key});

  final int itemId;

  @override
  ConsumerState<LoanRequestScreen> createState() => _LoanRequestScreenState();
}

class _LoanRequestScreenState extends ConsumerState<LoanRequestScreen> {
  DateTime? _dueDate;
  int _quantity = 1;

  Future<void> _selectDueDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? today.add(const Duration(days: 7)),
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      helpText: 'Pilih tanggal kembali',
    );
    if (selected != null) {
      setState(() => _dueDate = selected);
    }
  }

  Future<void> _submit() async {
    final dueDate = _dueDate;
    if (dueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih tanggal kembali terlebih dahulu.')),
      );
      return;
    }

    await ref.read(loanRequestProvider.notifier).submit(
      itemId: widget.itemId,
      quantity: _quantity,
      dueDate: dueDate,
    );
    if (!mounted) {
      return;
    }
    final result = ref.read(loanRequestProvider);
    if (result.asData?.value == true) {
      ref.invalidate(loanRequestProvider);
      ref.invalidate(loansProvider);
      ref.invalidate(dashboardProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengajuan peminjaman berhasil dikirim.')),
      );
      context.go('/loans');
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = ref.watch(itemProvider(widget.itemId));
    final request = ref.watch(loanRequestProvider);
    final error = request.error;
    return Scaffold(
      appBar: AppBar(title: const Text('Ajukan Peminjaman')),
      body: book.when(
        loading: () => const LoadingView(message: 'Memuat buku...'),
        error: (error, stackTrace) => ErrorView(
          message: error is ApiException
              ? error.message
              : 'Buku belum dapat dimuat. Coba kembali.',
          onRetry: () => ref.invalidate(itemProvider(widget.itemId)),
        ),
        data: (item) => ListView(
          padding: const EdgeInsets.all(AppTheme.spacingLarge),
          children: [
            Text(item.title, style: Theme.of(context).textTheme.titleLarge),
            Text('Penulis: ${item.author}'),
            Text('Stok tersedia: ${item.stock}'),
            const SizedBox(height: AppTheme.spacingLarge),
            if (item.stock > 0)
              DropdownButtonFormField<int>(
                initialValue: _quantity.clamp(1, item.stock).toInt(),
                decoration: const InputDecoration(labelText: 'Jumlah buku'),
                items: List.generate(
                  item.stock,
                  (index) => DropdownMenuItem(
                    value: index + 1,
                    child: Text('${index + 1}'),
                  ),
                ),
                onChanged: (value) => setState(() => _quantity = value ?? 1),
              )
            else
              const Text('Tidak ada stok buku yang dapat diajukan.'),
            const SizedBox(height: AppTheme.spacingMedium),
            OutlinedButton.icon(
              onPressed: _selectDueDate,
              icon: const Icon(Icons.calendar_month),
              label: Text(
                _dueDate == null
                    ? 'Pilih tanggal kembali'
                    : 'Tanggal kembali: ${formatDate(_dueDate!)}',
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: AppTheme.spacingMedium),
              ErrorView(
                message: error is ApiException
                    ? error.message
                    : 'Pengajuan belum berhasil. Silakan coba lagi.',
              ),
            ],
            const SizedBox(height: AppTheme.spacingLarge),
            AppButton(
              label: item.stock == 0 ? 'Stok sedang habis' : 'Kirim Pengajuan',
              isLoading: request.isLoading,
              onPressed: item.stock == 0 ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
