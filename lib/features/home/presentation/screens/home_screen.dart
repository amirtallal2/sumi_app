import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';

enum HomeScreenVariant {
  base,
  guest,
  quickLogin,
  accountReady,
  biometricPermission,
  faceId,
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.variant = HomeScreenVariant.base});

  final HomeScreenVariant variant;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _faceIdTimer;

  bool get _isGuest => widget.variant == HomeScreenVariant.guest;
  bool get _hasOverlay => widget.variant != HomeScreenVariant.base;

  @override
  void initState() {
    super.initState();
    if (widget.variant == HomeScreenVariant.faceId) {
      _faceIdTimer = Timer(const Duration(milliseconds: 1600), () {
        if (!mounted) {
          return;
        }

        Navigator.of(context).pushReplacementNamed(AppRoutes.home);
      });
    }
  }

  @override
  void dispose() {
    _faceIdTimer?.cancel();
    super.dispose();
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
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 632,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.primary, Colors.white],
                    stops: [-0.03, 0.50],
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _HomeHeader(isGuest: _isGuest),
                    const SizedBox(height: 22),
                    _HeroCarousel(isGuest: _isGuest),
                    const SizedBox(height: 16),
                    if (!_isGuest) ...[
                      const _PromoCardsRow(),
                      const SizedBox(height: 16),
                    ],
                    const _ServicesSection(),
                    const SizedBox(height: 24),
                    _ProductsSection(
                      title: _isGuest ? '🛒 تسوقي' : 'منتجات مميزة',
                    ),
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
              Positioned.fill(child: ColoredBox(color: AppColors.overlayScrim)),
            if (widget.variant == HomeScreenVariant.guest)
              _GuestJoinSheet(
                onJoinPressed: () {
                  Navigator.of(context).pushReplacementNamed(AppRoutes.signIn);
                },
              ),
            if (widget.variant == HomeScreenVariant.quickLogin)
              _QuickLoginSheet(
                onUsePressed: () {
                  Navigator.of(
                    context,
                  ).pushReplacementNamed(AppRoutes.homeBiometric);
                },
              ),
            if (widget.variant == HomeScreenVariant.accountReady)
              _AccountReadySheet(
                onClosePressed: () {
                  Navigator.of(context).pushReplacementNamed(AppRoutes.home);
                },
                onStartPressed: () {
                  Navigator.of(
                    context,
                  ).pushReplacementNamed(AppRoutes.homeBiometric);
                },
              ),
            if (widget.variant == HomeScreenVariant.biometricPermission)
              _BiometricPermissionSheet(
                onAllowPressed: () {
                  Navigator.of(
                    context,
                  ).pushReplacementNamed(AppRoutes.homeFaceId);
                },
                onRejectPressed: () {
                  Navigator.of(context).pushReplacementNamed(AppRoutes.home);
                },
              ),
            if (widget.variant == HomeScreenVariant.faceId)
              const _FaceIdDialog(),
          ],
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.isGuest});

  final bool isGuest;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _HeaderActions(),
          const Spacer(),
          if (isGuest) const _GuestIdentity() else const _UserIdentity(),
        ],
      ),
    );
  }
}

class _HeaderActions extends StatelessWidget {
  const _HeaderActions();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        _CircleHeaderButton(
          icon: Icons.notifications_none_rounded,
          badge: '99',
        ),
        SizedBox(width: 12),
        _CircleHeaderButton(icon: Icons.search_rounded),
      ],
    );
  }
}

class _CircleHeaderButton extends StatelessWidget {
  const _CircleHeaderButton({required this.icon, this.badge});

  final IconData icon;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 42,
      height: 42,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
          ),
          if (badge != null)
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accentRed,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'شمس الأميره',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'جمالكِ يبدأ هنا!',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFFFAF6FE),
                fontSize: 10,
              ),
            ),
          ],
        ),
        const SizedBox(width: 8),
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white),
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/images/home/avatar.png',
              fit: BoxFit.cover,
            ),
          ),
        ),
      ],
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
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'الأناقة فى إنتظارك',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.person_add_alt_1_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ],
            ),
            Text(
              'يرجي تسجيل الدخول لحجز الخدمات',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF5C277C),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroCarousel extends StatelessWidget {
  const _HeroCarousel({required this.isGuest});

  final bool isGuest;

  @override
  Widget build(BuildContext context) {
    final items = <_HeroCardData>[
      _HeroCardData(
        label: '3.7 ألف مشاهدة',
        gradient: const [Color(0xFFCF9BFF), AppColors.primaryDark],
        icon: isGuest
            ? Icons.auto_awesome_rounded
            : Icons.local_fire_department,
      ),
      const _HeroCardData(
        label: '3.7 ألف مشاهدة',
        assetPath: 'assets/images/home/hero_card_2.png',
      ),
      const _HeroCardData(
        label: '3.7 ألف مشاهدة',
        assetPath: 'assets/images/home/hero_card_3.png',
      ),
      const _HeroCardData(
        label: '3.7 ألف مشاهدة',
        assetPath: 'assets/images/home/hero_card_4.png',
      ),
    ];

    return SizedBox(
      height: 168,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: items.length,
          separatorBuilder: (_, index) => const SizedBox(width: 12),
          itemBuilder: (context, index) => _HeroCard(data: items[index]),
        ),
      ),
    );
  }
}

class _HeroCardData {
  const _HeroCardData({
    required this.label,
    this.assetPath,
    this.gradient,
    this.icon,
  });

  final String label;
  final String? assetPath;
  final List<Color>? gradient;
  final IconData? icon;
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.data});

  final _HeroCardData data;

  @override
  Widget build(BuildContext context) {
    final background = data.assetPath != null
        ? ClipRRect(
            borderRadius: BorderRadius.circular(21),
            child: Image.asset(
              data.assetPath!,
              width: 118,
              height: 168,
              fit: BoxFit.cover,
            ),
          )
        : DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(21),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: data.gradient!,
              ),
            ),
            child: Center(
              child: Icon(data.icon, color: Colors.white, size: 34),
            ),
          );

    return SizedBox(
      width: 118,
      height: 168,
      child: Stack(
        children: [
          Positioned.fill(child: background),
          Positioned(
            left: 20,
            right: 20,
            bottom: 10,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    data.label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontSize: 8,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.play_circle_outline_rounded,
                    color: Colors.white,
                    size: 12,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PromoCardsRow extends StatelessWidget {
  const _PromoCardsRow();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        children: const [
          Expanded(
            child: _PromoCard(
              title: 'العروض المميزة',
              subtitle: 'افضل العروض لدينا.',
              icon: Icons.local_offer_rounded,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: _PromoCard(
              title: 'بطاقات سومي',
              subtitle: 'أدارة بطاقات سومي.',
              icon: Icons.credit_card_rounded,
            ),
          ),
        ],
      ),
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 95,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: AppColors.lightPurpleBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.primaryDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  subtitle,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.primaryLight,
                    fontSize: 10,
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

class _ServicesSection extends StatelessWidget {
  const _ServicesSection();

  static const List<_ServiceItemData> _items = [
    _ServiceItemData('منسقي المناسبات', Icons.celebration_outlined),
    _ServiceItemData('الميكب أرتست', Icons.brush_outlined),
    _ServiceItemData('مراكز التجميل', Icons.spa_outlined),
    _ServiceItemData('صالونات التجميل', Icons.content_cut_rounded),
    _ServiceItemData('الميكب أرتست', Icons.palette_outlined),
    _ServiceItemData('مراكز التجميل', Icons.favorite_border_rounded),
    _ServiceItemData('مصوري الزفاف', Icons.camera_alt_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeader(title: '🎀 خدمات مقترحة ليكي', showMore: false),
        const SizedBox(height: 14),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            spacing: 22,
            runSpacing: 14,
            alignment: WrapAlignment.start,
            children: _items
                .map((item) => _ServiceItem(data: item))
                .toList(growable: false),
          ),
        ),
      ],
    );
  }
}

class _ServiceItemData {
  const _ServiceItemData(this.label, this.icon);

  final String label;
  final IconData icon;
}

class _ServiceItem extends StatelessWidget {
  const _ServiceItem({required this.data});

  final _ServiceItemData data;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 74,
      child: Column(
        children: [
          Container(
            width: 74,
            height: 75,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(data.icon, color: AppColors.primary, size: 30),
          ),
          const SizedBox(height: 8),
          Text(
            data.label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF353A62),
              fontSize: 11,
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

  @override
  Widget build(BuildContext context) {
    final items = <_ProductCardData>[
      const _ProductCardData(
        title: 'مولد النص التلقائي لعرض اسم المنتجات',
        subtitle: 'تصنيف المنتج',
        assetPath: 'assets/images/home/product_1.png',
      ),
      const _ProductCardData(
        title: 'مولد النص التلقائي لعرض اسم المنتجات',
        subtitle: 'تصنيف المنتج',
        assetPath: 'assets/images/home/product_2.png',
        rating: '4.3',
        price: '160 ر.س',
      ),
      const _ProductCardData(
        title: 'مولد النص التلقائي لعرض اسم المنتجات',
        subtitle: 'تصنيف المنتج',
        rating: '4.3',
        price: '160 ر.س',
        badge: 'الأفضل مبيعًا',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(title: title),
        const SizedBox(height: 14),
        SizedBox(
          height: 250,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, index) => const SizedBox(width: 11),
              itemBuilder: (context, index) => _ProductCard(data: items[index]),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProductCardData {
  const _ProductCardData({
    required this.title,
    required this.subtitle,
    this.assetPath,
    this.rating,
    this.price,
    this.badge,
  });

  final String title;
  final String subtitle;
  final String? assetPath;
  final String? rating;
  final String? price;
  final String? badge;
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.data});

  final _ProductCardData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 171,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFF6F6F6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
            child: Container(
              height: 150,
              color: AppColors.cardBackground,
              child: data.assetPath != null
                  ? Image.asset(data.assetPath!, fit: BoxFit.cover)
                  : const Icon(
                      Icons.shopping_bag_outlined,
                      size: 48,
                      color: AppColors.textSoft,
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  data.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF353A62),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  data.subtitle,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF727880),
                    fontSize: 11,
                  ),
                ),
                if (data.rating != null || data.price != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (data.price != null) ...[
                        Text(
                          data.price!,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: AppColors.title,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      if (data.rating != null)
                        Container(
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
                                data.rating!,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: const Color(0xFF313131),
                                      fontSize: 10,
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
                    ],
                  ),
                ],
                if (data.badge != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      data.badge!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.primaryDark,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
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
        const _SectionHeader(title: '📢 الوظائف المتاحة!'),
        const SizedBox(height: 14),
        ...List.generate(
          3,
          (index) => Padding(
            padding: EdgeInsets.only(bottom: index == 2 ? 0 : 12),
            child: const _JobCard(),
          ),
        ),
      ],
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.cardBackground)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'مطلوب UI/UX Designer',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.title,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.end,
                  children: const [
                    _JobChip(label: 'الراتب الأساسي : قابل للتفاوض'),
                    _JobChip(label: 'شركة الامانة لتصميم'),
                    _JobChip(label: 'الرياض'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.splashBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.design_services_outlined,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _JobChip extends StatelessWidget {
  const _JobChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.cardBackground),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: AppColors.primary, fontSize: 8),
      ),
    );
  }
}

class _VideosSection extends StatelessWidget {
  const _VideosSection();

  @override
  Widget build(BuildContext context) {
    final items = <_VideoCardData>[
      const _VideoCardData(
        'عنوان الفيديو المعروض هنا',
        '2 مليون المشاهدات • منذ يوم واحد',
        '7:43:34',
      ),
      const _VideoCardData(
        'عنوان الفيديو المعروض هنا',
        '2 مليون المشاهدات • منذ يومين',
        '5:45:28',
      ),
      const _VideoCardData(
        'عنوان الفيديو المعروض هنا',
        '2 مليون المشاهدات • منذ 4 أيام',
        '8:37:52',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeader(title: '👀 مكتبة فيديوهات الترند الان!'),
        const SizedBox(height: 14),
        SizedBox(
          height: 210,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) => _VideoCard(data: items[index]),
            ),
          ),
        ),
      ],
    );
  }
}

class _VideoCardData {
  const _VideoCardData(this.title, this.subtitle, this.duration);

  final String title;
  final String subtitle;
  final String duration;
}

class _VideoCard extends StatelessWidget {
  const _VideoCard({required this.data});

  final _VideoCardData data;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 236,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 136,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF7E4AA3), Color(0xFF29183B)],
              ),
            ),
            child: Stack(
              children: [
                const Center(
                  child: Icon(
                    Icons.play_circle_fill_rounded,
                    size: 52,
                    color: Colors.white,
                  ),
                ),
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      data.duration,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            data.title,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.title,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            data.subtitle,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _CommunitySection extends StatelessWidget {
  const _CommunitySection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeader(title: '🔥 المحتوي الأشهر فى المجتمع'),
        const SizedBox(height: 14),
        const _CommunityPost(
          author: 'ياسين الامير',
          body:
              'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد '
              'هذا النص من مولد النص العربى، حيث يمكنك أن تولد مثل هذا النص أو '
              'العديد من النصوص الأخرى إضافة إلى زيادة عدد الحروف',
          metrics: '60 🔎   11 👀   34 ❤️   22 😍   4 تعليقات',
        ),
        const SizedBox(height: 12),
        const _CommunityPost(
          author: 'ياسين الامير',
          body:
              'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد '
              'هذا النص من مولد النص العربى، حيث يمكنك أن تولد مثل هذا النص',
          metrics: '0 اعجبني   منذ 3 دقائق   أضف رد',
          tagLine: '#هاشتاج   #هاشتاج عن حدث معين',
        ),
      ],
    );
  }
}

class _CommunityPost extends StatelessWidget {
  const _CommunityPost({
    required this.author,
    required this.body,
    required this.metrics,
    this.tagLine,
  });

  final String author;
  final String body;
  final String metrics;
  final String? tagLine;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF3F3F3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      author,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.title,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'اليوم 10:23م',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primarySurface,
                child: Icon(Icons.person_rounded, color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            body,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.title,
              fontSize: 12,
            ),
          ),
          if (tagLine != null) ...[
            const SizedBox(height: 10),
            Text(
              tagLine!,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
                fontSize: 11,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            metrics,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.showMore = true});

  final String title;
  final bool showMore;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        children: [
          if (showMore)
            Text(
              'عرض المزيد',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
                fontSize: 12,
              ),
            ),
          if (showMore) const Spacer(),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: const Color(0xFF2B2F4E),
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeBottomNavigation extends StatelessWidget {
  const _HomeBottomNavigation();

  @override
  Widget build(BuildContext context) {
    const items = <(String, IconData, bool)>[
      ('المجتمع', Icons.groups_rounded, false),
      ('الفيديو', Icons.smart_display_rounded, false),
      ('المتجر', Icons.storefront_rounded, false),
      ('الخدمات', Icons.spa_rounded, false),
      ('الرئيسية', Icons.home_rounded, true),
    ];

    return SafeArea(
      top: false,
      child: Container(
        height: 78,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFF0F0F0))),
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: items
                .map((item) {
                  final isActive = item.$3;
                  final color = isActive
                      ? AppColors.primary
                      : AppColors.textSoft;
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(item.$2, color: color, size: 22),
                        const SizedBox(height: 4),
                        Text(
                          item.$1,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: color,
                                fontSize: 11,
                                fontWeight: isActive
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                        ),
                      ],
                    ),
                  );
                })
                .toList(growable: false),
          ),
        ),
      ),
    );
  }
}

class _GuestJoinSheet extends StatelessWidget {
  const _GuestJoinSheet({required this.onJoinPressed});

  final VoidCallback onJoinPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 94),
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
                    'تسجيلك بخطوات بسيطة وآمنة ، يضمنلك تجربة متكاملة '
                    'للإستمتاع بخدمات التطبيق',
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
                      child: const Text('الانضمام الان'),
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
  const _QuickLoginSheet({required this.onUsePressed});

  final VoidCallback onUsePressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 94),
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
                    'استخدم Face ID لتسجيل الدخول\nبشكل اسرع',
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
          padding: const EdgeInsets.only(bottom: 94),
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
                      'حسابك جاهز !',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: const Color(0xFF353A62),
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'الان يمكنك الاستمتاع بخدمات سومي المميزه',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 28),
                    FilledButton(
                      onPressed: onStartPressed,
                      child: const Text('يلا نبدأ الان'),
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
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 94),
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
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 180,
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
                        const SizedBox(width: 22),
                        SizedBox(
                          width: 180,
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
                      ],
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

class _FaceIdDialog extends StatelessWidget {
  const _FaceIdDialog();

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
