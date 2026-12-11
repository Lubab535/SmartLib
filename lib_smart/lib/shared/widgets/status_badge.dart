import 'package:flutter/material.dart';
import 'package:lib_smart/core/theme/app_colors.dart';
import 'package:lib_smart/core/theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.status, super.key});

  final String status;

  static const _labels = <String, String>{
    'pending': 'Menunggu',
    'borrowed': 'Dipinjam',
    'late': 'Terlambat',
    'returned': 'Dikembalikan',
    'rejected': 'Ditolak',
  };

  static String labelFor(String status) => _labels[status] ?? status;

  static String filterLabelFor(String? status) =>
      status == null ? 'Semua' : labelFor(status);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = ColorScheme.fromSeed(
      seedColor: _seedFor(status),
      brightness: theme.colorScheme.brightness,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacingMedium - AppTheme.spacingSmall,
          vertical: AppTheme.spacingXSmall,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_iconFor(status), size: 14, color: scheme.onPrimaryContainer),
            const SizedBox(width: AppTheme.spacingXSmall),
            Text(
              labelFor(status),
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Color _seedFor(String status) => switch (status) {
    'pending' => AppColors.pendingStatusSeed,
    'borrowed' => AppColors.borrowedStatusSeed,
    'late' => AppColors.lateStatusSeed,
    'returned' => AppColors.returnedStatusSeed,
    'rejected' => AppColors.rejectedStatusSeed,
    _ => AppColors.seed,
  };

  static IconData _iconFor(String status) => switch (status) {
    'pending' => Icons.schedule,
    'borrowed' => Icons.menu_book,
    'late' => Icons.warning_amber,
    'returned' => Icons.check_circle,
    'rejected' => Icons.cancel,
    _ => Icons.info_outline,
  };
}
