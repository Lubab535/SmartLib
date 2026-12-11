import 'package:flutter/material.dart';
import 'package:lib_smart/core/theme/app_theme.dart';

class StatCard extends StatelessWidget {
  const StatCard({
    required this.label,
    required this.value,
    required this.icon,
    this.accentColor,
    super.key,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final scheme = accentColor == null
        ? colorScheme
        : ColorScheme.fromSeed(
            seedColor: accentColor!,
            brightness: colorScheme.brightness,
          );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: AppTheme.spacingXLarge,
                child: Icon(
                  icon,
                  size: AppTheme.spacingMedium + AppTheme.spacingXSmall,
                  color: scheme.onSecondaryContainer,
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacingMedium),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: AppTheme.spacingXSmall),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
