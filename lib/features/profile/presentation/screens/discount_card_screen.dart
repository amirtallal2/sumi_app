import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/profile_data.dart';

abstract final class _DiscountFigmaAssets {
  static const freeCard = 'assets/images/profile/discount_card_figma_free.png';
  static const familyLogo =
      'assets/images/profile/discount_card_figma_family.png';
  static const familyCardBackground =
      'assets/svg/profile/discount_card_family_background.svg';
  static const goldCardBackground =
      'assets/svg/profile/discount_card_gold_background.svg';
  static const close = 'assets/svg/profile/discount1_close.svg';
  static const star =
      'assets/svg/profile/discount1_huge_icon_interface_solid_star.svg';
}

class DiscountCardScreen extends StatefulWidget {
  const DiscountCardScreen({
    super.key,
    this.initialCode,
    this.highlightHistory = false,
  });

  final String? initialCode;
  final bool highlightHistory;

  @override
  State<DiscountCardScreen> createState() => _DiscountCardScreenState();
}

class _DiscountCardScreenState extends State<DiscountCardScreen> {
  late final PageController _pageController;
  late int _selectedIndex;

  static final List<_DiscountFigmaCardData> _cards = [
    _DiscountFigmaCardData(
      title: 'البطاقة الذهبية',
      subtitle: 'خصومات حصرية لحامل الكارت فقط',
      priceLabel: 'مجاني',
      headerColor: const Color(0xFFD17401),
      offer: discountCardOffers[0],
      type: _DiscountCardType.free,
    ),
    _DiscountFigmaCardData(
      title: 'البطاقة الذهبية',
      subtitle: 'يمكنك استخدام البطاقه داخل الفروع',
      priceLabel: '200 ريال',
      headerColor: const Color(0xFFD17401),
      offer: discountCardOffers[2],
      type: _DiscountCardType.gold,
    ),
    _DiscountFigmaCardData(
      title: 'بطاقة العائلة',
      subtitle: 'يمكنك استخدام البطاقه داخل الفروع',
      priceLabel: '200 ريال',
      headerColor: const Color(0xFF15936E),
      offer: discountCardOffers[1],
      type: _DiscountCardType.family,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = _cards.indexWhere(
      (card) => card.offer.code == widget.initialCode,
    );
    if (_selectedIndex < 0) {
      _selectedIndex = 0;
    }
    _pageController = PageController(initialPage: _selectedIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentCard = _cards[_selectedIndex];

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: _DiscountBottomBar(
        onPressed: () => _requestCard(currentCard),
      ),
      body: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            height: 450,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [currentCard.headerColor, Colors.white],
                stops: const [0, 0.52],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  child: _DiscountHeader(
                    onClose: () => Navigator.of(context).maybePop(),
                    onAddCard: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.discountCardActivation),
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  height: 209,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _cards.length,
                    onPageChanged: (index) =>
                        setState(() => _selectedIndex = index),
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: _DiscountCardPreview(card: _cards[index]),
                      );
                    },
                  ),
                ),
                SizedBox(
                  height: 73,
                  child: Stack(
                    children: [
                      Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 15),
                          child: _DiscountPageDots(
                            selectedIndex: _selectedIndex,
                            count: _cards.length,
                            onTap: _selectDot,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 24,
                        top: 25,
                        child: _DiscountPricePill(
                          label: currentCard.priceLabel,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 24),
                        child: Text(
                          'مميزات البطاقة',
                          textAlign: TextAlign.right,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: const Color(0xFF2B2F4E),
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const _DiscountFeatureList(),
                      if (widget.highlightHistory) ...[
                        const SizedBox(height: 18),
                        _DiscountActiveCoupon(offer: currentCard.offer),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _selectDot(int index) {
    final targetIndex = index.clamp(0, _cards.length - 1);
    _pageController.animateToPage(
      targetIndex,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
    setState(() => _selectedIndex = targetIndex);
  }

  void _requestCard(_DiscountFigmaCardData card) {
    Navigator.of(context).pushNamed(
      AppRoutes.discountCardRequest,
      arguments: DiscountCardRequestArgs(
        offerCode: card.offer.code,
        cardTitle: card.title,
        priceLabel: card.priceLabel,
      ),
    );
  }
}

class _DiscountHeader extends StatelessWidget {
  const _DiscountHeader({required this.onClose, required this.onAddCard});

  final VoidCallback onClose;
  final VoidCallback onAddCard;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _DiscountHeaderButton(
          onTap: onClose,
          child: SvgPicture.asset(
            _DiscountFigmaAssets.close,
            width: 24,
            height: 24,
          ),
        ),
        const Spacer(),
        InkWell(
          onTap: onAddCard,
          borderRadius: BorderRadius.circular(60),
          child: Container(
            width: 153,
            height: 55,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.26),
              borderRadius: BorderRadius.circular(60),
            ),
            child: Text(
              'أضافة بطاقة',
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                height: 1.39,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DiscountHeaderButton extends StatelessWidget {
  const _DiscountHeaderButton({required this.child, required this.onTap});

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
          color: Colors.white.withValues(alpha: 0.24),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

class _DiscountCardPreview extends StatelessWidget {
  const _DiscountCardPreview({required this.card});

  final _DiscountFigmaCardData card;

  @override
  Widget build(BuildContext context) {
    return switch (card.type) {
      _DiscountCardType.free => Image.asset(
        _DiscountFigmaAssets.freeCard,
        width: double.infinity,
        height: 209,
        fit: BoxFit.fill,
      ),
      _DiscountCardType.family => Stack(
        children: [
          Positioned.fill(
            child: SvgPicture.asset(
              _DiscountFigmaAssets.familyCardBackground,
              fit: BoxFit.fill,
            ),
          ),
          _DiscountCardTextOverlay(card: card),
        ],
      ),
      _DiscountCardType.gold => Stack(
        children: [
          Positioned.fill(
            child: SvgPicture.asset(
              _DiscountFigmaAssets.goldCardBackground,
              fit: BoxFit.fill,
            ),
          ),
          _DiscountCardTextOverlay(card: card),
        ],
      ),
    };
  }
}

class _DiscountCardTextOverlay extends StatelessWidget {
  const _DiscountCardTextOverlay({required this.card});

  final _DiscountFigmaCardData card;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 30,
      top: 33,
      bottom: 24,
      child: SizedBox(
        width: 205,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              card.title,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.primarySurface,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                height: 1.18,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              card.subtitle,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.border,
                fontSize: 10,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
            const Spacer(),
            Image.asset(
              _DiscountFigmaAssets.familyLogo,
              width: 55,
              height: 51,
              fit: BoxFit.contain,
            ),
          ],
        ),
      ),
    );
  }
}

class _DiscountPageDots extends StatelessWidget {
  const _DiscountPageDots({
    required this.selectedIndex,
    required this.count,
    required this.onTap,
  });

  final int selectedIndex;
  final int count;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (index) {
        final isSelected = index == selectedIndex;
        return GestureDetector(
          onTap: () => onTap(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: isSelected ? 20 : 5,
            height: 5,
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFB6C3CD) : AppColors.border,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }),
    );
  }
}

class _DiscountPricePill extends StatelessWidget {
  const _DiscountPricePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 93,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(49),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.visible,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.primary,
          fontSize: 16,
          fontWeight: FontWeight.w700,
          height: 1.1,
        ),
      ),
    );
  }
}

class _DiscountFeatureList extends StatelessWidget {
  const _DiscountFeatureList();

  static const _features = [
    'خصومات حصرية لحامل الكارت فقط',
    'يدعم الكارت جميع مقدمي الخدمات داخل',
    'سهل الاستخدام ويدعم كافة طرق الدفع المختلفه',
    'عروض حصرية لمده محدده داخل التطبيق',
    'الاستفادة من نقاط الولاء فى الخصومات',
    'مناسب لحامل الكارت فقط',
    'إشعارات مهمة لمالكي البطاقات',
    'يمكن استخدام البطاقة للشراء عبر الإنترنت',
    'تخفيضات حصرية على المشتريات القادمة',
    'مزايا إضافية لمستخدمي البطاقة',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _features
          .map(
            (feature) => Padding(
              padding: const EdgeInsets.only(bottom: 17),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    _DiscountFigmaAssets.star,
                    width: 24,
                    height: 24,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      feature,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF161D2D),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        height: 1.39,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(growable: false),
    );
  }
}

class _DiscountActiveCoupon extends StatelessWidget {
  const _DiscountActiveCoupon({required this.offer});

  final DiscountCardOffer offer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.local_offer_rounded,
            color: AppColors.primary,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'الكود المفعل: ${offer.code}',
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DiscountBottomBar extends StatelessWidget {
  const _DiscountBottomBar({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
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
          height: 60,
          width: double.infinity,
          child: FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                height: 1.39,
              ),
            ),
            child: const Text('طلب البطاقة'),
          ),
        ),
      ),
    );
  }
}

enum _DiscountCardType { free, family, gold }

class _DiscountFigmaCardData {
  const _DiscountFigmaCardData({
    required this.title,
    required this.subtitle,
    required this.priceLabel,
    required this.headerColor,
    required this.offer,
    required this.type,
  });

  final String title;
  final String subtitle;
  final String priceLabel;
  final Color headerColor;
  final DiscountCardOffer offer;
  final _DiscountCardType type;
}
