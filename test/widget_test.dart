import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:orivis_fyp/core/constants/app_colors.dart';
import 'package:orivis_fyp/core/services/language_state_service.dart';
import 'package:orivis_fyp/core/services/profile_state_service.dart';
import 'package:orivis_fyp/core/widgets/scroll_aware_pinned_header.dart';
import 'package:orivis_fyp/core/utils/system_insets.dart';
import 'package:orivis_fyp/features/auth/presentation/screens/login_screen.dart';
import 'package:orivis_fyp/features/auth/presentation/screens/grower_login_screen.dart';
import 'package:orivis_fyp/features/auth/presentation/screens/grower_create_account_screen.dart';
import 'package:orivis_fyp/features/auth/presentation/screens/vendor_create_account_screen.dart';
import 'package:orivis_fyp/features/home/presentation/screens/grower_dashboard_screen.dart';
import 'package:orivis_fyp/features/home/presentation/screens/profile_screen.dart';
import 'package:orivis_fyp/features/auth/presentation/screens/welcome_role_screen.dart';
import 'package:orivis_fyp/main.dart';
import 'package:orivis_fyp/features/splash/presentation/screens/splash_screen.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    if (!dotenv.isInitialized) {
      dotenv.testLoad(fileInput: 'API_BASE_URL=http://127.0.0.1:8000');
    }
  });

  testWidgets('App renders splash screen test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byType(SplashScreen), findsOneWidget);
  });

  test(
    'Urdu selection translates app labels but preserves the logo text',
    () async {
      final language = LanguageStateService();
      await language.loadLanguage();
      await language.setLanguage('Urdu');

      expect(language.tr('Home'), 'ہوم');
      expect(language.tr('ORIVIS'), 'ORIVIS');

      await language.setLanguage('English');
      expect(language.tr('Home'), 'Home');
    },
  );

  testWidgets('Urdu selection sets right-to-left layout', (
    WidgetTester tester,
  ) async {
    await LanguageStateService().setLanguage('Urdu');
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(WelcomeRoleScreen));
    expect(Directionality.of(context), TextDirection.rtl);

    await LanguageStateService().setLanguage('English');
  });

  testWidgets(
    'Grower dashboard keeps header and bottom navigation fixed while scrolling',
    (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(375, 812);
      tester.view.padding = const FakeViewPadding(top: 24);
      tester.view.viewPadding = const FakeViewPadding(top: 24);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);

      await LanguageStateService().setLanguage('English');
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, child) =>
              const MaterialApp(home: GrowerDashboardScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final greeting = find.text('Assalam-o-Alaikum');
      final homeNav = find.text('Home').last;
      final greetingTopBeforeScroll = tester.getTopLeft(greeting).dy;
      final homeNavTopBeforeScroll = tester.getTopLeft(homeNav).dy;
      final headerBackground = find
          .ancestor(of: greeting, matching: find.byType(ColoredBox))
          .first;
      final backgroundBeforeScroll = tester
          .widget<ColoredBox>(headerBackground)
          .color;

      expect(greetingTopBeforeScroll, greaterThan(24));
      expect(backgroundBeforeScroll, AppColors.darkGreen);

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();

      expect(greeting, findsOneWidget);
      expect(tester.getTopLeft(greeting).dy, greetingTopBeforeScroll);
      expect(tester.getTopLeft(homeNav).dy, homeNavTopBeforeScroll);
      expect(
        tester.widget<ColoredBox>(headerBackground).color,
        isNot(backgroundBeforeScroll),
      );
    },
  );

  testWidgets('Pinned header respects status-bar padding and fades on scroll', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetPhysicalSize);

    final scrollOffset = ValueNotifier<double>(0);
    addTearDown(scrollOffset.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            padding: EdgeInsets.only(top: 24),
            viewPadding: EdgeInsets.only(top: 24),
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: ScrollAwarePinnedHeader(
              scrollOffset: scrollOffset,
              backgroundColor: AppColors.darkGreen,
              toolbarHeight: 72,
              contentPadding: const EdgeInsets.only(top: 16),
              child: const Text('Pinned header'),
            ),
          ),
        ),
      ),
    );

    final headerText = find.text('Pinned header');
    final headerTop = tester.getTopLeft(headerText).dy;
    final headerBackground = find
        .ancestor(of: headerText, matching: find.byType(ColoredBox))
        .first;
    final backgroundBeforeScroll = tester
        .widget<ColoredBox>(headerBackground)
        .color;

    expect(headerTop, greaterThan(24));
    expect(backgroundBeforeScroll, AppColors.darkGreen);

    scrollOffset.value = 90;
    await tester.pump();

    expect(tester.getTopLeft(headerText).dy, headerTop);
    expect(
      tester.widget<ColoredBox>(headerBackground).color,
      isNot(backgroundBeforeScroll),
    );
  });

  testWidgets('Login header keeps content below the status bar', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) => const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              padding: EdgeInsets.only(top: 24),
              viewPadding: EdgeInsets.only(top: 24),
              viewInsets: EdgeInsets.only(bottom: 300),
            ),
            child: LoginScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('Welcome back')).dy, greaterThan(24));
  });

  testWidgets(
    'Login, registration, and profile screens respect Android insets while scrolling',
    (WidgetTester tester) async {
      await LanguageStateService().setLanguage('English');

      final screens = <(Widget, Finder)>[
        (const LoginScreen(role: 'vendor'), find.text('Welcome back')),
        (const GrowerLoginScreen(), find.text('Welcome back')),
        (const GrowerCreateAccountScreen(), find.text('Create your account')),
        (
          const VendorCreateAccountScreen(),
          find.text('Create your vendor account'),
        ),
        (const ProfileScreen(), find.byIcon(Icons.camera_alt_rounded)),
      ];

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);

      for (final (screen, anchor) in screens) {
        for (final (size, reportedInset, expectedInset) in [
          (const Size(360, 740), 24.0, 24.0),
          (const Size(412, 915), 32.0, 32.0),
          (const Size(375, 812), 0.0, 24.0),
        ]) {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = size;
          tester.view.padding = FakeViewPadding(top: reportedInset);
          tester.view.viewPadding = FakeViewPadding(top: reportedInset);

          await tester.pumpWidget(
            ScreenUtilInit(
              designSize: const Size(375, 812),
              builder: (context, child) => MaterialApp(
                theme: ThemeData(platform: TargetPlatform.android),
                home: KeyedSubtree(
                  key: ValueKey('${screen.runtimeType}-$reportedInset'),
                  child: screen,
                ),
              ),
            ),
          );

          await tester.pumpAndSettle();

          final scrollView = find.byType(SingleChildScrollView).first;
          final scrollViewTop = tester.getTopLeft(scrollView).dy;
          expect(scrollViewTop, greaterThanOrEqualTo(expectedInset));
          final anchorTop = tester.getTopLeft(anchor).dy;
          expect(anchorTop, greaterThan(expectedInset));
          expect(anchorTop, lessThan(expectedInset + 240));
          expect(
            tester
                .widget<Scaffold>(find.byType(Scaffold).first)
                .backgroundColor,
            AppColors.darkGreen,
          );

          await tester.dragFrom(
            Offset(size.width / 2, expectedInset + 120),
            const Offset(0, -240),
          );
          await tester.pumpAndSettle();
          expect(
            tester.getTopLeft(find.byType(SingleChildScrollView).first).dy,
            greaterThanOrEqualTo(expectedInset),
          );
        }
      }
    },
  );

  testWidgets('Dashboard profile button opens populated profile screen', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    tester.view.padding = const FakeViewPadding(top: 24);
    tester.view.viewPadding = const FakeViewPadding(top: 24);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);

    await LanguageStateService().setLanguage('English');
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) =>
            const MaterialApp(home: GrowerDashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile').first);
    await tester.pumpAndSettle();

    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.byIcon(Icons.camera_alt_rounded), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Home').last).dy, greaterThan(600));
    expect(
      tester.getBottomRight(
        find.byKey(const ValueKey('profile-bottom-navigation')),
      ).dy,
      812,
    );
  });

  testWidgets('Edit profile uses the name saved during grower sign-up', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    tester.view.padding = const FakeViewPadding(top: 24);
    tester.view.viewPadding = const FakeViewPadding(top: 24);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);

    await ProfileStateService().updateProfile(
      name: 'Signup Grower',
      email: 'grower@example.com',
      phone: '03001234567',
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) =>
            const MaterialApp(home: ProfileScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextFormField &&
            widget.controller?.text == 'Signup Grower',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'Android status bar inset has a fallback when edge-to-edge is zero',
    (WidgetTester tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.android),
          home: Builder(
            builder: (buildContext) {
              context = buildContext;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(safeStatusBarHeight(context), greaterThanOrEqualTo(24));
    },
  );

  test('Profile information persists for a signed-in session', () async {
    final profile = ProfileStateService();
    addTearDown(profile.clearProfile);
    await profile.updateProfile(
      name: 'Persisted Name',
      email: 'persisted@example.com',
      phone: '5551234',
    );

    await profile.loadProfile();

    expect(profile.userName, 'Persisted Name');
    expect(profile.userEmail, 'persisted@example.com');
    expect(profile.userPhone, '5551234');
  });
}
