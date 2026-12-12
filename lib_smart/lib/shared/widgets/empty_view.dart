import 'package:flutter/material.dart';
import 'package:lib_smart/core/theme/app_theme.dart';

class EmptyView extends StatelessWidget {
  const EmptyView({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: AppTheme.spacingXLarge,
              backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
              child: Icon(
                Icons.auto_stories_outlined,
                size: AppTheme.spacingXLarge,
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: AppTheme.spacingMedium),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
