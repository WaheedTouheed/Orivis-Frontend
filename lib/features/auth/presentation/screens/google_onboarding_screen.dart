import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:orivis_fyp/core/services/language_state_service.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/services/profile_state_service.dart';
import '../../../home/presentation/screens/grower_dashboard_screen.dart';
import '../../../vendor/presentation/screens/vendor_dashboard_screen.dart';
import '../../data/repositories/auth_repository.dart';

/// Shown after "Continue with Google" when the Google account has no ORIVIS
/// account yet. Collects the same required details as the role's normal
/// registration form; the backend assigns the role.
class GoogleOnboardingScreen extends StatefulWidget {
  final String role; // 'grower' | 'vendor'
  final GoogleOnboardingInfo info;

  const GoogleOnboardingScreen({
    super.key,
    required this.role,
    required this.info,
  });

  @override
  State<GoogleOnboardingScreen> createState() => _GoogleOnboardingScreenState();
}

class _GoogleOnboardingScreenState extends State<GoogleOnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final _phoneController = TextEditingController();
  final _businessNameController = TextEditingController();
  final _businessLocationController = TextEditingController();
  bool _useGooglePhoto = true;
  bool _isSubmitting = false;

  bool get _isVendor => widget.role.toLowerCase() == 'vendor';
  String get _roleLabel => _isVendor ? 'Vendor' : 'Grower';
  bool get _hasGooglePhoto =>
      (widget.info.googlePictureUrl ?? '').startsWith('https://');

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.info.fullName ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _businessNameController.dispose();
    _businessLocationController.dispose();
    super.dispose();
  }

  String? _validateName(String? v) {
    final value = (v ?? '').trim();
    if (value.length < 2) return 'Please enter your full name.'.tr;
    if (!RegExp(r"^[a-zA-Z\s\.'-]+$").hasMatch(value)) {
      return 'Name can only contain letters, spaces and hyphens.'.tr;
    }
    return null;
  }

  String? _validatePhone(String? v) {
    final value = (v ?? '').replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (value.isEmpty) return null; // optional
    if (!RegExp(r'^\+?[0-9]{10,15}$').hasMatch(value)) {
      return 'Enter a valid phone number, e.g. +923001234567'.tr;
    }
    return null;
  }

  String? _validateBusinessName(String? v) {
    if (!_isVendor) return null;
    if ((v ?? '').trim().length < 2) return 'Please enter your business name.'.tr;
    return null;
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSubmitting = true);

    try {
      await AuthRepository().completeGoogleSignup(
        onboardingToken: widget.info.onboardingToken,
        role: widget.role,
        fullName: _nameController.text.trim(),
        phone: _phoneController.text.replaceAll(RegExp(r'[\s\-\(\)]'), ''),
        businessName: _isVendor ? _businessNameController.text.trim() : null,
        businessLocation:
            _isVendor ? _businessLocationController.text.trim() : null,
        useGooglePicture: _hasGooglePhoto && _useGooglePhoto,
      );
      await ProfileStateService().fetchProfileFromBackend();
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Account created. Welcome to ORIVIS!'.tr),
          backgroundColor: AppColors.darkGreen,
        ),
      );
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => _isVendor
              ? const VendorDashboardScreen()
              : const GrowerDashboardScreen(),
        ),
        (route) => false,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message.tr),
          backgroundColor: AppColors.errorRed,
          duration: const Duration(seconds: 4),
        ),
      );
      // Expired Google sign-in or account already set up: start again from
      // the login page.
      if (e.statusCode == 401 || e.statusCode == 409) {
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not create your account. Please try again.'.tr),
          backgroundColor: AppColors.errorRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  InputDecoration _decoration(String label, IconData icon, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.iconColor, size: 20.sp),
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: AppColors.cardBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: AppColors.cardBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: AppColors.darkGreen, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text('Finish creating your $_roleLabel account'.tr),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28.r,
                      backgroundColor: AppColors.lightGreen,
                      foregroundImage: _hasGooglePhoto
                          ? NetworkImage(widget.info.googlePictureUrl!)
                          : null,
                      child: Icon(Icons.person, color: AppColors.darkGreen, size: 28.sp),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Signed in with Google'.tr,
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: AppColors.secondaryText,
                            ),
                          ),
                          Text(
                            widget.info.email,
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryText,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 22.h),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: _decoration('Full name *'.tr, Icons.person_outline),
                  validator: _validateName,
                ),
                SizedBox(height: 14.h),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: _decoration(
                    'Phone number'.tr,
                    Icons.phone_outlined,
                    hint: '+923001234567',
                  ),
                  validator: _validatePhone,
                ),
                if (_isVendor) ...[
                  SizedBox(height: 14.h),
                  TextFormField(
                    controller: _businessNameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: _decoration(
                      'Business name *'.tr,
                      Icons.storefront_outlined,
                    ),
                    validator: _validateBusinessName,
                  ),
                  SizedBox(height: 14.h),
                  TextFormField(
                    controller: _businessLocationController,
                    textCapitalization: TextCapitalization.words,
                    decoration: _decoration(
                      'Business location'.tr,
                      Icons.location_on_outlined,
                    ),
                  ),
                ],
                if (_hasGooglePhoto) ...[
                  SizedBox(height: 10.h),
                  CheckboxListTile(
                    value: _useGooglePhoto,
                    onChanged: _isSubmitting
                        ? null
                        : (v) => setState(() => _useGooglePhoto = v ?? false),
                    activeColor: AppColors.darkGreen,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(
                      'Use my Google photo as my profile picture'.tr,
                      style: TextStyle(fontSize: 14.sp),
                    ),
                  ),
                ],
                SizedBox(height: 24.h),
                SizedBox(
                  height: 50.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.darkGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? SizedBox(
                            width: 22.w,
                            height: 22.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Create account'.tr,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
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
}
