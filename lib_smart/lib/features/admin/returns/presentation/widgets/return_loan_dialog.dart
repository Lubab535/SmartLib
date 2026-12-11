import 'package:flutter/material.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/admin/loan_requests/data/models/admin_transaction_model.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/overdue_notice.dart';

typedef SubmitReturn = Future<AdminTransactionModel> Function(
  Map<int, String> conditions,
);

class ReturnLoanDialog extends StatefulWidget {
  const ReturnLoanDialog({
    required this.transaction,
    required this.onSubmit,
    super.key,
  });

  final AdminTransactionModel transaction;
  final SubmitReturn onSubmit;

  @override
  State<ReturnLoanDialog> createState() => _ReturnLoanDialogState();
}

class _ReturnLoanDialogState extends State<ReturnLoanDialog> {
  final _formKey = GlobalKey<FormState>();
  late final Map<int, TextEditingController> _controllers;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final detail in widget.transaction.details)
        detail.itemId: TextEditingController(),
    };
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final conditions = _controllers.map(
        (itemId, controller) => MapEntry(itemId, controller.text.trim()),
      );
      final result = await widget.onSubmit(conditions);
      if (mounted) {
        Navigator.pop(context, result);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = error is ApiException
              ? error.message
              : 'Pengembalian belum dapat dicatat.';
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Pengembalian #${widget.transaction.id}'),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.transaction.isOverdue &&
                    widget.transaction.returnDate == null) ...[
                  OverdueNotice(
                    lateDays: widget.transaction.lateDays,
                    estimatedFine: widget.transaction.estimatedFine,
                  ),
                  const SizedBox(height: AppTheme.spacingMedium),
                ],
                for (final detail in widget.transaction.details) ...[
                  Text(
                    '${detail.book?.title ?? 'Buku'} (jumlah ${detail.quantity})',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppTheme.spacingSmall),
                  TextFormField(
                    controller: _controllers[detail.itemId],
                    decoration: const InputDecoration(
                      labelText: 'Kondisi buku',
                      hintText: 'Contoh: baik, sampul rusak',
                    ),
                    maxLength: 50,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Kondisi buku wajib diisi.'
                        : null,
                  ),
                  const SizedBox(height: AppTheme.spacingMedium),
                ],
                if (_errorMessage != null) ErrorView(message: _errorMessage!),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox.square(
                  dimension: AppTheme.spacingMedium,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Catat Pengembalian'),
        ),
      ],
    );
  }
}
