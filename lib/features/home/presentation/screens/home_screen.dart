import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../community/presentation/data/community_data.dart';
import '../../../community/presentation/screens/community_shared.dart';
import '../../../jobs/presentation/data/jobs_data.dart';
import '../../../profile/presentation/data/profile_data.dart';
import '../../../services/presentation/screens/services_screen.dart';
import '../../../store/presentation/data/store_data.dart';
import '../data/home_builder_assets.dart';

enum HomeScreenVariant {
  base,
  guest,
  quickLogin,
  accountReady,
  biometricPermission,
  faceId,
  notificationPermission,
  locationPermission,
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.variant = HomeScreenVariant.base});

  final HomeScreenVariant variant;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _faceIdTimer;
  late HomeScreenVariant _activeVariant;

  bool get _isGuest => _activeVariant == HomeScreenVariant.guest;
  bool get _hasOverlay => _activeVariant != HomeScreenVariant.base;
  Color get _overlayColor {
    if (_activeVariant == HomeScreenVariant.notificationPermission ||
        _activeVariant == HomeScreenVariant.locationPermission) {
      return AppColors.title.withValues(alpha: 0.5);
    }
    return AppColors.overlayScrim;
  }

  @override
  void initState() {
    super.initState();
    _activeVariant = widget.variant;
    _scheduleFaceIdTransition();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.variant != widget.variant &&
        widget.variant != _activeVariant) {
      _setVariant(widget.variant);
    }
  }

  @override
  void dispose() {
    _faceIdTimer?.cancel();
    super.dispose();
  }

  void _setVariant(HomeScreenVariant variant) {
    _faceIdTimer?.cancel();
    if (!mounted) {
      return;
    }
    setState(() {
      _activeVariant = variant;
    });
    _scheduleFaceIdTransition();
  }

  void _scheduleFaceIdTransition() {
    if (_activeVariant != HomeScreenVariant.faceId) {
      return;
    }
    _faceIdTimer = Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) {
        return;
      }
      _setVariant(HomeScreenVariant.notificationPermission);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        bottomNavigationBar: const _HomeBottomNavigation(),
        body: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.primary,
                      AppColors.primary.withValues(alpha: 0.15),
                      Colors.white,
                    ],
                    stops: const [0, 0.18, 0.34],
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 126),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _HomeHeader(isGuest: _isGuest),
                    const SizedBox(height: 20),
                    const _HeroStoriesSection(),
                    const SizedBox(height: 18),
                    if (!_isGuest) ...[
                      const _PromoCardsRow(),
                      const SizedBox(height: 22),
                    ],
                    const _ServicesSection(title: '🎀  خدمات سومي'),
                    const SizedBox(height: 24),
                    const _ProductsSection(title: '🛒 منتجات مميزة'),
                    const SizedBox(height: 24),
                    const _BookingOfferSection(),
                    const SizedBox(height: 24),
                    const _JobsSection(),
                    const SizedBox(height: 24),
                    const _VideosSection(),
                    const SizedBox(height: 24),
                    const _CommunitySection(),
                  ],
                ),
              ),
            ),
            if (_hasOverlay)
              Positioned.fill(child: ColoredBox(color: _overlayColor)),
            Positioned.fill(
              child: IgnorePointer(
                ignoring: !_hasOverlay,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  layoutBuilder: (currentChild, previousChildren) =>
                      currentChild ?? const SizedBox.shrink(),
                  transitionBuilder: (child, animation) {
                    final curved = CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                      reverseCurve: Curves.easeInCubic,
                    );
                    return FadeTransition(
                      opacity: curved,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.12),
                          end: Offset.zero,
                        ).animate(curved),
                        child: child,
                      ),
                    );
                  },
                  child: _buildOverlay(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverlay() {
    switch (_activeVariant) {
      case HomeScreenVariant.base:
        return const SizedBox.shrink();
      case HomeScreenVariant.guest:
        return _GuestJoinSheet(
          key: const ValueKey('guest-sheet'),
          onJoinPressed: () {
            Navigator.of(context).pushReplacementNamed(AppRoutes.signIn);
          },
        );
      case HomeScreenVariant.quickLogin:
        return _QuickLoginSheet(
          key: const ValueKey('quick-login-sheet'),
          onUsePressed: () =>
              _setVariant(HomeScreenVariant.biometricPermission),
        );
      case HomeScreenVariant.accountReady:
        return _AccountReadySheet(
          key: const ValueKey('account-ready-sheet'),
          onClosePressed: () => _setVariant(HomeScreenVariant.base),
          onStartPressed: () =>
              _setVariant(HomeScreenVariant.biometricPermission),
        );
      case HomeScreenVariant.biometricPermission:
        return _BiometricPermissionSheet(
          key: const ValueKey('biometric-sheet'),
          onAllowPressed: () => _setVariant(HomeScreenVariant.faceId),
          onRejectPressed: () =>
              _setVariant(HomeScreenVariant.notificationPermission),
        );
      case HomeScreenVariant.faceId:
        return const _FaceIdDialog(key: ValueKey('face-id-dialog'));
      case HomeScreenVariant.notificationPermission:
        return _SystemPermissionDialog(
          key: const ValueKey('notification-permission-dialog'),
          title: '"تطبيق سومي" يرغب في إرسال إشعارات إليك',
          message:
              'قد تتضمن الإخطارات تنبيهات،\nشارات الأصوات والأيقونات. يمكن تهيئتها في الإعدادات.',
          onAllowPressed: () =>
              _setVariant(HomeScreenVariant.locationPermission),
          onRejectPressed: () =>
              _setVariant(HomeScreenVariant.locationPermission),
        );
      case HomeScreenVariant.locationPermission:
        return _SystemPermissionDialog(
          key: const ValueKey('location-permission-dialog'),
          title: '"تطبيق سومي " يرغب في الحصول على موقعك الحالى',
          message: 'تحتاج التطبيقات موقعك للحصول على نتائج عرض افضل واقرب اليك',
          buttonRowHeight: 62,
          onAllowPressed: () => _setVariant(HomeScreenVariant.base),
          onRejectPressed: () => _setVariant(HomeScreenVariant.base),
        );
    }
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.isGuest});

  final bool isGuest;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isGuest) const _GuestIdentity() else const _UserIdentity(),
        const Spacer(),
        const _HeaderActions(),
      ],
    );
  }
}

class _HeaderActions extends StatelessWidget {
  const _HeaderActions();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _CircleHeaderButton(
          iconAsset: HomeBuilderSvgs.bell,
          badge: '99',
          onTap: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
        ),
        const SizedBox(width: 12),
        _CircleHeaderButton(
          iconAsset: HomeBuilderSvgs.search,
          onTap: () => Navigator.of(context).pushNamed(AppRoutes.search),
        ),
      ],
    );
  }
}

class _CircleHeaderButton extends StatelessWidget {
  const _CircleHeaderButton({required this.iconAsset, this.badge, this.onTap});

  final String iconAsset;
  final String? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 46,
      height: 46,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                customBorder: const CircleBorder(),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F8F8),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      iconAsset,
                      width: 20,
                      height: 20,
                      colorFilter: const ColorFilter.mode(
                        Color(0xFFC2CDD6),
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (badge != null)
            Positioned(
              top: 1,
              right: 1,
              child: Container(
                width: 16,
                height: 16,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF4D4D),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 7,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _UserIdentity extends StatelessWidget {
  const _UserIdentity();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.profile),
      borderRadius: BorderRadius.circular(999),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.8),
              image: const DecorationImage(
                image: AssetImage(HomeBuilderAssets.avatar),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'شمس الأميره',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'جمالكِ يبدأ هنا!',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GuestIdentity extends StatelessWidget {
  const _GuestIdentity();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.18),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.person_outline_rounded,
            color: Colors.white,
            size: 30,
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'زائرة جديدة',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'استكشفي العروض والخدمات',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroStoriesSection extends StatelessWidget {
  const _HeroStoriesSection();

  static const _items = <_StoryItem>[
    _StoryItem(
      imagePath: HomeBuilderAssets.story1,
      viewsLabel: '3.7 ألف مشاهدة',
    ),
    _StoryItem(
      imagePath: HomeBuilderAssets.story2,
      viewsLabel: '3.7 ألف مشاهدة',
    ),
    _StoryItem(
      imagePath: HomeBuilderAssets.story3,
      viewsLabel: '3.7 ألف مشاهدة',
    ),
    _StoryItem(
      imagePath: HomeBuilderAssets.story4,
      viewsLabel: '3.7 ألف مشاهدة',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 172,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _items.length,
        reverse: false,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) => _StoryCard(item: _items[index]),
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({required this.item});

  final _StoryItem item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pushNamed(AppRoutes.reels);
      },
      borderRadius: BorderRadius.circular(22),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            SizedBox(
              width: 118,
              height: 168,
              child: Image.asset(item.imagePath, fit: BoxFit.cover),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.02),
                      Colors.black.withValues(alpha: 0.42),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Row(
                children: [
                  SvgPicture.asset(
                    HomeBuilderSvgs.storyPlay,
                    width: 11,
                    height: 11,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      item.viewsLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromoCardsRow extends StatelessWidget {
  const _PromoCardsRow();

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _PromoCard(
              title: 'العروض المميزة',
              subtitle: 'افضل العروض لدينا.',
              imagePath: HomeBuilderAssets.promoOffer,
              onTap: _openBooking,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _PromoCard(
              title: 'بطاقات سومي',
              subtitle: 'أدارة بطاقات سومي.',
              imagePath: HomeBuilderAssets.promoCards,
              onTap: _openDiscountCards,
            ),
          ),
        ],
      ),
    );
  }

  static void _openBooking(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.booking, arguments: 'الكل');
  }

  static void _openDiscountCards(BuildContext context) {
    Navigator.of(context).pushNamed(
      AppRoutes.discountCard,
      arguments: const DiscountCardScreenArgs(initialCode: 'SUMI25'),
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String imagePath;
  final ValueChanged<BuildContext> onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onTap(context),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        constraints: const BoxConstraints(minHeight: 95),
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF6FE),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 54,
              height: 54,
              child: Image.asset(imagePath, fit: BoxFit.contain),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.right,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFF8534BC),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textAlign: TextAlign.right,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFFAF66E6),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServicesSection extends StatelessWidget {
  const _ServicesSection({required this.title});

  final String title;

  static const _services = <_ServiceItem>[
    _ServiceItem(
      title: 'منسقي المناسبات',
      iconAsset: HomeBuilderSvgs.serviceEvents,
    ),
    _ServiceItem(
      title: 'الميكب أرتست',
      iconAsset: HomeBuilderSvgs.serviceMakeup,
    ),
    _ServiceItem(
      title: 'مراكز التجميل',
      iconAsset: HomeBuilderSvgs.serviceCenters,
    ),
    _ServiceItem(
      title: 'صالونات التجميل',
      imagePath: HomeBuilderAssets.salonService,
    ),
    _ServiceItem(
      title: 'عرض المزيد',
      iconAsset: HomeBuilderSvgs.serviceMore,
      routeName: AppRoutes.services,
    ),
    _ServiceItem(
      title: 'الميكب أرتست',
      iconAsset: HomeBuilderSvgs.serviceMakeupAlt,
    ),
    _ServiceItem(
      title: 'مراكز التجميل',
      iconAsset: HomeBuilderSvgs.serviceCentersAlt,
    ),
    _ServiceItem(
      title: 'مصوري الزفاف',
      iconAsset: HomeBuilderSvgs.servicePhotography,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          title: title,
          onTap: () => Navigator.of(context).pushNamed(AppRoutes.services),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = (constraints.maxWidth - 24) / 4;
            return Wrap(
              spacing: 8,
              runSpacing: 14,
              children: _services
                  .map(
                    (service) => SizedBox(
                      width: itemWidth,
                      child: _ServiceCategoryCard(item: service),
                    ),
                  )
                  .toList(growable: false),
            );
          },
        ),
      ],
    );
  }
}

class _ServiceCategoryCard extends StatelessWidget {
  const _ServiceCategoryCard({required this.item});

  final _ServiceItem item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (item.routeName != null && item.routeName != AppRoutes.services) {
          Navigator.of(context).pushNamed(item.routeName!);
          return;
        }
        Navigator.of(context).pushNamed(
          AppRoutes.services,
          arguments: ServicesScreenArgs(
            initialCategory: item.title == 'عرض المزيد' ? null : item.title,
            openProvidersDirectly: item.title != 'عرض المزيد',
          ),
        );
      },
      borderRadius: BorderRadius.circular(18),
      child: Column(
        children: [
          Container(
            width: 74,
            height: 75,
            decoration: BoxDecoration(
              color: const Color(0xFFFAF6FE),
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.center,
            child: item.iconAsset != null
                ? SvgPicture.asset(
                    item.iconAsset!,
                    width: item.title == 'عرض المزيد' ? 45 : 50,
                    height: item.title == 'عرض المزيد' ? 45 : 50,
                    fit: BoxFit.contain,
                  )
                : Image.asset(
                    item.imagePath!,
                    width: 50,
                    height: 54,
                    fit: BoxFit.contain,
                  ),
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.title,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductsSection extends StatelessWidget {
  const _ProductsSection({required this.title});

  final String title;

  static const _products = <_ProductItem>[
    _ProductItem(
      title: 'مولد النص التلقائي لعرض اسم المنتجات',
      category: 'تصنيف المنتج',
      price: '160 ر.س',
      imagePath: HomeBuilderAssets.product3,
      tag: 'الأفضل مبيعًا',
      rating: '4.3',
    ),
    _ProductItem(
      title: 'مولد النص التلقائي لعرض اسم المنتجات',
      category: 'تصنيف المنتج',
      price: '160 ر.س',
      imagePath: HomeBuilderAssets.product4,
      tag: 'جديد',
      rating: '4.3',
    ),
    _ProductItem(
      title: 'مولد النص التلقائي لعرض اسم المنتجات',
      category: 'تصنيف المنتج',
      price: '160 ر.س',
      imagePath: HomeBuilderAssets.product3,
      tag: 'الأفضل مبيعًا',
      rating: '4.3',
    ),
    _ProductItem(
      title: 'مولد النص التلقائي لعرض اسم المنتجات',
      category: 'تصنيف المنتج',
      price: '160 ر.س',
      imagePath: HomeBuilderAssets.product4,
      tag: 'جديد',
      rating: '4.3',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(title: title),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _products.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.60,
          ),
          itemBuilder: (context, index) {
            return _ProductCard(
              item: _products[index],
              product: homePreviewProduct(index),
            );
          },
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.item, required this.product});

  final _ProductItem item;
  final StoreProduct product;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: () => Navigator.of(
          context,
        ).pushNamed(AppRoutes.storeProduct, arguments: product),
        borderRadius: BorderRadius.circular(11),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: const Color(0xFFF3F3F3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  Container(
                    height: 150,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF6F6F6),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(11),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: item.tag == 'جديد' ? 32 : 7,
                        right: item.tag == 'جديد' ? 32 : 7,
                        top: item.tag == 'جديد' ? 34 : 12,
                        bottom: item.tag == 'جديد' ? 30 : 8,
                      ),
                      child: Image.asset(item.imagePath, fit: BoxFit.contain),
                    ),
                  ),
                  Positioned(
                    top: 11,
                    right: 11,
                    child: _PillBadge(
                      label: item.tag,
                      background: item.tag == 'جديد'
                          ? const Color(0xFF27CD81)
                          : const Color(0xFFA61E1E),
                      foreground: Colors.white,
                      radius: 8,
                      padding: EdgeInsets.symmetric(
                        horizontal: item.tag == 'جديد' ? 6 : 8,
                        vertical: 3,
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.title,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 1.58,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        InkWell(
                          onTap: () => _showCustomerReviewsBottomSheet(context),
                          borderRadius: BorderRadius.circular(48),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.warningBackground,
                              borderRadius: BorderRadius.circular(48),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  item.rating,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: const Color(0xFF313131),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.star_rounded,
                                  color: AppColors.accentOrange,
                                  size: 12,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        Flexible(
                          child: Text(
                            item.category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: const Color(0xFF727880),
                                  fontSize: 11,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.price,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.primary,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _showCustomerReviewsBottomSheet(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _CustomerReviewsSheet(),
  );
}

class _CustomerReviewsSheet extends StatelessWidget {
  const _CustomerReviewsSheet();

  static const _reviews = <_CustomerReview>[
    _CustomerReview(
      author: 'محمد خالد',
      date: '23 يناير 2022',
      rating: '5.0',
      comment:
          'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص مولد النص يمكنك أن تولد مثل هذا النص أو العديد من النصوص الأخرى.',
    ),
    _CustomerReview(
      author: 'علي طه',
      date: '23 يناير 2022',
      rating: '4.3',
      comment:
          'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص مولد النص يمكنك أن تولد مثل هذا النص أو العديد من النصوص الأخرى.',
    ),
    _CustomerReview(
      author: 'عمر ناصر',
      date: '23 يناير 2022',
      rating: '3.4',
      comment:
          'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص مولد النص يمكنك أن تولد مثل هذا النص أو العديد من النصوص الأخرى.',
    ),
    _CustomerReview(
      author: 'نجلاء أحمد',
      date: '23 يناير 2022',
      rating: '3.4',
      comment:
          'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص مولد النص يمكنك أن تولد مثل هذا النص أو العديد من النصوص الأخرى.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.72;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 32),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            constraints: BoxConstraints(maxHeight: maxHeight),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 60,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 10),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.placeholder,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'عرض الكل',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 16),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'تقييم العملاء ',
                              style: textTheme.bodyLarge?.copyWith(
                                color: AppColors.title,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            TextSpan(
                              text: '(22)',
                              style: textTheme.bodyLarge?.copyWith(
                                color: AppColors.textSoft,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    itemCount: _reviews.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      return _CustomerReviewCard(item: _reviews[index]);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CustomerReviewCard extends StatelessWidget {
  const _CustomerReviewCard({required this.item});

  final _CustomerReview item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 20, 15, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.warningBackground,
                  borderRadius: BorderRadius.circular(48),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.rating,
                      style: textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF313131),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Icon(
                      Icons.star_rounded,
                      color: AppColors.accentOrange,
                      size: 10,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.author,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.title,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.date,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.disabled,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 10),
                  const CircleAvatar(
                    radius: 20,
                    backgroundImage: AssetImage(
                      'assets/images/home/avatar.png',
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.comment,
            textAlign: TextAlign.right,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.title,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerReview {
  const _CustomerReview({
    required this.author,
    required this.date,
    required this.rating,
    required this.comment,
  });

  final String author;
  final String date;
  final String rating;
  final String comment;
}

class _BookingOfferSection extends StatelessWidget {
  const _BookingOfferSection();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.booking),
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF9A46D7), Color(0xFFC783F4)],
            begin: AlignmentDirectional.centerStart,
            end: AlignmentDirectional.centerEnd,
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أفضل عروض حجز مقدمه.',
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'عنوان فرعي للعرض',
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'عرض المزيد',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Image.asset(
              HomeBuilderAssets.offerBanner,
              width: 122,
              height: 36,
              fit: BoxFit.contain,
            ),
          ],
        ),
      ),
    );
  }
}

class _JobsSection extends StatelessWidget {
  const _JobsSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          title: 'وظائف شاغرة',
          onTap: () => Navigator.of(context).pushNamed(AppRoutes.jobs),
        ),
        const SizedBox(height: 14),
        Column(
          children: jobsListings
              .map(
                (job) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _JobCard(item: job),
                ),
              )
              .toList(growable: false),
        ),
      ],
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({required this.item});

  final JobListing item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(
        context,
      ).pushNamed(AppRoutes.jobDetails, arguments: item),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (item.helper != null) ...[
              Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: Color(0xFF1ED29C),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.helper!,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF1ED29C),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 20, color: Color(0xFFF8F8F8)),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF1D2035),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item.details}\n${item.workMode}\n${item.level}',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF7991A4),
                          fontSize: 8,
                          height: 1.75,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 72,
                  height: 72,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F6F6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: item.iconAsset != null
                      ? SvgPicture.asset(item.iconAsset!, width: 50, height: 50)
                      : Image.asset(
                          item.imagePath!,
                          width: 50,
                          height: 54,
                          fit: BoxFit.contain,
                        ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.start,
              spacing: 8,
              runSpacing: 8,
              children: [
                _JobMetaChip(
                  label: item.salary,
                  icon: Icons.verified_user_outlined,
                ),
                _JobMetaChip(
                  label: item.city,
                  icon: Icons.location_on_outlined,
                ),
                _JobMetaChip(
                  label: item.salonName,
                  icon: Icons.apartment_rounded,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _JobMetaChip extends StatelessWidget {
  const _JobMetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        border: Border.all(color: const Color(0xFFF8F8F8)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
              fontSize: 8,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 6),
          Icon(icon, color: AppColors.primary, size: 12),
        ],
      ),
    );
  }
}

class _VideosSection extends StatelessWidget {
  const _VideosSection();

  static final _videos = <_VideoItem>[
    _VideoItem(
      title: 'عنوان الفيديو المعروض هنا',
      views: '2 مليون مشاهدة',
      timeAgo: 'منذ يوم واحد',
      duration: '7:43:34',
      imagePath: 'assets/images/home/hero_card_4.png',
      entry: communityVideoEntries[0],
    ),
    _VideoItem(
      title: 'عنوان الفيديو المعروض هنا',
      views: '2 مليون مشاهدة',
      timeAgo: 'منذ يومين',
      duration: '5:45:28',
      imagePath: 'assets/images/home/hero_card_2.png',
      entry: communityVideoEntries[1],
    ),
    _VideoItem(
      title: 'عنوان الفيديو المعروض هنا',
      views: '2 مليون مشاهدة',
      timeAgo: 'منذ 4 أيام',
      duration: '8:37:52',
      imagePath: 'assets/images/home/hero_card_3.png',
      entry: communityVideoEntries[2],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeader(title: '👀 مكتبة فيديوهات الترند الان!'),
        const SizedBox(height: 14),
        Column(
          children: _videos
              .map(
                (video) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _VideoCard(item: video),
                ),
              )
              .toList(growable: false),
        ),
      ],
    );
  }
}

class _VideoCard extends StatelessWidget {
  const _VideoCard({required this.item});

  final _VideoItem item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pushNamed(
          AppRoutes.communityVideoDetails,
          arguments: CommunityVideoDetailsArgs(entry: item.entry),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                SizedBox(
                  width: 160,
                  height: 90,
                  child: Image.asset(item.imagePath, fit: BoxFit.cover),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.08),
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  bottom: 9,
                  child: _PillBadge(
                    label: item.duration,
                    background: Colors.black.withValues(alpha: 0.8),
                    foreground: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.title,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${item.views}  •  ${item.timeAgo}',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF616161),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CommunitySection extends StatelessWidget {
  const _CommunitySection();

  static const _posts = <_CommunityPost>[
    _CommunityPost(
      author: 'ياسين الامير',
      role: 'متابع',
      timeAgo: 'اليوم 10:23م',
      content:
          'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص من مولد النص العربى، حيث يمكنك أن تولد مثل هذا النص أو العديد من النصوص الأخرى إضافة إلى زيادة عدد الحروف.',
      likes: '34',
      comments: '4 تعليقات',
      avatarPath: HomeBuilderAssets.commentAvatar1,
      verified: false,
      imageCardPath: HomeBuilderAssets.communityPost,
    ),
    _CommunityPost(
      author: 'ياسين الامير',
      role: 'صانعة محتوى',
      timeAgo: 'اليوم 10:23م',
      content:
          'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص من مولد النص العربى، حيث يمكنك أن تولد مثل هذا النص أو العديد من النصوص الأخرى إضافة إلى زيادة عدد الحروف.\n\n#هاشتاج\n#هاشتاج عن حدث معين',
      likes: '0',
      comments: '0 تعليقات',
      avatarPath: HomeBuilderAssets.commentAvatar2,
      verified: true,
    ),
    _CommunityPost(
      author: 'ياسين الامير',
      role: 'متابع',
      timeAgo: 'منذ 3 دقائق',
      content: 'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة',
      likes: '0',
      comments: 'أضف رد',
      avatarPath: HomeBuilderAssets.commentAvatar2,
      verified: false,
      compact: true,
    ),
    _CommunityPost(
      author: 'ياسين الامير',
      role: 'متابع',
      timeAgo: 'منذ 3 دقائق',
      content:
          'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص من مولد النص العربى، حيث يمكنك أن تولد مثل هذا النص',
      likes: '0',
      comments: 'أضف رد',
      avatarPath: HomeBuilderAssets.commentAvatar3,
      verified: false,
      compact: true,
    ),
    _CommunityPost(
      author: 'ياسين الامير',
      role: 'متابع',
      timeAgo: 'منذ 3 دقائق',
      content:
          'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص من مولد النص العربى، حيث يمكنك أن تولد مثل هذا النص',
      likes: '0',
      comments: 'أضف رد',
      avatarPath: HomeBuilderAssets.commentAvatar4,
      verified: false,
      compact: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          title: '🔥 المحتوي الأشهر فى المجتمع',
          onTap: () => Navigator.of(context).pushNamed(AppRoutes.community),
        ),
        const SizedBox(height: 14),
        Column(
          children: _posts
              .map((post) {
                final index = _posts.indexOf(post);
                final mappedPost =
                    communityFeedPosts[index % communityFeedPosts.length];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.communityPostDetails,
                      arguments: CommunityPostDetailsArgs(post: mappedPost),
                    ),
                    borderRadius: BorderRadius.circular(16),
                    child: _CommunityPostCard(item: post),
                  ),
                );
              })
              .toList(growable: false),
        ),
      ],
    );
  }
}

class _CommunityPostCard extends StatelessWidget {
  const _CommunityPostCard({required this.item});

  final _CommunityPost item;

  @override
  Widget build(BuildContext context) {
    if (item.imageCardPath != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(item.imageCardPath!, fit: BoxFit.cover),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF3F3F3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: item.compact ? 15 : 18,
                backgroundImage: AssetImage(item.avatarPath),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            item.author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.title,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                        if (item.verified)
                          const Padding(
                            padding: EdgeInsetsDirectional.only(start: 4),
                            child: Icon(
                              Icons.verified_rounded,
                              color: AppColors.primary,
                              size: 14,
                            ),
                          ),
                        const SizedBox(width: 8),
                        _PillBadge(
                          label: item.role,
                          background: item.verified
                              ? AppColors.primarySurface
                              : Colors.white,
                          foreground: item.verified
                              ? AppColors.primary
                              : AppColors.textSoft,
                          borderColor: item.verified
                              ? null
                              : AppColors.textSoft.withValues(alpha: 0.4),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.timeAgo,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSoft,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SvgPicture.asset(HomeBuilderSvgs.menuDots, width: 24, height: 24),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.content,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: item.compact ? AppColors.title : const Color(0xFF323F49),
              fontSize: item.compact ? 10 : 12,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 12),
          if (!item.compact) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const _ReactionChip(label: '60 🔎'),
                const SizedBox(width: 8),
                const _ReactionChip(label: '11 👀'),
                const SizedBox(width: 8),
                _ReactionChip(label: '${item.likes} ❤️'),
                const SizedBox(width: 8),
                const _ReactionChip(label: '22 😍'),
              ],
            ),
            const SizedBox(height: 12),
            Divider(color: AppColors.cardBackground, height: 1),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              _ActionLink(
                icon: Icons.favorite_border_rounded,
                label: item.compact ? 'اعجبني' : item.likes,
              ),
              const SizedBox(width: 18),
              _ActionLink(
                icon: item.compact ? Icons.mode_comment_outlined : null,
                svgAsset: item.compact ? null : HomeBuilderSvgs.messageLines,
                label: item.compact ? 'أضف رد' : item.comments,
              ),
              const Spacer(),
              if (item.compact)
                Text(
                  item.timeAgo,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSoft,
                    fontSize: 10,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReactionChip extends StatelessWidget {
  const _ReactionChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.textMuted,
          fontSize: 11,
        ),
      ),
    );
  }
}

class _ActionLink extends StatelessWidget {
  const _ActionLink({required this.label, this.icon, this.svgAsset});

  final IconData? icon;
  final String? svgAsset;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (svgAsset != null)
          SvgPicture.asset(svgAsset!, width: 20, height: 20)
        else if (icon != null)
          Icon(icon, color: AppColors.textMuted, size: 18),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PillBadge extends StatelessWidget {
  const _PillBadge({
    required this.label,
    required this.background,
    required this.foreground,
    this.borderColor,
    this.radius = 999,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  });

  final String label;
  final Color background;
  final Color foreground;
  final Color? borderColor;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
        border: borderColor == null ? null : Border.all(color: borderColor!),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: foreground,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.onTap});

  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.title,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(
              'عرض المزيد',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HomeBottomNavigation extends StatelessWidget {
  const _HomeBottomNavigation();

  @override
  Widget build(BuildContext context) {
    return const CommunityBottomNavigation(currentTab: CommunityNavTab.home);
  }
}

class _GuestJoinSheet extends StatelessWidget {
  const _GuestJoinSheet({super.key, required this.onJoinPressed});

  final VoidCallback onJoinPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 102),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0x14012276),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'هدية',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Image.asset(
                    'assets/images/home/gift_badge.png',
                    width: 50,
                    height: 54,
                  ),
                  const SizedBox(height: 8),
                  const Text('😄', style: TextStyle(fontSize: 28)),
                  const SizedBox(height: 8),
                  Text(
                    'انضمي ويانا',
                    style: Theme.of(
                      context,
                    ).textTheme.headlineMedium?.copyWith(fontSize: 28),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'تسجيلك بخطوات بسيطة وآمنة، يضمن لك تجربة متكاملة للاستمتاع بخدمات التطبيق.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textMuted,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: onJoinPressed,
                      child: const Text('الانضمام الآن'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickLoginSheet extends StatelessWidget {
  const _QuickLoginSheet({super.key, required this.onUsePressed});

  final VoidCallback onUsePressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 102),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0x14012276),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(
                      color: AppColors.primarySurface,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.face_rounded,
                      color: AppColors.primary,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'استخدم Face ID لتسجيل الدخول\nبشكل أسرع',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFF353A62),
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: onUsePressed,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.primarySurface,
                        side: BorderSide.none,
                        minimumSize: const Size.fromHeight(60),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'استخدام مفتاح المرور لتسجيل الدخول',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountReadySheet extends StatelessWidget {
  const _AccountReadySheet({
    super.key,
    required this.onClosePressed,
    required this.onStartPressed,
  });

  final VoidCallback onClosePressed;
  final VoidCallback onStartPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 102),
          child: SizedBox(
            width: MediaQuery.sizeOf(context).width,
            child: Material(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 60,
                        height: 6,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Spacer(),
                        Text(
                          'هدية',
                          textAlign: TextAlign.right,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: AppColors.title,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const Spacer(),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: onClosePressed,
                            borderRadius: BorderRadius.circular(16),
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(
                                Icons.close_rounded,
                                color: AppColors.placeholder,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Container(
                        width: 167,
                        height: 167,
                        decoration: const BoxDecoration(
                          color: AppColors.warningBackground,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Text('🤩', style: TextStyle(fontSize: 96)),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'حسابك جاهز!',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: const Color(0xFF353A62),
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'الآن يمكنك الاستمتاع بخدمات سومي المميزة',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 28),
                    FilledButton(
                      onPressed: onStartPressed,
                      child: const Text('يلا نبدأ الآن'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BiometricPermissionSheet extends StatelessWidget {
  const _BiometricPermissionSheet({
    super.key,
    required this.onAllowPressed,
    required this.onRejectPressed,
  });

  final VoidCallback onAllowPressed;
  final VoidCallback onRejectPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 102),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 6,
                    decoration: BoxDecoration(
                      color: const Color(0x14012276),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: 124,
                    height: 124,
                    decoration: const BoxDecoration(
                      color: AppColors.primarySurface,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.fingerprint_rounded,
                      size: 68,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      'السماح لهذا التطبيق بتسجيل الدخول باستخدام القياسات الحيوية',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: const Color(0xFF353A62),
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        height: 1.75,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 60,
                          child: FilledButton(
                            onPressed: onAllowPressed,
                            style: FilledButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'السماح',
                              style: TextStyle(
                                color: Color(0xFFFCFCFC),
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: SizedBox(
                          height: 60,
                          child: OutlinedButton(
                            onPressed: onRejectPressed,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFEAEAEA)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'رفض',
                              style: TextStyle(
                                color: Color(0xFFB0B0B0),
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SystemPermissionDialog extends StatelessWidget {
  const _SystemPermissionDialog({
    super.key,
    required this.title,
    required this.message,
    required this.onAllowPressed,
    required this.onRejectPressed,
    this.buttonRowHeight = 52,
  });

  final String title;
  final String message;
  final VoidCallback onAllowPressed;
  final VoidCallback onRejectPressed;
  final double buttonRowHeight;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 296,
        child: Material(
          color: Colors.white.withValues(alpha: 0.98),
          borderRadius: BorderRadius.circular(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: const Color(0xFF1C293E),
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        height: 1.22,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF1C293E),
                        fontSize: 14,
                        height: 1.28,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE3E5ED)),
              SizedBox(
                height: buttonRowHeight,
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: onRejectPressed,
                        borderRadius: const BorderRadius.only(
                          bottomRight: Radius.circular(16),
                        ),
                        child: Center(
                          child: Text(
                            'لا تسمح',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: AppColors.disabled,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ),
                    ),
                    const VerticalDivider(
                      width: 1,
                      thickness: 1,
                      color: Color(0xFFE3E5ED),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: onAllowPressed,
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(16),
                        ),
                        child: Center(
                          child: Text(
                            'السماح',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: AppColors.primary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FaceIdDialog extends StatelessWidget {
  const _FaceIdDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.face_rounded, size: 56, color: AppColors.title),
              const SizedBox(height: 14),
              Text(
                'Face ID',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.black,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoryItem {
  const _StoryItem({required this.imagePath, required this.viewsLabel});

  final String imagePath;
  final String viewsLabel;
}

class _ServiceItem {
  const _ServiceItem({
    required this.title,
    this.iconAsset,
    this.imagePath,
    this.routeName,
  });

  final String title;
  final String? iconAsset;
  final String? imagePath;
  final String? routeName;
}

class _ProductItem {
  const _ProductItem({
    required this.title,
    required this.category,
    required this.price,
    required this.imagePath,
    required this.tag,
    required this.rating,
  });

  final String title;
  final String category;
  final String price;
  final String imagePath;
  final String tag;
  final String rating;
}

class _VideoItem {
  const _VideoItem({
    required this.title,
    required this.views,
    required this.timeAgo,
    required this.duration,
    required this.imagePath,
    required this.entry,
  });

  final String title;
  final String views;
  final String timeAgo;
  final String duration;
  final String imagePath;
  final CommunityVideoEntry entry;
}

class _CommunityPost {
  const _CommunityPost({
    required this.author,
    required this.role,
    required this.timeAgo,
    required this.content,
    required this.likes,
    required this.comments,
    required this.avatarPath,
    required this.verified,
    this.compact = false,
    this.imageCardPath,
  });

  final String author;
  final String role;
  final String timeAgo;
  final String content;
  final String likes;
  final String comments;
  final String avatarPath;
  final bool verified;
  final bool compact;
  final String? imageCardPath;
}
