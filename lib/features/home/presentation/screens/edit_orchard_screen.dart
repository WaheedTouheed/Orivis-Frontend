import 'package:flutter/material.dart';
import 'package:orivis_fyp/core/services/language_state_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/orchard_state_service.dart';
import '../widgets/grower_bottom_navigation.dart';

class EditOrchardScreen extends StatefulWidget {
  final OrchardModel orchard;

  const EditOrchardScreen({super.key, required this.orchard});

  @override
  State<EditOrchardScreen> createState() => _EditOrchardScreenState();
}

class _EditOrchardScreenState extends State<EditOrchardScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late final TextEditingController _varietyController;
  late final TextEditingController _areaController;

  late String _selectedAreaUnit;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.orchard.name);
    _locationController = TextEditingController(text: widget.orchard.location);
    _varietyController = TextEditingController(text: widget.orchard.variety);
    _areaController = TextEditingController(
      text: widget.orchard.area.toString(),
    );
    _selectedAreaUnit = widget.orchard.areaUnit;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _varietyController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  void _handleSaveChanges() {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final location = _locationController.text.trim();
    final variety = _varietyController.text.trim();
    final area =
        double.tryParse(_areaController.text.trim()) ?? widget.orchard.area;

    OrchardStateService().updateOrchard(
      id: widget.orchard.id,
      name: name,
      location: location,
      variety: variety,
      area: area,
      areaUnit: _selectedAreaUnit,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Orchard updated successfully.'.tr),
        backgroundColor: AppColors.darkGreen,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(bottom: 90.h, left: 16.w, right: 16.w),
      ),
    );

    Navigator.of(context).pop();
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
                    'Edit orchard'.tr,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  SizedBox(width: 40.r), // Spacer
                ],
              ),
            ),

            // ==========================================
            // 2. SCROLLABLE FORM CONTENT
            // ==========================================
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.only(
                  left: 20.w,
                  right: 20.w,
                  top: 8.h,
                  bottom: 100.h,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Orchard name *'),
                      SizedBox(height: 8.h),
                      TextFormField(
                        controller: _nameController,
                        decoration: _buildInputDecoration(
                          hintText: 'e.g. Kinnow Block B'.tr,
                        ),
                        validator: (val) => val == null || val.trim().isEmpty
                            ? 'Please enter orchard name.'
                            : null,
                      ),

                      SizedBox(height: 20.h),

                      _buildFieldLabel('Location *'),
                      SizedBox(height: 8.h),
                      TextFormField(
                        controller: _locationController,
                        decoration: _buildInputDecoration(
                          hintText: 'e.g. Sargodha'.tr,
                        ),
                        validator: (val) => val == null || val.trim().isEmpty
                            ? 'Please enter location.'
                            : null,
                      ),

                      SizedBox(height: 20.h),

                      _buildFieldLabel('Fruit variety *'),
                      SizedBox(height: 8.h),
                      TextFormField(
                        controller: _varietyController,
                        decoration: _buildInputDecoration(
                          hintText: 'e.g. Kinnow'.tr,
                        ),
                        validator: (val) => val == null || val.trim().isEmpty
                            ? 'Please enter fruit variety.'
                            : null,
                      ),

                      SizedBox(height: 20.h),

                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isNarrow = constraints.maxWidth < 300;
                          if (isNarrow) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFieldLabel('Area *'),
                                SizedBox(height: 8.h),
                                TextFormField(
                                  controller: _areaController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  decoration: _buildInputDecoration(
                                    hintText: 'e.g. 10'.tr,
                                  ),
                                  validator: (val) {
                                    if (val == null || val.trim().isEmpty) {
                                      return 'Enter area.'.tr;
                                    }
                                    final parsed = double.tryParse(val.trim());
                                    if (parsed == null || parsed <= 0) {
                                      return 'Invalid number.'.tr;
                                    }
                                    if (parsed > 10000) {
                                      return 'Area cannot exceed 10,000.'.tr;
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: 16.h),
                                _buildFieldLabel('Unit'),
                                SizedBox(height: 8.h),
                                DropdownButtonFormField<String>(
                                  initialValue: _selectedAreaUnit,
                                  isExpanded: true,
                                  dropdownColor: Colors.white,
                                  decoration: _buildInputDecoration(
                                    hintText: ''.tr,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 14.h,
                                    ),
                                  ),
                                  items: ['acres', 'hectares']
                                      .map(
                                        (unit) => DropdownMenuItem(
                                          value: unit,
                                          child: Text(
                                            unit,
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              color: AppColors.primaryText,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _selectedAreaUnit = val);
                                    }
                                  },
                                ),
                              ],
                            );
                          }

                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 3,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildFieldLabel('Area *'),
                                    SizedBox(height: 8.h),
                                    TextFormField(
                                      controller: _areaController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      decoration: _buildInputDecoration(
                                        hintText: 'e.g. 10'.tr,
                                      ),
                                      validator: (val) {
                                        if (val == null || val.trim().isEmpty) {
                                          return 'Enter area.'.tr;
                                        }
                                        final parsed =
                                            double.tryParse(val.trim());
                                        if (parsed == null || parsed <= 0) {
                                          return 'Invalid number.'.tr;
                                        }
                                        if (parsed > 10000) {
                                          return 'Area cannot exceed 10,000.'.tr;
                                        }
                                        return null;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                flex: 2,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildFieldLabel('Unit'),
                                    SizedBox(height: 8.h),
                                    DropdownButtonFormField<String>(
                                      initialValue: _selectedAreaUnit,
                                      isExpanded: true,
                                      dropdownColor: Colors.white,
                                      decoration: _buildInputDecoration(
                                        hintText: ''.tr,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 12.w,
                                          vertical: 14.h,
                                        ),
                                      ),
                                      items: ['acres', 'hectares']
                                          .map(
                                            (unit) => DropdownMenuItem(
                                              value: unit,
                                              child: Text(
                                                unit,
                                                style: TextStyle(
                                                  fontSize: 14.sp,
                                                  color: AppColors.primaryText,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (val) {
                                        if (val != null) {
                                          setState(
                                            () => _selectedAreaUnit = val,
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),

                      SizedBox(height: 36.h),

                      // Save Changes Button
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
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                          ),
                          onPressed: _handleSaveChanges,
                          child: Text(
                            'Save changes'.tr,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryText,
                            ),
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

        // ==========================================
        // FIXED BOTTOM NAVIGATION BAR
        // ==========================================
        bottomNavigationBar: const GrowerBottomNavigation(selectedIndex: 0),
      ),
    );
  }

  Widget _buildFieldLabel(String labelText) {
    return Text(
      labelText,
      style: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.primaryText,
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String hintText,
    Color? fillColor,
    EdgeInsetsGeometry? padding,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(fontSize: 14.sp, color: AppColors.placeholderColor),
      filled: true,
      fillColor: fillColor ?? Colors.white,
      contentPadding:
          padding ?? EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16.r),
        borderSide: BorderSide(color: AppColors.cardBorder, width: 1.w),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16.r),
        borderSide: BorderSide(color: AppColors.cardBorder, width: 1.w),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16.r),
        borderSide: BorderSide(color: AppColors.darkGreen, width: 1.5.w),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16.r),
        borderSide: BorderSide(color: AppColors.errorRed, width: 1.w),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16.r),
        borderSide: BorderSide(color: AppColors.errorRed, width: 1.5.w),
      ),
    );
  }
}
