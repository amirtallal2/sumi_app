import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../community/presentation/screens/community_shared.dart';
import '../data/booking_data.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, this.initialCategory});

  final String? initialCategory;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  late String _selectedCategory;
  late final TextEditingController _searchController;
  final Set<String> _favoriteProviders = <String>{};
  String _selectedSort = 'الأقرب';
  bool _favoritesOnly = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = bookingCategories.contains(widget.initialCategory)
        ? widget.initialCategory!
        : bookingCategories.first;
    _searchController = TextEditingController()
      ..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BookingProvider> get _visibleProviders {
    Iterable<BookingProvider> result = bookingProviders;

    if (_selectedCategory != 'الكل') {
      result = result.where(
        (provider) => provider.category == _selectedCategory,
      );
    }

    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      result = result.where((provider) {
        return provider.title.contains(query) ||
            provider.location.contains(query) ||
            provider.tag.contains(query);
      });
    }
    if (_favoritesOnly) {
      result = result.where(
        (provider) => _favoriteProviders.contains(provider.title),
      );
    }

    final sorted = result.toList(growable: false);
    if (_selectedSort == 'الأقرب') {
      sorted.sort(
        (a, b) => _extractDistance(
          a.distance,
        ).compareTo(_extractDistance(b.distance)),
      );
    } else if (_selectedSort == 'الأعلى تقييمًا') {
      sorted.sort(
        (a, b) => double.parse(b.rating).compareTo(double.parse(a.rating)),
      );
    } else if (_selectedSort == 'المفتوح الآن') {
      sorted.sort((a, b) {
        if (a.isOpen == b.isOpen) {
          return 0;
        }
        return a.isOpen ? -1 : 1;
      });
    }

    return sorted;
  }

  List<BookingProvider> get _featuredProviders {
    return _visibleProviders
        .where((provider) => provider.isFeatured)
        .toList(growable: false);
  }

  void _toggleFavorite(String title) {
    setState(() {
      if (!_favoriteProviders.add(title)) {
        _favoriteProviders.remove(title);
      }
    });
  }

  double _extractDistance(String distanceText) {
    final match = RegExp(r'\d+(\.\d+)?').firstMatch(distanceText);
    return double.tryParse(match?.group(0) ?? '0') ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      bottomNavigationBar: const CommunityBottomNavigation(
        currentTab: CommunityNavTab.services,
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Row(
                children: [
                  const CommunityBackButton(),
                  const Spacer(),
                  Text(
                    'الحجز',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.title,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 38),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 104),
                children: [
                  Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: TextField(
                      controller: _searchController,
                      textAlign: TextAlign.right,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'ابحث عن خدمة أو موقع',
                        hintStyle: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: AppColors.textSoft, fontSize: 13),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        suffixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.textSoft,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'العروض والخصومات',
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.title,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF9A46D7), Color(0xFFC783F4)],
                        begin: AlignmentDirectional.centerStart,
                        end: AlignmentDirectional.centerEnd,
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'أفضل عروض حجز مقدمه.',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'اختاري الخدمة ومقدم الخدمة الأقرب لك ثم أكملي الطلب من نفس التدفق.',
                          textAlign: TextAlign.right,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontSize: 12,
                              ),
                        ),
                      ],
                    ),
                  ),
                  if (_featuredProviders.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 110,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        reverse: false,
                        itemCount: _featuredProviders.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final provider = _featuredProviders[index];
                          return _BookingOfferCard(
                            provider: provider,
                            onTap: () => Navigator.of(context).pushNamed(
                              AppRoutes.bookService,
                              arguments: BookServiceArgs(provider: provider),
                            ),
                            isFavorite: _favoriteProviders.contains(
                              provider.title,
                            ),
                            onFavoriteTap: () =>
                                _toggleFavorite(provider.title),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      reverse: false,
                      itemCount: bookingCategories.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final category = bookingCategories[index];
                        final isSelected = category == _selectedCategory;
                        return InkWell(
                          onTap: () =>
                              setState(() => _selectedCategory = category),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: isSelected
                                  ? null
                                  : Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              category,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textMuted,
                                    fontSize: 14,
                                  ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      reverse: false,
                      itemCount: const [
                        'الأقرب',
                        'الأعلى تقييمًا',
                        'المفتوح الآن',
                      ].length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        const sorts = [
                          'الأقرب',
                          'الأعلى تقييمًا',
                          'المفتوح الآن',
                        ];
                        final sort = sorts[index];
                        final isSelected = sort == _selectedSort;
                        return InkWell(
                          onTap: () => setState(() => _selectedSort = sort),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primarySurface
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary.withValues(alpha: 0.16)
                                    : AppColors.border,
                              ),
                            ),
                            child: Text(
                              sort,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.textMuted,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ChoiceChip(
                      label: Text(
                        _favoritesOnly
                            ? 'المفضلة فقط (${_visibleProviders.length})'
                            : 'المفضلة فقط',
                      ),
                      selected: _favoritesOnly,
                      selectedColor: AppColors.primarySurface,
                      labelStyle: TextStyle(
                        color: _favoritesOnly
                            ? AppColors.primary
                            : AppColors.textMuted,
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) =>
                          setState(() => _favoritesOnly = !_favoritesOnly),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'الأقرب إليك',
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.title,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_visibleProviders.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'لا توجد نتائج مطابقة حاليًا. جرّبي فلترًا آخر أو ابحثي باسم أقصر.',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textMuted,
                          height: 1.5,
                        ),
                      ),
                    )
                  else
                    ..._visibleProviders.map(
                      (provider) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _BookingProviderCard(
                          item: provider,
                          isFavorite: _favoriteProviders.contains(
                            provider.title,
                          ),
                          onFavoriteTap: () => _toggleFavorite(provider.title),
                          onTap: () => Navigator.of(context).pushNamed(
                            AppRoutes.bookService,
                            arguments: BookServiceArgs(provider: provider),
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
    );
  }
}

class _BookingOfferCard extends StatelessWidget {
  const _BookingOfferCard({
    required this.provider,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.onTap,
  });

  final BookingProvider provider;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 228,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                provider.imagePath,
                width: 72,
                height: 82,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 82,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      provider.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.title,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'خصم خاص على الحجز المباشر',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        height: 1.25,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Text(
                          provider.distance,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const Spacer(),
                        SizedBox.square(
                          dimension: 28,
                          child: IconButton(
                            onPressed: onFavoriteTap,
                            padding: EdgeInsets.zero,
                            icon: Icon(
                              isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: isFavorite
                                  ? const Color(0xFFE32B3D)
                                  : AppColors.textSoft,
                              size: 18,
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ],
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
}

class _BookingProviderCard extends StatelessWidget {
  const _BookingProviderCard({
    required this.item,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.onTap,
  });

  final BookingProvider item;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusColor = item.isOpen
        ? const Color(0xFF1AB385)
        : const Color(0xFFE32B3D);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.title,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          IconButton(
                            onPressed: onFavoriteTap,
                            icon: Icon(
                              isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: isFavorite
                                  ? const Color(0xFFE32B3D)
                                  : AppColors.textSoft,
                              size: 20,
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                          const Spacer(),
                          Text(
                            '⭐ ${item.rating}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: const Color(0xFFF68801),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                      Text(
                        item.description,
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textMuted,
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        alignment: WrapAlignment.start,
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _ProviderChip(
                            label: item.isOpen ? 'مفتوح الآن' : 'مغلق الآن',
                            color: statusColor,
                          ),
                          _ProviderChip(
                            label: item.location,
                            color: AppColors.primary,
                          ),
                          _ProviderChip(
                            label: item.distance,
                            color: const Color(0xFFF68801),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    item.imagePath,
                    width: 120,
                    height: 110,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),
          ),
          if (item.isFeatured)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: 54,
                height: 20,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(11),
                    topRight: Radius.circular(18),
                  ),
                  gradient: LinearGradient(
                    colors: [Color(0xFFFEBB69), Color(0xFFF68801)],
                  ),
                ),
                child: const Text(
                  'مميز',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProviderChip extends StatelessWidget {
  const _ProviderChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
