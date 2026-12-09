import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EqualWidthNavigationRow extends StatelessWidget {
  final List<Widget> children;

  const EqualWidthNavigationRow({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72.h,
      child: Row(
        children: children
            .map(
              (child) => Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 3.w),
                  child: child,
                ),
              ),
            )
            .toList(growable: false),
      ),
    );
  }
}
