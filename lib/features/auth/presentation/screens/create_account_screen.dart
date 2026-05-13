import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../widgets/auth_form_components.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _goBackToSignIn() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }

    Navigator.of(context).pushReplacementNamed(AppRoutes.signIn);
  }

  Future<void> _continueWithSocial(String provider, Widget icon) async {
    final selected = await showAuthSocialAccountsSheet(
      context: context,
      provider: provider,
      icon: icon,
    );
    if (!mounted || selected == null) {
      return;
    }
    Navigator.of(context).pushReplacementNamed(AppRoutes.homeAccountReady);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, constraints) {
            const designWidth = 430.0;
            const designHeight = 932.0;
            final scaleX = constraints.maxWidth / designWidth;
            final scaleY = constraints.maxHeight / designHeight;

            return Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: 330 * scaleY,
                  child: const ColoredBox(color: AppColors.primary),
                ),
                Positioned(
                  left: 24 * scaleX,
                  top: 60 * scaleY,
                  child: AuthTopCloseButton(
                    onPressed: _goBackToSignIn,
                    iconColor: Colors.white,
                    backgroundColor: AppColors.primaryDark,
                  ),
                ),
                Positioned(
                  left: 24 * scaleX,
                  top: 150 * scaleY,
                  width: 382 * scaleX,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الأناقة فى إنتظارك',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'بوابتك لأكبر تجمع عصري للخدمات النسائية المميزة',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 263 * scaleY,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(26),
                      ),
                    ),
                    child: SafeArea(
                      top: false,
                      child: LayoutBuilder(
                        builder: (context, sheetConstraints) {
                          return SingleChildScrollView(
                            padding: EdgeInsets.fromLTRB(
                              24 * scaleX,
                              55 * scaleY,
                              24 * scaleX,
                              24,
                            ),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight:
                                    sheetConstraints.maxHeight -
                                    (55 * scaleY) -
                                    24,
                              ),
                              child: IntrinsicHeight(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    AuthNameField(controller: _nameController),
                                    SizedBox(height: 24 * scaleY),
                                    AuthPhoneField(
                                      controller: _phoneController,
                                    ),
                                    SizedBox(height: 24 * scaleY),
                                    FilledButton(
                                      onPressed: () {
                                        Navigator.of(
                                          context,
                                        ).pushNamed(AppRoutes.createAccountOtp);
                                      },
                                      child: const Text('تسجيل'),
                                    ),
                                    const SizedBox(height: 20),
                                    Text(
                                      'او الانضمام باستخدام',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(color: AppColors.textSoft),
                                    ),
                                    const SizedBox(height: 20),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: AuthSocialButton(
                                            label: 'جوجل',
                                            icon: const GoogleMark(),
                                            onPressed: () =>
                                                _continueWithSocial(
                                                  'جوجل',
                                                  const GoogleMark(),
                                                ),
                                          ),
                                        ),
                                        const SizedBox(width: 21),
                                        Expanded(
                                          child: AuthSocialButton(
                                            label: 'ابل',
                                            icon: const Icon(
                                              Icons.apple,
                                              color: Colors.black,
                                              size: 24,
                                            ),
                                            onPressed: () =>
                                                _continueWithSocial(
                                                  'أبل',
                                                  const Icon(
                                                    Icons.apple,
                                                    color: Colors.black,
                                                    size: 24,
                                                  ),
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Spacer(),
                                    OutlinedButton(
                                      onPressed: _goBackToSignIn,
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(
                                          color: AppColors.border,
                                        ),
                                        minimumSize: const Size.fromHeight(60),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                      ),
                                      child: RichText(
                                        text: TextSpan(
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(fontSize: 14),
                                          children: const [
                                            TextSpan(
                                              text: 'عندك حساب بالفعل!',
                                              style: TextStyle(
                                                color: AppColors.title,
                                              ),
                                            ),
                                            TextSpan(
                                              text: ' تسجيل الدخول',
                                              style: TextStyle(
                                                color: AppColors.primary,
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
                        },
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
