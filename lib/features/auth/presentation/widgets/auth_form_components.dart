import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

class AuthTopCloseButton extends StatelessWidget {
  const AuthTopCloseButton({
    super.key,
    required this.onPressed,
    required this.iconColor,
    this.backgroundColor,
    this.size = 55,
    this.iconSize = 24,
  });

  final VoidCallback onPressed;
  final Color iconColor;
  final Color? backgroundColor;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    if (backgroundColor == null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Icon(Icons.close_rounded, color: iconColor, size: iconSize),
          ),
        ),
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: Material(
        color: backgroundColor,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: Icon(Icons.close_rounded, color: iconColor, size: iconSize),
        ),
      ),
    );
  }
}

class AuthNameField extends StatelessWidget {
  const AuthNameField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return _AuthLabeledField(
      label: 'الأسم',
      hintText: '*سارة',
      controller: controller,
      keyboardType: TextInputType.name,
      textDirection: TextDirection.rtl,
      trailing: const Icon(
        Icons.person_outline_rounded,
        color: Color(0xFF4A5E6D),
        size: 20,
      ),
    );
  }
}

class AuthPhoneField extends StatelessWidget {
  const AuthPhoneField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'رقم الهاتف',
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.title,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  const _AuthCountrySelector(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      keyboardType: TextInputType.phone,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.right,
                      decoration: const InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        hintText: '0570151550',
                        hintStyle: TextStyle(color: AppColors.placeholder),
                      ),
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: AppColors.title),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class AuthSocialButton extends StatelessWidget {
  const AuthSocialButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final Widget icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(60),
        side: const BorderSide(color: AppColors.softBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.title,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 12),
          icon,
        ],
      ),
    );
  }
}

class GoogleMark extends StatelessWidget {
  const GoogleMark({super.key});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) {
        return const SweepGradient(
          colors: [
            Color(0xFF4285F4),
            Color(0xFF34A853),
            Color(0xFFFBBC05),
            Color(0xFFEA4335),
            Color(0xFF4285F4),
          ],
        ).createShader(bounds);
      },
      child: const Icon(
        Icons.g_mobiledata_rounded,
        color: Colors.white,
        size: 30,
      ),
    );
  }
}

class _AuthLabeledField extends StatelessWidget {
  const _AuthLabeledField({
    required this.label,
    required this.hintText,
    required this.controller,
    required this.keyboardType,
    required this.textDirection,
    required this.trailing,
  });

  final String label;
  final String hintText;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final TextDirection textDirection;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.title,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      keyboardType: keyboardType,
                      textDirection: textDirection,
                      textAlign: TextAlign.right,
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        hintText: hintText,
                        hintStyle: const TextStyle(
                          color: AppColors.placeholder,
                        ),
                      ),
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: AppColors.title),
                    ),
                  ),
                  const SizedBox(width: 12),
                  trailing,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AuthCountrySelector extends StatelessWidget {
  const _AuthCountrySelector();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: Color(0xFF4A5E6D),
          size: 18,
        ),
        const SizedBox(width: 8),
        Text(
          'السعودية',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.title),
        ),
        const SizedBox(width: 8),
        Image.asset(
          'assets/images/auth/saudi_flag.png',
          width: 24,
          height: 16,
          fit: BoxFit.cover,
        ),
      ],
    );
  }
}
