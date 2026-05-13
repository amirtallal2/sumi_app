import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/app_routes.dart';
import '../models/onboarding_page_data.dart';
import '../widgets/onboarding_page_content.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _currentPage = 0;
  bool _isForward = true;
  bool _didPrecacheAssets = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didPrecacheAssets) {
      return;
    }

    for (final page in onboardingPages) {
      precacheImage(AssetImage(page.assetPath), context);
    }

    _didPrecacheAssets = true;
  }

  Future<void> _nextStep() async {
    if (_currentPage == onboardingPages.length - 1) {
      if (!mounted) {
        return;
      }

      await Navigator.of(context).pushReplacementNamed(AppRoutes.signIn);
      return;
    }

    setState(() {
      _isForward = true;
      _currentPage += 1;
    });
  }

  Future<void> _skipFlow() async {
    if (!mounted) {
      return;
    }

    await Navigator.of(context).pushReplacementNamed(AppRoutes.signIn);
  }

  void _previousStep() {
    if (_currentPage == 0) {
      return;
    }

    setState(() {
      _isForward = false;
      _currentPage -= 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final page = onboardingPages[_currentPage];
    final transitionDirection = _isForward ? 1 : -1;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragEnd: (details) {
            final velocity = details.primaryVelocity ?? 0;
            if (velocity < -180) {
              _nextStep();
            } else if (velocity > 180) {
              _previousStep();
            }
          },
          child: OnboardingPageContent(
            data: page,
            currentIndex: _currentPage,
            totalPages: onboardingPages.length,
            transitionDirection: transitionDirection,
            onPrimaryPressed: _nextStep,
            onSkipPressed: page.showSkipButton ? _skipFlow : null,
          ),
        ),
      ),
    );
  }
}
