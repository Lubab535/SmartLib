import 'package:flutter/material.dart';
import 'package:lib_smart/core/theme/app_theme.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({this.message, super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        if (message != null) ...[
          const SizedBox(height: AppTheme.spacingMedium),
          Text(message!),
        ],
      ],
    );
  }
}
