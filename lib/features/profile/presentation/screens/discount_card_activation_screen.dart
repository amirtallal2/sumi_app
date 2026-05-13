import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/profile_data.dart';

abstract final class _ActivationAssets {
  static const back =
      'assets/svg/profile/discount_request_address_arrow_sm_right.svg';
  static const illustration =
      'assets/images/profile/discount_card_activation_illustration.png';
  static const success =
      'assets/images/profile/discount_card_activation_success.png';
}

class DiscountCardActivationScreen extends StatefulWidget {
  const DiscountCardActivationScreen({super.key});

  @override
  State<DiscountCardActivationScreen> createState() =>
      _DiscountCardActivationScreenState();
}

class _DiscountCardActivationScreenState
    extends State<DiscountCardActivationScreen> {
  late final TextEditingController _codeController;

  bool get _canActivate => _codeController.text.trim().length >= 4;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController()..addListener(_onCodeChanged);
  }

  @override
  void dispose() {
    _codeController
      ..removeListener(_onCodeChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                child: _ActivationHeader(
                  onBack: () => Navigator.of(context).maybePop(),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(24, 58, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Image.asset(
                        _ActivationAssets.illustration,
                        width: 226,
                        height: 225,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 24),
                      _ActivationCodeField(controller: _codeController),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 60,
                        child: FilledButton(
                          onPressed: _canActivate ? _showSuccessSheet : null,
                          style: FilledButton.styleFrom(
                            disabledBackgroundColor: AppColors.primary
                                .withValues(alpha: 0.55),
                            disabledForegroundColor: Colors.white,
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            textStyle: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  height: 1.39,
                                ),
                          ),
                          child: const Text('تفعيل'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onCodeChanged() {
    setState(() {});
  }

  Future<void> _showSuccessSheet() async {
    FocusScope.of(context).unfocus();
    await showModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _ActivationSuccessSheet(
          onClose: () => Navigator.of(sheetContext).pop(),
          onConfirm: () {
            Navigator.of(sheetContext).pop();
            Navigator.of(context).pushReplacementNamed(
              AppRoutes.discountCardDetails,
              arguments: const DiscountCardDetailsArgs(
                offerCode: 'SUMI25',
                cardTitle: 'البطاقة الذهبية',
                priceLabel: 'مجاني',
              ),
            );
          },
        );
      },
    );
  }
}

class _ActivationHeader extends StatelessWidget {
  const _ActivationHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 95,
      child: Row(
        children: [
          _ActivationCircleButton(
            onTap: onBack,
            child: SvgPicture.asset(_ActivationAssets.back, width: 24),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Text(
              'تفعيل البطاقة',
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.title,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivationCircleButton extends StatelessWidget {
  const _ActivationCircleButton({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(60),
      child: Container(
        width: 55,
        height: 55,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

class _ActivationCodeField extends StatelessWidget {
  const _ActivationCodeField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'كود البطاقه*',
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.title,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 1.39,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          alignment: Alignment.center,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              textAlign: TextAlign.right,
              maxLength: 8,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                border: InputBorder.none,
                counterText: '',
                hintText: 'الكود الموجود على ظهر البطاقة',
                hintTextDirection: TextDirection.rtl,
                isCollapsed: true,
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.border,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.title,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: 3,
              ),
              onSubmitted: (_) {
                if (controller.text.trim().length < 4) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('ادخل كود البطاقة بالكامل')),
                  );
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _ActivationSuccessSheet extends StatelessWidget {
  const _ActivationSuccessSheet({
    required this.onClose,
    required this.onConfirm,
  });

  final VoidCallback onClose;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 6,
              decoration: BoxDecoration(
                color: const Color(0xFFDFE2EB),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 7),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: IconButton(
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded),
                color: AppColors.placeholder,
              ),
            ),
            Image.asset(
              _ActivationAssets.success,
              width: 139,
              height: 140,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 10),
            Text(
              'تم تفعيل البطاقة بنجاح',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: const Color(0xFF2B2F4E),
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'الآن يمكنك العودة وإستخدام البطاقة والإستمتاع بخدمات سومي المميزة والإستفادة من جميع العروض',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: FilledButton(
                onPressed: onConfirm,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    height: 1.39,
                  ),
                ),
                child: const Text('موافق'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
