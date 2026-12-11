import 'package:flutter/material.dart';
import 'package:lib_smart/core/theme/app_colors.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/core/utils/date_formatter.dart';
import 'package:lib_smart/features/dashboard/data/models/dashboard_model.dart';

class DashboardHeroCard extends StatelessWidget {
  const DashboardHeroCard({
    required this.name,
    required this.isAdmin,
    required this.summary,
    super.key,
  });

  final String name;
  final bool isAdmin;
  final DashboardModel summary;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final firstName = name.trim().split(RegExp(r'\s+')).firstOrNull ?? name;
    final userInitial = firstName.isEmpty ? '?' : firstName[0].toUpperCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_greeting()},',
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                  Text(
                    'Halo, $firstName',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
            CircleAvatar(
              radius: AppTheme.spacingLarge,
              backgroundColor: colorScheme.primaryContainer,
              child: Text(
                userInitial,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: colorScheme.onPrimaryContainer),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spacingMedium),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppTheme.spacingLarge),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colorScheme.primaryContainer,
                colorScheme.secondaryContainer,
              ],
            ),
            borderRadius: BorderRadius.circular(AppTheme.radiusXLarge),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isAdmin ? 'Ringkasan perpustakaan' : 'Ringkasan pinjaman',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppTheme.spacingMedium),
              Row(
                children: isAdmin
                    ? [
                        _HeroMetric(
                          label: 'Pengajuan pending',
                          value: '${summary.pendingRequests}',
                          icon: Icons.pending_actions,
                        ),
                        const SizedBox(width: AppTheme.spacingMedium),
                        _HeroMetric(
                          label: 'Transaksi terlambat',
                          value: '${summary.lateTransactions}',
                          icon: Icons.warning_amber,
                          valueColor: summary.lateTransactions > 0
                              ? colorScheme.error
                              : null,
                        ),
                      ]
                    : [
                        _HeroMetric(
                          label: 'Peminjaman aktif',
                          value: '${summary.activeLoans}',
                          icon: Icons.bookmark_added_outlined,
                        ),
                        const SizedBox(width: AppTheme.spacingMedium),
                        _HeroMetric(
                          label: 'Jatuh tempo terdekat',
                          value: summary.nearestDue == null
                              ? 'Tidak ada'
                              : formatDate(summary.nearestDue!),
                          icon: Icons.event_available,
                          valueColor: _dueColor(
                            summary.nearestDue,
                            colorScheme,
                          ),
                        ),
                      ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) {
      return 'Selamat pagi';
    }
    if (hour < 15) {
      return 'Selamat siang';
    }
    if (hour < 19) {
      return 'Selamat sore';
    }
    return 'Selamat malam';
  }

  Color? _dueColor(DateTime? dueDate, ColorScheme colorScheme) {
    if (dueDate == null) {
      return null;
    }
    final daysUntilDue = DateUtils.dateOnly(dueDate)
        .difference(DateUtils.dateOnly(DateTime.now()))
        .inDays;
    if (daysUntilDue < 0) {
      return colorScheme.error;
    }
    if (daysUntilDue <= 1) {
      return ColorScheme.fromSeed(
        seedColor: AppColors.pendingStatusSeed,
        brightness: colorScheme.brightness,
      ).primary;
    }
    return null;
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final contentColor = valueColor ?? colorScheme.onSurface;

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: contentColor),
          const SizedBox(height: AppTheme.spacingSmall),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(color: contentColor),
          ),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
