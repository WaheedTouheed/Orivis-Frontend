import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:orivis_fyp/core/services/language_state_service.dart';

import '../constants/app_colors.dart';

/// Popup shown when someone signs in on the wrong portal, e.g. vendor
/// credentials on the Grower sign-in page.
///
/// Returns `true` if the user tapped the button to switch portals.
Future<bool> showRoleMismatchDialog(
  BuildContext context, {
  required String accountRole, // 'grower' | 'vendor'
  required String message,
}) async {
  final isVendor = accountRole.toLowerCase() == 'vendor';
  final targetLabel = isVendor ? 'Vendor' : 'Grower';

  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      icon: Icon(
        isVendor ? Icons.storefront_rounded : Icons.agriculture_rounded,
        color: AppColors.darkGreen,
        size: 40.sp,
      ),
      title: Text(
        'Wrong sign-in page'.tr,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w700),
      ),
      content: Text(
        message.tr,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 14.sp, height: 1.4),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text('Cancel'.tr),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.darkGreen,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text('Go to $targetLabel sign in'.tr),
        ),
      ],
    ),
  );
  return result ?? false;
}
