import 'package:flutter/material.dart';
import 'package:orivis_fyp/core/services/language_state_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/notifications_state_service.dart';
import '../../../marketplace/presentation/screens/received_bids_screen.dart';
import '../../../scan/presentation/screens/scan_report_screen.dart';
import '../widgets/grower_bottom_navigation.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Bids',
    'Listings',
    'Scans',
    'System',
  ];

  Future<void> _markAllAsRead() async {
    await NotificationsStateService().markAllAsRead();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('All notifications marked as read.'.tr),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _clearAllNotifications() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        backgroundColor: Colors.white,
        title: Text(
          'Clear All Notifications?'.tr,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.darkGreen,
          ),
        ),
        content: Text(
          'Are you sure you want to clear all notifications? This action cannot be undone.'
              .tr,
          style: TextStyle(fontSize: 14.sp, color: AppColors.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              'Cancel'.tr,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.secondaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await NotificationsStateService().clearAll();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('All notifications cleared.'.tr),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: Text(
              'Clear All'.tr,
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleNotificationTap(NotificationItem notification) async {
    await NotificationsStateService().markAsRead(notification.id);
    if (!mounted) return;

    if (notification.category == 'Bids' ||
        notification.title.toLowerCase().contains('bid')) {
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const ReceivedBidsScreen()));
    } else if (notification.category == 'Scans' ||
        notification.title.toLowerCase().contains('scan')) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const ScanReportScreen(orchardName: 'Kinnow Block A'),
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          backgroundColor: Colors.white,
          title: Text(
            notification.title.tr,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notification.description.tr,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.primaryText,
                  height: 1.4,
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                notification.time.tr,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.secondaryText,
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.darkGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Close'.tr,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.viewPaddingOf(context).top;

    return AnimatedBuilder(
      animation: NotificationsStateService(),
      builder: (context, child) {
        final allNotifications = NotificationsStateService().notifications;
        final filteredNotifications = _selectedCategory == 'All'
            ? allNotifications
            : allNotifications
                  .where((n) => n.category == _selectedCategory)
                  .toList();

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          child: Scaffold(
            backgroundColor: AppColors.warmCream,
            body: Column(
              children: [
                // ==========================================
                // 1. FIXED TOP HEADER BAR
                // ==========================================
                Container(
                  padding: EdgeInsets.only(
                    top: topPadding > 0 ? topPadding + 8.h : 16.h,
                    left: 20.w,
                    right: 20.w,
                    bottom: 16.h,
                  ),
                  decoration: const BoxDecoration(color: AppColors.warmCream),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Back Button
                      InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        borderRadius: BorderRadius.circular(12.r),
                        child: Container(
                          height: 40.r,
                          width: 40.r,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: AppColors.cardBorder,
                              width: 1.w,
                            ),
                          ),
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18.r,
                            color: AppColors.darkGreen,
                          ),
                        ),
                      ),

                      // Screen Title
                      Text(
                        'Notifications'.tr,
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkGreen,
                        ),
                      ),

                      // Header Actions (Mark all read & Clear all)
                      Row(
                        children: [
                          if (NotificationsStateService().unreadCount > 0)
                            IconButton(
                              onPressed: _markAllAsRead,
                              tooltip: 'Mark all as read'.tr,
                              icon: Icon(
                                Icons.done_all_rounded,
                                size: 22.r,
                                color: AppColors.darkGreen,
                              ),
                            ),
                          if (allNotifications.isNotEmpty)
                            IconButton(
                              onPressed: _clearAllNotifications,
                              tooltip: 'Clear all'.tr,
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 22.r,
                                color: AppColors.errorRed,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ==========================================
                // 2. CATEGORY CHIPS SCFilter BAR
                // ==========================================
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 4.h,
                  ),
                  child: Row(
                    children: _categories.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return Padding(
                        padding: EdgeInsets.only(right: 8.w),
                        child: FilterChip(
                          selected: isSelected,
                          showCheckmark: false,
                          label: Text(cat.tr),
                          labelStyle: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : AppColors.secondaryText,
                          ),
                          backgroundColor: Colors.white,
                          selectedColor: AppColors.darkGreen,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.r),
                            side: BorderSide(
                              color: isSelected
                                  ? AppColors.darkGreen
                                  : AppColors.cardBorder,
                              width: 1.w,
                            ),
                          ),
                          onSelected: (_) {
                            setState(() {
                              _selectedCategory = cat;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),

                SizedBox(height: 12.h),

                // ==========================================
                // 3. NOTIFICATIONS LIST / EMPTY STATE
                // ==========================================
                Expanded(
                  child: filteredNotifications.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.notifications_off_outlined,
                                size: 64.r,
                                color: AppColors.secondaryText.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                              SizedBox(height: 16.h),
                              Text(
                                'No notifications found'.tr,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryText,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'You have no notifications in "$_selectedCategory".',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          physics: const ClampingScrollPhysics(),
                          padding: EdgeInsets.only(
                            left: 20.w,
                            right: 20.w,
                            top: 8.h,
                            bottom: 100.h,
                          ),
                          itemCount: filteredNotifications.length,
                          itemBuilder: (context, index) {
                            final notification = filteredNotifications[index];
                            return _buildNotificationCard(notification);
                          },
                        ),
                ),
              ],
            ),

            // ==========================================
            // 4. FIXED BOTTOM NAVIGATION BAR
            // ==========================================
            bottomNavigationBar: const GrowerBottomNavigation(selectedIndex: 0),
          ),
        );
      },
    );
  }

  Widget _buildNotificationCard(NotificationItem notification) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: notification.isRead ? Colors.white : const Color(0xFFF4FAF5),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: notification.isRead
              ? AppColors.cardBorder
              : AppColors.darkGreen.withValues(alpha: 0.3),
          width: 1.w,
        ),
      ),
      child: InkWell(
        onTap: () => _handleNotificationTap(notification),
        borderRadius: BorderRadius.circular(16.r),
        child: Padding(
          padding: EdgeInsets.all(14.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon Badge
              Container(
                height: 40.r,
                width: 40.r,
                decoration: BoxDecoration(
                  color: notification.isRead
                      ? AppColors.darkGreen.withValues(alpha: 0.1)
                      : AppColors.darkGreen,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  notification.iconData,
                  size: 20.r,
                  color: notification.isRead
                      ? AppColors.darkGreen
                      : Colors.white,
                ),
              ),

              SizedBox(width: 12.w),

              // Title, Description & Time
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            notification.title.tr,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: notification.isRead
                                  ? FontWeight.w600
                                  : FontWeight.bold,
                              color: AppColors.primaryText,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            height: 8.r,
                            width: 8.r,
                            decoration: const BoxDecoration(
                              color: Color(0xFFF99A20),
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      notification.description.tr,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.secondaryText,
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      notification.time.tr,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColors.secondaryText.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
