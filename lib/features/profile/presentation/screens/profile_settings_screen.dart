import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/profile_data.dart';

abstract final class _ProfileSettingsAssets {
  static const back = 'assets/svg/profile/profile_settings_arrow_sm_right.svg';
  static const chevron =
      'assets/svg/profile/profile_settings_icons_outline_chev_right.svg';
  static const userPen = 'assets/svg/profile/profile_settings_user_pen.svg';
  static const mapPin = 'assets/svg/profile/profile_settings_map_pin_alt.svg';
  static const quickLogin =
      'assets/svg/profile/profile_settings_folder_lock.svg';
  static const lock = 'assets/svg/profile/profile_settings_lock_alt.svg';
}

abstract final class _ProfileEditAssets {
  static const back = 'assets/svg/profile/edit_profile_new_arrow_sm_right.svg';
  static const user = 'assets/svg/profile/edit_profile_new_user_alt_1.svg';
  static const chevronLarge =
      'assets/svg/profile/edit_profile_new_chevron_down_2.svg';
  static const flag = 'assets/images/profile/edit_profile_saudi_flag.png';
}

class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 34),
          children: [
            _ProfileSimpleHeader(
              title: 'الملف الشخصي',
              backAsset: _ProfileSettingsAssets.back,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(height: 58),
            _ProfileSettingsTile(
              title: 'تعديل الملف الشخصي',
              subtitle: 'تعديل البيانات واللغة',
              icon: _ProfileSettingsAssets.userPen,
              onTap: () =>
                  Navigator.of(context).pushNamed(AppRoutes.profileEdit),
            ),
            _ProfileSettingsTile(
              title: 'عناويني',
              subtitle: 'عناوين الشحن والتوصيل وتقديم الخدمات',
              icon: _ProfileSettingsAssets.mapPin,
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.cart),
            ),
            _ProfileSettingsTile(
              title: 'تسجيل الدخول السريع',
              subtitle:
                  'تسجيل الدخول عبر وسائل التواصل الاجتماعي أو جوجل او البصمة .',
              icon: _ProfileSettingsAssets.quickLogin,
              onTap: () =>
                  Navigator.of(context).pushNamed(AppRoutes.homeQuickLogin),
            ),
            _ProfileSettingsTile(
              title: 'تغيير كلمة السر',
              subtitle:
                  'يتطلب كلمة السر القديمة او تغييرها باستخدام رقم الجوال .',
              icon: _ProfileSettingsAssets.lock,
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.otp),
            ),
          ],
        ),
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late String _country;
  late String _language;
  late String _city;

  @override
  void initState() {
    super.initState();
    final profile = profileSummaryNotifier.value;
    _nameController = TextEditingController(text: profile.name);
    _phoneController = TextEditingController(text: profile.phone);
    _country = profile.country;
    _language = profile.language;
    _city = profile.city;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        bottomNavigationBar: _EditProfileBottomBar(onSave: _saveProfile),
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              _ProfileSimpleHeader(
                title: 'تعديل الملف الشخصي',
                backAsset: _ProfileEditAssets.back,
                onBack: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 57),
              _EditTextField(
                label: 'اسم المستخدم',
                controller: _nameController,
                svgIcon: _ProfileEditAssets.user,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 24),
              _EditTextField(
                label: 'رقم الهاتف',
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                leading: Image.asset(
                  _ProfileEditAssets.flag,
                  width: 24,
                  height: 16,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 24),
              _EditSelectField(
                label: 'اللغة',
                value: _language,
                onTap: () => _showPicker(
                  title: 'اللغة',
                  values: const ['اللغة العربية', 'English'],
                  currentValue: _language,
                  onSelected: (value) => setState(() => _language = value),
                ),
              ),
              const SizedBox(height: 24),
              _EditSelectField(
                label: 'الدولة',
                value: _country,
                onTap: () => _showPicker(
                  title: 'الدولة',
                  values: const ['السعودية', 'مصر', 'الإمارات', 'الكويت'],
                  currentValue: _country,
                  onSelected: (value) => setState(() => _country = value),
                ),
              ),
              const SizedBox(height: 24),
              _EditSelectField(
                label: 'المدينة',
                value: _city,
                onTap: () => _showPicker(
                  title: 'المدينة',
                  values: const ['الرياض', 'جدة', 'الدمام', 'القاهرة'],
                  currentValue: _city,
                  onSelected: (value) => setState(() => _city = value),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showPicker({
    required String title,
    required List<String> values,
    required String currentValue,
    required ValueChanged<String> onSelected,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 54,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  title,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.title,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                ...values.map(
                  (value) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(value, textAlign: TextAlign.right),
                    trailing: value == currentValue
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primary,
                          )
                        : null,
                    onTap: () {
                      onSelected(value);
                      Navigator.of(sheetContext).pop();
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _saveProfile() {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    if (name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكمل اسم المستخدم ورقم الهاتف أولاً')),
      );
      return;
    }

    profileSummaryNotifier.value = profileSummaryNotifier.value.copyWith(
      name: name,
      phone: phone,
      country: _country,
      language: _language,
      city: _city,
    );

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم حفظ التعديلات')));
  }
}

class _ProfileSimpleHeader extends StatelessWidget {
  const _ProfileSimpleHeader({
    required this.title,
    required this.backAsset,
    required this.onBack,
  });

  final String title;
  final String backAsset;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ProfileCircleButton(
          onTap: onBack,
          child: SvgPicture.asset(backAsset, width: 24, height: 24),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.title,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileCircleButton extends StatelessWidget {
  const _ProfileCircleButton({required this.child, required this.onTap});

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
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: child,
      ),
    );
  }
}

class _ProfileSettingsTile extends StatelessWidget {
  const _ProfileSettingsTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.primarySurface,
                shape: BoxShape.circle,
              ),
              child: SvgPicture.asset(icon, width: 24, height: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.title,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF9DA2A7),
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            SvgPicture.asset(
              _ProfileSettingsAssets.chevron,
              width: 16,
              height: 16,
            ),
          ],
        ),
      ),
    );
  }
}

class _EditTextField extends StatelessWidget {
  const _EditTextField({
    required this.label,
    required this.controller,
    this.svgIcon,
    this.leading,
    this.keyboardType,
    this.textInputAction,
  });

  final String label;
  final TextEditingController controller;
  final String? svgIcon;
  final Widget? leading;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return _EditFieldFrame(
      label: label,
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 12)],
          if (svgIcon != null) ...[
            SvgPicture.asset(svgIcon!, width: 20, height: 20),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              textAlign: TextAlign.right,
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.title,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditSelectField extends StatelessWidget {
  const _EditSelectField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _EditFieldFrame(
      label: label,
      onTap: onTap,
      child: Row(
        children: [
          SvgPicture.asset(
            _ProfileEditAssets.chevronLarge,
            width: 20,
            height: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.title,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditFieldFrame extends StatelessWidget {
  const _EditFieldFrame({required this.label, required this.child, this.onTap});

  final String label;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.title,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            height: 1.39,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: child,
          ),
        ),
      ],
    );
  }
}

class _EditProfileBottomBar extends StatelessWidget {
  const _EditProfileBottomBar({required this.onSave});

  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 18),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x0D04060F),
            offset: Offset(0, 4),
            blurRadius: 60,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 55,
          child: FilledButton(
            onPressed: onSave,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                height: 1.25,
              ),
            ),
            child: const Text('حفظ التعديلات'),
          ),
        ),
      ),
    );
  }
}
