import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sumi_app/app/sumi_app.dart';
import 'package:sumi_app/app/theme/app_theme.dart';
import 'package:sumi_app/features/onboarding/presentation/models/onboarding_page_data.dart';
import 'package:sumi_app/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:sumi_app/features/onboarding/presentation/widgets/onboarding_page_content.dart';
import 'package:sumi_app/features/profile/presentation/screens/profile_screen.dart';

Finder _assetImageFinder(String assetName) {
  return find.byWidgetPredicate(
    (widget) =>
        widget is Image &&
        widget.image is AssetImage &&
        (widget.image as AssetImage).assetName == assetName,
  );
}

void main() {
  testWidgets('app forces Arabic locale and RTL direction', (tester) async {
    final platformDispatcher = tester.binding.platformDispatcher;
    platformDispatcher.localeTestValue = const Locale('en', 'US');
    addTearDown(platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(const SumiApp());

    final splashContext = tester.element(find.byType(SplashScreen));
    expect(Localizations.localeOf(splashContext), const Locale('ar'));
    expect(Directionality.of(splashContext), TextDirection.rtl);
  });

  testWidgets('splash transitions to onboarding flow', (tester) async {
    await tester.pumpWidget(const SumiApp());

    expect(find.text('جمالكِ بكل سهولة'), findsNothing);

    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pumpAndSettle();

    expect(find.text('جمالكِ بكل سهولة'), findsOneWidget);
    expect(find.text('التالى'), findsOneWidget);
  });

  testWidgets('profile screen renders Builder figma assets', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(430, 1233);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: ProfileScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('شمس الأميره'), findsOneWidget);
    expect(find.text('المعاملات'), findsOneWidget);
    expect(find.text('جميع الحقوق محفوظة | تطبيق سومي Somi'), findsOneWidget);
    expect(
      _assetImageFinder('assets/images/profile/profile_footer_1.png'),
      findsOneWidget,
    );
    expect(
      _assetImageFinder('assets/images/profile/profile_footer_2.png'),
      findsOneWidget,
    );
    expect(
      _assetImageFinder('assets/images/profile/profile_footer_3.png'),
      findsOneWidget,
    );
  });

  testWidgets('first onboarding screen matches figma key positions', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(430, 932);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: OnboardingPageContent(
              data: onboardingPages.first,
              currentIndex: 0,
              totalPages: onboardingPages.length,
              transitionDirection: 1,
              onPrimaryPressed: () {},
              onSkipPressed: () {},
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.byKey(OnboardingPageContent.titleBoxKey)).dx,
      closeTo(24, 0.5),
    );
    expect(
      tester.getTopLeft(find.byKey(OnboardingPageContent.titleBoxKey)).dy,
      closeTo(556, 0.5),
    );
    expect(
      tester.getTopLeft(find.byKey(OnboardingPageContent.skipButtonKey)).dx,
      closeTo(24, 0.5),
    );
    expect(
      tester.getTopLeft(find.byKey(OnboardingPageContent.skipButtonKey)).dy,
      closeTo(69, 0.5),
    );
    expect(
      tester.getTopLeft(find.byKey(OnboardingPageContent.primaryButtonKey)).dy,
      closeTo(798, 0.75),
    );
  });

  testWidgets('skip from onboarding routes to sign in', (tester) async {
    await tester.pumpWidget(const SumiApp());

    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pumpAndSettle();

    await tester.tap(find.text('تخطي'));
    await tester.pumpAndSettle();

    expect(find.text('رقم الهاتف'), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsWidgets);
  });

  testWidgets('register action from sign in opens create account', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(430, 932);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const SumiApp());

    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pumpAndSettle();

    await tester.tap(find.text('تخطي'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(OutlinedButton).last);
    await tester.tap(find.byType(OutlinedButton).last);
    await tester.pumpAndSettle();

    expect(find.text('الأناقة فى إنتظارك'), findsOneWidget);
    expect(find.text('الأسم'), findsOneWidget);
    expect(find.text('تسجيل'), findsOneWidget);
  });

  testWidgets('create account submit opens sign up otp flow', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(430, 932);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const SumiApp());

    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pumpAndSettle();

    await tester.tap(find.text('تخطي'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(OutlinedButton).last);
    await tester.tap(find.byType(OutlinedButton).last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('تسجيل'));
    await tester.tap(find.text('تسجيل'));
    await tester.pumpAndSettle();

    expect(find.text('التحقق من رقم الهاتف'), findsOneWidget);
    expect(
      find.text('سوف يتم ارسال كود التفعيل على رسائل جوالك'),
      findsOneWidget,
    );
  });
}
