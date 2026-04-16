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
  final List<String> _digits = <String>[];

  bool get _isComplete => _digits.length == _otpLength;
  bool get _isSignUpFlow => widget.flow == OtpVerificationFlow.signUp;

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

  @override
  Widget build(BuildContext context) {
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
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      Image.asset(
                        'assets/images/auth/otp_illustration.png',
                        width: 150,
                        height: 150,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'التحقق من رقم الهاتف',
                        textAlign: TextAlign.center,
                        style: Theme.of(
                          context,
                        ).textTheme.headlineMedium?.copyWith(fontSize: 28),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _isSignUpFlow
                            ? 'سوف يتم ارسال كود التفعيل على رسائل جوالك'
                            : 'سوف يتم ارسال الرسم السري على رسائل جوالك',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textMuted,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Directionality(
                        textDirection: TextDirection.ltr,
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
                      const SizedBox(height: 24),
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(fontSize: 14),
                          children: [
                            const TextSpan(
                              text: 'لم أتلق الرمز ( ',
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                            TextSpan(
                              text: _isComplete ? '00:00' : '30:00',
                              style: TextStyle(
                                color: _isComplete
                                    ? AppColors.primary
                                    : AppColors.accentOrange,
                              ),
                            ),
                            const TextSpan(
                              text: ' ) ',
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                            TextSpan(
                              text: 'اعادة الارسال',
                              style: TextStyle(
                                color: _isComplete
                                    ? AppColors.primary
                                    : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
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
                      const Spacer(),
                    ],
                  ),
                ),
              ),
              _NumericKeypad(
                onDigitPressed: _appendDigit,
                onBackspacePressed: _backspace,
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
    return Container(
      color: const Color(0xFFFAFAFA),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      child: Column(
        children: [
          _KeypadRow(
            children: [
              _KeypadButton(label: '1', onTap: () => onDigitPressed('1')),
              _KeypadButton(label: '2', onTap: () => onDigitPressed('2')),
              _KeypadButton(label: '3', onTap: () => onDigitPressed('3')),
            ],
          ),
          const SizedBox(height: 8),
          _KeypadRow(
            children: [
              _KeypadButton(label: '4', onTap: () => onDigitPressed('4')),
              _KeypadButton(label: '5', onTap: () => onDigitPressed('5')),
              _KeypadButton(label: '6', onTap: () => onDigitPressed('6')),
            ],
          ),
          const SizedBox(height: 8),
          _KeypadRow(
            children: [
              _KeypadButton(label: '7', onTap: () => onDigitPressed('7')),
              _KeypadButton(label: '8', onTap: () => onDigitPressed('8')),
              _KeypadButton(label: '9', onTap: () => onDigitPressed('9')),
            ],
          ),
          const SizedBox(height: 8),
          _KeypadRow(
            children: [
              const _KeypadButton(label: '*'),
              _KeypadButton(label: '0', onTap: () => onDigitPressed('0')),
              _KeypadButton(
                icon: Icons.backspace_outlined,
                onTap: onBackspacePressed,
              ),
            ],
          ),
        ],
      ),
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
  const _KeypadButton({this.label, this.icon, this.onTap});

  final String? label;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = icon != null
        ? Icon(icon, size: 28, color: const Color(0xFF212121))
        : Text(
            label ?? '',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF212121),
            ),
          );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(height: 56, child: Center(child: content)),
      ),
    );
  }
}
