import 'package:flutter/material.dart';
import 'package:lib_smart/core/theme/app_theme.dart';

class ResponsiveBody extends StatelessWidget {
  const ResponsiveBody({required this.child, super.key});

  final Widget child;

  static const double maxWidth = 720;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacingMedium,
          ),
          child: child,
        ),
      ),
    );
  }
}
