import 'package:flutter/material.dart';
import 'package:orivis_fyp/core/services/language_state_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../home/presentation/widgets/grower_bottom_navigation.dart';
import 'scan_orchard_screen.dart';
import 'scan_processing_screen.dart';
import 'scan_report_screen.dart';

class ScanRecordItem {
  final String id;
  final String orchardName;
  final String timeText;
  final String fruitCountText;
  final String status; // 'Completed', 'Processing', 'Failed'

  ScanRecordItem({
    required this.id,
    required this.orchardName,
    required this.timeText,
    required this.fruitCountText,
    required this.status,
  });
}

class ScanHistoryScreen extends StatefulWidget {
  const ScanHistoryScreen({super.key});

  @override
  State<ScanHistoryScreen> createState() => _ScanHistoryScreenState();
}

class _ScanHistoryScreenState extends State<ScanHistoryScreen> {
  String _selectedFilter = 'All';

  final List<String> _filters = ['All', 'Completed', 'Processing', 'Failed'];

  final List<ScanRecordItem> _scanRecords = [
    ScanRecordItem(
      id: '1',
      orchardName: 'Kinnow Block A',
      timeText: 'Today',
      fruitCountText: '1,248 fruits',
      status: 'Completed',
    ),
    ScanRecordItem(
      id: '2',
      orchardName: 'Block C',
      timeText: '3 days ago',
      fruitCountText: '860 fruits',
      status: 'Completed',
    ),
    ScanRecordItem(
      id: '3',
      orchardName: 'Kinnow Block A',
      timeText: 'Last week',
      fruitCountText: '— fruits',
      status: 'Processing',
    ),
    ScanRecordItem(
      id: '4',
      orchardName: 'Block B',
      timeText: '2 weeks ago',
      fruitCountText: '— fruits',
      status: 'Failed',
    ),
  ];

  List<ScanRecordItem> get _filteredRecords {
    if (_selectedFilter == 'All') {
      return _scanRecords;
    }
    return _scanRecords.where((r) => r.status == _selectedFilter).toList();
  }

  void _handleCardTap(ScanRecordItem record) {
    if (record.status == 'Completed') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ScanReportScreen(orchardName: record.orchardName),
        ),
      );
    } else if (record.status == 'Processing') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ScanProcessingScreen(orchardName: record.orchardName),
        ),
      );
    } else if (record.status == 'Failed') {
      _handleRetryScan(record);
    }
  }

  void _handleRetryScan(ScanRecordItem record) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ScanOrchardScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.viewPaddingOf(context).top;
    final filtered = _filteredRecords;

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
            // 1. FIXED TOP APP BAR & FILTER TABS
            // ==========================================
            Container(
              padding: EdgeInsets.only(
                top: topPadding > 0 ? topPadding + 8.h : 16.h,
                left: 20.w,
                right: 20.w,
                bottom: 12.h,
              ),
              decoration: BoxDecoration(color: AppColors.warmCream),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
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
                            size: 20.r,
                            color: AppColors.darkGreen,
                          ),
                        ),
                      ),
                      Text(
                        'Scan history'.tr,
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkGreen,
                        ),
                      ),
                      SizedBox(width: 40.r), // Spacer
                    ],
                  ),

                  SizedBox(height: 16.h),

                  // Status Filter Tabs
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const ClampingScrollPhysics(),
                    child: Row(
                      children: _filters.map((filter) {
                        final isSelected = _selectedFilter == filter;
                        return Padding(
                          padding: EdgeInsets.only(right: 8.w),
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _selectedFilter = filter;
                              });
                            },
                            borderRadius: BorderRadius.circular(12.r),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 10.h,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFFFEDD5)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFFF99A20)
                                      : AppColors.cardBorder,
                                  width: isSelected ? 1.5.w : 1.w,
                                ),
                              ),
                              child: Text(
                                filter.tr,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? AppColors.darkGreen
                                      : AppColors.primaryText,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  SizedBox(height: 12.h),

                  Divider(
                    height: 1.h,
                    thickness: 1.w,
                    color: AppColors.cardBorder,
                  ),
                ],
              ),
            ),

            // ==========================================
            // 2. SCROLLABLE SCAN CARDS
            // ==========================================
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            height: 64.r,
                            width: 64.r,
                            decoration: BoxDecoration(
                              color: AppColors.lightGreen,
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Icon(
                              Icons.access_time_outlined,
                              size: 32.r,
                              color: AppColors.darkGreen,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            'No scan records found'.tr,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryText,
                            ),
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            'There are no scans under "$_selectedFilter".',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView(
                      physics: const ClampingScrollPhysics(),
                      padding: EdgeInsets.only(
                        left: 20.w,
                        right: 20.w,
                        top: 8.h,
                        bottom: 100.h,
                      ),
                      children: [
                        ...filtered.map((record) => _buildScanCard(record)),
                        SizedBox(height: 16.h),
                        Center(
                          child: Text(
                            'Sample records.'.tr,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ),
                        SizedBox(height: 24.h),
                      ],
                    ),
            ),
          ],
        ),

        bottomNavigationBar: const GrowerBottomNavigation(selectedIndex: 1),
      ),
    );
  }

  Widget _buildScanCard(ScanRecordItem record) {
    Color badgeBg;
    Color badgeText;
    if (record.status == 'Completed') {
      badgeBg = const Color(0xFFE3EFE6);
      badgeText = AppColors.darkGreen;
    } else if (record.status == 'Processing') {
      badgeBg = const Color(0xFFFFEDD5);
      badgeText = const Color(0xFFC2410C);
    } else {
      // Failed
      badgeBg = const Color(0xFFFEE2E2);
      badgeText = AppColors.errorRed;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.cardBorder, width: 1.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20.r),
        child: InkWell(
          onTap: () => _handleCardTap(record),
          borderRadius: BorderRadius.circular(20.r),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Left Icon: Dark Green Container with Orange Fruit Symbol
                Container(
                  height: 46.r,
                  width: 46.r,
                  decoration: BoxDecoration(
                    color: AppColors.darkGreen,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.circle,
                      size: 20.r,
                      color: const Color(0xFFF99A20),
                    ),
                  ),
                ),
                SizedBox(width: 14.w),

                // Center Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        record.orchardName,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryText,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        '${record.timeText} · ${record.fruitCountText}'.tr,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(width: 8.w),

                // Right Column: Badge (+ Retry Button for Failed)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        record.status.tr,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: badgeText,
                        ),
                      ),
                    ),
                    if (record.status == 'Failed') ...[
                      SizedBox(height: 6.h),
                      InkWell(
                        onTap: () => _handleRetryScan(record),
                        borderRadius: BorderRadius.circular(6.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 4.w,
                            vertical: 2.h,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Retry'.tr,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.darkGreen,
                                ),
                              ),
                              SizedBox(width: 2.w),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 16.r,
                                color: AppColors.darkGreen,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

}
