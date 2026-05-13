import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../home/presentation/data/home_builder_assets.dart';

enum CommunityNavTab { community, video, store, services, home }

abstract final class CommunityUiSvgs {
  static const arrowRight = '''
<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M6 12H18M18 12L13 7M18 12L13 17" stroke="#323F49" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  static const link = '''
<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M14 7H16C18.7614 7 21 9.23858 21 12C21 14.7614 18.7614 17 16 17H14M10 7H8C5.23858 7 3 9.23858 3 12C3 14.7614 5.23858 17 8 17H10M8 12H16" stroke="#323F49" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';
}

class CommunityCircleActionButton extends StatelessWidget {
  const CommunityCircleActionButton({
    super.key,
    required this.child,
    this.onTap,
    this.size = 38,
    this.backgroundColor = Colors.white,
    this.borderColor = AppColors.border,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double size;
  final Color backgroundColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(size),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(size),
          border: Border.all(color: borderColor),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

class CommunityBackButton extends StatelessWidget {
  const CommunityBackButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isLtr = Directionality.of(context) == TextDirection.ltr;

    return CommunityCircleActionButton(
      onTap: onTap ?? () => Navigator.of(context).maybePop(),
      backgroundColor: AppColors.cardBackground,
      size: 38,
      child: Transform.flip(
        flipX: isLtr,
        child: SvgPicture.string(
          CommunityUiSvgs.arrowRight,
          width: 16,
          height: 16,
        ),
      ),
    );
  }
}

class CommunityLinkButton extends StatelessWidget {
  const CommunityLinkButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return CommunityCircleActionButton(
      onTap: onTap,
      backgroundColor: Colors.white,
      size: 38,
      child: SvgPicture.string(CommunityUiSvgs.link, width: 16, height: 16),
    );
  }
}

class CommunityBottomNavigation extends StatelessWidget {
  const CommunityBottomNavigation({super.key, this.currentTab});

  final CommunityNavTab? currentTab;

  @override
  Widget build(BuildContext context) {
    const items = <({String label, String iconPath, CommunityNavTab tab})>[
      (
        label: 'الرئيسية',
        iconPath: HomeBuilderSvgs.navHome,
        tab: CommunityNavTab.home,
      ),
      (
        label: 'الخدمات',
        iconPath: HomeBuilderSvgs.navServices,
        tab: CommunityNavTab.services,
      ),
      (
        label: 'المتجر',
        iconPath: HomeBuilderSvgs.navStore,
        tab: CommunityNavTab.store,
      ),
      (
        label: 'الفيديو',
        iconPath: HomeBuilderSvgs.navVideo,
        tab: CommunityNavTab.video,
      ),
      (
        label: 'المجتمع',
        iconPath: HomeBuilderSvgs.navCommunity,
        tab: CommunityNavTab.community,
      ),
    ];

    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF141936),
          boxShadow: [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 24,
              offset: Offset(0, -6),
            ),
          ],
        ),
        child: SizedBox(
          height: 74,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 7, 12, 4),
            child: Row(
              children: items
                  .map(
                    (item) => Expanded(
                      child: _CommunityBottomNavItem(
                        label: item.label,
                        iconPath: item.iconPath,
                        isActive: item.tab == currentTab,
                        onTap: () => _handleTap(context, item.tab),
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
          ),
        ),
      ),
    );
  }

  void _handleTap(BuildContext context, CommunityNavTab tab) {
    if (tab == currentTab) {
      return;
    }

    switch (tab) {
      case CommunityNavTab.home:
        Navigator.of(context).pushReplacementNamed(AppRoutes.home);
      case CommunityNavTab.services:
        Navigator.of(context).pushReplacementNamed(AppRoutes.services);
      case CommunityNavTab.store:
        Navigator.of(context).pushReplacementNamed(AppRoutes.store);
      case CommunityNavTab.video:
        Navigator.of(context).pushReplacementNamed(AppRoutes.communityVideo);
      case CommunityNavTab.community:
        Navigator.of(context).pushReplacementNamed(AppRoutes.community);
    }
  }
}

class _CommunityBottomNavItem extends StatelessWidget {
  const _CommunityBottomNavItem({
    required this.label,
    required this.iconPath,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final String iconPath;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.primary : const Color(0xFFC9CEDC);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              iconPath,
              width: 20,
              height: 20,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
