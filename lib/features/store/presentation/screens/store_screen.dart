import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../community/presentation/screens/community_shared.dart';
import '../data/store_data.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  int _currentCollection = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          children: [
            _StoreHeader(
              onCartTap: () => Navigator.of(context).pushNamed(AppRoutes.cart),
            ),
            const SizedBox(height: 24),
            _SectionTitle(
              title: 'أفضل العروض',
              action: 'عرض المزيد',
              onTap: () => Navigator.of(context).pushNamed(
                AppRoutes.search,
                arguments: storeCollections.first.title,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 184,
              child: PageView.builder(
                itemCount: storeCollections.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentCollection = index;
                  });
                },
                itemBuilder: (context, index) {
                  final item = storeCollections[index];
                  return _StoreHeroCard(
                    item: item,
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.search, arguments: item.title),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            _StoreBannerDots(
              count: storeCollections.length,
              currentIndex: _currentCollection,
            ),
            const SizedBox(height: 24),
            _SectionTitle(
              title: 'تسوق حسب احتياجاتك!',
              action: 'عرض المزيد',
              onTap: () => Navigator.of(context).pushNamed(
                AppRoutes.search,
                arguments: storeCategories.first.title,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: storeCategories
                  .map(
                    (item) => Expanded(
                      child: _StoreCategoryCard(
                        item: item,
                        onTap: () => Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.search, arguments: item.title),
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
            const SizedBox(height: 24),
            _SectionTitle(
              title: 'منتجات مميزة',
              action: 'عرض المزيد',
              onTap: () => Navigator.of(
                context,
              ).pushNamed(AppRoutes.search, arguments: 'المتجر'),
            ),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: storeProducts.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.60,
              ),
              itemBuilder: (context, index) {
                final product = storeProducts[index];
                return _StoreProductCard(
                  product: product,
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.storeProduct, arguments: product),
                );
              },
            ),
            const SizedBox(height: 24),
            _SectionTitle(
              title: 'أفضل الخصومات',
              action: 'عرض المزيد',
              onTap: () => Navigator.of(
                context,
              ).pushNamed(AppRoutes.search, arguments: 'المتجر'),
            ),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: storeProducts.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.60,
              ),
              itemBuilder: (context, index) {
                final product =
                    storeProducts[(index + 1) % storeProducts.length];
                return _StoreProductCard(
                  product: product,
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.storeProduct, arguments: product),
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: const _StoreBottomNavigation(),
    );
  }
}

class _StoreHeader extends StatelessWidget {
  const _StoreHeader({required this.onCartTap});

  final VoidCallback onCartTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: onCartTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              color: AppColors.title,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: InkWell(
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.search),
            borderRadius: BorderRadius.circular(18),
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Row(
                children: [
                  Icon(Icons.search_rounded, color: AppColors.textSoft),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'ابحث عن منتج أو تصنيف',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: AppColors.placeholder,
                        fontSize: 14,
                      ),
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

class _StoreHeroCard extends StatelessWidget {
  const _StoreHeroCard({required this.item, required this.onTap});

  final StoreCollection item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: item.accentColor,
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(30)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        item.badge,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.accentRed,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      item.title,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.title,
                        fontWeight: FontWeight.w800,
                        fontSize: 24,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.subtitle,
                      textAlign: TextAlign.right,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.title.withValues(alpha: 0.74),
                        fontSize: 13,
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  item.imagePath,
                  width: 108,
                  height: 148,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoreBannerDots extends StatelessWidget {
  const _StoreBannerDots({required this.count, required this.currentIndex});

  final int count;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        count,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: EdgeInsets.only(left: index == count - 1 ? 0 : 6),
          width: index == currentIndex ? 28 : 7,
          height: 7,
          decoration: BoxDecoration(
            color: index == currentIndex
                ? AppColors.primary
                : const Color(0xFFE4E7EE),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}

class _StoreCategoryCard extends StatelessWidget {
  const _StoreCategoryCard({required this.item, required this.onTap});

  final StoreCategoryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Column(
          children: [
            Container(
              height: 78,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: item.backgroundColor,
                borderRadius: BorderRadius.circular(22),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.asset(item.imagePath, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.title,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoreProductCard extends StatelessWidget {
  const _StoreProductCard({required this.product, required this.onTap});

  final StoreProduct product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  child: Image.asset(
                    product.imagePath,
                    height: 152,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: product.badge == 'جديد'
                          ? const Color(0xFF27CD81)
                          : const Color(0xFFA61E1E),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      product.badge,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.title,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warningBackground,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              product.rating,
                              style: const TextStyle(fontSize: 10),
                            ),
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
                      Text(
                        product.price.replaceAll('.00', ''),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.primary,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.action,
    required this.onTap,
  });

  final String title;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            padding: EdgeInsets.zero,
          ),
          child: Text(
            action,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        const Spacer(),
        Text(
          title,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.title,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _StoreBottomNavigation extends StatelessWidget {
  const _StoreBottomNavigation();

  @override
  Widget build(BuildContext context) {
    return const CommunityBottomNavigation(currentTab: CommunityNavTab.store);
  }
}
