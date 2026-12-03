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
        child: Text(message, textAlign: TextAlign.center),
      ),
    );
  }
}
