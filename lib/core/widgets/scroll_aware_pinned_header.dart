import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../utils/system_insets.dart';

class ScrollAwarePinnedHeader extends StatelessWidget {
  const ScrollAwarePinnedHeader({
    super.key,
    required this.scrollOffset,
    required this.backgroundColor,
    required this.child,
    required this.toolbarHeight,
    required this.contentPadding,
    this.fadeExtent = 180,
  });

  final ValueListenable<double> scrollOffset;
  final Color backgroundColor;
  final Widget child;
  final double toolbarHeight;
  final EdgeInsets contentPadding;
  final double fadeExtent;

  @override
  Widget build(BuildContext context) {
    final statusBarHeight = safeStatusBarHeight(context);

    return SizedBox(
      width: double.infinity,
      height: statusBarHeight + toolbarHeight,
      child: ValueListenableBuilder<double>(
        valueListenable: scrollOffset,
        child: child,
        builder: (context, offset, child) {
          final fade = (offset / fadeExtent).clamp(0.0, 1.0);
          final background = Color.lerp(
            backgroundColor,
            AppColors.warmCream,
            fade * 0.12,
          )!.withValues(alpha: 1 - fade * 0.04);

          return ColoredBox(
            color: background,
            child: Padding(
              padding: EdgeInsets.only(top: statusBarHeight),
              child: SizedBox(
                height: toolbarHeight,
                child: Padding(padding: contentPadding, child: child),
              ),
            ),
          );
        },
      ),
    );
  }
}
