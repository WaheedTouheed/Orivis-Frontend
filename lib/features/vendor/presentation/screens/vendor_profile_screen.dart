import 'package:flutter/material.dart';
import 'package:orivis_fyp/core/services/language_state_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/profile_state_service.dart';
import '../../../../core/services/google_auth_service.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../../core/widgets/profile_picture_viewer.dart';
import '../../../../core/utils/system_insets.dart';
import '../../../auth/presentation/screens/welcome_role_screen.dart';
import '../widgets/vendor_bottom_navigation.dart';
import 'vendor_bids_history_screen.dart';
import 'vendor_business_otp_screen.dart';
import 'vendor_change_password_screen.dart';
import 'vendor_edit_business_details_screen.dart';
import 'vendor_orders_screen.dart';
import 'vendor_payments_screen.dart';

class VendorProfileScreen extends StatefulWidget {
  const VendorProfileScreen({super.key});

  @override
  State<VendorProfileScreen> createState() => _VendorProfileScreenState();
}

class _VendorProfileScreenState extends State<VendorProfileScreen> {
  String _vendorName = 'Al-Noor Traders';
  String _email = 'alnoor.traders@orivis.pk';
  String _phone = '+92 300 9876543';
  String _location = 'Sargodha & Bhalwal Region';
  bool _bidAlerts = true;
  bool _listingAlerts = true;
  bool _paymentAlerts = true;

  Future<void> _startEditBusinessDetailsFlow() async {
    final verified = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const VendorBusinessOtpScreen()),
    );

    if (verified != true || !mounted) return;

    final result = await Navigator.of(context).push<Map<String, String>>(
      MaterialPageRoute(
        builder: (_) => VendorEditBusinessDetailsScreen(
          initialCompany: _vendorName,
          initialRegion: _location,
          initialEmail: _email,
          initialPhone: _phone,
        ),
      ),
    );

    if (result != null && mounted) {
      final comp = result['company'] ?? _vendorName;
      final em = result['email'] ?? _email;
      final ph = result['phone'] ?? _phone;
      await ProfileStateService().updateProfile(
        name: comp,
        email: em,
        phone: ph,
      );
      if (!mounted) return;
      setState(() {
        _vendorName = comp;
        _location = result['region'] ?? _location;
        _email = em;
        _phone = ph;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Business details updated successfully.'.tr),
          backgroundColor: AppColors.darkGreen,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: source);
      if (!mounted) return;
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
          content: Text('Could not pick image: $e'.tr),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  void _showImageSourceModal() {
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
                    'Update Vendor Profile Picture'.tr,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Select source to upload commercial vendor profile photo:'
                        .tr,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  SizedBox(height: 16.h),

                  // Option 0: View Profile Picture
                  ListTile(
                    leading: Container(
                      padding: EdgeInsets.all(10.r),
                      decoration: const BoxDecoration(
                        color: Color(0xFFE3F2FD),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.fullscreen_rounded,
                        color: Color(0xFF1976D2),
                        size: 20.r,
                      ),
                    ),
                    title: Text(
                      'View Profile Picture'.tr,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryText,
                      ),
                    ),
                    subtitle: Text(
                      'Open full-screen photo view'.tr,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColors.secondaryText,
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
                        onChangePhoto: _showImageSourceModal,
                      );
                    },
                  ),
                  const Divider(color: AppColors.cardBorder, height: 1),

                  // Option 1: Camera
                  ListTile(
                    leading: Container(
                      padding: EdgeInsets.all(10.r),
                      decoration: const BoxDecoration(
                        color: Color(0xFFE3EFE6),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.camera_alt_outlined,
                        color: AppColors.darkGreen,
                        size: 20.r,
                      ),
                    ),
                    title: Text(
                      'Take Photo (Camera)'.tr,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryText,
                      ),
                    ),
                    subtitle: Text(
                      'Use device camera to capture new photo'.tr,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickImage(ImageSource.camera);
                    },
                  ),
                  const Divider(color: AppColors.cardBorder, height: 1),

                  // Option 2: Gallery
                  ListTile(
                    leading: Container(
                      padding: EdgeInsets.all(10.r),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFF3E0),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.photo_library_outlined,
                        color: const Color(0xFFF99A20),
                        size: 20.r,
                      ),
                    ),
                    title: Text(
                      'Choose from Gallery'.tr,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryText,
                      ),
                    ),
                    subtitle: Text(
                      'Select photo from device photo gallery'.tr,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickImage(ImageSource.gallery);
                    },
                  ),
                  const Divider(color: AppColors.cardBorder, height: 1),

                  // Option 3: Drive / Files / PC Storage
                  ListTile(
                    leading: Container(
                      padding: EdgeInsets.all(10.r),
                      decoration: const BoxDecoration(
                        color: Color(0xFFE3F2FD),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.cloud_upload_outlined,
                        color: const Color(0xFF1976D2),
                        size: 20.r,
                      ),
                    ),
                    title: Text(
                      'Browse Files / Drive / PC Storage'.tr,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryText,
                      ),
                    ),
                    subtitle: Text(
                      'Select file from Google Drive or local storage'.tr,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickImage(ImageSource.gallery);
                    },
                  ),
                  if (ProfileStateService().hasProfileImage) ...[
                    const Divider(color: AppColors.cardBorder, height: 1),
                    ListTile(
                      leading: Container(
                        padding: EdgeInsets.all(10.r),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFEBEE),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.errorRed,
                          size: 20.r,
                        ),
                      ),
                      title: Text(
                        'Remove Photo'.tr,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.errorRed,
                        ),
                      ),
                      subtitle: Text(
                        'Delete current vendor profile picture'.tr,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      onTap: () async {
                        Navigator.pop(ctx);
                        try {
                          await ProfileStateService().deleteProfileImage();
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Vendor profile picture removed successfully.'
                                    .tr,
                              ),
                              backgroundColor: AppColors.darkGreen,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        } catch (e) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Could not remove photo: $e'.tr),
                              backgroundColor: AppColors.errorRed,
                            ),
                          );
                        }
                      },
                    ),
                  ],
                  SizedBox(height: 10.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = safeStatusBarHeight(context);

    return AnimatedBuilder(
      animation: ProfileStateService(),
      builder: (context, _) {
        final profileState = ProfileStateService();
        final vendorDisplayName = profileState.userName.contains('Grower')
            ? _vendorName
            : profileState.userName;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
          ),
          child: Scaffold(
            backgroundColor: AppColors.warmCream,
            body: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Column(
                      children: [
                        // Green header with Vendor Avatar & Verified Badge
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.only(
                            top: topPadding > 0 ? topPadding + 16.h : 24.h,
                            bottom: 32.h,
                            left: 20.w,
                            right: 20.w,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.darkGreen,
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(28.r),
                              bottomRight: Radius.circular(28.r),
                            ),
                          ),
                          child: Column(
                            children: [
                              // Avatar Stack with Edit Camera Badge
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  InkWell(
                                    onTap: _showImageSourceModal,
                                    borderRadius: BorderRadius.circular(44.r),
                                    child: Container(
                                      height: 84.r,
                                      width: 84.r,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: const Color(0xFFF99A20),
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2.5.w,
                                        ),
                                      ),
                                      child: ClipOval(
                                        child: profileState.isUploadingImage
                                            ? const Center(
                                                child:
                                                    CircularProgressIndicator(
                                                      color: Colors.white,
                                                      strokeWidth: 3,
                                                    ),
                                              )
                                            : profileState.hasProfileImage
                                            ? Image.network(
                                                profileState.profileImageUrl!,
                                                key: ValueKey(
                                                  'vendor_img_${profileState.imageVersion}',
                                                ),
                                                fit: BoxFit.cover,
                                                width: 84.r,
                                                height: 84.r,
                                                errorBuilder:
                                                    (
                                                      context,
                                                      error,
                                                      stackTrace,
                                                    ) {
                                                      profileState
                                                          .refreshSignedUrlIfNeeded();
                                                      return Center(
                                                        child: Text(
                                                          'AN'.tr,
                                                          style: TextStyle(
                                                            fontSize: 28.sp,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color: Colors.white,
                                                          ),
                                                        ),
                                                      );
                                                    },
                                              )
                                            : Center(
                                                child: Text(
                                                  'AN'.tr,
                                                  style: TextStyle(
                                                    fontSize: 28.sp,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: InkWell(
                                      onTap: _showImageSourceModal,
                                      borderRadius: BorderRadius.circular(14.r),
                                      child: Container(
                                        height: 28.r,
                                        width: 28.r,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.darkGreen,
                                            width: 1.5.w,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.camera_alt_rounded,
                                          size: 14.r,
                                          color: AppColors.darkGreen,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 12.h),
                              Text(
                                vendorDisplayName,
                                style: TextStyle(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.verified_rounded,
                                      color: const Color(0xFFF99A20),
                                      size: 16.r,
                                    ),
                                    SizedBox(width: 6.w),
                                    Flexible(
                                      child: Text(
                                        'Verified Commercial Vendor'.tr,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 20.h),

                        // Quick Management Shortcuts
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Vendor Shortcuts'.tr,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                              SizedBox(height: 10.h),
                              _buildInfoCard([
                                _buildTapRow(
                                  Icons.inventory_2_outlined,
                                  'My Orders',
                                  () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const VendorOrdersScreen(),
                                    ),
                                  ),
                                ),
                                _buildDivider(),
                                _buildTapRow(
                                  Icons.account_balance_wallet_outlined,
                                  'Payments & Milestones',
                                  () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const VendorPaymentsScreen(),
                                    ),
                                  ),
                                ),
                                _buildDivider(),
                                _buildTapRow(
                                  Icons.local_offer_outlined,
                                  'Bids History',
                                  () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const VendorBidsHistoryScreen(),
                                    ),
                                  ),
                                ),
                              ]),

                              SizedBox(height: 20.h),

                              Text(
                                'Business & Account Details'.tr,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                              SizedBox(height: 10.h),
                              _buildInfoCard([
                                _buildInfoRow(
                                  Icons.business_outlined,
                                  'Company',
                                  _vendorName,
                                ),
                                _buildDivider(),
                                _buildInfoRow(
                                  Icons.location_on_outlined,
                                  'Region',
                                  _location,
                                ),
                                _buildDivider(),
                                _buildInfoRow(
                                  Icons.email_outlined,
                                  'Email',
                                  _email,
                                ),
                                _buildDivider(),
                                _buildInfoRow(
                                  Icons.phone_outlined,
                                  'Phone',
                                  _phone,
                                ),
                              ]),
                              SizedBox(height: 12.h),
                              SizedBox(
                                width: double.infinity,
                                height: 44.h,
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                      color: AppColors.darkGreen,
                                      width: 1.w,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    backgroundColor: Colors.white,
                                  ),
                                  onPressed: _startEditBusinessDetailsFlow,
                                  icon: Icon(
                                    Icons.edit_outlined,
                                    size: 18.r,
                                    color: AppColors.darkGreen,
                                  ),
                                  label: Text(
                                    'Edit Details'.tr,
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.darkGreen,
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: 20.h),

                              Text(
                                'Notifications & Alerts'.tr,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                              SizedBox(height: 10.h),
                              _buildInfoCard([
                                _buildToggleRow(
                                  'Bid Updates & Acceptances',
                                  _bidAlerts,
                                  (val) {
                                    setState(() => _bidAlerts = val);
                                  },
                                ),
                                _buildDivider(),
                                _buildToggleRow(
                                  'New Listing Alerts',
                                  _listingAlerts,
                                  (val) {
                                    setState(() => _listingAlerts = val);
                                  },
                                ),
                                _buildDivider(),
                                _buildToggleRow(
                                  'Payment Milestones Alerts',
                                  _paymentAlerts,
                                  (val) {
                                    setState(() => _paymentAlerts = val);
                                  },
                                ),
                              ]),

                              SizedBox(height: 20.h),

                              Text(
                                'Security & Session'.tr,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                              SizedBox(height: 10.h),
                              _buildInfoCard([
                                _buildTapRow(
                                  Icons.lock_outline_rounded,
                                  'Change Password',
                                  () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const VendorChangePasswordScreen(),
                                    ),
                                  ),
                                ),
                                _buildDivider(),
                                _buildTapRow(
                                  Icons.logout_rounded,
                                  'Sign Out',
                                  () async {
                                    await GoogleAuthService().signOut();
                                    await SecureStorageService().clearAll();
                                    await ProfileStateService().clearProfile();
                                    if (!context.mounted) return;
                                    Navigator.of(context).pushAndRemoveUntil(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const WelcomeRoleScreen(),
                                      ),
                                      (route) => false,
                                    );
                                  },
                                  color: AppColors.errorRed,
                                ),
                              ]),
                            ],
                          ),
                        ),

                        SizedBox(height: 28.h),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            bottomNavigationBar: const VendorBottomNavigation(selectedIndex: 4),
          ),
        );
      },
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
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
      child: Column(children: children),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        children: [
          Icon(icon, size: 20.r, color: AppColors.secondaryText),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              label.tr,
              style: TextStyle(fontSize: 13.sp, color: AppColors.secondaryText),
            ),
          ),
          SizedBox(width: 8.w),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              softWrap: true,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleRow(
    String label,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label.tr,
              style: TextStyle(fontSize: 14.sp, color: AppColors.primaryText),
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: AppColors.darkGreen,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildTapRow(
    IconData icon,
    String label,
    VoidCallback onTap, {
    Color? color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            Icon(icon, size: 20.r, color: color ?? AppColors.primaryText),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                label.tr,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: color ?? AppColors.primaryText,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20.r,
              color: AppColors.secondaryText,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      color: AppColors.cardBorder,
      height: 1.h,
      indent: 16.w,
      endIndent: 16.w,
    );
  }
}
