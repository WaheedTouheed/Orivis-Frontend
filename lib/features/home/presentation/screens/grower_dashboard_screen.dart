import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/bids_state_service.dart';
import '../../../../core/services/language_state_service.dart';
import '../../../../core/services/notifications_state_service.dart';
import '../../../../core/services/orchard_state_service.dart';
import '../../../../core/services/profile_state_service.dart';
import '../../../../core/widgets/profile_picture_viewer.dart';
import '../../../../core/widgets/scroll_aware_pinned_header.dart';
import '../../../marketplace/presentation/screens/received_bids_screen.dart';
import '../../../scan/presentation/screens/scan_orchard_screen.dart';
import '../../../scan/presentation/screens/scan_history_screen.dart';
import '../../../scan/presentation/screens/scan_report_screen.dart';
import 'add_orchard_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'payment_schedule_screen.dart';

class GrowerDashboardScreen extends StatefulWidget {
  const GrowerDashboardScreen({super.key});

  @override
  State<GrowerDashboardScreen> createState() => _GrowerDashboardScreenState();
}

class _GrowerDashboardScreenState extends State<GrowerDashboardScreen> {
  int _selectedBottomIndex = 0;
  final ValueNotifier<double> _headerScrollOffset = ValueNotifier(0);

  @override
  void dispose() {
    _headerScrollOffset.dispose();
    super.dispose();
  }

  Future<void> _pickDashboardImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: source);
      if (pickedFile != null) {
        await ProfileStateService().updateProfileImage(pickedFile.path);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Profile picture updated successfully.'.tr),
            backgroundColor: AppColors.darkGreen,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update image: $e'.tr),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  void _openDashboardProfileViewer() {
    showProfilePictureViewer(
      context: context,
      imageFile: ProfileStateService().profileImageFile,
      name: ProfileStateService().userName,
      onChangePhoto: _showPhotoOptionsModal,
    );
  }

  void _showPhotoOptionsModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                margin: EdgeInsets.only(bottom: 16.h),
                decoration: BoxDecoration(
                  color: AppColors.cardBorder,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            Text(
              'Profile Photo Options'.tr,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
            SizedBox(height: 16.h),
            ListTile(
              leading: Icon(
                Icons.fullscreen_rounded,
                color: const Color(0xFF1976D2),
                size: 22.r,
              ),
              title: Text(
                'View Profile Picture'.tr,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.pop(ctx);
                showProfilePictureViewer(
                  context: context,
                  imageFile: ProfileStateService().profileImageFile,
                  name: ProfileStateService().userName,
                  onChangePhoto: _showPhotoOptionsModal,
                );
              },
            ),
            ListTile(
              leading: Icon(
                Icons.camera_alt_outlined,
                color: AppColors.darkGreen,
                size: 22.r,
              ),
              title: Text(
                'Take Photo (Camera)'.tr,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pickDashboardImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: Icon(
                Icons.photo_library_outlined,
                color: const Color(0xFFF99A20),
                size: 22.r,
              ),
              title: Text(
                'Choose from Gallery'.tr,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pickDashboardImage(ImageSource.gallery);
              },
            ),
            if (ProfileStateService().profileImageFile != null)
              ListTile(
                leading: Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.errorRed,
                  size: 22.r,
                ),
                title: Text(
                  'Remove Photo'.tr,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.errorRed,
                  ),
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  await ProfileStateService().clearProfileImage();
                },
              ),
            ListTile(
              leading: Icon(
                Icons.person_outline_rounded,
                color: AppColors.darkGreen,
                size: 22.r,
              ),
              title: Text(
                'View Full Profile'.tr,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  final Map<String, Map<String, dynamic>> _orchardData = {
    'Kinnow Block A': {
      'fruits': '1,248',
      'scans': '12',
      'activeListings': '1',
      'newBids': '3',
      'unripe': 12,
      'partiallyRipe': 28,
      'ripe': 52,
      'overripe': 8,
    },
    'Block C': {
      'fruits': '850',
      'scans': '8',
      'activeListings': '0',
      'newBids': '1',
      'unripe': 20,
      'partiallyRipe': 35,
      'ripe': 40,
      'overripe': 5,
    },
  };

  String _formatAmount(double amount) {
    final regex = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return amount
        .toStringAsFixed(0)
        .replaceAllMapped(regex, (match) => '${match[1]},');
  }

  void _showDemoMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message.tr),
        backgroundColor: AppColors.darkGreen,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _navigateToScanOrchard() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ScanOrchardScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        OrchardStateService(),
        BidsStateService(),
        NotificationsStateService(),
        LanguageStateService(),
      ]),
      builder: (context, child) {
        final unreadNotifications = NotificationsStateService().unreadCount;
        final selectedOrchard = OrchardStateService().selectedOrchard;
        final statusBarHeight = MediaQuery.viewPaddingOf(context).top;
        final currentData =
            _orchardData[selectedOrchard.name] ??
            _orchardData['Kinnow Block A']!;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
          ),
          child: Scaffold(
            backgroundColor: AppColors.warmCream,
            body: Stack(
              children: [
                Column(
                  children: [
                    Expanded(
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (notification) {
                          if (notification.depth == 0 &&
                              notification.metrics.axis == Axis.vertical) {
                            final offset = notification.metrics.pixels.clamp(
                              0.0,
                              double.infinity,
                            );
                            if (_headerScrollOffset.value != offset) {
                              _headerScrollOffset.value = offset;
                            }
                          }
                          return false;
                        },
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          child: Column(
                            children: [
                              Stack(
                                alignment: Alignment.topCenter,
                                children: [
                                  Container(
                                    width: double.infinity,
                                    height: 165.h + statusBarHeight,
                                    decoration: BoxDecoration(
                                      color: AppColors.darkGreen,
                                      borderRadius: BorderRadius.only(
                                        bottomLeft: Radius.circular(28.r),
                                        bottomRight: Radius.circular(28.r),
                                      ),
                                    ),
                                    padding: EdgeInsets.only(
                                      top: statusBarHeight + 16.h,
                                      left: 20.w,
                                      right: 20.w,
                                    ),
                                    child: const SizedBox.shrink(),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(
                                      top: statusBarHeight + 72.h,
                                      left: 20.w,
                                      right: 20.w,
                                    ),
                                    child: _buildEstimateCard(
                                      selectedOrchard.name,
                                      currentData,
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(
                                height: 20.h,
                              ), // Spacing before 'Start a new scan'

                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20.w),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // ==========================================
                                    // 2. START A NEW SCAN BUTTON
                                    // ==========================================
                                    SizedBox(
                                      width: double.infinity,
                                      height: 52.h,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFFF99A20,
                                          ), // Orange (#F99A20)
                                          foregroundColor:
                                              AppColors.primaryText,
                                          elevation: 3,
                                          shadowColor: const Color(0xFFF99A20)
                                              .withValues(alpha: 0.3),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              16.r,
                                            ),
                                          ),
                                        ),
                                        onPressed: _navigateToScanOrchard,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.camera_alt_outlined,
                                              size: 20.r,
                                              color: AppColors.primaryText,
                                            ),
                                            SizedBox(width: 8.w),
                                            Text(
                                              'Start a new scan'.tr,
                                              style: TextStyle(
                                                fontSize: 15.sp,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.primaryText,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),

                                    SizedBox(height: 24.h),

                                    // ==========================================
                                    // 3. QUICK ACTIONS GRID
                                    // ==========================================
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        _buildQuickActionItem(
                                          iconData: Icons.camera_alt_outlined,
                                          label: 'Scan'.tr,
                                          onTap: _navigateToScanOrchard,
                                        ),
                                        _buildQuickActionItem(
                                          iconData: Icons.access_time_outlined,
                                          label: 'History'.tr,
                                          onTap: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const ScanHistoryScreen(),
                                              ),
                                            );
                                          },
                                        ),
                                        _buildQuickActionItem(
                                          iconData: Icons.local_offer_outlined,
                                          label: 'Sell'.tr,
                                          onTap: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const ReceivedBidsScreen(),
                                              ),
                                            );
                                          },
                                        ),
                                        _buildQuickActionItem(
                                          iconData: Icons.credit_card_outlined,
                                          label: 'Payments'.tr,
                                          onTap: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const PaymentScheduleScreen(),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: 28.h),

                                    // ==========================================
                                    // 4. ORCHARDS SELECTOR SECTION
                                    // ==========================================
                                    Text(
                                      'Orchards'.tr,
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryText,
                                      ),
                                    ),

                                    SizedBox(height: 12.h),

                                    Wrap(
                                      spacing: 10.w,
                                      runSpacing: 10.h,
                                      children: [
                                        ...OrchardStateService().orchards.map((
                                          orchard,
                                        ) {
                                          final isSelected =
                                              OrchardStateService()
                                                  .selectedOrchard
                                                  .id ==
                                              orchard.id;
                                          return InkWell(
                                            onTap: () {
                                              setState(() {
                                                OrchardStateService()
                                                    .selectOrchard(orchard);
                                              });
                                            },
                                            borderRadius: BorderRadius.circular(
                                              12.r,
                                            ),
                                            child: Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 16.w,
                                                vertical: 10.h,
                                              ),
                                              decoration: BoxDecoration(
                                                color: isSelected
                                                    ? const Color(0xFFFFEDD5)
                                                    : Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(12.r),
                                                border: Border.all(
                                                  color: isSelected
                                                      ? const Color(0xFFF99A20)
                                                      : AppColors.cardBorder,
                                                  width: isSelected
                                                      ? 1.5.w
                                                      : 1.w,
                                                ),
                                              ),
                                              child: Text(
                                                orchard.name,
                                                style: TextStyle(
                                                  fontSize: 13.sp,
                                                  fontWeight: FontWeight.w600,
                                                  color: isSelected
                                                      ? AppColors.darkGreen
                                                      : AppColors.primaryText,
                                                ),
                                              ),
                                            ),
                                          );
                                        }),
                                        InkWell(
                                          onTap: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const AddOrchardScreen(),
                                              ),
                                            );
                                          },
                                          borderRadius: BorderRadius.circular(
                                            12.r,
                                          ),
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 16.w,
                                              vertical: 10.h,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(12.r),
                                              border: Border.all(
                                                color: AppColors.cardBorder,
                                                width: 1.w,
                                              ),
                                            ),
                                            child: Text(
                                              '+ Add'.tr,
                                              style: TextStyle(
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.darkGreen,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: 28.h),

                                    // ==========================================
                                    // 5. RIPENESS OVERVIEW CARD
                                    // ==========================================
                                    Container(
                                      padding: EdgeInsets.all(18.w),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(
                                          20.r,
                                        ),
                                        border: Border.all(
                                          color: AppColors.cardBorder,
                                          width: 1.w,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.04,
                                            ),
                                            blurRadius: 10,
                                            offset: const Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Title & Link
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  'Ripeness overview'.tr,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 16.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color:
                                                        AppColors.primaryText,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 8.w),
                                              InkWell(
                                                onTap: () {
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          ScanReportScreen(
                                                            orchardName:
                                                                selectedOrchard
                                                                    .name,
                                                          ),
                                                    ),
                                                  );
                                                },
                                                child: Text(
                                                  'Full report'.tr,
                                                  style: TextStyle(
                                                    fontSize: 14.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.darkGreen,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),

                                          SizedBox(height: 16.h),

                                          // Stacked Percentage Bar
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              6.r,
                                            ),
                                            child: SizedBox(
                                              height: 12.h,
                                              width: double.infinity,
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    flex: currentData['unripe'],
                                                    child: Container(
                                                      color: const Color(
                                                        0xFF9BC6A0,
                                                      ),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    flex:
                                                        currentData['partiallyRipe'],
                                                    child: Container(
                                                      color: const Color(
                                                        0xFFD8BF45,
                                                      ),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    flex: currentData['ripe'],
                                                    child: Container(
                                                      color: const Color(
                                                        0xFFF99A20,
                                                      ),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    flex:
                                                        currentData['overripe'],
                                                    child: Container(
                                                      color: const Color(
                                                        0xFFB5623B,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),

                                          SizedBox(height: 16.h),

                                          // Legend Items
                                          Wrap(
                                            spacing: 14.w,
                                            runSpacing: 8.h,
                                            children: [
                                              _buildLegendItem(
                                                color: const Color(0xFF9BC6A0),
                                                label:
                                                    'Unripe ${currentData['unripe']}%'
                                                        .tr,
                                              ),
                                              _buildLegendItem(
                                                color: const Color(0xFFD8BF45),
                                                label:
                                                    'Partially ripe ${currentData['partiallyRipe']}%'
                                                        .tr,
                                              ),
                                              _buildLegendItem(
                                                color: const Color(0xFFF99A20),
                                                label:
                                                    'Ripe ${currentData['ripe']}%'
                                                        .tr,
                                              ),
                                              _buildLegendItem(
                                                color: const Color(0xFFB5623B),
                                                label:
                                                    'Overripe ${currentData['overripe']}%'
                                                        .tr,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),

                                    SizedBox(height: 28.h),

                                    // ==========================================
                                    // 6. RECENT SCANS SECTION (3 Cards)
                                    // ==========================================
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Recent scans'.tr,
                                          style: TextStyle(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primaryText,
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const ScanHistoryScreen(),
                                              ),
                                            );
                                          },
                                          child: Text(
                                            'See all'.tr,
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.darkGreen,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: 12.h),

                                    // Scan Card 1
                                    _buildRecentScanCard(
                                      orchardTitle: 'Kinnow Block A',
                                      subtitle: 'Today · 1,248 fruits'.tr,
                                      statusLabel: 'Completed',
                                      isCompleted: true,
                                    ),

                                    SizedBox(height: 10.h),

                                    // Scan Card 2
                                    _buildRecentScanCard(
                                      orchardTitle: 'Block C',
                                      subtitle: '3 days ago · 860 fruits'.tr,
                                      statusLabel: 'Completed',
                                      isCompleted: true,
                                    ),

                                    SizedBox(height: 10.h),

                                    // Scan Card 3
                                    _buildRecentScanCard(
                                      orchardTitle: 'Kinnow Block A',
                                      subtitle: 'Last week · — fruits'.tr,
                                      statusLabel: 'Processing',
                                      isCompleted: false,
                                    ),

                                    SizedBox(height: 28.h),

                                    // ==========================================
                                    // 7. YOUR LISTING SECTION
                                    // ==========================================
                                    Text(
                                      'Your listing'.tr,
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryText,
                                      ),
                                    ),

                                    SizedBox(height: 12.h),

                                    Container(
                                      padding: EdgeInsets.all(18.w),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(
                                          20.r,
                                        ),
                                        border: Border.all(
                                          color: AppColors.cardBorder,
                                          width: 1.w,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.04,
                                            ),
                                            blurRadius: 10,
                                            offset: const Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Title & Active Badge
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  selectedOrchard.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 16.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color:
                                                        AppColors.primaryText,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 8.w),
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 10.w,
                                                  vertical: 5.h,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: const Color(
                                                    0xFFEAF1E9,
                                                  ), // Light green badge
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        10.r,
                                                      ),
                                                ),
                                                child: Text(
                                                  'Active'.tr,
                                                  style: TextStyle(
                                                    fontSize: 12.sp,
                                                    fontWeight: FontWeight.bold,
                                                    color: AppColors.darkGreen,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),

                                          SizedBox(height: 8.h),

                                          // Bidding Summary Details
                                          Text(
                                            'Asking PKR ${_formatAmount(selectedOrchard.askingPrice)} · ${BidsStateService().bidCount} ${BidsStateService().bidCount == 1 ? "bid" : "bids"}',
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              height: 1.35,
                                              color: AppColors.secondaryText,
                                            ),
                                          ),

                                          SizedBox(height: 16.h),

                                          // Outlined Button: Review bids
                                          SizedBox(
                                            width: double.infinity,
                                            height: 48.h,
                                            child: OutlinedButton(
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor:
                                                    AppColors.darkGreen,
                                                side: BorderSide(
                                                  color: AppColors.darkGreen,
                                                  width: 1.5.w,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        14.r,
                                                      ),
                                                ),
                                              ),
                                              onPressed: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        const ReceivedBidsScreen(),
                                                  ),
                                                );
                                              },
                                              child: Text(
                                                'Review bids'.tr,
                                                style: TextStyle(
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.darkGreen,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    SizedBox(height: 28.h),

                                    // ==========================================
                                    // 8. SCANNING TIP CARD
                                    // ==========================================
                                    Container(
                                      padding: EdgeInsets.all(18.w),
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFFEAF1E9,
                                        ), // Light pale green background
                                        borderRadius: BorderRadius.circular(
                                          20.r,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.lightbulb_outline_rounded,
                                                size: 20.r,
                                                color: AppColors.darkGreen,
                                              ),
                                              SizedBox(width: 8.w),
                                              Text(
                                                'Scanning tip'.tr,
                                                style: TextStyle(
                                                  fontSize: 15.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.darkGreen,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 8.h),
                                          Text(
                                            'Move slowly around the tree for about 20 seconds in even daylight. Steady footage gives a more reliable count.'
                                                .tr,
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              height: 1.4,
                                              color: AppColors.secondaryText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    SizedBox(height: 20.h),

                                    // ==========================================
                                    // 9. SAMPLE DATA DISCLAIMER
                                    // ==========================================
                                    Center(
                                      child: Text(
                                        'All figures are sample data for the prototype.'
                                            .tr,
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: AppColors.secondaryText,
                                        ),
                                      ),
                                    ),

                                    SizedBox(height: 28.h),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: ScrollAwarePinnedHeader(
                    scrollOffset: _headerScrollOffset,
                    backgroundColor: AppColors.darkGreen,
                    toolbarHeight: 72.h,
                    contentPadding: EdgeInsets.only(
                      top: 16.h,
                      left: 20.w,
                      right: 20.w,
                    ),
                    child: _buildProfileHeaderRow(unreadNotifications),
                  ),
                ),
              ],
            ),

            // ==========================================
            // 10. PERSISTENT BOTTOM NAVIGATION BAR
            // ==========================================
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24.r),
                  topRight: Radius.circular(24.r),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildBottomNavItem(
                        index: 0,
                        iconData: Icons.home_outlined,
                        activeIconData: Icons.home_rounded,
                        label: 'Home'.tr,
                      ),
                      _buildBottomNavItem(
                        index: 1,
                        iconData: Icons.access_time_outlined,
                        activeIconData: Icons.access_time_filled_rounded,
                        label: 'History'.tr,
                      ),
                      // Center Elevated Scan Action
                      _buildCenterScanNavItem(),
                      _buildBottomNavItem(
                        index: 3,
                        iconData: Icons.local_offer_outlined,
                        activeIconData: Icons.local_offer_rounded,
                        label: 'Bids'.tr,
                      ),
                      _buildBottomNavItem(
                        index: 4,
                        iconData: Icons.person_outline_rounded,
                        activeIconData: Icons.person_rounded,
                        label: 'Profile'.tr,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileHeaderRow(int unreadNotifications) {
    return AnimatedBuilder(
      animation: ProfileStateService(),
      builder: (context, child) {
        final profileService = ProfileStateService();
        final imageFile = profileService.profileImageFile;
        final userName = profileService.userName;
        final initials = userName.isNotEmpty
            ? userName
                  .split(' ')
                  .map((part) => part.isNotEmpty ? part[0] : '')
                  .take(2)
                  .join()
                  .toUpperCase()
            : 'GA';

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: _openDashboardProfileViewer,
              borderRadius: BorderRadius.circular(24.r),
              child: Stack(
                children: [
                  Container(
                    width: 48.r,
                    height: 48.r,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF99A20),
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: imageFile != null
                          ? Image.file(imageFile, fit: BoxFit.cover)
                          : Center(
                              child: Text(
                                initials,
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: EdgeInsets.all(3.r),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.camera_alt,
                        size: 11.r,
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(8.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Assalam-o-Alaikum'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: AppColors.subtitleLight,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      userName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 8.w),
            InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const NotificationsScreen(),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(16.r),
              child: Container(
                height: 44.r,
                width: 44.r,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      Icons.notifications_none_outlined,
                      size: 22.r,
                      color: Colors.white,
                    ),
                    if (unreadNotifications > 0)
                      Positioned(
                        top: 5.r,
                        right: 5.r,
                        child: Container(
                          constraints: BoxConstraints(
                            minWidth: 14.r,
                            minHeight: 14.r,
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 2.r),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF99A20),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '$unreadNotifications',
                              style: TextStyle(
                                fontSize: 9.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEstimateCard(
    String orchardName,
    Map<String, dynamic> currentData,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.cardBorder, width: 1.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Latest AI estimate ? $orchardName'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.secondaryText,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE8C7),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  'Sample'.tr,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFB5623B),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${currentData['fruits']}',
                style: TextStyle(
                  fontSize: 32.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkGreen,
                ),
              ),
              SizedBox(width: 6.w),
              Text(
                'fruits'.tr,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.secondaryText,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(color: AppColors.cardBorder, thickness: 1.w, height: 1.h),
          SizedBox(height: 12.h),
          Row(
            children: [
              _buildStatCol('${currentData['scans']}', 'Scans'),
              _buildStatCol(
                '${currentData['activeListings']}',
                'Active listing',
              ),
              _buildStatCol(
                '${currentData['newBids']}',
                'New bids',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ReceivedBidsScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentScanCard({
    required String orchardTitle,
    required String subtitle,
    required String statusLabel,
    required bool isCompleted,
  }) {
    return Container(
      padding: EdgeInsets.all(14.w),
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
      child: Row(
        children: [
          // Fruit Thumbnail Container
          Container(
            height: 52.r,
            width: 52.r,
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

          // Details Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  orchardTitle,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryText,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  subtitle.tr,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 8.w),

          // Status Badge
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: isCompleted
                  ? const Color(0xFFEAF1E9) // Light green
                  : const Color(0xFFFFE8C7), // Pale orange
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Text(
              statusLabel.tr,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: isCompleted
                    ? AppColors.darkGreen
                    : const Color(0xFFB5623B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCol(String count, String label, {VoidCallback? onTap}) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 4.h),
          child: Column(
            children: [
              Text(
                count,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkGreen,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                label.tr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.secondaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionItem({
    required IconData iconData,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Column(
        children: [
          Container(
            height: 56.r,
            width: 56.r,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.cardBorder, width: 1.w),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Center(
              child: Icon(iconData, size: 22.r, color: AppColors.primaryText),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            label.tr,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem({required Color color, required String label}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 8.r,
          width: 8.r,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 6.w),
        Text(
          label.tr,
          style: TextStyle(fontSize: 12.sp, color: AppColors.secondaryText),
        ),
      ],
    );
  }

  Widget _buildBottomNavItem({
    required int index,
    required IconData iconData,
    required IconData activeIconData,
    required String label,
  }) {
    final isSelected = _selectedBottomIndex == index;

    return InkWell(
      onTap: () {
        if (index == 1) {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const ScanHistoryScreen()));
        } else if (index == 3) {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const ReceivedBidsScreen()));
        } else if (index == 4) {
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
        } else {
          setState(() {
            _selectedBottomIndex = index;
          });
          if (index != 0) {
            _showDemoMessage('Demo mode: $label tab is not connected yet.');
          }
        }
      },
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE3EFE6) : Colors.transparent,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIconData : iconData,
              size: 22.r,
              color: isSelected ? AppColors.darkGreen : AppColors.secondaryText,
            ),
            SizedBox(height: 2.h),
            Text(
              label.tr,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected
                    ? AppColors.darkGreen
                    : AppColors.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterScanNavItem() {
    return InkWell(
      onTap: _navigateToScanOrchard,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: const Color(0xFFF99A20), // Prominent Orange (#F99A20)
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFF99A20).withValues(alpha: 0.35),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.camera_alt_outlined,
              size: 22.r,
              color: AppColors.primaryText,
            ),
            SizedBox(height: 2.h),
            Text(
              'Scan'.tr,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
