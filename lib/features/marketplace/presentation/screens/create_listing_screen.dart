import 'package:flutter/material.dart';
import 'package:orivis_fyp/core/services/language_state_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/listing_state_service.dart';
import '../../../../core/services/notifications_state_service.dart';
import '../../../home/presentation/screens/grower_dashboard_screen.dart';
import '../../../home/presentation/widgets/grower_bottom_navigation.dart';

class CreateListingScreen extends StatefulWidget {
  final String orchardName;
  final String estimatedFruits;
  final String dominantStage;

  const CreateListingScreen({
    super.key,
    this.orchardName = 'Kinnow Block A',
    this.estimatedFruits = '1,248',
    this.dominantStage = 'Ripe 52%',
  });

  @override
  State<CreateListingScreen> createState() => _CreateListingScreenState();
}

class _CreateListingScreenState extends State<CreateListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _minBidFieldKey = GlobalKey<FormFieldState<String>>();
  final _varietyController = TextEditingController(text: 'Kinnow');
  final _askingPriceController = TextEditingController();
  final _minBidController = TextEditingController();
  final _notesController = TextEditingController();

  bool _openForBids = true;

  @override
  void dispose() {
    _varietyController.dispose();
    _askingPriceController.dispose();
    _minBidController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _showDemoMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message.tr),
        backgroundColor: AppColors.darkGreen,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(bottom: 90.h, left: 16.w, right: 16.w),
      ),
    );
  }

  Future<void> _handlePublishListing() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final askingPrice = int.parse(_askingPriceController.text.trim())
        .toDouble();
    final minBid = int.parse(_minBidController.text.trim()).toDouble();

    double ripenessVal = 52.0;
    final ripeMatch = RegExp(r'(\d+)').firstMatch(widget.dominantStage);
    if (ripeMatch != null) {
      ripenessVal = double.tryParse(ripeMatch.group(1) ?? '') ?? 52.0;
    }

    final estimatedFruits =
        int.tryParse(widget.estimatedFruits.replaceAll(',', '')) ?? 0;

    final newListing = ListingModel(
      id: 'lst_${DateTime.now().millisecondsSinceEpoch}',
      orchardId: DateTime.now().millisecondsSinceEpoch.toString(),
      orchardName: widget.orchardName,
      location: 'Sargodha',
      fruitVariety: _varietyController.text.trim().isEmpty
          ? 'Kinnow'
          : _varietyController.text.trim(),
      estimatedFruitCount: estimatedFruits,
      ripenessPercentage: ripenessVal,
      healthyPercentage: 85.0,
      askingPrice: askingPrice,
      minimumBid: minBid,
      createdAt: DateTime.now(),
      listingStatus: _openForBids ? ListingStatus.open : ListingStatus.paused,
      isAiScanned: true,
      notes: _notesController.text.trim(),
    );

    ListingStateService().addListing(newListing);

    await NotificationsStateService().addNotification(
      NotificationItem(
        id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Listing Published!',
        description:
            'Your listing for "${widget.orchardName}" is now live on the marketplace.',
        time: 'Just now',
        category: 'Listings',
        iconData: Icons.storefront_outlined,
        isRead: false,
      ),
    );

    _showDemoMessage(
      'Listing published! Vendors can now see "${widget.orchardName}" in their dashboard.',
    );

    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const GrowerDashboardScreen()),
          (route) => false,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.viewPaddingOf(context).top;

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
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.only(
                  top: topPadding > 0 ? topPadding + 8.h : 16.h,
                  left: 20.w,
                  right: 20.w,
                  bottom: 100.h,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ==========================================
                      // 1. HEADER ROW
                      // ==========================================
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
                                size: 18.r,
                                color: AppColors.darkGreen,
                              ),
                            ),
                          ),
                          Text(
                            'Create listing'.tr,
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkGreen,
                            ),
                          ),
                          SizedBox(width: 40.r),
                        ],
                      ),

                      SizedBox(height: 20.h),

                      // ==========================================
                      // 2. ORCHARD SUMMARY BANNER
                      // ==========================================
                      Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: AppColors.cardBorder,
                            width: 1.w,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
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
                                  size: 22.r,
                                  color: const Color(0xFFF99A20),
                                ),
                              ),
                            ),
                            SizedBox(width: 14.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.orchardName,
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryText,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    '~${widget.estimatedFruits} fruits · ${widget.dominantStage}'
                                        .tr,
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: AppColors.secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 22.h),

                      // ==========================================
                      // 3. FIELD 1 — VARIETY
                      // ==========================================
                      _buildFieldLabel('Fruit variety', isRequired: true),
                      SizedBox(height: 8.h),
                      TextFormField(
                        controller: _varietyController,
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: AppColors.primaryText,
                        ),
                        decoration: _buildInputDecoration(
                          hintText: 'Enter tree variety'.tr,
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Please enter fruit variety.'.tr
                            : null,
                      ),

                      SizedBox(height: 18.h),

                      // ==========================================
                      // 4. FIELD 2 — ASKING PRICE (PKR) *
                      // ==========================================
                      _buildFieldLabel('Asking price (PKR)', isRequired: true),
                      SizedBox(height: 8.h),
                      TextFormField(
                        controller: _askingPriceController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: AppColors.primaryText,
                        ),
                        decoration: _buildInputDecoration(
                          hintText: 'e.g. 200000 (Max 10 Lac)'.tr,
                        ),
                        onChanged: (_) {
                          if (_minBidController.text.trim().isNotEmpty) {
                            _minBidFieldKey.currentState?.validate();
                          }
                        },
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter asking price.'.tr;
                          }
                          final parsed = int.tryParse(value.trim());
                          if (parsed == null || parsed <= 0) {
                            return 'Please enter a valid asking price.'.tr;
                          }
                          if (parsed < 1000) {
                            return 'Asking price must be at least PKR 1,000.'
                                .tr;
                          }
                          if (parsed > 1000000) {
                            return 'Asking price cannot exceed PKR 10 Lac (1,000,000).'
                                .tr;
                          }
                          return null;
                        },
                      ),

                      SizedBox(height: 18.h),

                      // ==========================================
                      // 5. FIELD 3 — MINIMUM BID (PKR) *
                      // ==========================================
                      _buildFieldLabel('Minimum bid (PKR)', isRequired: true),
                      SizedBox(height: 8.h),
                      TextFormField(
                        key: _minBidFieldKey,
                        controller: _minBidController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: AppColors.primaryText,
                        ),
                        decoration: _buildInputDecoration(
                          hintText: 'e.g. 150000 (Max 10 Lac)'.tr,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter minimum bid.'.tr;
                          }
                          final parsedMin = int.tryParse(value.trim());
                          if (parsedMin == null || parsedMin <= 0) {
                            return 'Please enter a valid minimum bid.'.tr;
                          }
                          if (parsedMin < 1000) {
                            return 'Minimum bid must be at least PKR 1,000.'.tr;
                          }
                          if (parsedMin > 1000000) {
                            return 'Minimum bid cannot exceed PKR 10 Lac (1,000,000).'
                                .tr;
                          }
                          final askingText = _askingPriceController.text.trim();
                          if (askingText.isNotEmpty) {
                            final parsedAsking = int.tryParse(askingText);
                            if (parsedAsking != null &&
                                parsedMin > parsedAsking) {
                              return 'Minimum bid cannot exceed asking price.'
                                  .tr;
                            }
                          }
                          return null;
                        },
                      ),

                      SizedBox(height: 18.h),

                      // ==========================================
                      // 6. FIELD 4 — NOTES / INSTRUCTIONS
                      // ==========================================
                      _buildFieldLabel('Additional notes', isRequired: false),
                      SizedBox(height: 8.h),
                      TextFormField(
                        controller: _notesController,
                        maxLines: 3,
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: AppColors.primaryText,
                        ),
                        decoration: _buildInputDecoration(
                          hintText: 'e.g. Open for inspection on weekends.'.tr,
                        ),
                      ),

                      SizedBox(height: 22.h),

                      // ==========================================
                      // 7. OPEN FOR BIDS TOGGLE SWITCH
                      // ==========================================
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 12.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: AppColors.cardBorder,
                            width: 1.w,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Open for bids immediately'.tr,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  'Vendors can submit bids right away'.tr,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                            Switch.adaptive(
                              value: _openForBids,
                              activeThumbColor: AppColors.darkGreen,
                              activeTrackColor: AppColors.darkGreen.withValues(
                                alpha: 0.2,
                              ),
                              onChanged: (val) {
                                setState(() => _openForBids = val);
                              },
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 32.h),

                      // ==========================================
                      // 8. PUBLISH LISTING BUTTON
                      // ==========================================
                      SizedBox(
                        width: double.infinity,
                        height: 52.h,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF99A20),
                            foregroundColor: AppColors.primaryText,
                            elevation: 2,
                            shadowColor: const Color(0xFFF99A20)
                                .withValues(alpha: 0.35),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                          ),
                          onPressed: _handlePublishListing,
                          child: Text(
                            'Publish listing'.tr,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryText,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),

        // ==========================================
        // 9. PERSISTENT BOTTOM NAVIGATION BAR
        // ==========================================
        bottomNavigationBar: const GrowerBottomNavigation(selectedIndex: 3),
      ),
    );
  }

  Widget _buildFieldLabel(String labelText, {required bool isRequired}) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: labelText,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
          if (isRequired)
            TextSpan(
              text: ' *'.tr,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.errorRed,
              ),
            ),
        ],
      ),
    );
  }

  InputDecoration _buildInputDecoration({required String hintText}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(fontSize: 15.sp, color: AppColors.placeholderColor),
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: BorderSide(color: AppColors.cardBorder, width: 1.w),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: BorderSide(color: AppColors.cardBorder, width: 1.w),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: BorderSide(color: AppColors.secondaryGreen, width: 1.5.w),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: BorderSide(color: AppColors.errorRed, width: 1.w),
      ),
    );
  }
}
