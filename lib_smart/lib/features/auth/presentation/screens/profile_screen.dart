import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/auth/providers/auth_provider.dart';
import 'package:lib_smart/shared/widgets/app_button.dart';
import 'package:lib_smart/shared/widgets/app_card.dart';
import 'package:lib_smart/shared/widgets/loading_view.dart';
import 'package:lib_smart/shared/widgets/responsive_body.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari LibSmart?'),
        content: const Text('Anda perlu masuk kembali untuk menggunakan akun.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (shouldLogout != true) {
      return;
    }

    try {
      await ref.read(authProvider.notifier).logout();
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Tidak dapat keluar: $error')));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.asData?.value;
    if (user == null) {
      return const Scaffold(
        appBar: _ProfileAppBar(),
        body: ResponsiveBody(child: LoadingView()),
      );
    }

    final initials = user.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    return Scaffold(
      appBar: _ProfileAppBar(isAdmin: user.isAdmin),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingLarge),
          children: [
            CircleAvatar(
              radius: AppTheme.spacingXLarge,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Text(
                initials,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacingMedium),
            Text(
              user.name,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppTheme.spacingLarge),
            AppCard(
              child: Column(
                children: [
                  _ProfileField(label: 'Nama', value: user.name),
                  const Divider(height: AppTheme.spacingLarge),
                  _ProfileField(label: 'Email', value: user.email),
                  const Divider(height: AppTheme.spacingLarge),
                  _ProfileField(
                    label: 'Peran',
                    value: user.isAdmin ? 'Pustakawan (Admin)' : 'Anggota',
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacingLarge),
            AppButton(
              label: 'Keluar',
              onPressed: () => _confirmLogout(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _ProfileAppBar({this.isAdmin = false});

  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    return AppBar(title: Text(isAdmin ? 'Profil Pustakawan' : 'Profil'));
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: AppTheme.spacingXLarge * 2,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: AppTheme.spacingMedium),
        Expanded(
          child: Text(value, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ],
    );
  }
}
