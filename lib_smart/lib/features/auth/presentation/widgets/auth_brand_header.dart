import 'package:flutter/material.dart';
import 'package:lib_smart/core/theme/app_colors.dart';
import 'package:lib_smart/core/theme/app_theme.dart';

class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Container(
          width: AppTheme.authLogoSize,
          height: AppTheme.authLogoSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.seed, colorScheme.primary],
            ),
          ),
          child: Icon(
            Icons.local_library_outlined,
            size: AppTheme.authLogoIconSize,
            color: colorScheme.onPrimary,
          ),
        ),
        const SizedBox(height: AppTheme.spacingMedium),
        Text('LibSmart', style: theme.textTheme.headlineMedium),
        const SizedBox(height: AppTheme.spacingXSmall),
        Text(
          'Pinjam buku jadi lebih mudah',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
