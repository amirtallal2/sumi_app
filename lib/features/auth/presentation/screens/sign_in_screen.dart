import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../widgets/auth_form_components.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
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
    Navigator.of(context).pushReplacementNamed(AppRoutes.homeQuickLogin);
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
                  height: 388 * scaleY,
                  child: const ColoredBox(color: AppColors.primary),
                ),
                Positioned(
                  left: 25 * scaleX,
                  top: 60 * scaleY,
                  child: AuthTopCloseButton(
                    onPressed: () {
                      Navigator.of(
                        context,
                      ).pushReplacementNamed(AppRoutes.homeGuest);
                    },
                    iconColor: Colors.white,
                  ),
                ),
                Positioned(
                  left: 24 * scaleX,
                  top: 235 * scaleY,
                  width: 382 * scaleX,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'جمالكِ يبدأ هنا! 🌸',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'سجّلي دخولك لحجز أرقى خدمات الجمال والموضة بسهولة',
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
                  top: 357 * scaleY,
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
                                    AuthPhoneField(
                                      controller: _phoneController,
                                    ),
                                    SizedBox(height: 24 * scaleY),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: FilledButton(
                                            onPressed: () {
                                              Navigator.of(
                                                context,
                                              ).pushNamed(AppRoutes.otp);
                                            },
                                            child: const Text('تسجيل الدخول'),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        _SquareActionButton(
                                          onPressed: () {
                                            Navigator.of(
                                              context,
                                            ).pushReplacementNamed(
                                              AppRoutes.homeQuickLogin,
                                            );
                                          },
                                          child: const Icon(
                                            Icons.face_rounded,
                                            color: AppColors.primary,
                                            size: 24,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),
                                    Text(
                                      'او سجل دخولك باستخدام',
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
                                      onPressed: () {
                                        Navigator.of(
                                          context,
                                        ).pushNamed(AppRoutes.createAccount);
                                      },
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
                                              text: 'ليس لديك حساب!',
                                              style: TextStyle(
                                                color: AppColors.title,
                                              ),
                                            ),
                                            TextSpan(
                                              text: ' سجل الان',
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

class _SquareActionButton extends StatelessWidget {
  const _SquareActionButton({required this.onPressed, required this.child});

  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 66,
      height: 60,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          side: const BorderSide(color: AppColors.softBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: child,
      ),
    );
  }
}
