import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/shared/widgets/responsive_body.dart';

class AdminMoreScreen extends StatelessWidget {
  const AdminMoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lainnya')),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingMedium),
          children: const [
            _MoreAction(
              title: 'Kategori',
              subtitle: 'Kelola kategori koleksi',
              icon: Icons.category_outlined,
              route: '/admin/categories',
            ),
            _MoreAction(
              title: 'Pengajuan peminjaman',
              subtitle: 'Tinjau dan proses pengajuan',
              icon: Icons.pending_actions,
              route: '/admin/loan-requests',
            ),
            _MoreAction(
              title: 'Profil',
              subtitle: 'Informasi akun dan keluar',
              icon: Icons.person_outline,
              route: '/profile',
            ),
          ],
        ),
      ),
    );
  }
}

class _MoreAction extends StatelessWidget {
  const _MoreAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String route;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingSmall),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.go(route),
      ),
    );
  }
}
