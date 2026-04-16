import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sumi_app/app/sumi_app.dart';
import 'package:sumi_app/app/theme/app_theme.dart';
import 'package:sumi_app/features/onboarding/presentation/models/onboarding_page_data.dart';
import 'package:sumi_app/features/onboarding/presentation/widgets/onboarding_page_content.dart';

void main() {
  testWidgets('splash transitions to onboarding flow', (tester) async {
    await tester.pumpWidget(const SumiApp());

    expect(find.text('جمالكِ بكل سهولة'), findsNothing);

    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pumpAndSettle();

    expect(find.text('جمالكِ بكل سهولة'), findsOneWidget);
    expect(find.text('التالى'), findsOneWidget);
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
