import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../features/auth/presentation/screens/create_account_screen.dart';
import '../features/auth/presentation/screens/otp_verification_screen.dart';
import '../features/auth/presentation/screens/sign_in_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../features/onboarding/presentation/screens/splash_screen.dart';
import 'app_routes.dart';
import 'theme/app_theme.dart';

class SumiApp extends StatelessWidget {
  const SumiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'سومي',
      theme: AppTheme.lightTheme,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (_) => const SplashScreen(),
        AppRoutes.onboarding: (_) => const OnboardingScreen(),
        AppRoutes.signIn: (_) => const SignInScreen(),
        AppRoutes.createAccount: (_) => const CreateAccountScreen(),
        AppRoutes.otp: (_) => const OtpVerificationScreen(),
        AppRoutes.createAccountOtp: (_) =>
            const OtpVerificationScreen(flow: OtpVerificationFlow.signUp),
        AppRoutes.home: (_) => const HomeScreen(),
        AppRoutes.homeGuest: (_) =>
            const HomeScreen(variant: HomeScreenVariant.guest),
        AppRoutes.homeQuickLogin: (_) =>
            const HomeScreen(variant: HomeScreenVariant.quickLogin),
        AppRoutes.homeAccountReady: (_) =>
            const HomeScreen(variant: HomeScreenVariant.accountReady),
        AppRoutes.homeBiometric: (_) =>
            const HomeScreen(variant: HomeScreenVariant.biometricPermission),
        AppRoutes.homeFaceId: (_) =>
            const HomeScreen(variant: HomeScreenVariant.faceId),
      },
    );
  }
}
