import 'package:flutter/material.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/dashboard/presentation/widgets/dashboard_action_tile.dart';

class AdminDashboardActions extends StatelessWidget {
  const AdminDashboardActions({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        SizedBox(height: AppTheme.spacingMedium),
        DashboardActionTile(
          title: 'Kelola buku',
          icon: Icons.menu_book_outlined,
          route: '/admin/books',
        ),
        DashboardActionTile(
          title: 'Kelola kategori',
          icon: Icons.category_outlined,
          route: '/admin/categories',
        ),
        DashboardActionTile(
          title: 'Pengajuan peminjaman',
          icon: Icons.pending_actions,
          route: '/admin/loan-requests',
        ),
        DashboardActionTile(
          title: 'Catat pengembalian',
          icon: Icons.assignment_return,
          route: '/admin/returns',
        ),
        DashboardActionTile(
          title: 'Semua transaksi',
          icon: Icons.receipt_long,
          route: '/admin/transactions',
        ),
      ],
    );
  }
}
