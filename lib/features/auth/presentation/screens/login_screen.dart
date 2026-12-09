import 'package:flutter/material.dart';
import 'package:orivis_fyp/core/services/language_state_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/services/google_auth_service.dart';
import '../../../../core/services/profile_state_service.dart';
import '../../../../core/utils/system_insets.dart';
import '../../../../core/widgets/role_mismatch_dialog.dart';
import '../../data/repositories/auth_repository.dart';
import '../../../home/presentation/screens/grower_dashboard_screen.dart';
import '../../../vendor/presentation/screens/vendor_dashboard_screen.dart';
import 'google_onboarding_screen.dart';
import 'forgot_password_screen.dart';
import 'grower_create_account_screen.dart';
import 'grower_login_screen.dart';
import 'otp_verification_screen.dart';
import 'vendor_create_account_screen.dart';

class LoginScreen extends StatefulWidget {
  final String? role;
  final String? initialEmail;

  const LoginScreen({super.key, this.role, this.initialEmail});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialEmail != null) {
      _emailController.text = widget.initialEmail!;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      final user = await AuthRepository().login(
        email: email,
        password: password,
        role: widget.role == 'vendor' ? 'vendor' : 'grower',
      );

      final displayName = user.name.isNotEmpty
          ? user.name
          : (email.contains('@') ? email.split('@').first : email);

      await ProfileStateService().updateProfile(
        name: displayName,
        email: user.email.isNotEmpty ? user.email : email,
        phone: user.phone,
      );

      if (!mounted) return;

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => OtpVerificationScreen(
            role: user.role.isNotEmpty
                ? user.role
                : (widget.role == 'vendor' ? 'Vendor' : 'Grower'),
            email: email,
            pendingToken: user.token,
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isRoleMismatch) {
        await _handleRoleMismatch(e);
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message.tr),
          backgroundColor: AppColors.errorRed,
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Invalid email or password. Please check your credentials and try again.'
                .tr,
          ),
          backgroundColor: AppColors.errorRed,
          duration: Duration(seconds: 3),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Continue with Google. The backend verifies the Google account and its
  /// role; we navigate only after it approves this portal.
  Future<void> _handleGoogleSignIn() async {
    if (_isGoogleLoading || _isLoading) return; // one request at a time
    final role = widget.role == 'vendor' ? 'vendor' : 'grower';
    setState(() => _isGoogleLoading = true);

    try {
      final result = await AuthRepository().signInWithGoogle(role: role);
      if (!mounted) return;

      if (result.needsOnboarding) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                GoogleOnboardingScreen(role: role, info: result.onboarding!),
          ),
        );
        return;
      }

      await ProfileStateService().fetchProfileFromBackend();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            (role == 'vendor'
                    ? 'Welcome to Vendor Portal.'
                    : 'Welcome to Grower Portal.')
                .tr,
          ),
          backgroundColor: AppColors.darkGreen,
          duration: const Duration(seconds: 2),
        ),
      );
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => role == 'vendor'
              ? const VendorDashboardScreen()
              : const GrowerDashboardScreen(),
        ),
        (route) => false,
      );
    } on GoogleSignInCancelled {
      // User closed the account picker: stay on this page quietly.
    } on GoogleSignInFailure catch (e) {
      _showGoogleError(e.message);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isRoleMismatch) {
        // Show the message and offer the correct login page. Never open the
        // other portal's dashboard.
        await _handleRoleMismatch(e);
      } else {
        _showGoogleError(e.message);
      }
    } catch (_) {
      _showGoogleError('Google sign-in failed. Please try again.');
    } finally {
      if (mounted) setState(() => _isGoogleLoading = false);
    }
  }

  void _showGoogleError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message.tr),
        backgroundColor: AppColors.errorRed,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Account belongs to the other portal: show popup and offer to switch.
  Future<void> _handleRoleMismatch(ApiException e) async {
    final accountRole = e.accountRole ?? 'grower';
    final goThere = await showRoleMismatchDialog(
      context,
      accountRole: accountRole,
      message: e.message,
    );
    if (!goThere || !mounted) return;

    final email = _emailController.text.trim();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => accountRole == 'vendor'
            ? LoginScreen(role: 'vendor', initialEmail: email)
            : GrowerLoginScreen(initialEmail: email),
      ),
    );
  }

  void _navigateToForgotPassword() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ForgotPasswordScreen(
          role: widget.role == 'vendor' ? 'Vendor' : 'Account',
          initialEmail: _emailController.text.trim(),
        ),
      ),
    );
  }

  void _navigateToCreateAccount() {
    if (widget.role == 'vendor') {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const VendorCreateAccountScreen()),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const GrowerCreateAccountScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountTypeLabel = widget.role == 'vendor'
        ? 'Vendor account'
        : 'Account login';
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness:
            Brightness.light, // White status bar icons on Android
        statusBarBrightness: Brightness.dark, // White status bar text on iOS
      ),
      child: Scaffold(
        backgroundColor: AppColors.darkGreen,
        body: safeAreaBelowStatusBar(
          context,
          ColoredBox(
            color: AppColors.warmCream,
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
            children: [
              // ==========================================
              // 1. GREEN HEADER SECTION (~245 px height)
              // ==========================================
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.darkGreen,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(28.r),
                    bottomRight: Radius.circular(28.r),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.only(
                    top: 8.h,
                    left: 20.w,
                    right: 20.w,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Row: Back Button
                      Row(
                        children: [
                          if (Navigator.canPop(context))
                            InkWell(
                              onTap: () => Navigator.of(context).pop(),
                              borderRadius: BorderRadius.circular(12.r),
                              child: Container(
                                height: 40.r,
                                width: 40.r,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 20.r,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),

                      SizedBox(height: 16.h),

                      // Logo
                      Image.asset(
                        AppAssets.logo,
                        height: 44.h,
                        width: 44.w,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.eco,
                            size: 40.r,
                            color: Colors.white,
                          );
                        },
                      ),

                      SizedBox(height: 14.h),

                      // Main Heading
                      Text(
                        'Welcome back'.tr,
                        style: TextStyle(
                          fontSize: 28.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),

                      SizedBox(height: 4.h),

                      // Subtitle (e.g. "Vendor account")
                      Text(
                        accountTypeLabel.tr,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w400,
                          color: AppColors.subtitleLight,
                        ),
                      ),

                      SizedBox(height: 45.h), // Space for card overlap
                    ],
                  ),
                ),
              ),

              // ==========================================
              // 2. MAIN WHITE OVERLAPPING FORM CARD
              // ==========================================
              Transform.translate(
                offset: Offset(0, -28.h),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(20.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24.r),
                          border: Border.all(
                            color: AppColors.cardBorder,
                            width: 1.w,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // ----------------------------------------
                              // A. EMAIL INPUT FIELD
                              // ----------------------------------------
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Email '.tr,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryText,
                                      ),
                                    ),
                                    TextSpan(
                                      text: '*'.tr,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.errorRed,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 8.h),

                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  color: AppColors.primaryText,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'name@example.com'.tr,
                                  hintStyle: TextStyle(
                                    fontSize: 15.sp,
                                    color: AppColors.placeholderColor,
                                  ),
                                  prefixIcon: Icon(
                                    Icons.mail_outline_rounded,
                                    size: 21.r,
                                    color: AppColors.iconColor,
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                    vertical: 15.h,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.r),
                                    borderSide: BorderSide(
                                      color: AppColors.cardBorder,
                                      width: 1.w,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.r),
                                    borderSide: BorderSide(
                                      color: AppColors.cardBorder,
                                      width: 1.w,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.r),
                                    borderSide: BorderSide(
                                      color: AppColors.secondaryGreen,
                                      width: 1.5.w,
                                    ),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.r),
                                    borderSide: BorderSide(
                                      color: AppColors.errorRed,
                                      width: 1.w,
                                    ),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter your email'.tr;
                                  }
                                  if (!value.contains('@') ||
                                      !value.contains('.')) {
                                    return 'Please enter a valid email address'
                                        .tr;
                                  }
                                  return null;
                                },
                              ),

                              SizedBox(height: 18.h),

                              // ----------------------------------------
                              // B. PASSWORD INPUT FIELD
                              // ----------------------------------------
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Password '.tr,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryText,
                                      ),
                                    ),
                                    TextSpan(
                                      text: '*'.tr,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.errorRed,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 8.h),

                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  color: AppColors.primaryText,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'At least 8 characters'.tr,
                                  hintStyle: TextStyle(
                                    fontSize: 15.sp,
                                    color: AppColors.placeholderColor,
                                  ),
                                  prefixIcon: Icon(
                                    Icons.lock_outline_rounded,
                                    size: 21.r,
                                    color: AppColors.iconColor,
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      size: 22.r,
                                      color: AppColors.iconColor,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                    vertical: 15.h,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.r),
                                    borderSide: BorderSide(
                                      color: AppColors.cardBorder,
                                      width: 1.w,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.r),
                                    borderSide: BorderSide(
                                      color: AppColors.cardBorder,
                                      width: 1.w,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.r),
                                    borderSide: BorderSide(
                                      color: AppColors.secondaryGreen,
                                      width: 1.5.w,
                                    ),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14.r),
                                    borderSide: BorderSide(
                                      color: AppColors.errorRed,
                                      width: 1.w,
                                    ),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter your password'.tr;
                                  }
                                  if (value.trim().length < 8) {
                                    return 'Password must be at least 8 characters'
                                        .tr;
                                  }
                                  return null;
                                },
                              ),

                              SizedBox(height: 12.h),

                              // ----------------------------------------
                              // C. FORGOT PASSWORD LINK
                              // ----------------------------------------
                              Align(
                                alignment: Alignment.centerRight,
                                child: InkWell(
                                  onTap: _navigateToForgotPassword,
                                  borderRadius: BorderRadius.circular(4.r),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 2.h,
                                    ),
                                    child: Text(
                                      'Forgot password?'.tr,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.secondaryGreen,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: 20.h),

                              // ----------------------------------------
                              // D. SIGN IN BUTTON
                              // ----------------------------------------
                              SizedBox(
                                width: double.infinity,
                                height: 52.h,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.darkGreen,
                                    foregroundColor: Colors.white,
                                    elevation: 2,
                                    shadowColor: Colors.black.withValues(
                                      alpha: 0.15,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                  ),
                                  onPressed: (_isLoading || _isGoogleLoading)
                                      ? null
                                      : _handleLogin,
                                  child: _isLoading
                                      ? SizedBox(
                                          height: 20.r,
                                          width: 20.r,
                                          child:
                                              const CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2,
                                              ),
                                        )
                                      : Text(
                                          'Sign in'.tr,
                                          style: TextStyle(
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),

                              SizedBox(height: 18.h),

                              // ----------------------------------------
                              // E. SOCIAL LOGIN DIVIDER
                              // ----------------------------------------
                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      color: AppColors.cardBorder,
                                      thickness: 1.w,
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10.w,
                                    ),
                                    child: Text(
                                      'or'.tr,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: AppColors.dividerText,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(
                                      color: AppColors.cardBorder,
                                      thickness: 1.w,
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: 18.h),

                              // ----------------------------------------
                              // F. GOOGLE SIGN IN
                              // ----------------------------------------
                              _buildSocialButton(
                                label: 'Continue with Google'.tr,
                                iconWidget: _isGoogleLoading
                                    ? SizedBox(
                                        width: 20.w,
                                        height: 20.w,
                                        child: const CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          color: AppColors.darkGreen,
                                        ),
                                      )
                                    : Text(
                                        'G',
                                        style: TextStyle(
                                          fontSize: 20.sp,
                                          fontWeight: FontWeight.w900,
                                          color: const Color(0xFFDB4437),
                                        ),
                                      ),
                                onTap: _handleGoogleSignIn,
                              ),

                              SizedBox(height: 20.h),

                              // ----------------------------------------
                              // G. CREATE ACCOUNT LINK
                              // ----------------------------------------
                              Center(
                                child: InkWell(
                                  onTap: _navigateToCreateAccount,
                                  borderRadius: BorderRadius.circular(4.r),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8.w,
                                      vertical: 4.h,
                                    ),
                                    child: Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                            text: 'New here? '.tr,
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              fontWeight: FontWeight.w400,
                                              color: AppColors.secondaryText,
                                            ),
                                          ),
                                          TextSpan(
                                            text: 'Create account'.tr,
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.secondaryGreen,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 20.h),

                      // ==========================================
                      // 3. CHANGE ROLE BUTTON (Outside White Card)
                      // ==========================================
                      if (Navigator.canPop(context))
                        Center(
                          child: InkWell(
                            onTap: () => Navigator.of(context).pop(),
                            borderRadius: BorderRadius.circular(8.r),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 8.h,
                              ),
                              child: Text(
                                'Change role'.tr,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.secondaryGreen,
                                ),
                              ),
                            ),
                          ),
                        ),

                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        ),
        ),
      ),
    );
  }

  Widget _buildSocialButton({
    required String label,
    required Widget iconWidget,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        height: 56.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColors.cardBorder, width: 1.w),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 26.r,
              width: 26.r,
              child: Center(child: iconWidget),
            ),
            SizedBox(width: 10.w),
            Flexible(
              child: Text(
                label.tr,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
