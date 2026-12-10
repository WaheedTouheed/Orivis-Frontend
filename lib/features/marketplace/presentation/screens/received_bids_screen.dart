import 'package:flutter/material.dart';
import 'package:orivis_fyp/core/services/language_state_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/bids_state_service.dart';
import '../../../../core/services/listing_state_service.dart';
import '../../../../core/services/notifications_state_service.dart';
import '../../../../core/services/orders_state_service.dart';
import '../../../../core/services/payments_state_service.dart';
import '../../../home/presentation/widgets/grower_bottom_navigation.dart';

class ReceivedBidsScreen extends StatefulWidget {
  const ReceivedBidsScreen({super.key});

  @override
  State<ReceivedBidsScreen> createState() => _ReceivedBidsScreenState();
}

class _ReceivedBidsScreenState extends State<ReceivedBidsScreen> {
  String _formatAmount(double amount) {
    final regex = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return amount
        .toStringAsFixed(0)
        .replaceAllMapped(regex, (match) => '${match[1]},');
  }

  ListingModel? _listingForBid(BidItem bid) {
    for (final vendorBid in ListingStateService().vendorBids) {
      if (vendorBid.id == bid.id) {
        return ListingStateService().getById(vendorBid.listingId);
      }
    }
    return ListingStateService().getById(bid.listingId);
  }

  void _showAcceptanceBlockedMessage(BidItem bid, ListingModel? listing) {
    final message = listing == null
        ? 'This bid cannot be accepted because its listing and asking price could not be verified.'
        : 'This bid cannot be accepted. PKR ${_formatAmount(bid.amount)} is below the asking price of PKR ${_formatAmount(listing.askingPrice)}.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.errorRed,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showConfirmationDialog({required BidItem bid, required bool isAccept}) {
    final listing = _listingForBid(bid);
    if (isAccept && (listing == null || bid.amount < listing.askingPrice)) {
      _showAcceptanceBlockedMessage(bid, listing);
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        backgroundColor: Colors.white,
        title: Text(
          isAccept ? 'Accept Bid?' : 'Reject Bid?',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.darkGreen,
          ),
        ),
        content: Text(
          isAccept
              ? 'Are you sure you want to accept the bid of PKR ${_formatAmount(bid.amount)} from ${bid.companyName}?'
              : 'Are you sure you want to reject the bid from ${bid.companyName}?',
          style: TextStyle(fontSize: 14.sp, color: AppColors.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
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
              backgroundColor: isAccept
                  ? AppColors.darkGreen
                  : AppColors.errorRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            onPressed: () async {
              final currentListing = isAccept ? _listingForBid(bid) : null;
              if (isAccept &&
                  (currentListing == null ||
                      bid.amount < currentListing.askingPrice)) {
                Navigator.of(context).pop();
                _showAcceptanceBlockedMessage(bid, currentListing);
                return;
              }

              Navigator.of(context).pop();
              if (isAccept) {
                final orchardName = currentListing!.orchardName;
                OrdersStateService().reflectAcceptedBid(
                  bidId: bid.id,
                  orchardName: orchardName,
                  amount: bid.amount,
                  quantity: bid.quantity,
                  growerName: 'Grower account',
                );
                PaymentsStateService().syncAcceptedBid(
                  orchardName: orchardName,
                  totalAmount: bid.amount,
                  growerName: 'Grower account',
                );
                ListingStateService().updateVendorBidStatus(
                  bid.id,
                  VendorBidStatus.accepted,
                );
                await NotificationsStateService().addNotification(
                  NotificationItem(
                    id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
                    title: 'Bid Accepted!',
                    description:
                        'You accepted ${bid.companyName}\'s bid of PKR ${_formatAmount(bid.amount)} for $orchardName.',
                    time: 'Just now',
                    category: 'Bids',
                    iconData: Icons.check_circle_outline,
                    isRead: false,
                  ),
                );
              } else {
                ListingStateService().updateVendorBidStatus(
                  bid.id,
                  VendorBidStatus.rejected,
                );
                await NotificationsStateService().addNotification(
                  NotificationItem(
                    id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
                    title: 'Bid Rejected',
                    description:
                        'You rejected ${bid.companyName}\'s bid for Kinnow Block A.',
                    time: 'Just now',
                    category: 'Bids',
                    iconData: Icons.cancel_outlined,
                    isRead: false,
                  ),
                );
              }
              await BidsStateService().removeBid(bid.id);
              if (!mounted) return;
              ScaffoldMessenger.of(this.context).showSnackBar(
                SnackBar(
                  content: Text(
                    isAccept
                        ? 'Bid from ${bid.companyName} accepted successfully.'
                        : 'Bid from ${bid.companyName} rejected.',
                  ),
                  backgroundColor: isAccept
                      ? AppColors.darkGreen
                      : AppColors.errorRed,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: Text(
              isAccept ? 'Accept' : 'Reject',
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

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.viewPaddingOf(context).top;

    return AnimatedBuilder(
      animation: BidsStateService(),
      builder: (context, child) {
        final bids = BidsStateService().bids;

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
                // 1. FIXED TOP APP BAR
                // ==========================================
                Container(
                  padding: EdgeInsets.only(
                    top: topPadding > 0 ? topPadding + 8.h : 16.h,
                    left: 20.w,
                    right: 20.w,
                    bottom: 16.h,
                  ),
                  decoration: BoxDecoration(color: AppColors.warmCream),
                  child: Row(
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
                        'Received bids'.tr,
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkGreen,
                        ),
                      ),
                      SizedBox(width: 40.r), // Spacer for title centering
                    ],
                  ),
                ),

                // ==========================================
                // 2. SCROLLABLE CONTENT (Orchard Summary + Bid Cards)
                // ==========================================
                Expanded(
                  child: ListView(
                    physics: const ClampingScrollPhysics(),
                    padding: EdgeInsets.only(
                      left: 20.w,
                      right: 20.w,
                      top: 8.h,
                      bottom: 100.h,
                    ),
                    children: [
                      // Orchard Summary Card
                      Container(
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: AppColors.cardBorder,
                            width: 1.w,
                          ),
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
                            Container(
                              height: 42.r,
                              width: 42.r,
                              decoration: BoxDecoration(
                                color: AppColors.darkGreen,
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.circle,
                                  size: 18.r,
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
                                    'Kinnow Block A'.tr,
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryText,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Asking PKR 200,000 · ${bids.length} ${bids.length == 1 ? "bid" : "bids"}',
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

                      SizedBox(height: 16.h),

                      // Bid Cards
                      if (bids.isEmpty)
                        Container(
                          padding: EdgeInsets.symmetric(
                            vertical: 40.h,
                            horizontal: 20.w,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(
                              color: AppColors.cardBorder,
                              width: 1.w,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.local_offer_outlined,
                                size: 48.r,
                                color: AppColors.secondaryText.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                              SizedBox(height: 12.h),
                              Text(
                                'No pending bids'.tr,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryText,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'All bids have been actioned.'.tr,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ...bids.map((bid) => _buildBidCard(bid)),

                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ],
            ),

            bottomNavigationBar: const GrowerBottomNavigation(selectedIndex: 3),
          ),
        );
      },
    );
  }

  Widget _buildBidCard(BidItem bid) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Company Initials + Name & Quantity + Status Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 44.r,
                width: 44.r,
                decoration: BoxDecoration(
                  color: AppColors.darkGreen,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Center(
                  child: Text(
                    bid.initials,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bid.companyName,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryText,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      bid.quantity,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatusBadge(bid.status),
            ],
          ),

          SizedBox(height: 16.h),

          // Middle row: Bid Amount and Highest Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'PKR ${_formatAmount(bid.amount)}'.tr,
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),
              if (bid.isHighest)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEDD5), // light orange
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    'Highest'.tr,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFC2410C),
                    ),
                  ),
                ),
            ],
          ),

          SizedBox(height: 16.h),

          // Bottom buttons: Reject and Accept
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44.h,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.errorRed,
                      side: BorderSide(color: AppColors.errorRed, width: 1.5.w),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    onPressed: () =>
                        _showConfirmationDialog(bid: bid, isAccept: false),
                    child: Text(
                      'Reject'.tr,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.errorRed,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: SizedBox(
                  height: 44.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.darkGreen,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shadowColor: AppColors.darkGreen.withValues(alpha: 0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    onPressed: () =>
                        _showConfirmationDialog(bid: bid, isAccept: true),
                    child: Text(
                      'Accept'.tr,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;
    if (status == 'Accepted') {
      bgColor = const Color(0xFFE3EFE6);
      textColor = AppColors.darkGreen;
    } else if (status == 'Rejected') {
      bgColor = const Color(0xFFFEE2E2);
      textColor = AppColors.errorRed;
    } else {
      bgColor = const Color(0xFFFFEDD5); // soft pale orange
      textColor = const Color(0xFFC2410C);
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        status.tr,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}
