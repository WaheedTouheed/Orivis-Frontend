import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';

enum LegalDocument { terms, privacy }

class LegalInformationScreen extends StatelessWidget {
  final LegalDocument document;

  const LegalInformationScreen({super.key, required this.document});

  bool get _isTerms => document == LegalDocument.terms;

  @override
  Widget build(BuildContext context) {
    final title = _isTerms ? 'Terms of Service' : 'Privacy Policy';
    final sections = _isTerms ? _termsSections : _privacySections;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: AppColors.darkGreen,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 32.h),
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: const Color(0xFFE3EFE6),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Text(
              'Orivis connects growers and vendors and provides orchard scanning, listings, bids, and related account features. This page explains the terms and data practices for this project.',
              style: TextStyle(
                fontSize: 13.sp,
                height: 1.5,
                color: AppColors.darkGreen,
              ),
            ),
          ),
          SizedBox(height: 16.h),
          for (final section in sections) ...[
            Container(
              margin: EdgeInsets.only(bottom: 12.h),
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.$1,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryText,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    section.$2,
                    style: TextStyle(
                      fontSize: 13.sp,
                      height: 1.5,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  static const _termsSections = <(String, String)>[
    (
      'Using Orivis',
      'Use Orivis lawfully and provide accurate account, business, orchard, and listing information. Keep your sign-in credentials private and tell the app operator if you believe your account has been used without permission.',
    ),
    (
      'Listings and bids',
      'Growers are responsible for the accuracy of listing details, asking prices, and minimum bids. Vendors are responsible for the accuracy of their bids. Review all details before submitting or accepting. In this project, listings and bids are demo features and do not process payments or complete a real-world sale. Confirm quantity, quality, delivery, and payment directly before arranging any transaction.',
    ),
    (
      'Scans and estimates',
      'Orchard scans, fruit counts, ripeness, and other generated results are estimates to help users review produce. They can be incomplete or inaccurate and are not a substitute for an inspection or professional advice.',
    ),
    (
      'Acceptable use',
      'Do not submit misleading or fraudulent listings or bids, interfere with the service, attempt unauthorized access, or use another person’s account or information without permission.',
    ),
    (
      'Service availability',
      'Features may change, be unavailable, or contain errors. The project does not guarantee uninterrupted access or the completion of a sale, payment, delivery, or other transaction.',
    ),
    (
      'Questions',
      'For questions about these terms or an account, contact the Orivis project operator through the support channel provided with your deployment.',
    ),
  ];

  static const _privacySections = <(String, String)>[
    (
      'Information used by the app',
      'Depending on the features you use, Orivis may process account and contact details, grower or vendor profile information, orchard and listing details, bids, scan images and results, profile images, and app preferences.',
    ),
    (
      'How information is used',
      'Information is used to provide sign-in and profile features, create and display listings, manage bids and related notifications, show orchard scan results, and maintain the app.',
    ),
    (
      'Information visible to other users',
      'Marketplace information is shown to users who need it to browse listings or respond to bids. Do not include private or sensitive information in public listing descriptions or other marketplace content.',
    ),
    (
      'Storage and service providers',
      'Information is handled by the services configured for the specific Orivis deployment. The project operator should identify those providers, applicable storage locations, and retention periods in deployment-specific notices.',
    ),
    (
      'Your choices',
      'You can update information through available profile and listing controls. For access, correction, or deletion requests, contact the Orivis project operator through the support channel provided with your deployment.',
    ),
    (
      'Protect your information',
      'Use a strong, private password and share only information needed to use the service. No online service can promise absolute security.',
    ),
    (
      'Deployment notice',
      'This policy describes the project’s intended app behavior. Before a public or commercial launch, the operator should confirm it against the actual data flows, service providers, retention practices, and local legal requirements.',
    ),
  ];
}
