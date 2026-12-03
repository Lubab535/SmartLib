import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/core/utils/date_formatter.dart';
import 'package:lib_smart/features/auth/providers/auth_provider.dart';
import 'package:lib_smart/features/dashboard/data/models/dashboard_model.dart';
import 'package:lib_smart/features/dashboard/providers/dashboard_provider.dart';
import 'package:lib_smart/features/dashboard/presentation/widgets/admin_dashboard_actions.dart';
import 'package:lib_smart/features/dashboard/presentation/widgets/dashboard_action_tile.dart';
import 'package:lib_smart/shared/widgets/app_button.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/loading_view.dart';
import 'package:lib_smart/shared/widgets/notification_badge_button.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);
    final user = ref.watch(authProvider).asData?.value;
    final isAdmin = user?.isAdmin == true;
    final unreadCount =
        dashboard.asData?.value.unreadNotifications ?? 0;
    return Scaffold(
      appBar: AppBar(
        title: Text(isAdmin ? 'Dashboard Admin' : 'Dashboard Anggota'),
        actions: [
          NotificationBadgeButton(
            count: unreadCount,
            onPressed: () => context.push('/notifications'),
          ),
        ],
      ),
      body: dashboard.when(
        loading: () => const LoadingView(message: 'Memuat ringkasan...'),
        error: (error, stackTrace) => ErrorView(
          message: error is ApiException
              ? error.message
              : 'Dashboard belum dapat dimuat. Periksa koneksi lalu coba lagi.',
          onRetry: () => ref.invalidate(dashboardProvider),
        ),
        data: (summary) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(dashboardProvider);
            await ref.read(dashboardProvider.future);
          },
          child: ListView(
            padding: const EdgeInsets.all(AppTheme.spacingMedium),
            children: [
              Text(
                'Halo, ${user?.name ?? ''}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppTheme.spacingMedium),
              if (isAdmin)
                _AdminSummary(summary: summary)
              else
                _UserSummary(summary: summary),
              if (isAdmin)
                const AdminDashboardActions()
              else ...[
                DashboardActionTile(
                  title: 'Jelajahi katalog buku',
                  icon: Icons.menu_book_outlined,
                  route: '/catalog',
                ),
                DashboardActionTile(
                  title: 'Lihat kategori',
                  icon: Icons.category_outlined,
                  route: '/categories',
                ),
                DashboardActionTile(
                  title: 'Riwayat peminjaman',
                  icon: Icons.history,
                  route: '/loans',
                ),
                DashboardActionTile(
                  title: 'Notifikasi',
                  icon: Icons.notifications_outlined,
                  route: '/notifications',
                  badgeCount: summary.unreadNotifications,
                ),
              ],
              const SizedBox(height: AppTheme.spacingMedium),
              AppButton(
                label: 'Keluar',
                onPressed: () => ref.read(authProvider.notifier).logout(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserSummary extends StatelessWidget {
  const _UserSummary({required this.summary});

  final DashboardModel summary;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SummaryTile(
          label: 'Peminjaman aktif',
          value: '${summary.activeLoans}',
          icon: Icons.bookmark_added_outlined,
        ),
        _SummaryTile(
          label: 'Menunggu persetujuan',
          value: '${summary.pendingLoans}',
          icon: Icons.hourglass_top,
        ),
        _SummaryTile(
          label: 'Jatuh tempo terdekat',
          value: summary.nearestDue == null
              ? 'Tidak ada'
              : formatDate(summary.nearestDue!),
          icon: Icons.event_available,
        ),
      ],
    );
  }
}

class _AdminSummary extends StatelessWidget {
  const _AdminSummary({required this.summary});

  final DashboardModel summary;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SummaryTile(label: 'Total buku', value: '${summary.totalBooks}', icon: Icons.menu_book),
        _SummaryTile(label: 'Kategori', value: '${summary.totalCategories}', icon: Icons.category),
        _SummaryTile(label: 'Pengajuan pending', value: '${summary.pendingRequests}', icon: Icons.pending_actions),
        _SummaryTile(label: 'Buku sedang dipinjam', value: '${summary.borrowedBooks}', icon: Icons.bookmark),
        _SummaryTile(label: 'Transaksi terlambat', value: '${summary.lateTransactions}', icon: Icons.warning_amber),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: Text(value, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}
