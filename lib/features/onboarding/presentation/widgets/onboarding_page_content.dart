import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/app_colors.dart';
import '../models/onboarding_page_data.dart';

class OnboardingPageContent extends StatelessWidget {
  static const Key titleBoxKey = Key('onboarding_title_box');
  static const Key descriptionBoxKey = Key('onboarding_description_box');
  static const Key indicatorKey = Key('onboarding_indicator');
  static const Key primaryButtonKey = Key('onboarding_primary_button');
  static const Key skipButtonKey = Key('onboarding_skip_button');

  const OnboardingPageContent({
    super.key,
    required this.data,
    required this.currentIndex,
    required this.totalPages,
    required this.onPrimaryPressed,
    this.onSkipPressed,
  });

  final OnboardingPageData data;
  final int currentIndex;
  final int totalPages;
  final VoidCallback onPrimaryPressed;
  final VoidCallback? onSkipPressed;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const designWidth = 430.0;
        const designHeight = 932.0;
        final scaleX = constraints.maxWidth / designWidth;
        final scaleY = constraints.maxHeight / designHeight;
        final contentLeft = 24.0 * scaleX;
        final contentTop = 556.0 * scaleY;
        final contentWidth = 382.0 * scaleX;
        final contentHeight = 302.0 * scaleY;
        final titleHeight = 52.0 * scaleY;
        final descriptionTop = 68.0 * scaleY;
        final descriptionHeight = 88.67 * scaleY;
        final indicatorTop = 195.67 * scaleY;
        final indicatorWidth = 58.18 * scaleX;
        final indicatorHeight = 6.84 * scaleY;
        final buttonTop = 242.0 * scaleY;
        final buttonHeight = 60.0 * scaleY;
        final skipTop = 69.0 * scaleY;
        final skipLeft = 24.0 * scaleX;
        final skipWidth = 91.0 * scaleX;
        final skipHeight = 45.0 * scaleY;

        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 503 * scaleY,
              child: _OnboardingArtwork(data: data),
            ),
            Positioned(
              left: contentLeft,
              top: contentTop,
              width: contentWidth,
              height: contentHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  SizedBox(
                    key: titleBoxKey,
                    width: contentWidth,
                    height: titleHeight,
                    child: Center(
                      child: AutoSizeText(
                        data.title,
                        maxLines: 1,
                        minFontSize: 26,
                        stepGranularity: 0.5,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                  ),
                  Positioned(
                    top: descriptionTop,
                    left: 0,
                    right: 0,
                    height: descriptionHeight,
                    child: SizedBox(
                      key: descriptionBoxKey,
                      child: Center(
                        child: AutoSizeText(
                          data.description,
                          maxLines: 4,
                          minFontSize: 14,
                          stepGranularity: 0.5,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: indicatorTop,
                    left: (contentWidth - indicatorWidth) / 2,
                    width: indicatorWidth,
                    height: indicatorHeight,
                    child: SizedBox(
                      key: indicatorKey,
                      child: Center(
                        child: _PageIndicator(
                          currentIndex: currentIndex,
                          totalPages: totalPages,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: buttonTop,
                    left: 0,
                    right: 0,
                    height: buttonHeight,
                    child: SizedBox(
                      key: primaryButtonKey,
                      child: _PrimaryOnboardingButton(
                        label: data.buttonLabel,
                        onPressed: onPrimaryPressed,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (data.showSkipButton)
              Positioned(
                left: skipLeft,
                top: skipTop,
                child: SizedBox(
                  key: skipButtonKey,
                  width: skipWidth,
                  height: skipHeight,
                  child: _SkipButton(onPressed: onSkipPressed),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _OnboardingArtwork extends StatelessWidget {
  const _OnboardingArtwork({required this.data});

  final OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        switch (data.artworkVariant) {
          case OnboardingArtworkVariant.fullBleedImage:
            return Image.asset(
              data.assetPath,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
            );
          case OnboardingArtworkVariant.gradientIllustration:
            return Stack(
              fit: StackFit.expand,
              children: [
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.onboardingGradientTop,
                        AppColors.surface,
                      ],
                      stops: [0.36, 1],
                    ),
                  ),
                ),
                Positioned(
                  top: 48 * (constraints.maxHeight / 503),
                  left: 241 * (constraints.maxWidth / 430),
                  child: SizedBox(
                    width: 185 * (constraints.maxWidth / 430),
                    height: 229 * (constraints.maxHeight / 503),
                    child: SvgPicture.asset(
                      'assets/svg/onboarding_flower.svg',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Positioned(
                  left: 50 * (constraints.maxWidth / 430),
                  top: 153 * (constraints.maxHeight / 503),
                  child: SizedBox(
                    width: 330 * (constraints.maxWidth / 430),
                    height: 341 * (constraints.maxHeight / 503),
                    child: Image.asset(
                      data.assetPath,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                ),
              ],
            );
        }
      },
    );
  }
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.currentIndex, required this.totalPages});

  final int currentIndex;
  final int totalPages;

  @override
  Widget build(BuildContext context) {
    const dotSize = 6.84236;
    const activeWidth = 35.3522;
    const gap = 4.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < totalPages; index++) ...[
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            width: index == currentIndex ? activeWidth : dotSize,
            height: dotSize,
            decoration: BoxDecoration(
              color: index == currentIndex
                  ? AppColors.primary
                  : AppColors.indicatorInactive,
              borderRadius: BorderRadius.circular(999),
              border: index == currentIndex
                  ? Border.all(color: AppColors.primary, width: 1.14)
                  : null,
            ),
          ),
          if (index != totalPages - 1) const SizedBox(width: gap),
        ],
      ],
    );
  }
}

class _PrimaryOnboardingButton extends StatelessWidget {
  const _PrimaryOnboardingButton({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Center(
          child: Text(label, style: Theme.of(context).textTheme.labelLarge),
        ),
      ),
    );
  }
}

class _SkipButton extends StatelessWidget {
  const _SkipButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.skipOverlay,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            'تخطي',
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }
}
