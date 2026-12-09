import 'dart:math' as math;

import 'package:flutter/material.dart';

double safeStatusBarHeight(BuildContext context) {
  final mediaQuery = MediaQuery.of(context);
  final androidMinimum = Theme.of(context).platform == TargetPlatform.android
      ? 24.0
      : 0.0;

  return math
      .max(
        androidMinimum,
        math.max(mediaQuery.viewPadding.top, mediaQuery.padding.top),
      )
      .toDouble();
}

Widget safeAreaBelowStatusBar(BuildContext context, Widget child) {
  final mediaQuery = MediaQuery.of(context);
  final topInset = safeStatusBarHeight(context);

  return MediaQuery(
    data: mediaQuery.copyWith(
      padding: mediaQuery.padding.copyWith(top: topInset),
    ),
    child: SafeArea(top: true, bottom: false, child: child),
  );
}
