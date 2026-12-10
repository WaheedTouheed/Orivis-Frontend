import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:orivis_fyp/core/services/language_state_service.dart';
import 'package:orivis_fyp/core/services/listing_state_service.dart';
import 'package:orivis_fyp/core/services/payments_state_service.dart';
import 'package:orivis_fyp/features/vendor/presentation/screens/vendor_bids_history_screen.dart';
import 'package:orivis_fyp/features/vendor/presentation/screens/vendor_dashboard_screen.dart';
import 'package:orivis_fyp/features/vendor/presentation/screens/vendor_notifications_screen.dart';
import 'package:orivis_fyp/features/vendor/presentation/screens/vendor_orders_screen.dart';
import 'package:orivis_fyp/features/vendor/presentation/screens/vendor_payments_screen.dart';
import 'package:orivis_fyp/features/vendor/presentation/screens/vendor_profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('vendor order details remain usable on a short viewport', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
    tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 24);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);

    await LanguageStateService().setLanguage('English');
    expect(
      ListingStateService().acceptedBidCount,
      PaymentsStateService().confirmedBids.length,
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) =>
            const MaterialApp(home: VendorOrdersScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Completed').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('View Details'));
    await tester.pumpAndSettle();

    expect(find.text('Block C Mixed'), findsNWidgets(2));
    expect(find.textContaining('Completed order.'), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('vendor screens fit a short mobile viewport', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
    tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 24);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
    await LanguageStateService().setLanguage('English');

    final screens = <Widget>[
      const VendorDashboardScreen(),
      const VendorPaymentsScreen(),
      const VendorOrdersScreen(),
      const VendorBidsHistoryScreen(),
      const VendorProfileScreen(),
      const VendorNotificationsScreen(),
    ];

    for (final screen in screens) {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, child) => MaterialApp(home: screen),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '${screen.runtimeType}');
    }
  });
}
