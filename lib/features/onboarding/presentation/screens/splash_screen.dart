import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotationController;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _navigationTimer = Timer(const Duration(milliseconds: 2200), () {
      if (!mounted) {
        return;
      }

      Navigator.of(context).pushReplacementNamed('/onboarding');
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.splashBackground,
        body: LayoutBuilder(
          builder: (context, constraints) {
            const designWidth = 430.0;
            const designHeight = 932.0;
            final scaleX = constraints.maxWidth / designWidth;
            final scaleY = constraints.maxHeight / designHeight;
            final logoSize = math.min(316 * scaleX, 316 * scaleY);
            final logoTop = 328 * scaleY;
            final loaderSize = math.min(58 * scaleX, 58 * scaleY);
            final loaderTop = 802 * scaleY;

            return Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: AppColors.splashBackground),
                Positioned(
                  top: logoTop,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: SizedBox.square(
                      dimension: logoSize,
                      child: Image.asset(
                        'assets/images/splash_logo.png',
                        fit: BoxFit.contain,
                        alignment: Alignment.center,
                        filterQuality: FilterQuality.medium,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: loaderTop,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: RotationTransition(
                      turns: _rotationController,
                      child: SizedBox.square(
                        dimension: loaderSize,
                        child: const CustomPaint(
                          painter: _SplashLoaderPainter(),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SplashLoaderPainter extends CustomPainter {
  const _SplashLoaderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = 7.0;
    final rect = Offset.zero & size;
    final basePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawArc(
      rect.deflate(strokeWidth / 2),
      -math.pi / 4,
      1.6 * math.pi,
      false,
      basePaint..color = AppColors.primary.withValues(alpha: 0.18),
    );

    canvas.drawArc(
      rect.deflate(strokeWidth / 2),
      math.pi * 0.6,
      1.55 * math.pi,
      false,
      basePaint..color = AppColors.primary,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
