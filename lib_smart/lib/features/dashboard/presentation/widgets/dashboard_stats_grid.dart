import 'package:flutter/material.dart';
import 'package:lib_smart/core/theme/app_colors.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/dashboard/data/models/dashboard_model.dart';
import 'package:lib_smart/shared/widgets/stat_card.dart';

class DashboardStatsGrid extends StatelessWidget {
  const DashboardStatsGrid({
    required this.summary,
    required this.isAdmin,
    super.key,
  });

  final DashboardModel summary;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    final stats = isAdmin
        ? [
            _DashboardStat(
              'Total buku',
              '${summary.totalBooks}',
              Icons.menu_book,
            ),
            _DashboardStat(
              'Kategori',
              '${summary.totalCategories}',
              Icons.category,
            ),
            _DashboardStat(
              'Pengajuan pending',
              '${summary.pendingRequests}',
              Icons.pending_actions,
            ),
            _DashboardStat(
              'Buku dipinjam',
              '${summary.borrowedBooks}',
              Icons.bookmark,
            ),
            _DashboardStat(
              'Transaksi terlambat',
              '${summary.lateTransactions}',
              Icons.warning_amber,
              accentColor: summary.lateTransactions > 0
                  ? AppColors.lateStatusSeed
                  : null,
            ),
          ]
        : [
            _DashboardStat(
              'Peminjaman aktif',
              '${summary.activeLoans}',
              Icons.bookmark_added_outlined,
            ),
            _DashboardStat(
              'Menunggu persetujuan',
              '${summary.pendingLoans}',
              Icons.hourglass_top,
            ),
            _DashboardStat(
              'Notifikasi belum dibaca',
              '${summary.unreadNotifications}',
              Icons.notifications_outlined,
            ),
          ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: stats.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: AppTheme.dashboardStatMaxCrossAxisExtent,
        mainAxisExtent: AppTheme.dashboardStatMainAxisExtent,
        crossAxisSpacing: AppTheme.spacingSmall,
        mainAxisSpacing: AppTheme.spacingSmall,
      ),
      itemBuilder: (context, index) {
        final stat = stats[index];
        return StatCard(
          label: stat.label,
          value: stat.value,
          icon: stat.icon,
          accentColor: stat.accentColor,
        );
      },
    );
  }
}

class _DashboardStat {
  const _DashboardStat(this.label, this.value, this.icon, {this.accentColor});

  final String label;
  final String value;
  final IconData icon;
  final Color? accentColor;
}
