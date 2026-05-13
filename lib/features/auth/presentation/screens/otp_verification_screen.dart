import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';

enum OtpVerificationFlow { signIn, signUp }

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({
    super.key,
    this.flow = OtpVerificationFlow.signIn,
  });

  final OtpVerificationFlow flow;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  static const int _otpLength = 5;
  static const int _resendSeconds = 30;
  final List<String> _digits = <String>[];
  Timer? _timer;
  int _remainingSeconds = _resendSeconds;

  bool get _isComplete => _digits.length == _otpLength;
  bool get _isSignUpFlow => widget.flow == OtpVerificationFlow.signUp;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    _timer?.cancel();
    _remainingSeconds = _resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        setState(() => _remainingSeconds = 0);
        timer.cancel();
        return;
      }
      setState(() => _remainingSeconds -= 1);
    });
  }

  void _appendDigit(String digit) {
    if (_digits.length >= _otpLength) {
      return;
    }

    setState(() {
      _digits.add(digit);
    });
  }

  void _backspace() {
    if (_digits.isEmpty) {
      return;
    }

    setState(() {
      _digits.removeLast();
    });
  }

  void _confirm() {
    if (!_isComplete) {
      return;
    }

    Navigator.of(context).pushReplacementNamed(
      _isSignUpFlow ? AppRoutes.homeAccountReady : AppRoutes.homeQuickLogin,
    );
  }

  void _resendCode() {
    if (_remainingSeconds > 0) {
      return;
    }
    setState(() {
      _digits.clear();
    });
    _startResendTimer();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم إرسال رمز جديد')));
  }

  String _formatRemaining(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainder = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainder';
  }

  @override
  Widget build(BuildContext context) {
    final remainingLabel = _formatRemaining(_remainingSeconds);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: 24,
                  top: 12,
                  end: 24,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                          return;
                        }

                        Navigator.of(context).pushReplacementNamed(
                          _isSignUpFlow
                              ? AppRoutes.createAccount
                              : AppRoutes.signIn,
                        );
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.close_rounded,
                          color: AppColors.title,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxHeight < 430;
                      final illustrationSize = compact ? 110.0 : 150.0;
                      final verticalGap = compact ? 12.0 : 24.0;
                      final contentChildren = [
                        SizedBox(height: compact ? 4 : 12),
                        Image.asset(
                          'assets/images/auth/otp_illustration.png',
                          width: illustrationSize,
                          height: illustrationSize,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(height: compact ? 12 : 16),
                        Text(
                          'التحقق من رقم الهاتف',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontSize: compact ? 24 : 28),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _isSignUpFlow
                              ? 'سوف يتم ارسال كود التفعيل على رسائل جوالك'
                              : 'سوف يتم ارسال الرسم السري على رسائل جوالك',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.textMuted,
                                fontSize: compact ? 14 : 16,
                              ),
                        ),
                        SizedBox(height: verticalGap),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                _otpLength,
                                (index) => Padding(
                                  padding: EdgeInsets.only(
                                    right: index == _otpLength - 1 ? 0 : 14,
                                  ),
                                  child: _OtpBox(
                                    value: index < _digits.length
                                        ? _digits[index]
                                        : '0',
                                    isFilled: index < _digits.length,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: verticalGap),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 4,
                          children: [
                            Text(
                              'لم أتلق الرمز',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: AppColors.textMuted,
                                    fontSize: 14,
                                  ),
                            ),
                            Text(
                              '($remainingLabel)',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: _remainingSeconds == 0
                                        ? AppColors.primary
                                        : AppColors.accentOrange,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            InkWell(
                              onTap: _remainingSeconds == 0
                                  ? _resendCode
                                  : null,
                              borderRadius: BorderRadius.circular(10),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                                child: Text(
                                  'إعادة الإرسال',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: _remainingSeconds == 0
                                            ? AppColors.primary
                                            : AppColors.textMuted,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: verticalGap),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _isComplete ? _confirm : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: _isComplete
                                  ? AppColors.primary
                                  : AppColors.disabled,
                            ),
                            child: const Text('تاكيد'),
                          ),
                        ),
                      ];

                      return SingleChildScrollView(
                        padding: EdgeInsets.only(bottom: compact ? 12 : 0),
                        child: Column(children: contentChildren),
                      );
                    },
                  ),
                ),
              ),
              Flexible(
                child: _NumericKeypad(
                  onDigitPressed: _appendDigit,
                  onBackspacePressed: _backspace,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({required this.value, required this.isFilled});

  final String value;
  final bool isFilled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isFilled ? AppColors.primary : AppColors.border,
        ),
      ),
      child: Text(
        value,
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
          fontSize: 24,
          color: isFilled ? AppColors.title : const Color(0xFFCED7DE),
        ),
      ),
    );
  }
}

class _NumericKeypad extends StatelessWidget {
  const _NumericKeypad({
    required this.onDigitPressed,
    required this.onBackspacePressed,
  });

  final ValueChanged<String> onDigitPressed;
  final VoidCallback onBackspacePressed;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 250;
        final rowGap = compact ? 4.0 : 8.0;
        final topPadding = compact ? 6.0 : 12.0;
        final bottomPadding = compact ? 8.0 : 24.0;
        final availableHeight =
            constraints.maxHeight - topPadding - bottomPadding - (rowGap * 3);
        final buttonHeight = (availableHeight / 4).clamp(40.0, 56.0);
        final labelSize = compact ? 22.0 : 24.0;
        final iconSize = compact ? 24.0 : 28.0;

        return Container(
          color: const Color(0xFFFAFAFA),
          padding: EdgeInsets.fromLTRB(12, topPadding, 12, bottomPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _KeypadRow(
                children: [
                  _KeypadButton(
                    label: '1',
                    height: buttonHeight,
                    labelSize: labelSize,
                    iconSize: iconSize,
                    onTap: () => onDigitPressed('1'),
                  ),
                  _KeypadButton(
                    label: '2',
                    height: buttonHeight,
                    labelSize: labelSize,
                    iconSize: iconSize,
                    onTap: () => onDigitPressed('2'),
                  ),
                  _KeypadButton(
                    label: '3',
                    height: buttonHeight,
                    labelSize: labelSize,
                    iconSize: iconSize,
                    onTap: () => onDigitPressed('3'),
                  ),
                ],
              ),
              SizedBox(height: rowGap),
              _KeypadRow(
                children: [
                  _KeypadButton(
                    label: '4',
                    height: buttonHeight,
                    labelSize: labelSize,
                    iconSize: iconSize,
                    onTap: () => onDigitPressed('4'),
                  ),
                  _KeypadButton(
                    label: '5',
                    height: buttonHeight,
                    labelSize: labelSize,
                    iconSize: iconSize,
                    onTap: () => onDigitPressed('5'),
                  ),
                  _KeypadButton(
                    label: '6',
                    height: buttonHeight,
                    labelSize: labelSize,
                    iconSize: iconSize,
                    onTap: () => onDigitPressed('6'),
                  ),
                ],
              ),
              SizedBox(height: rowGap),
              _KeypadRow(
                children: [
                  _KeypadButton(
                    label: '7',
                    height: buttonHeight,
                    labelSize: labelSize,
                    iconSize: iconSize,
                    onTap: () => onDigitPressed('7'),
                  ),
                  _KeypadButton(
                    label: '8',
                    height: buttonHeight,
                    labelSize: labelSize,
                    iconSize: iconSize,
                    onTap: () => onDigitPressed('8'),
                  ),
                  _KeypadButton(
                    label: '9',
                    height: buttonHeight,
                    labelSize: labelSize,
                    iconSize: iconSize,
                    onTap: () => onDigitPressed('9'),
                  ),
                ],
              ),
              SizedBox(height: rowGap),
              _KeypadRow(
                children: [
                  _KeypadButton(
                    label: '*',
                    height: buttonHeight,
                    labelSize: labelSize,
                    iconSize: iconSize,
                  ),
                  _KeypadButton(
                    label: '0',
                    height: buttonHeight,
                    labelSize: labelSize,
                    iconSize: iconSize,
                    onTap: () => onDigitPressed('0'),
                  ),
                  _KeypadButton(
                    icon: Icons.backspace_outlined,
                    height: buttonHeight,
                    labelSize: labelSize,
                    iconSize: iconSize,
                    onTap: onBackspacePressed,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _KeypadRow extends StatelessWidget {
  const _KeypadRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: children
          .map(
            (child) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: child,
              ),
            ),
          )
          .toList(),
    );
  }
}

class _KeypadButton extends StatelessWidget {
  const _KeypadButton({
    this.label,
    this.icon,
    this.onTap,
    required this.height,
    required this.labelSize,
    required this.iconSize,
  });

  final String? label;
  final IconData? icon;
  final VoidCallback? onTap;
  final double height;
  final double labelSize;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final content = icon != null
        ? Icon(icon, size: iconSize, color: const Color(0xFF212121))
        : Text(
            label ?? '',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontSize: labelSize,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF212121),
            ),
          );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          height: height,
          child: Center(child: content),
        ),
      ),
    );
  }
}
