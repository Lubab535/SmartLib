import 'package:flutter/material.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/core/utils/currency_formatter.dart';

class OverdueNotice extends StatelessWidget {
  const OverdueNotice({
    required this.lateDays,
    required this.estimatedFine,
    super.key,
  });

  final int lateDays;
  final double estimatedFine;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(
        AppTheme.spacingSmall + AppTheme.spacingXSmall,
      ),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber, color: scheme.onErrorContainer, size: 20),
          const SizedBox(width: AppTheme.spacingSmall),
          Expanded(
            child: Text(
              'Terlambat $lateDays hari - estimasi denda ${formatRupiah(estimatedFine)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: scheme.onErrorContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
