import 'package:flutter/material.dart';
import 'package:lib_smart/core/theme/app_theme.dart';

class AnimatedContent extends StatelessWidget {
  const AnimatedContent({
    required this.stateKey,
    required this.child,
    super.key,
  });

  final Object stateKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return AnimatedSwitcher(
      duration: reduceMotion ? Duration.zero : AppTheme.transitionDuration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final position = animation.drive(
          Tween<Offset>(
            begin: AppTheme.transitionOffset,
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeOutCubic)),
        );
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: position, child: child),
        );
      },
      child: KeyedSubtree(key: ValueKey(stateKey), child: child),
    );
  }
}
