import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/language_state_service.dart';
import '../../../../core/services/listing_state_service.dart';
import '../../../../core/services/notifications_state_service.dart';
import '../../../../core/services/profile_state_service.dart';
import '../../../../core/widgets/profile_picture_viewer.dart';
import '../../../../core/widgets/scroll_aware_pinned_header.dart';
import 'vendor_notifications_screen.dart';
import 'vendor_profile_screen.dart';
import 'vendor_bid_screen.dart';
import 'vendor_bids_history_screen.dart';
import 'vendor_payments_screen.dart';
import '../widgets/vendor_bottom_navigation.dart';

class VendorDashboardScreen extends StatefulWidget {
  const VendorDashboardScreen({super.key});

  @override
  State<VendorDashboardScreen> createState() => _VendorDashboardScreenState();
}

class _VendorDashboardScreenState extends State<VendorDashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<double> _headerScrollOffset = ValueNotifier(0);
  String _searchQuery = '';
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Mostly ripe',
    'High yield',
    'Newest',
  ];

  Future<void> _pickVendorImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: source);
      if (pickedFile != null) {
        await ProfileStateService().updateProfileImage(pickedFile.path);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Vendor profile picture updated successfully.'.tr),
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

  void _openVendorDashboardProfileViewer() {
    showProfilePictureViewer(
      context: context,
      imageFile: ProfileStateService().hasProfileImage
          ? ProfileStateService().profileImageUrl
          : ProfileStateService().profileImageFile,
      name: ProfileStateService().userName.contains('Grower')
          ? 'Al-Noor Traders'
          : ProfileStateService().userName,
      onChangePhoto: _showVendorPhotoModal,
    );
  }

  String _vendorInitials(String name) {
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0])
        .join()
        .toUpperCase();
    return initials.isEmpty ? 'AN' : initials;
  }

  void _showVendorPhotoModal() {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.9,
          ),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            ),
            child: SingleChildScrollView(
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
                    'Vendor Profile Photo Options'.tr,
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
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      showProfilePictureViewer(
                        context: context,
                        imageFile: ProfileStateService().hasProfileImage
                            ? ProfileStateService().profileImageUrl
                            : ProfileStateService().profileImageFile,
                        name: ProfileStateService().userName.contains('Grower')
                            ? 'Al-Noor Traders'
                            : ProfileStateService().userName,
                        onChangePhoto: _showVendorPhotoModal,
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
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickVendorImage(ImageSource.camera);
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
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickVendorImage(ImageSource.gallery);
                    },
                  ),
                  if (ProfileStateService().hasProfileImage)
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
                        await ProfileStateService().deleteProfileImage();
                      },
                    ),
                  ListTile(
                    leading: Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.darkGreen,
                      size: 22.r,
                    ),
                    title: Text(
                      'View Full Vendor Profile'.tr,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const VendorProfileScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _headerScrollOffset.dispose();
    super.dispose();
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

  String _formatAmount(double amount) {
    final regex = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return amount
        .toStringAsFixed(0)
        .replaceAllMapped(regex, (match) => '${match[1]},');
  }

  String _formatCount(int count) {
    final regex = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return count.toString().replaceAllMapped(regex, (match) => '${match[1]},');
  }

  List<ListingModel> _filteredListings(List<ListingModel> all) {
    List<ListingModel> result = all
        .where((l) => l.listingStatus == ListingStatus.open)
        .toList();

    // Search filter
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result
          .where(
            (l) =>
                l.orchardName.toLowerCase().contains(q) ||
                l.location.toLowerCase().contains(q),
          )
          .toList();
    }

    // Category filter
    switch (_selectedCategory) {
      case 'Mostly ripe':
        result = result.where((l) => l.ripenessPercentage >= 60).toList();
        break;
      case 'High yield':
        result = result
          ..sort(
            (a, b) => b.estimatedFruitCount.compareTo(a.estimatedFruitCount),
          );
        break;
      case 'Newest':
        result = result..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      default:
        break;
    }

    return result;
  }

  void _showFilterBottomSheet() {
    String? tempVariety;
    String? tempLocation;
    double minPrice = 0;
    double maxPrice = 500000;
    bool aiOnly = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          padding: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
            top: 20.h,
            bottom: MediaQuery.paddingOf(ctx).bottom + 20.h,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColors.cardBorder,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Filter listings'.tr,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryText,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setModalState(() {
                          tempVariety = null;
                          tempLocation = null;
                          minPrice = 0;
                          maxPrice = 500000;
                          aiOnly = false;
                        });
                      },
                      child: Text(
                        'Clear filters'.tr,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.secondaryGreen,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),

                // Fruit variety
                Text(
                  'Fruit variety'.tr,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
                SizedBox(height: 8.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: ['Kinnow', 'Mandarin', 'Mixed citrus', 'Orange']
                      .map(
                        (v) => ChoiceChip(
                          label: Text(
                            v,
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: tempVariety == v
                                  ? AppColors.darkGreen
                                  : AppColors.secondaryText,
                            ),
                          ),
                          selected: tempVariety == v,
                          selectedColor: const Color(0xFFE3EFE6),
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: tempVariety == v
                                ? AppColors.darkGreen
                                : AppColors.cardBorder,
                          ),
                          onSelected: (sel) {
                            setModalState(() {
                              tempVariety = sel ? v : null;
                            });
                          },
                        ),
                      )
                      .toList(),
                ),
                SizedBox(height: 16.h),

                // Location
                Text(
                  'Location'.tr,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
                SizedBox(height: 8.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: ['Sargodha', 'Bhalwal', 'Lahore', 'Multan']
                      .map(
                        (loc) => ChoiceChip(
                          label: Text(
                            loc,
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: tempLocation == loc
                                  ? AppColors.darkGreen
                                  : AppColors.secondaryText,
                            ),
                          ),
                          selected: tempLocation == loc,
                          selectedColor: const Color(0xFFE3EFE6),
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: tempLocation == loc
                                ? AppColors.darkGreen
                                : AppColors.cardBorder,
                          ),
                          onSelected: (sel) {
                            setModalState(() {
                              tempLocation = sel ? loc : null;
                            });
                          },
                        ),
                      )
                      .toList(),
                ),
                SizedBox(height: 16.h),

                // Price range
                Text(
                  'Price range (PKR)'.tr,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'PKR ${_formatAmount(minPrice)} – PKR ${_formatAmount(maxPrice)}'
                      .tr,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.secondaryText,
                  ),
                ),
                RangeSlider(
                  values: RangeValues(minPrice, maxPrice),
                  min: 0,
                  max: 500000,
                  divisions: 50,
                  activeColor: AppColors.darkGreen,
                  inactiveColor: AppColors.cardBorder,
                  onChanged: (values) {
                    setModalState(() {
                      minPrice = values.start;
                      maxPrice = values.end;
                    });
                  },
                ),
                SizedBox(height: 8.h),

                // AI scanned only
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'AI-scanned listings only'.tr,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primaryText,
                        ),
                      ),
                    ),
                    Switch(
                      value: aiOnly,
                      activeThumbColor: AppColors.darkGreen,
                      onChanged: (val) {
                        setModalState(() => aiOnly = val);
                      },
                    ),
                  ],
                ),
                SizedBox(height: 20.h),

                // Apply button
                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.darkGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _showDemoMessage('Filters applied locally.');
                    },
                    child: Text(
                      'Apply filters'.tr,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        ListingStateService(),
        NotificationsStateService(),
        ProfileStateService(),
        LanguageStateService(),
      ]),
      builder: (context, _) {
        final service = ListingStateService();
        final profileService = ProfileStateService();
        final vendorNameDisplay = profileService.userName.contains('Grower')
            ? 'Al-Noor Traders'
            : profileService.userName;
        final allListings = service.listings;
        final filtered = _filteredListings(allListings);
        final pendingBids = service.pendingBidCount;
        final acceptedBids = service.acceptedBidCount;
        final openListings = service.openListingCount;
        final recentBids = service.vendorBids.take(5).toList();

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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // ==========================================
                              // HEADER + BIDDING ACTIVITY CARD
                              // ==========================================
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  // Green Header
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.only(
                                      top: 14.h,
                                      left: 20.w,
                                      right: 20.w,
                                      bottom: 60.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.darkGreen,
                                      borderRadius: BorderRadius.only(
                                        bottomLeft: Radius.circular(28.r),
                                        bottomRight: Radius.circular(28.r),
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          height: 50.r,
                                          child: Offstage(
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                // Orange Avatar + Camera Badge -> Vendor Photo Viewer
                                                Stack(
                                                  children: [
                                                    InkWell(
                                                      onTap:
                                                          _openVendorDashboardProfileViewer,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            25.r,
                                                          ),
                                                      child: Container(
                                                        height: 50.r,
                                                        width: 50.r,
                                                        decoration:
                                                            const BoxDecoration(
                                                              color: Color(
                                                                0xFFF99A20,
                                                              ),
                                                              shape: BoxShape
                                                                  .circle,
                                                            ),
                                                        child: ClipRRect(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                25.r,
                                                              ),
                                                          child:
                                                              profileService
                                                                  .isUploadingImage
                                                              ? const Center(
                                                                  child: CircularProgressIndicator(
                                                                    color: Colors
                                                                        .white,
                                                                    strokeWidth:
                                                                        2,
                                                                  ),
                                                                )
                                                              : profileService
                                                                    .hasProfileImage
                                                              ? Image.network(
                                                                  profileService
                                                                      .profileImageUrl!,
                                                                  key: ValueKey(
                                                                    'vendor_dash_${profileService.imageVersion}',
                                                                  ),
                                                                  fit: BoxFit
                                                                      .cover,
                                                                  width: 50.r,
                                                                  height: 50.r,
                                                                  errorBuilder: (context, error, stackTrace) {
                                                                    profileService
                                                                        .refreshSignedUrlIfNeeded();
                                                                    return Center(
                                                                      child: Text(
                                                                        _vendorInitials(
                                                                          vendorNameDisplay,
                                                                        ),
                                                                        style: TextStyle(
                                                                          fontSize:
                                                                              18.sp,
                                                                          fontWeight:
                                                                              FontWeight.bold,
                                                                          color:
                                                                              Colors.white,
                                                                        ),
                                                                      ),
                                                                    );
                                                                  },
                                                                )
                                                              : Center(
                                                                  child: Text(
                                                                    _vendorInitials(
                                                                      vendorNameDisplay,
                                                                    ),
                                                                    style: TextStyle(
                                                                      fontSize:
                                                                          18.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                      color: Colors
                                                                          .white,
                                                                    ),
                                                                  ),
                                                                ),
                                                        ),
                                                      ),
                                                    ),
                                                    Positioned(
                                                      right: 0,
                                                      bottom: 0,
                                                      child: InkWell(
                                                        onTap:
                                                            _openVendorDashboardProfileViewer,
                                                        child: Container(
                                                          padding:
                                                              EdgeInsets.all(
                                                                3.r,
                                                              ),
                                                          decoration:
                                                              const BoxDecoration(
                                                                color: Colors
                                                                    .white,
                                                                shape: BoxShape
                                                                    .circle,
                                                              ),
                                                          child: Icon(
                                                            Icons.camera_alt,
                                                            size: 11.r,
                                                            color: AppColors
                                                                .darkGreen,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(width: 14.w),
                                                // Greeting + Name -> Profile
                                                Expanded(
                                                  child: InkWell(
                                                    onTap: () {
                                                      Navigator.of(
                                                        context,
                                                      ).push(
                                                        MaterialPageRoute(
                                                          builder: (_) =>
                                                              const VendorProfileScreen(),
                                                        ),
                                                      );
                                                    },
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8.r,
                                                        ),
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          LanguageStateService()
                                                              .tr(
                                                                'Assalam-o-Alaikum',
                                                              ),
                                                          style: TextStyle(
                                                            fontSize: 13.sp,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                            color: AppColors
                                                                .subtitleLight,
                                                          ),
                                                        ),
                                                        SizedBox(height: 2.h),
                                                        Text(
                                                          vendorNameDisplay,
                                                          style: TextStyle(
                                                            fontSize: 18.sp,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color: Colors.white,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                // Notification Bell
                                                InkWell(
                                                  onTap: () {
                                                    Navigator.of(context).push(
                                                      MaterialPageRoute(
                                                        builder: (_) =>
                                                            const VendorNotificationsScreen(),
                                                      ),
                                                    );
                                                  },
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        16.r,
                                                      ),
                                                  child: Container(
                                                    height: 44.r,
                                                    width: 44.r,
                                                    decoration: BoxDecoration(
                                                      color: Colors.white
                                                          .withValues(
                                                            alpha: 0.12,
                                                          ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16.r,
                                                          ),
                                                    ),
                                                    child: Stack(
                                                      alignment:
                                                          Alignment.center,
                                                      children: [
                                                        Icon(
                                                          Icons
                                                              .notifications_none_outlined,
                                                          size: 22.r,
                                                          color: Colors.white,
                                                        ),
                                                        if (NotificationsStateService()
                                                                .unreadCount >
                                                            0)
                                                          Positioned(
                                                            top: 8.r,
                                                            right: 8.r,
                                                            child: Container(
                                                              height: 15.r,
                                                              width: 15.r,
                                                              decoration:
                                                                  const BoxDecoration(
                                                                    color: Color(
                                                                      0xFFF99A20,
                                                                    ),
                                                                    shape: BoxShape
                                                                        .circle,
                                                                  ),
                                                              child: Center(
                                                                child: Text(
                                                                  '${NotificationsStateService().unreadCount}'
                                                                      .tr,
                                                                  style: TextStyle(
                                                                    fontSize:
                                                                        9.sp,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    color: Colors
                                                                        .white,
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
                                            ),
                                          ),
                                        ),
                                        SizedBox(height: 28.h),
                                      ],
                                    ),
                                  ),

                                  // Bidding Activity Card (overlapping)
                                  Positioned(
                                    left: 20.w,
                                    right: 20.w,
                                    bottom: -40.h,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 20.w,
                                        vertical: 16.h,
                                      ),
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
                                              alpha: 0.07,
                                            ),
                                            blurRadius: 14,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Your bidding activity'.tr,
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.secondaryText,
                                            ),
                                          ),
                                          SizedBox(height: 12.h),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: InkWell(
                                                  onTap: () {
                                                    Navigator.of(context).push(
                                                      MaterialPageRoute(
                                                        builder: (_) =>
                                                            const VendorBidsHistoryScreen(),
                                                      ),
                                                    );
                                                  },
                                                  child: _buildBidStat(
                                                    value: pendingBids
                                                        .toString(),
                                                    label: 'Pending bids'.tr,
                                                  ),
                                                ),
                                              ),
                                              _buildVerticalDivider(),
                                              Expanded(
                                                child: InkWell(
                                                  onTap: () {
                                                    Navigator.of(context).push(
                                                      MaterialPageRoute(
                                                        builder: (_) =>
                                                            const VendorPaymentsScreen(),
                                                      ),
                                                    );
                                                  },
                                                  child: _buildBidStat(
                                                    value: acceptedBids
                                                        .toString(),
                                                    label: 'Accepted'.tr,
                                                  ),
                                                ),
                                              ),
                                              _buildVerticalDivider(),
                                              Expanded(
                                                child: _buildBidStat(
                                                  value: openListings
                                                      .toString(),
                                                  label: 'Open listings'.tr,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(
                                height: 56.h,
                              ), // space for the overlapping card
                              // Quick Payment Shortcut Banner
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20.w),
                                child: InkWell(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const VendorPaymentsScreen(),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(16.r),
                                  child: Container(
                                    padding: EdgeInsets.all(14.w),
                                    decoration: BoxDecoration(
                                      color: AppColors.darkGreen,
                                      borderRadius: BorderRadius.circular(16.r),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.darkGreen.withValues(
                                            alpha: 0.25,
                                          ),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          height: 42.r,
                                          width: 42.r,
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(
                                              alpha: 0.15,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              12.r,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons
                                                .account_balance_wallet_rounded,
                                            color: const Color(0xFFF99A20),
                                            size: 22.r,
                                          ),
                                        ),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Send Payments for Confirmed Bids'
                                                    .tr,
                                                style: TextStyle(
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              SizedBox(height: 2.h),
                                              Text(
                                                'Pay by percentage stage via Card or Account'
                                                    .tr,
                                                style: TextStyle(
                                                  fontSize: 11.sp,
                                                  color: Colors.white
                                                      .withValues(alpha: 0.8),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Icon(
                                          Icons.arrow_forward_ios_rounded,
                                          color: Colors.white,
                                          size: 16.r,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: 20.h),

                              // ==========================================
                              // SEARCH + FILTER
                              // ==========================================
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20.w),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        height: 48.h,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            14.r,
                                          ),
                                          border: Border.all(
                                            color: AppColors.cardBorder,
                                            width: 1.w,
                                          ),
                                        ),
                                        child: TextField(
                                          controller: _searchController,
                                          onChanged: (val) {
                                            setState(() => _searchQuery = val);
                                          },
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            color: AppColors.primaryText,
                                          ),
                                          decoration: InputDecoration(
                                            hintText:
                                                'Search by orchard or location'
                                                    .tr,
                                            hintStyle: TextStyle(
                                              fontSize: 14.sp,
                                              color: AppColors.placeholderColor,
                                            ),
                                            prefixIcon: Icon(
                                              Icons.search_rounded,
                                              size: 20.r,
                                              color: AppColors.secondaryText,
                                            ),
                                            border: InputBorder.none,
                                            contentPadding:
                                                EdgeInsets.symmetric(
                                                  horizontal: 14.w,
                                                  vertical: 14.h,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    InkWell(
                                      onTap: _showFilterBottomSheet,
                                      borderRadius: BorderRadius.circular(14.r),
                                      child: Container(
                                        height: 48.h,
                                        width: 48.h,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            14.r,
                                          ),
                                          border: Border.all(
                                            color: AppColors.cardBorder,
                                            width: 1.w,
                                          ),
                                        ),
                                        child: Center(
                                          child: Icon(
                                            Icons.tune_rounded,
                                            size: 20.r,
                                            color: AppColors.primaryText,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              SizedBox(height: 14.h),

                              // ==========================================
                              // HORIZONTAL CATEGORY CHIPS
                              // ==========================================
                              SizedBox(
                                height: 40.h,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 20.w,
                                  ),
                                  itemCount: _categories.length,
                                  separatorBuilder: (_, idx) =>
                                      SizedBox(width: 10.w),
                                  itemBuilder: (context, index) {
                                    final cat = _categories[index];
                                    final isSelected = _selectedCategory == cat;
                                    return GestureDetector(
                                      onTap: () {
                                        setState(() => _selectedCategory = cat);
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16.w,
                                          vertical: 8.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? const Color(0xFFFFF3E0)
                                              : Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            10.r,
                                          ),
                                          border: Border.all(
                                            color: isSelected
                                                ? const Color(0xFFF99A20)
                                                : const Color(0xFFE6E0D2),
                                            width: isSelected ? 1.5.w : 1.w,
                                          ),
                                        ),
                                        child: Text(
                                          cat.tr,
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.w400,
                                            color: isSelected
                                                ? const Color(0xFFF99A20)
                                                : AppColors.primaryText,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),

                              SizedBox(height: 20.h),

                              // ==========================================
                              // AVAILABLE PRODUCE SECTION
                              // ==========================================
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20.w),
                                child: Text(
                                  'Available produce'.tr,
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                              ),

                              SizedBox(height: 12.h),

                              if (filtered.isEmpty)
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 20.w,
                                    vertical: 32.h,
                                  ),
                                  child: Center(
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.search_off_rounded,
                                          size: 48.r,
                                          color: AppColors.secondaryText,
                                        ),
                                        SizedBox(height: 12.h),
                                        Text(
                                          'No listings match your search.'.tr,
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            color: AppColors.secondaryText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              else
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 20.w,
                                  ),
                                  child: Column(
                                    children: filtered
                                        .map(
                                          (listing) => Padding(
                                            padding: EdgeInsets.only(
                                              bottom: 14.h,
                                            ),
                                            child: _buildProduceCard(listing),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),

                              SizedBox(height: 8.h),

                              // ==========================================
                              // YOUR RECENT BIDS
                              // ==========================================
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20.w),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Your recent bids'.tr,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.darkGreen,
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 8.w,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const VendorBidsHistoryScreen(),
                                          ),
                                        );
                                      },
                                      child: Text(
                                        'See all'.tr,
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.secondaryGreen,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              SizedBox(height: 8.h),

                              if (recentBids.isEmpty)
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 20.w,
                                  ),
                                  child: Text(
                                    'No bids yet. Tap Bid on any listing to get started.'
                                        .tr,
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: AppColors.secondaryText,
                                    ),
                                  ),
                                )
                              else
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 20.w,
                                  ),
                                  child: Column(
                                    children: recentBids
                                        .map(
                                          (bid) => Padding(
                                            padding: EdgeInsets.only(
                                              bottom: 10.h,
                                            ),
                                            child: _buildRecentBidCard(bid),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),

                              SizedBox(height: 16.h),

                              // Disclaimer
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 32.w),
                                child: Text(
                                  'Listings and figures are sample data. Minimum bids are set separately for each listing.'
                                      .tr,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: AppColors.secondaryText,
                                    height: 1.5,
                                  ),
                                ),
                              ),

                              SizedBox(height: 24.h),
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
                      top: 14.h,
                      left: 20.w,
                      right: 20.w,
                    ),
                    child: _buildPinnedVendorHeader(),
                  ),
                ),
              ],
            ),

            // ==========================================
            // BOTTOM NAVIGATION BAR
            // ==========================================
            bottomNavigationBar: const VendorBottomNavigation(selectedIndex: 0),
          ),
        );
      },
    );
  }

  Widget _buildPinnedVendorHeader() {
    final profileService = ProfileStateService();
    final vendorNameDisplay = profileService.userName.contains('Grower')
        ? 'Al-Noor Traders'
        : profileService.userName;
    final unreadCount = NotificationsStateService().unreadCount;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        InkWell(
          onTap: _openVendorDashboardProfileViewer,
          borderRadius: BorderRadius.circular(25.r),
          child: Stack(
            children: [
              Container(
                height: 50.r,
                width: 50.r,
                decoration: const BoxDecoration(
                  color: Color(0xFFF99A20),
                  shape: BoxShape.circle,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(25.r),
                  child: profileService.hasProfileImage
                      ? Image.network(
                          profileService.profileImageUrl!,
                          key: ValueKey(
                            'vendor_pinned_${profileService.imageVersion}',
                          ),
                          fit: BoxFit.cover,
                          width: 50.r,
                          height: 50.r,
                          errorBuilder: (context, error, stackTrace) {
                            profileService.refreshSignedUrlIfNeeded();
                            return Center(
                              child: Text(
                                _vendorInitials(vendorNameDisplay),
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            );
                          },
                        )
                      : Center(
                          child: Text(
                            _vendorInitials(vendorNameDisplay),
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
                MaterialPageRoute(builder: (_) => const VendorProfileScreen()),
              );
            },
            borderRadius: BorderRadius.circular(8.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  LanguageStateService().tr('Assalam-o-Alaikum'),
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    color: AppColors.subtitleLight,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  vendorNameDisplay,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const VendorNotificationsScreen(),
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
                if (unreadCount > 0)
                  Positioned(
                    top: 8.r,
                    right: 8.r,
                    child: Container(
                      height: 15.r,
                      width: 15.r,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF99A20),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '$unreadCount'.tr,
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
  }

  // ============================================================
  // PRODUCE CARD
  // ============================================================
  Widget _buildProduceCard(ListingModel listing) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.cardBorder, width: 1.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Icon + Info + Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Green fruit icon
              Container(
                height: 56.r,
                width: 56.r,
                decoration: BoxDecoration(
                  color: AppColors.darkGreen,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Center(
                  child: Icon(
                    Icons.circle,
                    size: 24.r,
                    color: const Color(0xFFF99A20),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            listing.orchardName,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryText,
                            ),
                          ),
                        ),
                        if (listing.isAiScanned) ...[
                          SizedBox(width: 6.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 3.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE3EFE6),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              'AI-scanned'.tr,
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.secondaryGreen,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 13.r,
                          color: AppColors.secondaryText,
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: Text(
                            '${listing.location} · ~${_formatCount(listing.estimatedFruitCount)} fruits (AI estimate)'
                                .tr,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 14.h),

          // Ripeness Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4.r),
            child: LinearProgressIndicator(
              value: listing.ripenessPercentage / 100,
              minHeight: 8.h,
              backgroundColor: AppColors.cardBorder,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFFF99A20),
              ),
            ),
          ),

          SizedBox(height: 6.h),

          Text(
            'Ripe ${listing.ripenessPercentage.toInt()}% · Visibly healthy ${listing.healthyPercentage.toInt()}%'
                .tr,
            style: TextStyle(fontSize: 12.sp, color: AppColors.secondaryText),
          ),

          SizedBox(height: 14.h),

          // Divider
          Divider(color: AppColors.cardBorder, height: 1.h),

          SizedBox(height: 12.h),

          // Price Row + Bid Button
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Asking'.tr,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'PKR ${_formatAmount(listing.askingPrice)}'.tr,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryText,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Min bid'.tr,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'PKR ${_formatAmount(listing.minimumBid)}'.tr,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryText,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => VendorBidScreen(listing: listing),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(14.r),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 22.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF99A20),
                    borderRadius: BorderRadius.circular(14.r),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFF99A20).withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    'Bid'.tr,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryText,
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

  // ============================================================
  // RECENT BID CARD
  // ============================================================
  Widget _buildRecentBidCard(VendorBidRecord bid) {
    Color statusBg;
    Color statusText;
    String statusLabel;

    switch (bid.status) {
      case VendorBidStatus.pending:
        statusBg = const Color(0xFFFFF3E0);
        statusText = const Color(0xFFF99A20);
        statusLabel = 'Pending';
        break;
      case VendorBidStatus.accepted:
        statusBg = const Color(0xFFE3EFE6);
        statusText = AppColors.darkGreen;
        statusLabel = 'Accepted';
        break;
      case VendorBidStatus.rejected:
        statusBg = const Color(0xFFFFE5E5);
        statusText = const Color(0xFFD92D20);
        statusLabel = 'Rejected';
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.cardBorder, width: 1.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bid.orchardName,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryText,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'PKR ${_formatAmount(bid.bidAmount)}'.tr,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              statusLabel.tr,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: statusText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STAT WIDGET
  // ============================================================
  Widget _buildBidStat({required String value, required String label}) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 26.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.darkGreen,
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          label.tr,
          style: TextStyle(fontSize: 11.sp, color: AppColors.secondaryText),
        ),
      ],
    );
  }

  Widget _buildVerticalDivider() {
    return Container(height: 32.h, width: 1.w, color: AppColors.cardBorder);
  }
}
