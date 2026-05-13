import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../community/presentation/screens/community_shared.dart';
import '../../../creator_center/presentation/data/creator_center_data.dart';
import '../data/profile_data.dart';

abstract final class _ProfileFigmaAssets {
  static const footer1 = 'assets/images/profile/profile_footer_1.png';
  static const footer2 = 'assets/images/profile/profile_footer_2.png';
  static const footer3 = 'assets/images/profile/profile_footer_3.png';
  static const rewardPoints = 'assets/images/profile/profile_reward_points.png';
  static const wallet = 'assets/svg/profile/profile_wallet.svg';
  static const idCard = 'assets/svg/profile/profile_id_card_clip.svg';
  static const shieldHeart = 'assets/svg/profile/profile_shield_heart.svg';
  static const share = 'assets/svg/profile/profile_share_network.svg';
  static const userPen = 'assets/svg/profile/profile_user_pen.svg';
  static const badgeCheck = 'assets/svg/profile/profile_badge_check.svg';
  static const rocket = 'assets/svg/profile/profile_rocket.svg';
  static const help = 'assets/svg/profile/profile_message_circle_question.svg';
  static const lifeRing = 'assets/svg/profile/profile_life_ring.svg';
  static const logout = 'assets/svg/profile/profile_arrow_square_right.svg';
  static const chevron = 'assets/svg/profile/profile_chevron_left.svg';
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _openRoute(BuildContext context, String routeName, {Object? arguments}) {
    Navigator.of(context).pushNamed(routeName, arguments: arguments);
  }

  void _logout(BuildContext context) {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.signIn, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: const CommunityBottomNavigation(
        currentTab: CommunityNavTab.home,
      ),
      body: Stack(
        children: [
          const Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 650,
            child: _ProfileTopGradient(),
          ),
          SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 54, 24, 116),
              children: [
                const _ProfileIdentity(),
                const SizedBox(height: 26),
                const _ProfileBalanceCard(),
                const SizedBox(height: 28),
                _ProfileMenuTile(
                  svgAsset: _ProfileFigmaAssets.wallet,
                  iconBackground: AppColors.primarySurface,
                  title: 'المعاملات',
                  subtitle: 'المحفظة - طلباتي - حجوزاتي - المفضلة - المراجعات',
                  onTap: () => _openRoute(
                    context,
                    AppRoutes.wallet,
                    arguments: const WalletScreenArgs(),
                  ),
                ),
                _ProfileMenuTile(
                  svgAsset: _ProfileFigmaAssets.idCard,
                  iconBackground: AppColors.primarySurface,
                  title: 'بطاقاتي',
                  subtitle: 'بطاقات العروض والخصومات الشخصية والعائلية',
                  onTap: () => _openRoute(
                    context,
                    AppRoutes.discountCard,
                    arguments: const DiscountCardScreenArgs(
                      highlightHistory: true,
                    ),
                  ),
                ),
                _ProfileMenuTile(
                  svgAsset: _ProfileFigmaAssets.shieldHeart,
                  iconBackground: AppColors.primarySurface,
                  title: 'نقاطي',
                  subtitle: 'أكمل التحديات واحصل على قسائم خصم ونقاط مجانية',
                  onTap: () => _openRoute(context, AppRoutes.creatorPoints),
                ),
                _ProfileMenuTile(
                  svgAsset: _ProfileFigmaAssets.share,
                  iconBackground: AppColors.primarySurface,
                  title: 'شارك واربح',
                  subtitle: 'كن شريك سومي واربح نسبة عائد من خلال أصدقائك',
                  onTap: () => _openRoute(
                    context,
                    AppRoutes.creatorShareWin,
                    arguments: const CreatorShareWinScreenArgs(
                      sourceLabel: 'الملف الشخصي',
                      highlightPointsShortcut: true,
                    ),
                  ),
                ),
                const _ProfileMenuDivider(),
                _ProfileMenuTile(
                  svgAsset: _ProfileFigmaAssets.userPen,
                  iconBackground: AppColors.primarySurface,
                  title: 'الملف الشخصي',
                  subtitle:
                      'تعديل البيانات - العناوين - الدخول وكلمة السر - اللغة',
                  onTap: () => _openRoute(context, AppRoutes.profileEdit),
                ),
                _ProfileMenuTile(
                  svgAsset: _ProfileFigmaAssets.badgeCheck,
                  iconBackground: AppColors.primarySurface,
                  title: 'مركز المبدعين',
                  subtitle: 'مساحة مخصصة لصناع المحتوى والمؤثرين بالمجتمع',
                  onTap: () => _openRoute(
                    context,
                    AppRoutes.creatorCenter,
                    arguments: const CreatorCenterScreenArgs(
                      highlightedSection: CreatorCenterSection.account,
                    ),
                  ),
                ),
                const _ProfileMenuDivider(),
                _ProfileMenuTile(
                  svgAsset: _ProfileFigmaAssets.rocket,
                  iconBackground: AppColors.warningBackground,
                  title: 'خدمات سومي',
                  subtitle:
                      'من نحن - الخدمات التسويقية - التسويق بالعمولة - وكلائنا',
                  onTap: () => _openRoute(context, AppRoutes.sumiServices),
                ),
                _ProfileMenuTile(
                  svgAsset: _ProfileFigmaAssets.help,
                  iconBackground: AppColors.primarySurface,
                  title: 'مركز المساعدة',
                  subtitle:
                      'الأسئلة الشائعة - سياسة الخصوصية - الشروط والأحكام',
                  onTap: () => _openRoute(context, AppRoutes.helpCenter),
                ),
                _ProfileMenuTile(
                  svgAsset: _ProfileFigmaAssets.lifeRing,
                  iconBackground: AppColors.primarySurface,
                  title: 'الإقتراحات',
                  subtitle: 'شاركنا أفكارك وساعد في تطوير مجتمع سومي',
                  onTap: () => _openRoute(
                    context,
                    AppRoutes.helpCenter,
                    arguments: const HelpCenterScreenArgs(
                      initialCategory: 'الدعم',
                      initialDraft:
                          'لدي اقتراح لتحسين تطبيق سومي وأرغب في مشاركته.',
                      openComposerOnLoad: true,
                    ),
                  ),
                ),
                _ProfileMenuTile(
                  svgAsset: _ProfileFigmaAssets.logout,
                  iconBackground: const Color(0xFFFADCDF),
                  title: 'تسجيل الخروج',
                  subtitle: 'سوف يتطلب منك تسجيل معلومات الدخول مرة أخري',
                  foregroundColor: AppColors.accentRed,
                  showChevron: false,
                  onTap: () => _logout(context),
                ),
                const SizedBox(height: 32),
                const _ProfileFooterBrand(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileTopGradient extends StatelessWidget {
  const _ProfileTopGradient();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.primary, Colors.white],
          stops: [0, 0.5],
        ),
      ),
    );
  }
}

class _ProfileIdentity extends StatelessWidget {
  const _ProfileIdentity();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppProfileSummary>(
      valueListenable: profileSummaryNotifier,
      builder: (context, profile, _) {
        return Row(
          children: [
            Container(
              width: 69,
              height: 69,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x1F000000),
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(profile.avatarPath, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'ادارة حسابك بشكل آمن',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.primarySurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ProfileBalanceCard extends StatelessWidget {
  const _ProfileBalanceCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 94,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: const Row(
        children: [
          Expanded(
            child: _ProfileBalanceTile(
              svgAsset: _ProfileFigmaAssets.shieldHeart,
              title: 'حالة الاشتراك',
              value: 'مجاني!',
            ),
          ),
          SizedBox(
            height: 54,
            child: VerticalDivider(
              color: Color(0x3DFFFFFF),
              thickness: 1,
              width: 24,
            ),
          ),
          Expanded(
            child: _ProfileBalanceTile(
              imageAsset: _ProfileFigmaAssets.rewardPoints,
              title: 'رصيد نقاط المكافآت',
              value: '230 يوم',
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileBalanceTile extends StatelessWidget {
  const _ProfileBalanceTile({
    required this.title,
    required this.value,
    this.svgAsset,
    this.imageAsset,
  });

  final String title;
  final String value;
  final String? svgAsset;
  final String? imageAsset;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.18),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: imageAsset != null
              ? Image.asset(imageAsset!, width: 24, height: 24)
              : SvgPicture.asset(svgAsset!, width: 24, height: 24),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.76),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.svgAsset,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.foregroundColor,
    this.showChevron = true,
  });

  final String svgAsset;
  final Color iconBackground;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? foregroundColor;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final titleColor = foregroundColor ?? AppColors.title;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBackground,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: SvgPicture.asset(svgAsset, width: 24, height: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: titleColor,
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
                      color: AppColors.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
            if (showChevron) ...[
              const SizedBox(width: 14),
              SvgPicture.asset(
                _ProfileFigmaAssets.chevron,
                width: 16,
                height: 16,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileFooterBrand extends StatelessWidget {
  const _ProfileFooterBrand();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(_ProfileFigmaAssets.footer3, width: 43, height: 61),
              const SizedBox(width: 32),
              Image.asset(_ProfileFigmaAssets.footer2, width: 91, height: 61),
              const SizedBox(width: 32),
              Image.asset(_ProfileFigmaAssets.footer1, width: 55, height: 61),
            ],
          ),
        ),
        const SizedBox(height: 15),
        Text(
          'جميع الحقوق محفوظة | تطبيق سومي Somi',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textMuted,
            fontSize: 8,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _ProfileMenuDivider extends StatelessWidget {
  const _ProfileMenuDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Divider(color: AppColors.border, height: 1),
    );
  }
}
