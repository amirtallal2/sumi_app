import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/store_data.dart';
import '../data/store_profile_data.dart';
import 'cart_screen.dart';
import 'store_message_screen.dart';

class StoreProductDetailsScreen extends StatefulWidget {
  const StoreProductDetailsScreen({super.key, required this.product});

  final StoreProduct product;

  @override
  State<StoreProductDetailsScreen> createState() =>
      _StoreProductDetailsScreenState();
}

class _StoreProductDetailsScreenState extends State<StoreProductDetailsScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  int _selectedColor = 0;
  late int _selectedSize;
  int _quantity = 1;
  bool _showSpecifications = false;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _selectedSize = widget.product.sizes.isEmpty
        ? 0
        : widget.product.sizes.length - 1;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final reviews = product.reviews;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  SizedBox(
                    height: 360,
                    child: Stack(
                      children: [
                        PageView.builder(
                          controller: _pageController,
                          reverse: false,
                          itemCount: product.galleryImages.length,
                          onPageChanged: (index) {
                            setState(() {
                              _currentPage = index;
                            });
                          },
                          itemBuilder: (context, index) {
                            return Image.asset(
                              product.galleryImages[index],
                              fit: BoxFit.cover,
                              width: double.infinity,
                            );
                          },
                        ),
                        Positioned(
                          top: 16,
                          right: 16,
                          child: _RoundIconButton(
                            icon: Icons.arrow_back_ios_new_rounded,
                            onTap: () => Navigator.of(context).maybePop(),
                          ),
                        ),
                        Positioned(
                          top: 16,
                          left: 16,
                          child: Row(
                            children: [
                              _RoundIconButton(
                                icon: _isFavorite
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: _isFavorite
                                    ? AppColors.accentRose
                                    : AppColors.title,
                                onTap: () {
                                  setState(() {
                                    _isFavorite = !_isFavorite;
                                  });
                                },
                              ),
                              const SizedBox(width: 8),
                              _RoundIconButton(
                                icon: Icons.share_outlined,
                                onTap: _shareProductLink,
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          bottom: 18,
                          left: 18,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.34),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${_currentPage + 1} / ${product.galleryImages.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.title,
                          textAlign: TextAlign.right,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: AppColors.title,
                                fontWeight: FontWeight.w800,
                                fontSize: 22,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          product.description,
                          textAlign: TextAlign.right,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.textMuted,
                                fontSize: 13,
                              ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Text(
                              product.oldPrice,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: AppColors.textSoft,
                                    fontSize: 13,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              product.price,
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 24,
                                  ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.warningBackground,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(product.rating),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 14,
                                    color: AppColors.accentOrange,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          product.ratingCount,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.textMuted,
                                fontSize: 13,
                              ),
                        ),
                        const SizedBox(height: 24),
                        _BlockTitle(title: 'اللون:'),
                        const SizedBox(height: 12),
                        Row(
                          children: List.generate(product.colors.length, (
                            index,
                          ) {
                            final color = product.colors[index];
                            final isSelected = _selectedColor == index;
                            return Padding(
                              padding: EdgeInsets.only(
                                left: index == product.colors.length - 1
                                    ? 0
                                    : 12,
                              ),
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    _selectedColor = index;
                                  });
                                },
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: color.color,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primary
                                          : Colors.transparent,
                                      width: 3,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).reversed.toList(growable: false),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            TextButton(
                              onPressed: _showSizeGuide,
                              child: const Text('دليل المقاسات'),
                            ),
                            const Spacer(),
                            _BlockTitle(title: 'الحجم'),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.start,
                          children: List.generate(product.sizes.length, (
                            index,
                          ) {
                            final isSelected = _selectedSize == index;
                            return InkWell(
                              onTap: () {
                                setState(() {
                                  _selectedSize = index;
                                });
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                width: 56,
                                height: 44,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primarySurface
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.border,
                                  ),
                                ),
                                child: Text(
                                  product.sizes[index],
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: isSelected
                                            ? AppColors.primary
                                            : AppColors.title,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          product.stockLabel,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.textMuted,
                                fontSize: 13,
                              ),
                        ),
                        const SizedBox(height: 24),
                        _StoreSellerCard(
                          onOpenProfile: () => Navigator.of(
                            context,
                          ).pushNamed(AppRoutes.storeProfile),
                          onOpenReviews: () => Navigator.of(
                            context,
                          ).pushNamed(AppRoutes.storeReviews),
                          onOpenMessage: () => Navigator.of(context).pushNamed(
                            AppRoutes.storeMessage,
                            arguments: StoreMessageArgs(
                              initialMessage:
                                  'مرحبًا، أريد الاستفسار عن المنتج ${product.title}.',
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _ToggleTab(
                                  label: 'المواصفات',
                                  isSelected: _showSpecifications,
                                  onTap: () {
                                    setState(() {
                                      _showSpecifications = true;
                                    });
                                  },
                                ),
                              ),
                              Expanded(
                                child: _ToggleTab(
                                  label: 'نظرة عامة',
                                  isSelected: !_showSpecifications,
                                  onTap: () {
                                    setState(() {
                                      _showSpecifications = false;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        if (_showSpecifications)
                          _SpecificationsBlock(product: product)
                        else
                          _OverviewBlock(
                            product: product,
                            onShowAllReviews: () =>
                                _showAllReviewsSheet(context, reviews),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 20,
                    offset: Offset(0, -6),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).pushNamed(
                          AppRoutes.cart,
                          arguments: CartScreenArgs(initialProduct: product),
                        ),
                        child: const Text('أضف للسلة'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 110,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: IconButton(
                              onPressed: () {
                                if (_quantity == 1) {
                                  return;
                                }
                                setState(() {
                                  _quantity -= 1;
                                });
                              },
                              icon: const Icon(Icons.remove_rounded),
                            ),
                          ),
                          Text('$_quantity'),
                          Expanded(
                            child: IconButton(
                              onPressed: () {
                                setState(() {
                                  _quantity += 1;
                                });
                              },
                              icon: const Icon(Icons.add_rounded),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAllReviewsSheet(
    BuildContext context,
    List<StoreReview> reviews,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final maxHeight = MediaQuery.of(context).size.height * 0.78;
        return SafeArea(
          top: false,
          child: Container(
            constraints: BoxConstraints(maxHeight: maxHeight),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'تقييمات العملاء',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.title,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: ListView.separated(
                    itemCount: reviews.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        _ReviewTile(review: reviews[index]),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _shareProductLink() async {
    await Clipboard.setData(
      ClipboardData(
        text: 'https://sumi.app/store/product/${widget.product.id}',
      ),
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم نسخ رابط المنتج')));
  }

  Future<void> _showSizeGuide() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'دليل المقاسات',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.title,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                ...widget.product.sizes.map(
                  (size) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FB),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: size == widget.product.sizes[_selectedSize]
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            size == widget.product.sizes[_selectedSize]
                                ? 'المحدد حاليًا'
                                : 'متاح',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color:
                                      size ==
                                          widget.product.sizes[_selectedSize]
                                      ? AppColors.primary
                                      : AppColors.textMuted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const Spacer(),
                          Text(
                            size,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.title,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StoreSellerCard extends StatelessWidget {
  const _StoreSellerCard({
    required this.onOpenProfile,
    required this.onOpenReviews,
    required this.onOpenMessage,
  });

  final VoidCallback onOpenProfile;
  final VoidCallback onOpenReviews;
  final VoidCallback onOpenMessage;

  @override
  Widget build(BuildContext context) {
    final profile = beautyStoreProfile;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FB),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                onTap: onOpenReviews,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warningBackground,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        profile.rating,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: AppColors.accentOrange,
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.name,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.title,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    profile.trustLabel,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF1AB385),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            profile.description,
            textAlign: TextAlign.right,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              OutlinedButton(
                onPressed: onOpenMessage,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(98, 44),
                  side: const BorderSide(color: AppColors.border),
                ),
                child: const Text('المحادثة'),
              ),
              const SizedBox(width: 10),
              FilledButton.tonal(
                onPressed: onOpenProfile,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primarySurface,
                  foregroundColor: AppColors.primary,
                  minimumSize: const Size(122, 44),
                ),
                child: const Text('تفاصيل المتجر'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OverviewBlock extends StatelessWidget {
  const _OverviewBlock({required this.product, required this.onShowAllReviews});

  final StoreProduct product;
  final VoidCallback onShowAllReviews;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...product.overviewHighlights.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              item,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.title,
                fontSize: 13,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            TextButton(
              onPressed: onShowAllReviews,
              child: const Text('عرض الكل'),
            ),
            const Spacer(),
            Text(
              'تقييم العملاء (${product.reviews.length})',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.title,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...product.reviews
            .take(3)
            .map(
              (review) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ReviewTile(review: review),
              ),
            ),
      ],
    );
  }
}

class _SpecificationsBlock extends StatelessWidget {
  const _SpecificationsBlock({required this.product});

  final StoreProduct product;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'المواصفات',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.title,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        ...product.specifications.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Icon(Icons.circle, size: 8, color: AppColors.primary),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final StoreReview review;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.warningBackground,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(review.rating, style: const TextStyle(fontSize: 10)),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.star_rounded,
                      size: 12,
                      color: AppColors.accentOrange,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    review.author,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.title,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    review.date,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSoft,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            review.comment,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _BlockTitle extends StatelessWidget {
  const _BlockTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      textAlign: TextAlign.right,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: AppColors.title,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _ToggleTab extends StatelessWidget {
  const _ToggleTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primarySurface : Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: isSelected ? AppColors.primary : AppColors.textMuted,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.onTap,
    this.color = AppColors.title,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }
}
