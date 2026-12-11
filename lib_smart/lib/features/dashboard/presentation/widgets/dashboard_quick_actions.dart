import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_smart/core/theme/app_theme.dart';

class DashboardQuickActions extends StatelessWidget {
  const DashboardQuickActions({required this.isAdmin, super.key});

  final bool isAdmin;

  static const _memberActions = [
    _QuickAction('Katalog', Icons.menu_book_outlined, '/catalog'),
    _QuickAction('Kategori', Icons.category_outlined, '/categories'),
    _QuickAction('Pinjaman', Icons.bookmark_outline, '/loans'),
    _QuickAction('Notifikasi', Icons.notifications_outlined, '/notifications'),
  ];

  static const _adminActions = [
    _QuickAction('Buku', Icons.menu_book_outlined, '/admin/books'),
    _QuickAction('Kategori', Icons.category_outlined, '/admin/categories'),
    _QuickAction('Pengajuan', Icons.pending_actions, '/admin/loan-requests'),
    _QuickAction('Pengembalian', Icons.assignment_return, '/admin/returns'),
    _QuickAction('Transaksi', Icons.receipt_long, '/admin/transactions'),
  ];

  @override
  Widget build(BuildContext context) {
    final actions = isAdmin ? _adminActions : _memberActions;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: AppTheme.quickActionMaxCrossAxisExtent,
        mainAxisExtent: AppTheme.quickActionMainAxisExtent,
        crossAxisSpacing: AppTheme.spacingSmall,
        mainAxisSpacing: AppTheme.spacingSmall,
      ),
      itemBuilder: (context, index) {
        final action = actions[index];
        final colorScheme = Theme.of(context).colorScheme;
        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
            onTap: () => context.go(action.route),
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingSmall),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: AppTheme.spacingLarge,
                    backgroundColor: colorScheme.secondaryContainer,
                    child: Icon(
                      action.icon,
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingSmall),
                  Text(
                    action.label,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _QuickAction {
  const _QuickAction(this.label, this.icon, this.route);

  final String label;
  final IconData icon;
  final String route;
}
